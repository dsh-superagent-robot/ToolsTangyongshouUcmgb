// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct UCMAttributedText: UIViewRepresentable {
    let attributedUCMValue: NSAttributedString

    func makeUIView(context: Context) -> UITextView {
        let viewUCMValue = UITextView()
        viewUCMValue.isEditable = false
        viewUCMValue.backgroundColor = .clear
        viewUCMValue.attributedText = attributedUCMValue
        viewUCMValue.textContainerInset = UIEdgeInsets(top: 8, left: 0, bottom: 8, right: 0)
        return viewUCMValue
    }

    func updateUIView(_ viewUCMValue: UITextView, context: Context) {
        viewUCMValue.attributedText = attributedUCMValue
    }
}

struct MarkdownEditorUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @EnvironmentObject private var settingsUCMValue: UCMSettingsStore
    @Environment(\.dismiss) private var dismissUCMValue
    let recordIdentifierUCMValue: UUID?
    @State private var titleUCMValue = "未命名文档"
    @State private var textUCMValue = "# 未命名文档\n\n开始输入 Markdown 内容…"
    @State private var showsPreviewUCMValue = false
    @State private var messageUCMValue: String?
    @State private var showsMessageUCMValue = false
    @State private var isSavingUCMValue = false
    @State private var hasChangesUCMValue = false
    @State private var showsDiscardUCMValue = false
    @StateObject private var offlineStoreUCMValue = UCMOfflineTranslationStore()
    @State private var isTranslatingUCMValue = false
    @State private var showsTranslateUCMValue = false
    @State private var translateSourceUCMValue = "zh"
    @State private var translateTargetUCMValue = "en"

    private var recordUCMValue: RecordsUCMRecord? {
        guard let recordIdentifierUCMValue else { return nil }
        return contextUCMValue.ucmRecord(recordIdentifierUCMValue)
    }

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(
                titleUCMValue: recordUCMValue == nil ? "新建 Markdown" : "编辑 Markdown",
                trailingUCMValue: AnyView(
                    HStack(spacing: 12) {
                        Button(showsPreviewUCMValue ? "编辑" : "预览") {
                            showsPreviewUCMValue.toggle()
                        }
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(UCMTheme.brand)
                        Button {
                            saveUCMValue()
                        } label: {
                            Text(isSavingUCMValue ? "保存中…" : "保存")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(UCMTheme.brand)
                        }
                        .disabled(isSavingUCMValue)
                    }
                )
            )
            HStack(spacing: 10) {
                TextField("文档标题", text: $titleUCMValue)
                    .font(.system(size: 15, weight: .semibold))
                    .padding(12)
                    .background(UCMTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                Menu {
                    Button("导出 PDF") { exportPDFUCMValue() }
                    Button("导出 Word（HTML）") { exportWordUCMValue() }
                    Button("翻译全文") { showsTranslateUCMValue = true }
                    Button("分享原文") { shareMarkdownUCMValue() }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 19))
                        .foregroundStyle(UCMTheme.textPrimary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)

            if showsPreviewUCMValue {
                ScrollView {
                    UCMAttributedText(attributedUCMValue: contextUCMValue.markdownUCMValue.ucmAttributedString(markdownUCMValue: textUCMValue))
                        .padding(.horizontal, 16)
                }
            } else {
                TextEditor(text: $textUCMValue)
                    .font(.system(size: 14, design: .monospaced))
                    .scrollContentBackground(.hidden)
                    .padding(12)
                    .background(UCMTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .padding(.horizontal, 16)
                    .onChange(of: textUCMValue) { _ in hasChangesUCMValue = true }
                formatBar
            }
        }
        .background(UCMTheme.pageBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task {
            if let recordUCMValue {
                titleUCMValue = recordUCMValue.recordUCMTitle
                textUCMValue = recordUCMValue.recordUCMText ?? ""
                hasChangesUCMValue = false
            }
        }
        .alert("提示", isPresented: $showsMessageUCMValue) {
            Button("好", role: .cancel) {}
        } message: {
            Text(messageUCMValue ?? "")
        }
        .confirmationDialog("未保存的更改将被丢弃", isPresented: $showsDiscardUCMValue, titleVisibility: .visible) {
            Button("保留编辑", role: .cancel) {}
            Button("丢弃", role: .destructive) { dismissUCMValue() }
        }
        .confirmationDialog("翻译全文", isPresented: $showsTranslateUCMValue, titleVisibility: .visible) {
            Button("在线翻译（\(UCMLanguage.ucmSupported.first { $0.codeUCMValue == translateTargetUCMValue }?.nameUCMValue ?? "英语")）") {
                translateUCMValue(offline: false)
            }
            if settingsUCMValue.offlineTranslationEnabledUCMValue {
                Button("离线翻译（ML Kit）") { translateUCMValue(offline: true) }
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("译文会以对照形式追加到文末，不覆盖原文。离线翻译需要已下载语言包。")
        }
    }

    private var formatBar: some View {
        HStack(spacing: 14) {
            formatButton("H1", insert: "# ")
            formatButton("H2", insert: "## ")
            formatButton("粗体", insert: "**粗体**")
            formatButton("列表", insert: "- 项目")
            formatButton("引用", insert: "> ")
            formatButton("表格", insert: "| 列 1 | 列 2 |\n| --- | --- |\n| 内容 | 内容 |")
            Spacer()
            Button {
                if hasChangesUCMValue { showsDiscardUCMValue = true } else { dismissUCMValue() }
            } label: {
                Image(systemName: "chevron.left")
                    .foregroundStyle(UCMTheme.textTertiary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(UCMTheme.barBackground)
    }

    private func formatButton(_ titleUCMValue: String, insert textUCMValue: String) -> some View {
        Button {
            self.textUCMValue += (self.textUCMValue.hasSuffix("\n") ? "" : "\n") + textUCMValue + "\n"
        } label: {
            Text(titleUCMValue)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(UCMTheme.textSecondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(UCMTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
    }

    private func saveUCMValue() {
        guard !isSavingUCMValue else { return }
        isSavingUCMValue = true
        Task {
            defer { isSavingUCMValue = false }
            do {
                if var recordUCMValue {
                    recordUCMValue.recordUCMTitle = titleUCMValue
                    recordUCMValue.recordUCMText = textUCMValue
                    try await contextUCMValue.ucmApply(.saveUCMRecord(recordUCMValue))
                } else {
                    _ = try await contextUCMValue.libraryUCMValue.ucmSaveTextRecord(
                        titleUCMValue: titleUCMValue,
                        kindUCMKind: .markdown,
                        folderIDUCMValue: nil,
                        textUCMValue: textUCMValue
                    )
                }
                await contextUCMValue.ucmReload()
                hasChangesUCMValue = false
                UCMToastCenter.shared.showUCMToast("已保存")
            } catch {
                messageUCMValue = (error as? LocalizedError)?.errorDescription ?? "保存失败"
                showsMessageUCMValue = true
            }
        }
    }

    private func exportPDFUCMValue() {
        guard let dataUCMValue = contextUCMValue.markdownUCMValue.ucmPDFData(titleUCMValue: titleUCMValue, markdownUCMValue: textUCMValue),
              let urlUCMValue = contextUCMValue.ucmFileURL(for: dataUCMValue, fileNameUCMValue: "\(titleUCMValue).pdf") else {
            messageUCMValue = "PDF 导出失败"
            showsMessageUCMValue = true
            return
        }
        contextUCMValue.ucmShare([urlUCMValue])
    }

    private func exportWordUCMValue() {
        let htmlUCMValue = contextUCMValue.markdownUCMValue.ucmHTML(titleUCMValue: titleUCMValue, markdownUCMValue: textUCMValue)
        guard let dataUCMValue = htmlUCMValue.data(using: .utf8),
              let urlUCMValue = contextUCMValue.ucmFileURL(for: dataUCMValue, fileNameUCMValue: "\(titleUCMValue).doc") else {
            messageUCMValue = "Word 导出失败"
            showsMessageUCMValue = true
            return
        }
        contextUCMValue.ucmShare([urlUCMValue])
    }

    private func shareMarkdownUCMValue() {
        guard let dataUCMValue = textUCMValue.data(using: .utf8),
              let urlUCMValue = contextUCMValue.ucmFileURL(for: dataUCMValue, fileNameUCMValue: "\(titleUCMValue).md") else { return }
        contextUCMValue.ucmShare([urlUCMValue])
    }

    private func translateUCMValue(offline: Bool) {
        guard !isTranslatingUCMValue else { return }
        isTranslatingUCMValue = true
        Task {
            defer { isTranslatingUCMValue = false }
            do {
                let translatedUCMValue: String
                if offline {
                    translatedUCMValue = try await offlineStoreUCMValue.ucmTranslate(
                        textUCMValue: textUCMValue,
                        sourceUCMValue: translateSourceUCMValue,
                        targetUCMValue: translateTargetUCMValue
                    )
                } else {
                    translatedUCMValue = try await contextUCMValue.translationUCMValue.clientUCMValue.ucmTranslate(
                        textUCMValue: textUCMValue,
                        fromUCMValue: translateSourceUCMValue,
                        toUCMValue: translateTargetUCMValue
                    )
                }
                textUCMValue += "\n\n---\n\n## 译文\n\n\(translatedUCMValue)\n"
                hasChangesUCMValue = true
                UCMToastCenter.shared.showUCMToast("译文已以对照形式追加")
            } catch {
                messageUCMValue = (error as? LocalizedError)?.errorDescription ?? "翻译失败"
                showsMessageUCMValue = true
            }
        }
    }
}
