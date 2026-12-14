// Architecture: MicrokernelModules
// Layer: Feature module / Data
import Foundation
import SwiftUI
#if canImport(MLKitTranslate)
import MLKitTranslate
#endif

enum UCMOfflineModelStatus: String, Sendable {
    case downloaded
    case downloading
    case notDownloaded
    case unsupported

    var ucmTitle: String {
        switch self {
        case .downloaded: "已下载"
        case .downloading: "下载中"
        case .notDownloaded: "下载"
        case .unsupported: "不支持离线"
        }
    }
}

@MainActor
final class UCMOfflineTranslationStore: ObservableObject {
    @Published private(set) var statusesUCMValue: [String: UCMOfflineModelStatus] = [:]
    @Published private(set) var availableLanguagesUCMValue: [UCMLanguage] = []
    @Published var errorUCMValue: String?

    #if canImport(MLKitTranslate)
    private var downloadingCodesUCMValue: Set<String> = []
    #endif

    init() {
        availableLanguagesUCMValue = UCMLanguage.ucmSupported.filter { $0.codeUCMValue != "auto" }
        refreshUCMValue()
    }

    func refreshUCMValue() {
        #if canImport(MLKitTranslate)
        let allUCMValue = Set(TranslateLanguage.allLanguages())
        for languageUCMValue in availableLanguagesUCMValue {
            let languageCodeUCMValue = TranslateLanguage(rawValue: Self.ucmMLKitCode(languageUCMValue.codeUCMValue))
            guard allUCMValue.contains(languageCodeUCMValue) else {
                statusesUCMValue[languageUCMValue.codeUCMValue] = .unsupported
                continue
            }
            let modelUCMValue = TranslateRemoteModel.translateRemoteModel(language: languageCodeUCMValue)
            if ModelManager.modelManager().isModelDownloaded(modelUCMValue) {
                statusesUCMValue[languageUCMValue.codeUCMValue] = .downloaded
            } else if downloadingCodesUCMValue.contains(languageUCMValue.codeUCMValue) {
                statusesUCMValue[languageUCMValue.codeUCMValue] = .downloading
            } else {
                statusesUCMValue[languageUCMValue.codeUCMValue] = .notDownloaded
            }
        }
        #else
        for languageUCMValue in availableLanguagesUCMValue {
            statusesUCMValue[languageUCMValue.codeUCMValue] = .unsupported
        }
        #endif
    }

    func downloadUCMValue(_ languageUCMValue: UCMLanguage) {
        #if canImport(MLKitTranslate)
        let languageCodeUCMValue = TranslateLanguage(rawValue: Self.ucmMLKitCode(languageUCMValue.codeUCMValue))
        guard statusesUCMValue[languageUCMValue.codeUCMValue] != .downloading else { return }
        downloadingCodesUCMValue.insert(languageUCMValue.codeUCMValue)
        statusesUCMValue[languageUCMValue.codeUCMValue] = .downloading
        let modelUCMValue = TranslateRemoteModel.translateRemoteModel(language: languageCodeUCMValue)
        let conditionsUCMValue = ModelDownloadConditions(allowsCellularAccess: false, allowsBackgroundDownloading: true)
        _ = ModelManager.modelManager().download(modelUCMValue, conditions: conditionsUCMValue)
        Task { @MainActor [weak self] in
            guard let self else { return }
            for _ in 0..<120 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if ModelManager.modelManager().isModelDownloaded(modelUCMValue) {
                    self.downloadingCodesUCMValue.remove(languageUCMValue.codeUCMValue)
                    self.refreshUCMValue()
                    return
                }
            }
            self.downloadingCodesUCMValue.remove(languageUCMValue.codeUCMValue)
            self.statusesUCMValue[languageUCMValue.codeUCMValue] = .notDownloaded
            self.errorUCMValue = "语言包下载超时，请检查网络后重试"
        }
        #else
        errorUCMValue = "离线翻译组件未安装，无法下载语言包。"
        #endif
    }

    func ucmTranslate(textUCMValue: String, sourceUCMValue: String, targetUCMValue: String) async throws -> String {
        let textUCMValue = textUCMValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !textUCMValue.isEmpty else { throw AppUCMError.invalidUCMRequest }
        guard sourceUCMValue != "auto" else { throw AppUCMError.serverUCMFailure("离线翻译暂不支持自动检测，请手动选择源语言") }
        guard sourceUCMValue != targetUCMValue else { throw AppUCMError.serverUCMFailure("源语言和目标语言不能相同") }
        #if canImport(MLKitTranslate)
        let sourceLanguageUCMValue = TranslateLanguage(rawValue: Self.ucmMLKitCode(sourceUCMValue))
        let targetLanguageUCMValue = TranslateLanguage(rawValue: Self.ucmMLKitCode(targetUCMValue))
        let allUCMValue = Set(TranslateLanguage.allLanguages())
        guard allUCMValue.contains(sourceLanguageUCMValue), allUCMValue.contains(targetLanguageUCMValue) else {
            throw AppUCMError.serverUCMFailure("当前语言不支持 Google 离线翻译")
        }
        let sourceModelUCMValue = TranslateRemoteModel.translateRemoteModel(language: sourceLanguageUCMValue)
        let targetModelUCMValue = TranslateRemoteModel.translateRemoteModel(language: targetLanguageUCMValue)
        guard ModelManager.modelManager().isModelDownloaded(sourceModelUCMValue),
              ModelManager.modelManager().isModelDownloaded(targetModelUCMValue) else {
            throw AppUCMError.serverUCMFailure("请先下载源语言与目标语言的语言包")
        }
        let optionsUCMValue = TranslatorOptions(sourceLanguage: sourceLanguageUCMValue, targetLanguage: targetLanguageUCMValue)
        let translatorUCMValue = Translator.translator(options: optionsUCMValue)
        return try await withCheckedThrowingContinuation { continuationUCMValue in
            translatorUCMValue.translate(textUCMValue) { translatedUCMValue, errorUCMValue in
                let trimmedUCMValue = translatedUCMValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                if errorUCMValue != nil || trimmedUCMValue.isEmpty {
                    continuationUCMValue.resume(throwing: AppUCMError.serverUCMFailure("离线翻译失败，请确认语言包已下载"))
                } else {
                    continuationUCMValue.resume(returning: trimmedUCMValue)
                }
            }
        }
        #else
        throw AppUCMError.serverUCMFailure("离线翻译组件未安装")
        #endif
    }

    static func ucmMLKitCode(_ codeUCMValue: String) -> String {
        if codeUCMValue.hasPrefix("zh-Hant") { return "zh" }
        return codeUCMValue.components(separatedBy: "-").first ?? codeUCMValue
    }
}

struct OfflineLanguagesUCMScreen: View {
    @EnvironmentObject private var settingsUCMValue: UCMSettingsStore
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @StateObject private var storeUCMValue = UCMOfflineTranslationStore()

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(titleUCMValue: "离线翻译", subtitleUCMValue: "Google ML Kit · 端侧翻译")
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Toggle(isOn: $settingsUCMValue.offlineTranslationEnabledUCMValue) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("开启离线翻译")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(UCMTheme.textPrimary)
                            Text("离线翻译仅支持手动源语言，需先下载语言包。")
                                .font(.system(size: 10))
                                .foregroundStyle(UCMTheme.textTertiary)
                        }
                    }
                    .tint(UCMTheme.brand)
                    .padding(14)
                    .background(UCMTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))

                    if let errorUCMValue = storeUCMValue.errorUCMValue {
                        Text(errorUCMValue)
                            .font(.system(size: 11))
                            .foregroundStyle(.red)
                    }

                    VStack(spacing: 0) {
                        ForEach(storeUCMValue.availableLanguagesUCMValue) { languageUCMValue in
                            HStack(spacing: 10) {
                                Text(languageUCMValue.nameUCMValue)
                                    .font(.system(size: 13))
                                    .foregroundStyle(UCMTheme.textPrimary)
                                Text(languageUCMValue.codeUCMValue)
                                    .font(.system(size: 10))
                                    .foregroundStyle(UCMTheme.textTertiary)
                                Spacer()
                                let statusUCMValue = storeUCMValue.statusesUCMValue[languageUCMValue.codeUCMValue] ?? .unsupported
                                switch statusUCMValue {
                                case .downloaded:
                                    Text("已下载")
                                        .font(.system(size: 11))
                                        .foregroundStyle(UCMTheme.brand)
                                case .downloading:
                                    HStack(spacing: 6) {
                                        ProgressView().controlSize(.mini)
                                        Text("下载中")
                                            .font(.system(size: 11))
                                            .foregroundStyle(UCMTheme.textTertiary)
                                    }
                                case .notDownloaded:
                                    Button("下载") {
                                        storeUCMValue.downloadUCMValue(languageUCMValue)
                                    }
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(UCMTheme.brand)
                                case .unsupported:
                                    Text("不支持离线")
                                        .font(.system(size: 11))
                                        .foregroundStyle(UCMTheme.textTertiary)
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 11)
                            Divider().padding(.leading, 14)
                        }
                    }
                    .background(UCMTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))

                    Text("语言包由 Google ML Kit 提供，下载后可在无网络时翻译 Markdown 正文与表格。离线翻译不支持自动检测源语言。")
                        .font(.system(size: 10))
                        .foregroundStyle(UCMTheme.textTertiary)
                }
                .padding(16)
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { storeUCMValue.refreshUCMValue() }
    }
}
