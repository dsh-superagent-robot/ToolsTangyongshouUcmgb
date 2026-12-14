// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI
import UIKit

struct OCRUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @EnvironmentObject private var settingsUCMValue: UCMSettingsStore
    @EnvironmentObject private var subscriptionUCMValue: UCMSubscriptionStore
    let recordIdentifierUCMValue: UUID?
    @State private var selectedRecordIDUCMValue: UUID?
    @State private var selectedPageUCMValue = 0
    @State private var textUCMValue = ""
    @State private var isRecognizingUCMValue = false
    @State private var showsLanguageUCMValue = false
    @State private var messageUCMValue: String?
    @State private var showsMessageUCMValue = false
    @State private var showsPaywallUCMValue = false

    private var currentRecordUCMValue: RecordsUCMRecord? {
        guard let selectedRecordIDUCMValue else { return nil }
        return contextUCMValue.ucmRecord(selectedRecordIDUCMValue)
    }

    private var currentImageUCMValue: UIImage? {
        guard let pageUCMValue = currentRecordUCMValue?.recordUCMPages[safe: selectedPageUCMValue] else { return nil }
        return contextUCMValue.libraryUCMValue.ucmImage(for: pageUCMValue)
    }

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(
                titleUCMValue: "文字识别",
                subtitleUCMValue: currentRecordUCMValue?.recordUCMTitle,
                trailingUCMValue: currentRecordUCMValue == nil ? nil : AnyView(
                    Menu {
                        Button("识别当前页") { recognizeUCMValue(allPagesUCMValue: false) }
                        Button("识别全部页") { recognizeUCMValue(allPagesUCMValue: true) }
                        Button("选择语言") { showsLanguageUCMValue = true }
                        Button("复制文本") { copyUCMValue() }
                        Button("导出 TXT") { exportTXTUCMValue() }
                        Button("导出 Word") { exportWordUCMValue() }
                        Button("保存识别文字") { saveTextUCMValue() }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.system(size: 17))
                            .foregroundStyle(UCMTheme.textPrimary)
                    }
                )
            )
            if currentRecordUCMValue == nil {
                UCMRecordPicker(titleUCMValue: "选择文档") { recordUCMValue in
                    selectedRecordIDUCMValue = recordUCMValue.id
                    textUCMValue = recordUCMValue.recordUCMPages.first?.pageUCMOCRText ?? ""
                }
            } else {
                ScrollView {
                    VStack(spacing: 14) {
                        if let currentImageUCMValue {
                            Image(uiImage: currentImageUCMValue)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 240)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .padding(.horizontal, 16)
                        }
                        if let recordUCMValue = currentRecordUCMValue, recordUCMValue.recordUCMPages.count > 1 {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(Array(recordUCMValue.recordUCMPages.enumerated()), id: \.element.id) { indexUCMValue, pageUCMValue in
                                        Button {
                                            selectedPageUCMValue = indexUCMValue
                                            textUCMValue = pageUCMValue.pageUCMOCRText ?? ""
                                        } label: {
                                            Text("\(indexUCMValue + 1)")
                                                .font(.system(size: 12, weight: .semibold))
                                                .foregroundStyle(selectedPageUCMValue == indexUCMValue ? .white : UCMTheme.textSecondary)
                                                .frame(width: 30, height: 30)
                                                .background(selectedPageUCMValue == indexUCMValue ? UCMTheme.brand : UCMTheme.cardBackground)
                                                .clipShape(Circle())
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.horizontal, 16)
                            }
                        }
                        HStack(spacing: 10) {
                            Button {
                                recognizeUCMValue(allPagesUCMValue: false)
                            } label: {
                                Label(isRecognizingUCMValue ? "识别中…" : "识别当前页", systemImage: "text.viewfinder")
                                    .font(.system(size: 13, weight: .medium))
                            }
                            .buttonStyle(UCMSecondaryButtonStyle())
                            Button {
                                showsLanguageUCMValue = true
                            } label: {
                                Label(ucmLanguageName(settingsUCMValue.ocrLanguageUCMValue), systemImage: "globe")
                                    .font(.system(size: 13, weight: .medium))
                            }
                            .buttonStyle(UCMSecondaryButtonStyle())
                        }
                        .padding(.horizontal, 16)

                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("识别结果")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(UCMTheme.textPrimary)
                                Spacer()
                                Text("本地识别 · 不消耗积分")
                                    .font(.system(size: 10))
                                    .foregroundStyle(UCMTheme.textTertiary)
                            }
                            TextEditor(text: $textUCMValue)
                                .font(.system(size: 13))
                                .frame(minHeight: 260)
                                .scrollContentBackground(.hidden)
                                .padding(8)
                                .background(UCMTheme.cardBackground)
                                .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
                        }
                        .padding(.horizontal, 16)
                        Text("提示：识别结果可编辑，保存后会写入文档的全文检索。低置信度文字可能不准确。")
                            .font(.system(size: 10))
                            .foregroundStyle(UCMTheme.textTertiary)
                            .padding(.horizontal, 16)
                    }
                    .padding(.vertical, 12)
                }
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            if let recordIdentifierUCMValue {
                selectedRecordIDUCMValue = recordIdentifierUCMValue
                textUCMValue = contextUCMValue.ucmRecord(recordIdentifierUCMValue)?.recordUCMPages[safe: 0]?.pageUCMOCRText ?? ""
            }
        }
        .sheet(isPresented: $showsLanguageUCMValue) {
            NavigationStack {
                List {
                    ForEach(UCMLanguage.ucmSupported.filter { $0.codeUCMValue != "auto" }) { languageUCMValue in
                        Button {
                            let codeUCMValue = languageUCMValue.codeUCMValue
                            settingsUCMValue.ocrLanguageUCMValue = codeUCMValue == "zh" ? "zh-Hans" : (codeUCMValue == "zh-Hant-tw" ? "zh-Hant" : codeUCMValue)
                            showsLanguageUCMValue = false
                        } label: {
                            HStack {
                                Text(languageUCMValue.nameUCMValue)
                                Spacer()
                                if ucmLanguageName(settingsUCMValue.ocrLanguageUCMValue) == languageUCMValue.nameUCMValue {
                                    Image(systemName: "checkmark").foregroundStyle(UCMTheme.brand)
                                }
                            }
                        }
                        .foregroundStyle(UCMTheme.textPrimary)
                    }
                }
                .navigationTitle("识别语言")
                .navigationBarTitleDisplayMode(.inline)
            }
        }
        .alert("提示", isPresented: $showsMessageUCMValue) {
            Button("好", role: .cancel) {}
        } message: {
            Text(messageUCMValue ?? "")
        }
        .alert("今日免费识别次数已用完", isPresented: $showsPaywallUCMValue) {
            Button("稍后再说", role: .cancel) {}
            Button("升级会员") { contextUCMValue.ucmPresentPaywall() }
        } message: {
            Text("免费版每天可识别 3 次，升级会员后可不限次数使用，识别仍在本机完成。")
        }
    }

    private func ucmLanguageName(_ codeUCMValue: String) -> String {
        let normalizedUCMValue = codeUCMValue.replacingOccurrences(of: "-Hans", with: "").replacingOccurrences(of: "-Hant", with: "")
        return UCMLanguage.ucmSupported.first { $0.codeUCMValue == normalizedUCMValue }?.nameUCMValue
            ?? UCMLanguage.ucmSupported.first { $0.codeUCMValue == codeUCMValue }?.nameUCMValue
            ?? "简体中文"
    }

    private func recognizeUCMValue(allPagesUCMValue: Bool) {
        guard !isRecognizingUCMValue, let recordUCMValue = currentRecordUCMValue else { return }
        if !subscriptionUCMValue.isPremiumUCMValue && settingsUCMValue.ucmOCRDailyUsed >= 3 {
            showsPaywallUCMValue = true
            return
        }
        isRecognizingUCMValue = true
        let pagesUCMValue = allPagesUCMValue ? Array(recordUCMValue.recordUCMPages.prefix(30)) : [recordUCMValue.recordUCMPages[safe: selectedPageUCMValue]].compactMap { $0 }
        Task {
            defer { isRecognizingUCMValue = false }
            var textsUCMValue: [String] = []
            var updatedRecordUCMValue = recordUCMValue
            for pageUCMValue in pagesUCMValue {
                guard let imageUCMValue = contextUCMValue.libraryUCMValue.ucmImage(for: pageUCMValue) else { continue }
                do {
                    let resultUCMValue = try OCRUCMFeature().ucmRecognize(
                        imageUCMValue: imageUCMValue,
                        languagesUCMValue: [settingsUCMValue.ocrLanguageUCMValue, "en-US"]
                    )
                    guard !resultUCMValue.plainTextUCMValue.isEmpty else { continue }
                    textsUCMValue.append(resultUCMValue.plainTextUCMValue)
                    if let indexUCMValue = updatedRecordUCMValue.recordUCMPages.firstIndex(where: { $0.id == pageUCMValue.id }) {
                        updatedRecordUCMValue.recordUCMPages[indexUCMValue].pageUCMOCRText = resultUCMValue.plainTextUCMValue
                    }
                } catch {
                    continue
                }
            }
            guard !textsUCMValue.isEmpty else {
                messageUCMValue = "未识别到文字，请尝试更换语言或重新拍摄。"
                showsMessageUCMValue = true
                return
            }
            settingsUCMValue.ucmIncrementOCRDaily()
            textUCMValue = textsUCMValue.joined(separator: "\n\n")
            do {
                try await contextUCMValue.ucmApply(.saveUCMRecord(updatedRecordUCMValue))
                await contextUCMValue.ucmReload()
            } catch {
                messageUCMValue = "识别结果保存失败"
                showsMessageUCMValue = true
            }
        }
    }

    private func saveTextUCMValue() {
        guard let recordUCMValue = currentRecordUCMValue,
              recordUCMValue.recordUCMPages.indices.contains(selectedPageUCMValue) else { return }
        var updatedUCMValue = recordUCMValue
        updatedUCMValue.recordUCMPages[selectedPageUCMValue].pageUCMOCRText = textUCMValue
        Task {
            do {
                try await contextUCMValue.ucmApply(.saveUCMRecord(updatedUCMValue))
                await contextUCMValue.ucmReload()
                UCMToastCenter.shared.showUCMToast("识别文字已保存")
            } catch {
                messageUCMValue = "保存失败"
                showsMessageUCMValue = true
            }
        }
    }

    private func copyUCMValue() {
        UIPasteboard.general.string = textUCMValue
        UCMToastCenter.shared.showUCMToast("文本已复制")
    }

    private func exportWordUCMValue() {
        guard !textUCMValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            messageUCMValue = "没有可导出的内容"
            showsMessageUCMValue = true
            return
        }
        let htmlUCMValue = contextUCMValue.markdownUCMValue.ucmHTML(
            titleUCMValue: currentRecordUCMValue?.recordUCMTitle ?? "文字识别",
            markdownUCMValue: textUCMValue
        )
        guard let dataUCMValue = htmlUCMValue.data(using: .utf8),
              let urlUCMValue = contextUCMValue.ucmFileURL(for: dataUCMValue, fileNameUCMValue: "文字识别.doc") else {
            messageUCMValue = "导出失败"
            showsMessageUCMValue = true
            return
        }
        contextUCMValue.ucmShare([urlUCMValue])
    }

    private func exportTXTUCMValue() {
        guard !textUCMValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            messageUCMValue = "没有可导出的内容"
            showsMessageUCMValue = true
            return
        }
        guard let dataUCMValue = textUCMValue.data(using: .utf8),
              let urlUCMValue = contextUCMValue.ucmFileURL(for: dataUCMValue, fileNameUCMValue: "\(currentRecordUCMValue?.recordUCMTitle ?? "文字识别").txt") else {
            messageUCMValue = "导出失败"
            showsMessageUCMValue = true
            return
        }
        contextUCMValue.ucmShare([urlUCMValue])
    }
}

extension Array {
    subscript(safe indexUCMValue: Int) -> Element? {
        indices.contains(indexUCMValue) ? self[indexUCMValue] : nil
    }
}
