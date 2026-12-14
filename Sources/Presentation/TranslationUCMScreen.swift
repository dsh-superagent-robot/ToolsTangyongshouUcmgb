// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI
import UIKit

struct TranslationUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @EnvironmentObject private var settingsUCMValue: UCMSettingsStore
    let recordIdentifierUCMValue: UUID?
    @State private var selectedRecordIDUCMValue: UUID?
    @State private var sourceUCMValue = "auto"
    @State private var targetUCMValue = "en"
    @State private var paragraphsUCMValue: [UCMTranslationParagraph] = []
    @State private var isWorkingUCMValue = false
    @State private var progressTextUCMValue = ""
    @State private var messageUCMValue: String?
    @State private var showsMessageUCMValue = false
    @State private var showsSourcePickerUCMValue = false
    @State private var showsTargetPickerUCMValue = false
    @State private var offlineUCMValue = false
    @StateObject private var offlineStoreUCMValue = UCMOfflineTranslationStore()
    @State private var originalTextUCMValue = ""

    private var currentRecordUCMValue: RecordsUCMRecord? {
        guard let selectedRecordIDUCMValue else { return nil }
        return contextUCMValue.ucmRecord(selectedRecordIDUCMValue)
    }

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(
                titleUCMValue: "文档翻译",
                subtitleUCMValue: currentRecordUCMValue?.recordUCMTitle,
                trailingUCMValue: currentRecordUCMValue == nil ? nil : AnyView(
                    Menu {
                        Button("保存译文为文档") { saveTranslationUCMValue() }
                        Button("分享译文 TXT") { shareTranslationUCMValue() }
                        Button("重新翻译") { translateUCMValue() }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.system(size: 17))
                            .foregroundStyle(UCMTheme.textPrimary)
                    }
                )
            )
            if currentRecordUCMValue == nil {
                UCMRecordPicker(titleUCMValue: "选择要翻译的文档") { recordUCMValue in
                    selectedRecordIDUCMValue = recordUCMValue.id
                }
            } else {
                ScrollView {
                    VStack(spacing: 14) {
                        languageBar
                        if isWorkingUCMValue {
                            VStack(spacing: 8) {
                                ProgressView().tint(UCMTheme.brand)
                                Text(progressTextUCMValue.isEmpty ? "正在准备…" : progressTextUCMValue)
                                    .font(.system(size: 12))
                                    .foregroundStyle(UCMTheme.textSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(20)
                            .background(UCMTheme.cardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
                            .padding(.horizontal, 16)
                        }
                        if paragraphsUCMValue.isEmpty {
                            UCMEmptyState(
                                iconUCMValue: "character.bubble",
                                titleUCMValue: "还没有译文",
                                messageUCMValue: "选择语言后点击「开始翻译」。文档文字会先在本机识别。"
                            )
                            .frame(height: 260)
                        } else {
                            VStack(spacing: 8) {
                                ForEach($paragraphsUCMValue) { $paragraphUCMValue in
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(paragraphUCMValue.sourceUCMValue)
                                            .font(.system(size: 12))
                                            .foregroundStyle(UCMTheme.textTertiary)
                                        if paragraphUCMValue.failedUCMValue {
                                            HStack {
                                                Text("翻译失败，点击重试")
                                                    .font(.system(size: 13))
                                                    .foregroundStyle(.red)
                                                Spacer()
                                                Button("重试") {
                                                    retryParagraphUCMValue(paragraphUCMValue.id)
                                                }
                                                .font(.system(size: 12, weight: .medium))
                                                .foregroundStyle(UCMTheme.brand)
                                            }
                                        } else if paragraphUCMValue.translatedUCMValue.isEmpty {
                                            Text("等待翻译…")
                                                .font(.system(size: 13))
                                                .foregroundStyle(UCMTheme.textTertiary)
                                        } else {
                                            Text(paragraphUCMValue.translatedUCMValue)
                                                .font(.system(size: 14))
                                                .foregroundStyle(UCMTheme.textPrimary)
                                                .fixedSize(horizontal: false, vertical: true)
                                        }
                                    }
                                    .padding(12)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(UCMTheme.cardBackground)
                                    .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.vertical, 12)
                }
                HStack(spacing: 12) {
                    Toggle("离线翻译", isOn: $offlineUCMValue)
                        .tint(UCMTheme.brand)
                        .font(.system(size: 12))
                    Spacer()
                    Button {
                        translateUCMValue()
                    } label: {
                        Text(isWorkingUCMValue ? "翻译中…" : "开始翻译")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 11)
                            .background(UCMTheme.brand)
                            .clipShape(Capsule())
                    }
                    .disabled(isWorkingUCMValue)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(UCMTheme.barBackground)
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            if let recordIdentifierUCMValue { selectedRecordIDUCMValue = recordIdentifierUCMValue }
            targetUCMValue = settingsUCMValue.targetLanguageUCMValue
            offlineUCMValue = settingsUCMValue.offlineTranslationEnabledUCMValue
            if let recordUCMValue = currentRecordUCMValue {
                originalTextUCMValue = recordUCMValue.recordUCMText ?? ""
            }
        }
        .sheet(isPresented: $showsSourcePickerUCMValue) {
            languagePicker(titleUCMValue: "选择源语言", allowAutoUCMValue: !offlineUCMValue, selectedUCMValue: $sourceUCMValue)
        }
        .sheet(isPresented: $showsTargetPickerUCMValue) {
            languagePicker(titleUCMValue: "选择目标语言", allowAutoUCMValue: false, selectedUCMValue: $targetUCMValue)
        }
        .alert("提示", isPresented: $showsMessageUCMValue) {
            Button("好", role: .cancel) {}
        } message: {
            Text(messageUCMValue ?? "")
        }
    }

    private var languageBar: some View {
        HStack(spacing: 8) {
            Button {
                showsSourcePickerUCMValue = true
            } label: {
                languagePill(titleUCMValue: "源：\(languageNameUCMValue(sourceUCMValue))")
            }
            Image(systemName: "arrow.right")
                .font(.system(size: 12))
                .foregroundStyle(UCMTheme.textTertiary)
            Button {
                showsTargetPickerUCMValue = true
            } label: {
                languagePill(titleUCMValue: "目标：\(languageNameUCMValue(targetUCMValue))")
            }
            Button {
                swap(UCMValue: &sourceUCMValue, &targetUCMValue)
            } label: {
                Image(systemName: "arrow.left.arrow.right")
                    .font(.system(size: 12))
                    .foregroundStyle(UCMTheme.brand)
                    .padding(8)
                    .background(UCMTheme.cardBackground)
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 16)
    }

    private func languagePill(titleUCMValue: String) -> some View {
        Text(titleUCMValue)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(UCMTheme.textPrimary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(UCMTheme.cardBackground)
            .clipShape(Capsule())
    }

    private func languageNameUCMValue(_ codeUCMValue: String) -> String {
        UCMLanguage.ucmSupported.first { $0.codeUCMValue == codeUCMValue }?.nameUCMValue ?? codeUCMValue
    }

    private func swap(UCMValue firstUCMValue: inout String, _ secondUCMValue: inout String) {
        let temporaryUCMValue = firstUCMValue == "auto" ? "zh" : firstUCMValue
        firstUCMValue = secondUCMValue
        secondUCMValue = temporaryUCMValue
    }

    private func languagePicker(titleUCMValue: String, allowAutoUCMValue: Bool, selectedUCMValue: Binding<String>) -> some View {
        NavigationStack {
            List {
                ForEach(UCMLanguage.ucmSupported.filter { allowAutoUCMValue || $0.codeUCMValue != "auto" }) { languageUCMValue in
                    Button {
                        selectedUCMValue.wrappedValue = languageUCMValue.codeUCMValue
                        settingsUCMValue.targetLanguageUCMValue = targetUCMValue
                        if titleUCMValue == "选择源语言" { showsSourcePickerUCMValue = false }
                        else { showsTargetPickerUCMValue = false }
                    } label: {
                        HStack {
                            Text(languageUCMValue.nameUCMValue)
                            Text(languageUCMValue.codeUCMValue)
                                .font(.system(size: 10))
                                .foregroundStyle(UCMTheme.textTertiary)
                            Spacer()
                            if selectedUCMValue.wrappedValue == languageUCMValue.codeUCMValue {
                                Image(systemName: "checkmark").foregroundStyle(UCMTheme.brand)
                            }
                        }
                    }
                    .foregroundStyle(UCMTheme.textPrimary)
                }
            }
            .navigationTitle(titleUCMValue)
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.medium])
    }

    private func translateUCMValue() {
        guard !isWorkingUCMValue, let recordUCMValue = currentRecordUCMValue else { return }
        if offlineUCMValue && sourceUCMValue == "auto" {
            messageUCMValue = "离线翻译暂不支持自动检测，请手动选择源语言"
            showsMessageUCMValue = true
            return
        }
        if offlineUCMValue && sourceUCMValue == targetUCMValue {
            messageUCMValue = "源语言和目标语言不能相同"
            showsMessageUCMValue = true
            return
        }
        isWorkingUCMValue = true
        progressTextUCMValue = "正在提取文字…"
        Task {
            defer { isWorkingUCMValue = false }
            var textUCMValue = recordUCMValue.recordUCMText ?? ""
            if textUCMValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                var collectedUCMValue: [String] = []
                let pagesUCMValue = recordUCMValue.recordUCMPages.prefix(5)
                for pageUCMValue in pagesUCMValue {
                    guard let imageUCMValue = contextUCMValue.libraryUCMValue.ucmImage(for: pageUCMValue) else { continue }
                    if let resultUCMValue = try? OCRUCMFeature().ucmRecognize(
                        imageUCMValue: imageUCMValue,
                        languagesUCMValue: [settingsUCMValue.ocrLanguageUCMValue, "en-US"]
                    ) {
                        collectedUCMValue.append(resultUCMValue.plainTextUCMValue)
                    }
                }
                textUCMValue = collectedUCMValue.joined(separator: "\n")
            }
            guard !textUCMValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                messageUCMValue = "未识别到可翻译的文字，请先使用 OCR 提取文字。"
                showsMessageUCMValue = true
                return
            }
            originalTextUCMValue = textUCMValue
            var generatedUCMValue = UCMTranslationFeature.ucmParagraphs(from: textUCMValue)
            guard !generatedUCMValue.isEmpty else {
                messageUCMValue = "没有可翻译的段落"
                showsMessageUCMValue = true
                return
            }
            progressTextUCMValue = "翻译中（0/\(generatedUCMValue.count)）"
            if offlineUCMValue {
                for indexUCMValue in generatedUCMValue.indices {
                    do {
                        let translatedUCMValue = try await offlineStoreUCMValue.ucmTranslate(
                            textUCMValue: generatedUCMValue[indexUCMValue].sourceUCMValue,
                            sourceUCMValue: sourceUCMValue,
                            targetUCMValue: targetUCMValue
                        )
                        generatedUCMValue[indexUCMValue].translatedUCMValue = translatedUCMValue
                    } catch {
                        generatedUCMValue[indexUCMValue].failedUCMValue = true
                    }
                    progressTextUCMValue = "翻译中（\(indexUCMValue + 1)/\(generatedUCMValue.count)）"
                }
            } else {
                generatedUCMValue = await contextUCMValue.translationUCMValue.ucmTranslateParagraphs(
                    generatedUCMValue,
                    fromUCMValue: sourceUCMValue,
                    toUCMValue: targetUCMValue
                )
                progressTextUCMValue = "翻译完成"
            }
            paragraphsUCMValue = generatedUCMValue
            let failedUCMValue = generatedUCMValue.filter(\.failedUCMValue).count
            if failedUCMValue > 0 {
                messageUCMValue = "有 \(failedUCMValue) 段翻译失败，可点击重试。"
                showsMessageUCMValue = true
            }
        }
    }

    private func retryParagraphUCMValue(_ identifierUCMValue: UUID) {
        guard let indexUCMValue = paragraphsUCMValue.firstIndex(where: { $0.id == identifierUCMValue }) else { return }
        let sourceTextUCMValue = paragraphsUCMValue[indexUCMValue].sourceUCMValue
        Task {
            do {
                let translatedUCMValue: String
                if offlineUCMValue {
                    translatedUCMValue = try await offlineStoreUCMValue.ucmTranslate(
                        textUCMValue: sourceTextUCMValue,
                        sourceUCMValue: sourceUCMValue,
                        targetUCMValue: targetUCMValue
                    )
                } else {
                    translatedUCMValue = try await contextUCMValue.translationUCMValue.clientUCMValue.ucmTranslate(
                        textUCMValue: sourceTextUCMValue,
                        fromUCMValue: sourceUCMValue,
                        toUCMValue: targetUCMValue
                    )
                }
                paragraphsUCMValue[indexUCMValue].translatedUCMValue = translatedUCMValue
                paragraphsUCMValue[indexUCMValue].failedUCMValue = false
            } catch {
                paragraphsUCMValue[indexUCMValue].failedUCMValue = true
            }
        }
    }

    private var translatedTextUCMValue: String {
        paragraphsUCMValue
            .map { $0.translatedUCMValue.isEmpty ? $0.sourceUCMValue : $0.translatedUCMValue }
            .joined(separator: "\n")
    }

    private func saveTranslationUCMValue() {
        guard !translatedTextUCMValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            messageUCMValue = "没有可保存的译文"
            showsMessageUCMValue = true
            return
        }
        let titleUCMValue = "译文_" + (currentRecordUCMValue?.recordUCMTitle ?? "文档")
        Task {
            do {
                _ = try await contextUCMValue.libraryUCMValue.ucmSaveTextRecord(
                    titleUCMValue: titleUCMValue,
                    kindUCMKind: .text,
                    folderIDUCMValue: nil,
                    textUCMValue: translatedTextUCMValue,
                    metadataUCMValue: ["source": "translation", "target": targetUCMValue]
                )
                await contextUCMValue.ucmReload()
                UCMToastCenter.shared.showUCMToast("译文已保存为文档")
            } catch {
                messageUCMValue = (error as? LocalizedError)?.errorDescription ?? "保存失败"
                showsMessageUCMValue = true
            }
        }
    }

    private func shareTranslationUCMValue() {
        guard let dataUCMValue = translatedTextUCMValue.data(using: .utf8),
              let urlUCMValue = contextUCMValue.ucmFileURL(for: dataUCMValue, fileNameUCMValue: "译文.txt") else { return }
        contextUCMValue.ucmShare([urlUCMValue])
    }
}
