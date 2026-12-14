// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI
import UniformTypeIdentifiers
import UIKit

struct PDFToolsUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @EnvironmentObject private var subscriptionUCMValue: UCMSubscriptionStore
    let recordIdentifierUCMValue: UUID?
    @State private var selectedRecordIDUCMValue: UUID?
    @State private var showsImporterUCMValue = false
    @State private var selectedPageUCMValue = 0
    @State private var messageUCMValue: String?
    @State private var showsMessageUCMValue = false
    @State private var showsMergeUCMValue = false
    @State private var mergeSelectionUCMValue: Set<UUID> = []
    @State private var showsPasswordUCMValue = false
    @State private var passwordUCMValue = ""
    @State private var isWorkingUCMValue = false

    private var currentRecordUCMValue: RecordsUCMRecord? {
        guard let selectedRecordIDUCMValue else { return nil }
        return contextUCMValue.ucmRecord(selectedRecordIDUCMValue)
    }

    private var pdfRecordsUCMValue: [RecordsUCMRecord] {
        contextUCMValue.recordsUCMValue.filter { $0.recordUCMKind == .pdf }
    }

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(
                titleUCMValue: "PDF 工具",
                subtitleUCMValue: currentRecordUCMValue?.recordUCMTitle,
                trailingUCMValue: currentRecordUCMValue == nil ? nil : AnyView(
                    Menu {
                        Button("分享 PDF") { sharePDFUCMValue() }
                        Button("分享图片") { shareImagesUCMValue() }
                        Button("导出长图") { shareLongImageUCMValue() }
                        Button("加密 PDF") { showsPasswordUCMValue = true }
                        Button("添加页码并分享") { shareNumberedPDFUCMValue() }
                        Button("添加水印并分享") { shareWatermarkedPDFUCMValue() }
                        Button("打印") { printUCMValue() }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.system(size: 17))
                            .foregroundStyle(UCMTheme.textPrimary)
                    }
                )
            )
            if currentRecordUCMValue == nil {
                pdfHome
            } else {
                workbench
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            if let recordIdentifierUCMValue { selectedRecordIDUCMValue = recordIdentifierUCMValue }
        }
        .fileImporter(
            isPresented: $showsImporterUCMValue,
            allowedContentTypes: [.pdf, .image],
            allowsMultipleSelection: false
        ) { resultUCMValue in
            guard case .success(let urlsUCMValue) = resultUCMValue, let urlUCMValue = urlsUCMValue.first else { return }
            Task {
                do {
                    _ = try await contextUCMValue.ucmImportFile(urlUCMValue: urlUCMValue)
                    UCMToastCenter.shared.showUCMToast("导入成功")
                } catch {
                    messageUCMValue = (error as? LocalizedError)?.errorDescription ?? "导入失败"
                    showsMessageUCMValue = true
                }
            }
        }
        .sheet(isPresented: $showsMergeUCMValue) {
            mergeSheet
        }
        .alert("设置 PDF 密码", isPresented: $showsPasswordUCMValue) {
            SecureField("密码（6-64 位）", text: $passwordUCMValue)
            Button("取消", role: .cancel) { passwordUCMValue = "" }
            Button("加密并分享") {
                encryptUCMValue()
            }
        } message: {
            Text("加密后的 PDF 需要密码才能打开。")
        }
        .alert("提示", isPresented: $showsMessageUCMValue) {
            Button("好", role: .cancel) {}
        } message: {
            Text(messageUCMValue ?? "")
        }
    }

    private var pdfHome: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("PDF 工具箱")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(UCMTheme.textPrimary)
                    Text("合并、拆分、压缩、加密、页码与格式转换，全部在本机完成。")
                        .font(.system(size: 12))
                        .foregroundStyle(UCMTheme.textSecondary)
                    HStack(spacing: 10) {
                        Button {
                            showsImporterUCMValue = true
                        } label: {
                            Label("导入 PDF", systemImage: "square.and.arrow.down")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(UCMTheme.brand)
                                .clipShape(Capsule())
                        }
                        Button {
                            showsMergeUCMValue = true
                        } label: {
                            Label("合并 PDF", systemImage: "rectangle.stack")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(UCMTheme.brand)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(UCMTheme.brand.opacity(0.1))
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(UCMTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))

                Text("PDF 文档")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(UCMTheme.textPrimary)
                if pdfRecordsUCMValue.isEmpty {
                    UCMEmptyState(iconUCMValue: "doc.richtext", titleUCMValue: "还没有 PDF 文档", messageUCMValue: "导入 PDF，或把扫描件导出为 PDF。")
                        .frame(height: 220)
                        .background(UCMTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
                } else {
                    ForEach(pdfRecordsUCMValue) { recordUCMValue in
                        Button {
                            selectedRecordIDUCMValue = recordUCMValue.id
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "doc.richtext")
                                    .foregroundStyle(UCMTheme.brand)
                                    .frame(width: 38, height: 46)
                                    .background(UCMTheme.brand.opacity(0.08))
                                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                                VStack(alignment: .leading, spacing: 3) {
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

    private var workbench: some View {
        ScrollView {
            VStack(spacing: 14) {
                if let recordUCMValue = currentRecordUCMValue {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(Array(recordUCMValue.recordUCMPages.enumerated()), id: \.element.id) { indexUCMValue, pageUCMValue in
                                Button {
                                    selectedPageUCMValue = indexUCMValue
                                } label: {
                                    ZStack(alignment: .topLeading) {
                                        if let imageUCMValue = contextUCMValue.libraryUCMValue.ucmThumbnail(for: pageUCMValue) {
                                            Image(uiImage: imageUCMValue)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 92, height: 124)
                                                .clipped()
                                                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                                                        .stroke(selectedPageUCMValue == indexUCMValue ? UCMTheme.brand : Color.clear, lineWidth: 2)
                                                )
                                        }
                                        Text("\(indexUCMValue + 1)")
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundStyle(.white)
                                            .padding(4)
                                            .background(Color.black.opacity(0.5))
                                            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                                            .padding(4)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    actionGrid
                    if isWorkingUCMValue {
                        ProgressView("处理中…").tint(UCMTheme.brand)
                    }
                }
            }
            .padding(.vertical, 12)
        }
    }

    private var actionGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 14) {
            action("旋转页面", "rotate.right") { rotatePageUCMValue() }
            action("删除页面", "trash") { deletePageUCMValue() }
            action("提取页面", "square.and.arrow.up.on.square") { extractPageUCMValue() }
            action("压缩", "arrow.down.right.and.arrow.up.left") { compressUCMValue() }
            action("加密", "lock") { showsPasswordUCMValue = true }
            action("页码", "number") { shareNumberedPDFUCMValue() }
            action("转图片", "photo.on.rectangle") { shareImagesUCMValue() }
            action("长图", "arrow.up.and.down.text.horizontal") { shareLongImageUCMValue() }
            action("水印", "drop.triangle") { shareWatermarkedPDFUCMValue() }
            action("分享", "square.and.arrow.up") { sharePDFUCMValue() }
            action("打印", "printer") { printUCMValue() }
            action("返回列表", "list.bullet") { selectedRecordIDUCMValue = nil }
        }
        .padding(16)
        .background(UCMTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
        .padding(.horizontal, 16)
    }

    private func action(_ titleUCMValue: String, _ iconUCMValue: String, _ actionUCMValue: @escaping () -> Void) -> some View {
        Button(action: actionUCMValue) {
            VStack(spacing: 5) {
                Image(systemName: iconUCMValue)
                    .font(.system(size: 18, weight: .light))
                    .foregroundStyle(UCMTheme.brand)
                    .frame(width: 40, height: 40)
                    .background(UCMTheme.brand.opacity(0.08))
                    .clipShape(Circle())
                Text(titleUCMValue)
                    .font(.system(size: 9.5))
                    .foregroundStyle(UCMTheme.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .buttonStyle(.plain)
    }

    private var mergeSheet: some View {
        NavigationStack {
            List {
                ForEach(pdfRecordsUCMValue) { recordUCMValue in
                    Button {
                        if mergeSelectionUCMValue.contains(recordUCMValue.id) {
                            mergeSelectionUCMValue.remove(recordUCMValue.id)
                        } else {
                            mergeSelectionUCMValue.insert(recordUCMValue.id)
                        }
                    } label: {
                        HStack {
                            Image(systemName: mergeSelectionUCMValue.contains(recordUCMValue.id) ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(mergeSelectionUCMValue.contains(recordUCMValue.id) ? UCMTheme.brand : UCMTheme.textTertiary)
                            Text(recordUCMValue.recordUCMTitle)
                            Spacer()
                            Text("\(recordUCMValue.recordUCMPages.count) 页")
                                .font(.system(size: 11))
                                .foregroundStyle(UCMTheme.textTertiary)
                        }
                    }
                    .foregroundStyle(UCMTheme.textPrimary)
                }
            }
            .navigationTitle("合并 PDF")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { showsMergeUCMValue = false }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("合并") { mergeUCMValue() }
                        .disabled(mergeSelectionUCMValue.count < 2)
                }
            }
            .overlay {
                if pdfRecordsUCMValue.isEmpty {
                    UCMEmptyState(iconUCMValue: "doc.richtext", titleUCMValue: "没有可合并的 PDF", messageUCMValue: "先导入至少两份 PDF。")
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func imagesUCMValue() -> [UIImage] {
        guard let recordUCMValue = currentRecordUCMValue else { return [] }
        return recordUCMValue.recordUCMPages.compactMap { contextUCMValue.libraryUCMValue.ucmImage(for: $0) }
    }

    private func pdfDataUCMValue() -> Data? {
        let imagesUCMValue = imagesUCMValue()
        guard !imagesUCMValue.isEmpty else { return nil }
        return UCMImageProcessor.shared.ucmPDFData(imagesUCMValue: imagesUCMValue)
    }

    private func sharePDFUCMValue() {
        guard let dataUCMValue = pdfDataUCMValue(),
              let urlUCMValue = contextUCMValue.ucmFileURL(for: dataUCMValue, fileNameUCMValue: "\(currentRecordUCMValue?.recordUCMTitle ?? "文档").pdf") else {
            messageUCMValue = "当前文档没有可导出的页面"
            showsMessageUCMValue = true
            return
        }
        contextUCMValue.ucmShare([urlUCMValue])
    }

    private func shareImagesUCMValue() {
        let imagesUCMValue = imagesUCMValue()
        guard !imagesUCMValue.isEmpty else { return }
        contextUCMValue.ucmShare(imagesUCMValue)
    }

    private func shareLongImageUCMValue() {
        let resultUCMValue = UCMImageProcessor.shared.ucmLongImage(imagesUCMValue: imagesUCMValue())
        guard let dataUCMValue = resultUCMValue.imageUCMValue.jpegData(compressionQuality: 0.9),
              let urlUCMValue = contextUCMValue.ucmFileURL(for: dataUCMValue, fileNameUCMValue: "PDF-长图.jpg") else { return }
        contextUCMValue.ucmShare([urlUCMValue])
    }

    private func shareNumberedPDFUCMValue() {
        let imagesUCMValue = imagesUCMValue()
        guard let dataUCMValue = UCMImageProcessor.shared.ucmPDFData(imagesUCMValue: imagesUCMValue, pageNumbersUCMValue: true),
              let urlUCMValue = contextUCMValue.ucmFileURL(for: dataUCMValue, fileNameUCMValue: "带页码.pdf") else { return }
        contextUCMValue.ucmShare([urlUCMValue])
    }

    private func shareWatermarkedPDFUCMValue() {
        let imagesUCMValue = imagesUCMValue()
        guard let dataUCMValue = UCMImageProcessor.shared.ucmPDFData(
            imagesUCMValue: imagesUCMValue,
            watermarkUCMValue: (text: contextUCMValue.settingsUCMValue.watermarkTextUCMValue, opacity: 0.15)
        ), let urlUCMValue = contextUCMValue.ucmFileURL(for: dataUCMValue, fileNameUCMValue: "带水印.pdf") else { return }
        contextUCMValue.ucmShare([urlUCMValue])
    }

    private func printUCMValue() {
        let imagesUCMValue = imagesUCMValue()
        guard !imagesUCMValue.isEmpty else { return }
        PrintUCMFeature.shared.ucmPrint(imagesUCMValue: imagesUCMValue, jobNameUCMValue: currentRecordUCMValue?.recordUCMTitle ?? "PDF")
    }

    private func encryptUCMValue() {
        guard passwordUCMValue.count >= 6, passwordUCMValue.count <= 64 else {
            messageUCMValue = "密码长度为 6 到 64 个字符"
            showsMessageUCMValue = true
            return
        }
        guard let dataUCMValue = contextUCMValue.pdfUCMValue.ucmEncryptedPDF(imagesUCMValue: imagesUCMValue(), passwordUCMValue: passwordUCMValue),
              let urlUCMValue = contextUCMValue.ucmFileURL(for: dataUCMValue, fileNameUCMValue: "加密文档.pdf") else {
            messageUCMValue = "加密失败"
            showsMessageUCMValue = true
            return
        }
        passwordUCMValue = ""
        contextUCMValue.ucmShare([urlUCMValue])
    }

    private func compressUCMValue() {
        guard !isWorkingUCMValue else { return }
        isWorkingUCMValue = true
        Task {
            defer { isWorkingUCMValue = false }
            let originalUCMValue = imagesUCMValue()
            guard let originalDataUCMValue = UCMImageProcessor.shared.ucmPDFData(imagesUCMValue: originalUCMValue),
                  let compressedDataUCMValue = contextUCMValue.pdfUCMValue.ucmCompressed(originalDataUCMValue, maxWidthUCMValue: 900) else {
                messageUCMValue = "压缩失败，请重试"
                showsMessageUCMValue = true
                return
            }
            let savedUCMValue = Double(compressedDataUCMValue.count) / 1024 / 1024
            guard let urlUCMValue = contextUCMValue.ucmFileURL(for: compressedDataUCMValue, fileNameUCMValue: "压缩文档.pdf") else { return }
            contextUCMValue.ucmShare([urlUCMValue])
            messageUCMValue = String(format: "已完成，文档已压缩至 %.2f MB", savedUCMValue)
            showsMessageUCMValue = true
        }
    }

    private func rotatePageUCMValue() {
        guard var recordUCMValue = currentRecordUCMValue,
              recordUCMValue.recordUCMPages.indices.contains(selectedPageUCMValue) else { return }
        let pageUCMValue = recordUCMValue.recordUCMPages[selectedPageUCMValue]
        guard let imageUCMValue = contextUCMValue.libraryUCMValue.ucmImage(for: pageUCMValue) else { return }
        let rotatedUCMValue = UCMImageProcessor.shared.ucmRotatedImage(imageUCMValue, degreesUCMValue: 90)
        var imagesUCMValue = imagesUCMValue()
        guard imagesUCMValue.indices.contains(selectedPageUCMValue) else { return }
        imagesUCMValue[selectedPageUCMValue] = rotatedUCMValue
        Task {
            do {
                try await contextUCMValue.libraryUCMValue.ucmUpdateRecord(recordUCMValue, replacedImagesUCMValue: imagesUCMValue)
                await contextUCMValue.ucmReload()
                recordUCMValue = currentRecordUCMValue ?? recordUCMValue
                UCMToastCenter.shared.showUCMToast("页面已旋转")
            } catch {
                messageUCMValue = "旋转失败"
                showsMessageUCMValue = true
            }
        }
    }

    private func deletePageUCMValue() {
        guard let recordUCMValue = currentRecordUCMValue,
              recordUCMValue.recordUCMPages.indices.contains(selectedPageUCMValue) else { return }
        var imagesUCMValue = imagesUCMValue()
        imagesUCMValue.remove(at: selectedPageUCMValue)
        guard !imagesUCMValue.isEmpty else {
            messageUCMValue = "至少保留一页"
            showsMessageUCMValue = true
            return
        }
        Task {
            do {
                try await contextUCMValue.libraryUCMValue.ucmUpdateRecord(recordUCMValue, replacedImagesUCMValue: imagesUCMValue)
                await contextUCMValue.ucmReload()
                selectedPageUCMValue = 0
                UCMToastCenter.shared.showUCMToast("页面已删除")
            } catch {
                messageUCMValue = "删除失败"
                showsMessageUCMValue = true
            }
        }
    }

    private func extractPageUCMValue() {
        guard let imageUCMValue = imagesUCMValue()[safe: selectedPageUCMValue],
              let dataUCMValue = UCMImageProcessor.shared.ucmPDFData(imagesUCMValue: [imageUCMValue]),
              let urlUCMValue = contextUCMValue.ucmFileURL(for: dataUCMValue, fileNameUCMValue: "提取页.pdf") else { return }
        contextUCMValue.ucmShare([urlUCMValue])
    }

    private func mergeUCMValue() {
        let selectedUCMValue = pdfRecordsUCMValue.filter { mergeSelectionUCMValue.contains($0.id) }
        guard selectedUCMValue.count >= 2 else { return }
        var allImagesUCMValue: [UIImage] = []
        for recordUCMValue in selectedUCMValue {
            allImagesUCMValue.append(contentsOf: recordUCMValue.recordUCMPages.compactMap {
                contextUCMValue.libraryUCMValue.ucmImage(for: $0)
            })
        }
        guard allImagesUCMValue.count <= 500 else {
            messageUCMValue = "每次最多合并 500 页。"
            showsMessageUCMValue = true
            return
        }
        Task {
            do {
                _ = try await contextUCMValue.libraryUCMValue.ucmSaveRecord(
                    titleUCMValue: "合并文档 \(Date().ucmShortTimeText)",
                    kindUCMValue: .pdf,
                    folderIDUCMValue: nil,
                    imagesUCMValue: allImagesUCMValue,
                    filterUCMValue: .original
                )
                await contextUCMValue.ucmReload()
                showsMergeUCMValue = false
                mergeSelectionUCMValue = []
                UCMToastCenter.shared.showUCMToast("已合并为新文档")
            } catch {
                messageUCMValue = "合并失败"
                showsMessageUCMValue = true
            }
        }
    }
}
