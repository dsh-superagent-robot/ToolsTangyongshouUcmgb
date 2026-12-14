// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI

struct DocumentDetailUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @Environment(\.dismiss) private var dismissUCMValue
    let recordUCMValue: RecordsUCMRecord
    @State private var selectedPageUCMValue = 0
    @State private var showsRenameUCMValue = false
    @State private var renameTextUCMValue = ""
    @State private var showsMoveUCMValue = false
    @State private var showsDeleteUCMValue = false
    @State private var messageUCMValue: String?
    @State private var showsMessageUCMValue = false
    @State private var isWorkingUCMValue = false

    private var currentRecordUCMValue: RecordsUCMRecord {
        contextUCMValue.ucmRecord(recordUCMValue.id) ?? recordUCMValue
    }

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(
                titleUCMValue: currentRecordUCMValue.recordUCMTitle,
                subtitleUCMValue: currentRecordUCMValue.ucmSubtitle,
                trailingUCMValue: AnyView(
                    Menu {
                        Button("重命名") {
                            renameTextUCMValue = currentRecordUCMValue.recordUCMTitle
                            showsRenameUCMValue = true
                        }
                        Button("移动到文件夹") { showsMoveUCMValue = true }
                        Button("分享 PDF") { sharePDFUCMValue() }
                        Button("打印") { printUCMValue() }
                        Divider()
                        Button("删除", role: .destructive) { showsDeleteUCMValue = true }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.system(size: 17))
                            .foregroundStyle(UCMTheme.textPrimary)
                    }
                )
            )
            ScrollView {
                VStack(spacing: 16) {
                    if currentRecordUCMValue.recordUCMPages.isEmpty {
                        if let textUCMValue = currentRecordUCMValue.recordUCMText {
                            textPreview(textUCMValue)
                        } else {
                            UCMEmptyState(iconUCMValue: "doc", titleUCMValue: "没有可预览的内容")
                                .frame(height: 300)
                        }
                    } else {
                        pagePreview
                    }
                    actionGrid
                    infoCard
                }
                .padding(.bottom, 30)
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .alert("重命名", isPresented: $showsRenameUCMValue) {
            TextField("文档名称", text: $renameTextUCMValue)
            Button("取消", role: .cancel) {}
            Button("保存") {
                var updatedUCMValue = currentRecordUCMValue
                updatedUCMValue.recordUCMTitle = renameTextUCMValue
                Task {
                    do {
                        try await contextUCMValue.ucmApply(.saveUCMRecord(updatedUCMValue))
                        await contextUCMValue.ucmReload()
                    } catch {
                        messageUCMValue = (error as? LocalizedError)?.errorDescription ?? "重命名失败"
                        showsMessageUCMValue = true
                    }
                }
            }
        }
        .sheet(isPresented: $showsMoveUCMValue) {
            NavigationStack {
                List {
                    Button("文档库根目录") {
                        moveUCMValue(to: nil)
                    }
                    ForEach(contextUCMValue.foldersUCMValue) { folderUCMValue in
                        Button(folderUCMValue.folderUCMName) {
                            moveUCMValue(to: folderUCMValue.id)
                        }
                    }
                }
                .navigationTitle("移动到")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("取消") { showsMoveUCMValue = false }
                    }
                }
            }
            .presentationDetents([.medium])
        }
        .alert("删除文档？", isPresented: $showsDeleteUCMValue) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) {
                Task {
                    do {
                        try await contextUCMValue.ucmDelete(currentRecordUCMValue)
                        dismissUCMValue()
                    } catch {
                        messageUCMValue = (error as? LocalizedError)?.errorDescription ?? "删除失败"
                        showsMessageUCMValue = true
                    }
                }
            }
        } message: {
            Text("删除后不可恢复，文档中的图片也会一并删除。")
        }
        .alert("提示", isPresented: $showsMessageUCMValue) {
            Button("好", role: .cancel) {}
        } message: {
            Text(messageUCMValue ?? "")
        }
    }

    private var pagePreview: some View {
        VStack(spacing: 8) {
            TabView(selection: $selectedPageUCMValue) {
                ForEach(Array(currentRecordUCMValue.recordUCMPages.enumerated()), id: \.element.id) { indexUCMValue, pageUCMValue in
                    Group {
                        if let imageUCMValue = contextUCMValue.libraryUCMValue.ucmImage(for: pageUCMValue) {
                            Image(uiImage: imageUCMValue)
                                .resizable()
                                .scaledToFit()
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        } else {
                            UCMEmptyState(iconUCMValue: "photo", titleUCMValue: "图片无法读取")
                        }
                    }
                    .padding(.horizontal, 16)
                    .tag(indexUCMValue)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 430)
            if currentRecordUCMValue.recordUCMPages.count > 1 {
                HStack(spacing: 6) {
                    ForEach(0..<currentRecordUCMValue.recordUCMPages.count, id: \.self) { indexUCMValue in
                        Circle()
                            .fill(indexUCMValue == selectedPageUCMValue ? UCMTheme.brand : UCMTheme.textTertiary.opacity(0.3))
                            .frame(width: 5, height: 5)
                    }
                }
            }
            Text("第 \(selectedPageUCMValue + 1) / \(currentRecordUCMValue.recordUCMPages.count) 页")
                .font(.system(size: 11))
                .foregroundStyle(UCMTheme.textTertiary)
        }
    }

    private func textPreview(_ textUCMValue: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(currentRecordUCMValue.recordUCMKind == .markdown ? "Markdown 内容" : "文本内容")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(UCMTheme.textPrimary)
            ScrollView {
                Text(textUCMValue)
                    .font(.system(size: 13))
                    .foregroundStyle(UCMTheme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxHeight: 400)
        }
        .padding(16)
        .background(UCMTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
        .padding(.horizontal, 16)
    }

    private var actionGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 14) {
            if currentRecordUCMValue.recordUCMKind == .markdown {
                NavigationLink(value: UCMRoute.markdown(currentRecordUCMValue.id)) {
                    actionLabel(titleUCMValue: "编辑", iconUCMValue: "slider.horizontal.3")
                }
                .buttonStyle(.plain)
            } else {
                NavigationLink(value: UCMRoute.editor(currentRecordUCMValue.id)) {
                    actionLabel(titleUCMValue: "编辑", iconUCMValue: "slider.horizontal.3")
                }
                .buttonStyle(.plain)
            }
            NavigationLink(value: UCMRoute.ocr(currentRecordUCMValue.id)) {
                actionLabel(titleUCMValue: "OCR", iconUCMValue: "text.viewfinder")
            }
            .buttonStyle(.plain)
            NavigationLink(value: UCMRoute.translation(currentRecordUCMValue.id)) {
                actionLabel(titleUCMValue: "翻译", iconUCMValue: "character.bubble")
            }
            .buttonStyle(.plain)
            NavigationLink(value: UCMRoute.pdfWorkbench(currentRecordUCMValue.id)) {
                actionLabel(titleUCMValue: "PDF 工具", iconUCMValue: "doc.richtext")
            }
            .buttonStyle(.plain)
            NavigationLink(value: UCMRoute.watermark(currentRecordUCMValue.id)) {
                actionLabel(titleUCMValue: "水印", iconUCMValue: "drop.triangle")
            }
            .buttonStyle(.plain)
            NavigationLink(value: UCMRoute.signature(currentRecordUCMValue.id)) {
                actionLabel(titleUCMValue: "签名", iconUCMValue: "signature")
            }
            .buttonStyle(.plain)
            NavigationLink(value: UCMRoute.redaction(currentRecordUCMValue.id)) {
                actionLabel(titleUCMValue: "隐私打码", iconUCMValue: "eye.slash")
            }
            .buttonStyle(.plain)
            Button {
                sharePDFUCMValue()
            } label: {
                actionLabel(titleUCMValue: "分享", iconUCMValue: "square.and.arrow.up")
            }
            .buttonStyle(.plain)
            Button {
                printUCMValue()
            } label: {
                actionLabel(titleUCMValue: "打印", iconUCMValue: "printer")
            }
            .buttonStyle(.plain)
            NavigationLink(value: UCMRoute.markdownNew) {
                actionLabel(titleUCMValue: "Markdown", iconUCMValue: "text.alignleft")
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .background(UCMTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
        .padding(.horizontal, 16)
    }

    private func actionLabel(titleUCMValue: String, iconUCMValue: String) -> some View {
        VStack(spacing: 5) {
            Image(systemName: iconUCMValue)
                .font(.system(size: 18, weight: .light))
                .foregroundStyle(UCMTheme.brand)
                .frame(width: 42, height: 42)
                .background(UCMTheme.brand.opacity(0.08))
                .clipShape(Circle())
            Text(titleUCMValue)
                .font(.system(size: 10))
                .foregroundStyle(UCMTheme.textSecondary)
        }
    }

    private var infoCard: some View {
        VStack(spacing: 0) {
            infoRow(labelUCMValue: "类型", valueUCMValue: currentRecordUCMValue.recordUCMKind.ucmDisplayName)
            Divider().padding(.leading, 14)
            infoRow(labelUCMValue: "页数", valueUCMValue: "\(currentRecordUCMValue.recordUCMPages.count) 页")
            Divider().padding(.leading, 14)
            infoRow(labelUCMValue: "创建时间", valueUCMValue: currentRecordUCMValue.recordUCMCreatedAt.ucmFullDateText)
            Divider().padding(.leading, 14)
            infoRow(labelUCMValue: "标签", valueUCMValue: currentRecordUCMValue.recordUCMTags.isEmpty ? "暂无" : currentRecordUCMValue.recordUCMTags.joined(separator: "、"))
        }
        .background(UCMTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
        .padding(.horizontal, 16)
    }

    private func infoRow(labelUCMValue: String, valueUCMValue: String) -> some View {
        HStack {
            Text(labelUCMValue)
                .font(.system(size: 12))
                .foregroundStyle(UCMTheme.textSecondary)
            Spacer()
            Text(valueUCMValue)
                .font(.system(size: 12))
                .foregroundStyle(UCMTheme.textTertiary)
        }
        .padding(14)
    }

    private func moveUCMValue(to folderIDUCMValue: UUID?) {
        var updatedUCMValue = currentRecordUCMValue
        updatedUCMValue.recordUCMFolderID = folderIDUCMValue
        Task {
            do {
                try await contextUCMValue.ucmApply(.saveUCMRecord(updatedUCMValue))
                await contextUCMValue.ucmReload()
                showsMoveUCMValue = false
                UCMToastCenter.shared.showUCMToast("已移动")
            } catch {
                messageUCMValue = (error as? LocalizedError)?.errorDescription ?? "移动失败"
                showsMessageUCMValue = true
            }
        }
    }

    private func renderedImagesUCMValue() -> [UIImage] {
        currentRecordUCMValue.recordUCMPages.compactMap { contextUCMValue.libraryUCMValue.ucmImage(for: $0) }
    }

    private func sharePDFUCMValue() {
        let imagesUCMValue = renderedImagesUCMValue()
        guard !imagesUCMValue.isEmpty else {
            messageUCMValue = "当前文档没有可分享的页面"
            showsMessageUCMValue = true
            return
        }
        guard let dataUCMValue = UCMImageProcessor.shared.ucmPDFData(imagesUCMValue: imagesUCMValue),
              let urlUCMValue = contextUCMValue.ucmFileURL(for: dataUCMValue, fileNameUCMValue: "\(currentRecordUCMValue.recordUCMTitle).pdf") else {
            messageUCMValue = "PDF 生成失败"
            showsMessageUCMValue = true
            return
        }
        contextUCMValue.ucmShare([urlUCMValue])
    }

    private func printUCMValue() {
        let imagesUCMValue = renderedImagesUCMValue()
        guard !imagesUCMValue.isEmpty else { return }
        PrintUCMFeature.shared.ucmPrint(imagesUCMValue: imagesUCMValue, jobNameUCMValue: currentRecordUCMValue.recordUCMTitle)
    }
}

extension Date {
    var ucmFullDateText: String {
        let formatterUCMValue = DateFormatter()
        formatterUCMValue.locale = Locale(identifier: "zh_Hans_CN")
        formatterUCMValue.dateFormat = "yyyy-MM-dd HH:mm"
        return formatterUCMValue.string(from: self)
    }
}

struct UCMRecordPicker: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    let titleUCMValue: String
    let onSelectUCMValue: (RecordsUCMRecord) -> Void

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(titleUCMValue: titleUCMValue, subtitleUCMValue: "选择一份文档")
            ScrollView {
                VStack(spacing: 8) {
                    if contextUCMValue.recordsUCMValue.isEmpty {
                        UCMEmptyState(iconUCMValue: "doc", titleUCMValue: "还没有文档", messageUCMValue: "扫描或导入文档后再使用该工具。")
                            .frame(height: 300)
                    } else {
                        ForEach(contextUCMValue.recordsUCMValue) { recordUCMValue in
                            Button {
                                onSelectUCMValue(recordUCMValue)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: recordUCMValue.recordUCMKind == .markdown ? "text.alignleft" : "doc.text")
                                        .foregroundStyle(UCMTheme.brand)
                                        .frame(width: 34, height: 40)
                                        .background(UCMTheme.brand.opacity(0.08))
                                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(recordUCMValue.recordUCMTitle)
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundStyle(UCMTheme.textPrimary)
                                            .lineLimit(1)
                                        Text(recordUCMValue.ucmSubtitle)
                                            .font(.system(size: 11))
                                            .foregroundStyle(UCMTheme.textTertiary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundStyle(UCMTheme.textTertiary)
                                }
                                .padding(12)
                                .background(UCMTheme.cardBackground)
                                .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(16)
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
}
