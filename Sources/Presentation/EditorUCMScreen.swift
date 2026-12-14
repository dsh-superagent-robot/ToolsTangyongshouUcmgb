// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI
import UIKit
import PhotosUI

struct UCMEditorPage: Identifiable {
    let idUCMValue: UUID
    var imageUCMValue: UIImage
    var filterUCMValue: UCMFilter
    var rotationUCMValue: Int
    var hasMarkupUCMValue: Bool

    init(
        idUCMValue: UUID = UUID(),
        imageUCMValue: UIImage,
        filterUCMValue: UCMFilter = .original,
        rotationUCMValue: Int = 0,
        hasMarkupUCMValue: Bool = false
    ) {
        self.idUCMValue = idUCMValue
        self.imageUCMValue = imageUCMValue
        self.filterUCMValue = filterUCMValue
        self.rotationUCMValue = rotationUCMValue
        self.hasMarkupUCMValue = hasMarkupUCMValue
    }

    var id: UUID { idUCMValue }

    var renderedUCMValue: UIImage {
        let filteredUCMValue = UCMImageProcessor.shared.ucmFilteredImage(imageUCMValue, filterUCMValue: filterUCMValue)
        return rotationUCMValue == 0 ? filteredUCMValue : UCMImageProcessor.shared.ucmRotatedImage(filteredUCMValue, degreesUCMValue: rotationUCMValue)
    }
}

struct EditorUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @EnvironmentObject private var subscriptionUCMValue: UCMSubscriptionStore
    @Environment(\.dismiss) private var dismissUCMValue
    let recordUCMValue: RecordsUCMRecord
    @State private var pagesUCMValue: [UCMEditorPage] = []
    @State private var selectedIndexUCMValue = 0
    @State private var showsAnnotationUCMValue = false
    @State private var showsMosaicUCMValue = false
    @State private var showsWatermarkUCMValue = false
    @State private var showsSignatureUCMValue = false
    @State private var showsPageManagerUCMValue = false
    @State private var showsExportUCMValue = false
    @State private var showsPhotosPickerUCMValue = false
    @State private var selectedPhotosUCMValue: [PhotosPickerItem] = []
    @State private var hasEditsUCMValue = false
    @State private var isSavingUCMValue = false
    @State private var messageUCMValue: String?
    @State private var showsMessageUCMValue = false
    @State private var showsPaywallGateUCMValue = false

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(
                titleUCMValue: "编辑文档",
                subtitleUCMValue: "\(pagesUCMValue.count) 页",
                trailingUCMValue: AnyView(
                    HStack(spacing: 12) {
                        Button("导出") { requestExportUCMValue() }
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(UCMTheme.brand)
                        Button {
                            saveUCMValue()
                        } label: {
                            Text(isSavingUCMValue ? "保存中…" : "保存")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(UCMTheme.brand)
                        }
                        .disabled(isSavingUCMValue || pagesUCMValue.isEmpty)
                    }
                )
            )
            if pagesUCMValue.isEmpty {
                UCMEmptyState(iconUCMValue: "doc", titleUCMValue: "没有可编辑的页面", messageUCMValue: "扫描或导入页面后再编辑。")
            } else {
                ScrollView {
                    VStack(spacing: 14) {
                        pageStrip
                        mainImage
                        filterBar
                        actionBar
                    }
                    .padding(.bottom, 30)
                }
            }
        }
        .background(UCMTheme.pageBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task { loadPagesUCMValue() }
        .sheet(isPresented: $showsAnnotationUCMValue) {
            AnnotationUCMScreen(imageUCMValue: currentPageUCMValue?.imageUCMValue ?? UIImage()) { updatedUCMValue in
                updateCurrentPageImageUCMValue(updatedUCMValue)
            }
        }
        .sheet(isPresented: $showsMosaicUCMValue) {
            MosaicUCMScreen(imageUCMValue: currentPageUCMValue?.renderedUCMValue ?? UIImage()) { updatedUCMValue in
                updateCurrentPageImageUCMValue(updatedUCMValue)
            }
        }
        .sheet(isPresented: $showsWatermarkUCMValue) {
            WatermarkEditorSheet(defaultTextUCMValue: contextUCMValue.settingsUCMValue.watermarkTextUCMValue) { watermarkUCMValue in
                applyWatermarkUCMValue(watermarkUCMValue)
            }
        }
        .sheet(isPresented: $showsSignatureUCMValue) {
            SignaturePadSheet { signatureUCMValue in
                applySignatureUCMValue(signatureUCMValue)
            }
        }
        .sheet(isPresented: $showsPageManagerUCMValue) {
            PageManagerSheet(pagesUCMValue: $pagesUCMValue, selectedIndexUCMValue: $selectedIndexUCMValue)
        }
        .sheet(isPresented: $showsExportUCMValue) {
            exportSheet
        }
        .photosPicker(isPresented: $showsPhotosPickerUCMValue, selection: $selectedPhotosUCMValue, maxSelectionCount: 20, matching: .images)
        .onChange(of: selectedPhotosUCMValue) { itemsUCMValue in
            guard !itemsUCMValue.isEmpty else { return }
            Task {
                for itemUCMValue in itemsUCMValue {
                    if let dataUCMValue = try? await itemUCMValue.loadTransferable(type: Data.self),
                       let imageUCMValue = UIImage(data: dataUCMValue) {
                        pagesUCMValue.append(UCMEditorPage(imageUCMValue: imageUCMValue))
                    }
                }
                selectedPhotosUCMValue = []
                hasEditsUCMValue = true
            }
        }
        .alert("提示", isPresented: $showsMessageUCMValue) {
            Button("好", role: .cancel) {}
        } message: {
            Text(messageUCMValue ?? "")
        }
        .alert("这是会员功能", isPresented: $showsPaywallGateUCMValue) {
            Button("取消", role: .cancel) {}
            Button("清除编辑") {
                resetEditsUCMValue()
            }
            Button("升级会员") {
                contextUCMValue.ucmPresentPaywall()
            }
        } message: {
            Text("升级后可导出带签名、批注与水印的文档，或清除编辑后免费导出无编辑版本。")
        }
    }

    private var currentPageUCMValue: UCMEditorPage? {
        guard pagesUCMValue.indices.contains(selectedIndexUCMValue) else { return nil }
        return pagesUCMValue[selectedIndexUCMValue]
    }

    private var pageStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(pagesUCMValue.enumerated()), id: \.element.id) { indexUCMValue, pageUCMValue in
                    Button {
                        selectedIndexUCMValue = indexUCMValue
                    } label: {
                        ZStack(alignment: .topLeading) {
                            Image(uiImage: pageUCMValue.renderedUCMValue)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 54, height: 70)
                                .clipped()
                                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                                        .stroke(selectedIndexUCMValue == indexUCMValue ? UCMTheme.brand : Color.clear, lineWidth: 2)
                                )
                            Text("\(indexUCMValue + 1)")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(3)
                                .background(Color.black.opacity(0.5))
                                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                                .padding(3)
                        }
                    }
                    .buttonStyle(.plain)
                }
                Button {
                    showsPhotosPickerUCMValue = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .light))
                        .foregroundStyle(UCMTheme.brand)
                        .frame(width: 54, height: 70)
                        .background(UCMTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
                .accessibilityLabel("添加页面")
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
        }
    }

    private var mainImage: some View {
        Group {
            if let pageUCMValue = currentPageUCMValue {
                Image(uiImage: pageUCMValue.renderedUCMValue)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 380)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .padding(.horizontal, 16)
            }
        }
    }

    private var filterBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("滤镜（应用到当前页）")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(UCMTheme.textTertiary)
                .padding(.horizontal, 16)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(UCMFilter.allCases) { filterUCMValue in
                        Button {
                            guard pagesUCMValue.indices.contains(selectedIndexUCMValue) else { return }
                            pagesUCMValue[selectedIndexUCMValue].filterUCMValue = filterUCMValue
                            hasEditsUCMValue = true
                        } label: {
                            VStack(spacing: 4) {
                                Image(systemName: filterUCMValue.ucmSystemIcon)
                                    .font(.system(size: 16, weight: .light))
                                Text(filterUCMValue.ucmTitle)
                                    .font(.system(size: 9))
                                    .lineLimit(1)
                            }
                            .foregroundStyle(currentPageUCMValue?.filterUCMValue == filterUCMValue ? .white : UCMTheme.textSecondary)
                            .frame(width: 58, height: 50)
                            .background(currentPageUCMValue?.filterUCMValue == filterUCMValue ? UCMTheme.brand : UCMTheme.cardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private var actionBar: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 12) {
            actionButton(titleUCMValue: "旋转", iconUCMValue: "rotate.right") {
                guard pagesUCMValue.indices.contains(selectedIndexUCMValue) else { return }
                pagesUCMValue[selectedIndexUCMValue].rotationUCMValue += 90
                hasEditsUCMValue = true
            }
            actionButton(titleUCMValue: "手写批注", iconUCMValue: "pencil.tip") {
                showsAnnotationUCMValue = true
            }
            actionButton(titleUCMValue: "马赛克", iconUCMValue: "square.grid.3x3") {
                showsMosaicUCMValue = true
            }
            actionButton(titleUCMValue: "水印", iconUCMValue: "drop.triangle") {
                showsWatermarkUCMValue = true
            }
            actionButton(titleUCMValue: "签名", iconUCMValue: "signature") {
                showsSignatureUCMValue = true
            }
            actionButton(titleUCMValue: "页面管理", iconUCMValue: "rectangle.3.group") {
                showsPageManagerUCMValue = true
            }
            actionButton(titleUCMValue: "拼页", iconUCMValue: "rectangle.split.2x2") {
                guard pagesUCMValue.count > 1 else {
                    messageUCMValue = "至少需要两页才能拼页"
                    showsMessageUCMValue = true
                    return
                }
                let collageUCMValue = UCMImageProcessor.shared.ucmCollage(
                    imagesUCMValue: pagesUCMValue.map(\.renderedUCMValue),
                    rowsUCMValue: pagesUCMValue.count > 4 ? 3 : 2,
                    columnsUCMValue: pagesUCMValue.count > 4 ? 3 : 2
                )
                pagesUCMValue = [UCMEditorPage(imageUCMValue: collageUCMValue)]
                selectedIndexUCMValue = 0
                hasEditsUCMValue = true
                UCMToastCenter.shared.showUCMToast("已拼页，保存后生效")
            }
            actionButton(titleUCMValue: "打印", iconUCMValue: "printer") {
                printUCMValue()
            }
            actionButton(titleUCMValue: "分享", iconUCMValue: "square.and.arrow.up") {
                sharePDFUCMValue()
            }
        }
        .padding(16)
        .background(UCMTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
        .padding(.horizontal, 16)
    }

    private func actionButton(titleUCMValue: String, iconUCMValue: String, actionUCMValue: @escaping () -> Void) -> some View {
        Button(action: actionUCMValue) {
            VStack(spacing: 5) {
                Image(systemName: iconUCMValue)
                    .font(.system(size: 19, weight: .light))
                    .foregroundStyle(UCMTheme.brand)
                    .frame(width: 42, height: 42)
                    .background(UCMTheme.brand.opacity(0.08))
                    .clipShape(Circle())
                Text(titleUCMValue)
                    .font(.system(size: 10))
                    .foregroundStyle(UCMTheme.textSecondary)
            }
        }
        .buttonStyle(.plain)
    }

    private var exportSheet: some View {
        VStack(spacing: 0) {
            UCMTopBar(titleUCMValue: "导出")
            VStack(spacing: 10) {
                exportRow(titleUCMValue: "分享 PDF", iconUCMValue: "doc.richtext") {
                    sharePDFUCMValue()
                }
                exportRow(titleUCMValue: "分享图片", iconUCMValue: "photo.on.rectangle") {
                    shareImagesUCMValue()
                }
                exportRow(titleUCMValue: "导出长图", iconUCMValue: "arrow.up.and.down.text.horizontal") {
                    shareLongImageUCMValue()
                }
                exportRow(titleUCMValue: "保存修改到文档", iconUCMValue: "square.and.arrow.down") {
                    saveUCMValue()
                    showsExportUCMValue = false
                }
                exportRow(titleUCMValue: "打印", iconUCMValue: "printer") {
                    printUCMValue()
                }
                Spacer()
            }
            .padding(16)
        }
        .background(UCMTheme.pageBackground.ignoresSafeArea())
        .presentationDetents([.medium])
    }

    private func exportRow(titleUCMValue: String, iconUCMValue: String, actionUCMValue: @escaping () -> Void) -> some View {
        Button(action: actionUCMValue) {
            HStack(spacing: 12) {
                Image(systemName: iconUCMValue)
                    .foregroundStyle(UCMTheme.brand)
                    .frame(width: 28)
                Text(titleUCMValue)
                    .font(.system(size: 14))
                    .foregroundStyle(UCMTheme.textPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundStyle(UCMTheme.textTertiary)
            }
            .padding(14)
            .background(UCMTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func loadPagesUCMValue() {
        guard pagesUCMValue.isEmpty else { return }
        pagesUCMValue = recordUCMValue.recordUCMPages.compactMap { pageUCMValue in
            guard let imageUCMValue = contextUCMValue.libraryUCMValue.ucmImage(for: pageUCMValue) else { return nil }
            return UCMEditorPage(
                idUCMValue: pageUCMValue.id,
                imageUCMValue: imageUCMValue,
                filterUCMValue: UCMFilter(rawValue: pageUCMValue.pageUCMFilter) ?? .original,
                rotationUCMValue: pageUCMValue.pageUCMRotation
            )
        }
    }

    private func updateCurrentPageImageUCMValue(_ imageUCMValue: UIImage) {
        guard pagesUCMValue.indices.contains(selectedIndexUCMValue) else { return }
        pagesUCMValue[selectedIndexUCMValue].imageUCMValue = imageUCMValue
        pagesUCMValue[selectedIndexUCMValue].filterUCMValue = .original
        pagesUCMValue[selectedIndexUCMValue].rotationUCMValue = 0
        hasEditsUCMValue = true
    }

    private func applyWatermarkUCMValue(_ watermarkUCMValue: UCMWatermarkSettings) {
        for indexUCMValue in pagesUCMValue.indices {
            pagesUCMValue[indexUCMValue].imageUCMValue = UCMImageProcessor.shared.ucmDrawingWatermark(
                on: pagesUCMValue[indexUCMValue].renderedUCMValue,
                textUCMValue: watermarkUCMValue.textUCMValue,
                colorUCMValue: watermarkUCMValue.colorUCMValue,
                opacityUCMValue: watermarkUCMValue.opacityUCMValue,
                fontSizeUCMValue: watermarkUCMValue.fontSizeUCMValue,
                angleUCMValue: watermarkUCMValue.angleUCMValue,
                tileUCMValue: watermarkUCMValue.tileUCMValue
            )
            pagesUCMValue[indexUCMValue].filterUCMValue = .original
            pagesUCMValue[indexUCMValue].rotationUCMValue = 0
        }
        hasEditsUCMValue = true
        UCMToastCenter.shared.showUCMToast("水印已应用到全部页面")
    }

    private func applySignatureUCMValue(_ signatureUCMValue: UIImage) {
        guard pagesUCMValue.indices.contains(selectedIndexUCMValue) else { return }
        let baseUCMValue = pagesUCMValue[selectedIndexUCMValue].renderedUCMValue
        let rendererUCMValue = UIGraphicsImageRenderer(size: baseUCMValue.size)
        let mergedUCMValue = rendererUCMValue.image { _ in
            baseUCMValue.draw(in: CGRect(origin: .zero, size: baseUCMValue.size))
            let signatureWidthUCMValue = baseUCMValue.size.width * 0.32
            let signatureHeightUCMValue = signatureWidthUCMValue * signatureUCMValue.size.height / max(signatureUCMValue.size.width, 1)
            signatureUCMValue.draw(in: CGRect(
                x: baseUCMValue.size.width - signatureWidthUCMValue - baseUCMValue.size.width * 0.06,
                y: baseUCMValue.size.height - signatureHeightUCMValue - baseUCMValue.size.height * 0.06,
                width: signatureWidthUCMValue,
                height: signatureHeightUCMValue
            ))
        }
        pagesUCMValue[selectedIndexUCMValue].imageUCMValue = mergedUCMValue
        pagesUCMValue[selectedIndexUCMValue].filterUCMValue = .original
        pagesUCMValue[selectedIndexUCMValue].rotationUCMValue = 0
        hasEditsUCMValue = true
    }

    private func requestExportUCMValue() {
        if hasEditsUCMValue && !subscriptionUCMValue.isPremiumUCMValue {
            showsPaywallGateUCMValue = true
        } else {
            showsExportUCMValue = true
        }
    }

    private func resetEditsUCMValue() {
        pagesUCMValue = recordUCMValue.recordUCMPages.compactMap { pageUCMValue in
            guard let imageUCMValue = contextUCMValue.libraryUCMValue.ucmImage(for: pageUCMValue) else { return nil }
            return UCMEditorPage(imageUCMValue: imageUCMValue)
        }
        hasEditsUCMValue = false
        UCMToastCenter.shared.showUCMToast("已清除编辑")
    }

    private func renderedImagesUCMValue() -> [UIImage] {
        pagesUCMValue.map(\.renderedUCMValue)
    }

    private func sharePDFUCMValue() {
        let imagesUCMValue = renderedImagesUCMValue()
        guard let dataUCMValue = UCMImageProcessor.shared.ucmPDFData(imagesUCMValue: imagesUCMValue) else {
            messageUCMValue = "PDF 生成失败"
            showsMessageUCMValue = true
            return
        }
        guard let urlUCMValue = contextUCMValue.ucmFileURL(for: dataUCMValue, fileNameUCMValue: "\(recordUCMValue.recordUCMTitle).pdf") else {
            messageUCMValue = "文件写入失败"
            showsMessageUCMValue = true
            return
        }
        contextUCMValue.ucmShare([urlUCMValue])
        showsExportUCMValue = false
    }

    private func shareImagesUCMValue() {
        let imagesUCMValue = renderedImagesUCMValue()
        contextUCMValue.ucmShare(imagesUCMValue)
        showsExportUCMValue = false
    }

    private func shareLongImageUCMValue() {
        let resultUCMValue = UCMImageProcessor.shared.ucmLongImage(imagesUCMValue: renderedImagesUCMValue())
        guard let dataUCMValue = resultUCMValue.imageUCMValue.jpegData(compressionQuality: 0.9),
              let urlUCMValue = contextUCMValue.ucmFileURL(for: dataUCMValue, fileNameUCMValue: "\(recordUCMValue.recordUCMTitle)-长图.jpg") else {
            messageUCMValue = "长图生成失败"
            showsMessageUCMValue = true
            return
        }
        if resultUCMValue.truncatedUCMValue {
            UCMToastCenter.shared.showUCMToast("文档过长，长图已按内存保护截断")
        }
        contextUCMValue.ucmShare([urlUCMValue])
        showsExportUCMValue = false
    }

    private func printUCMValue() {
        PrintUCMFeature.shared.ucmPrint(imagesUCMValue: renderedImagesUCMValue(), jobNameUCMValue: recordUCMValue.recordUCMTitle)
    }

    private func saveUCMValue() {
        guard !isSavingUCMValue else { return }
        isSavingUCMValue = true
        Task {
            defer { isSavingUCMValue = false }
            do {
                try await contextUCMValue.libraryUCMValue.ucmUpdateRecord(
                    recordUCMValue,
                    replacedImagesUCMValue: renderedImagesUCMValue()
                )
                await contextUCMValue.ucmReload()
                UCMToastCenter.shared.showUCMToast("修改已保存")
                dismissUCMValue()
            } catch {
                messageUCMValue = (error as? LocalizedError)?.errorDescription ?? "保存失败"
                showsMessageUCMValue = true
            }
        }
    }
}

struct UCMWatermarkSettings {
    var textUCMValue: String
    var opacityUCMValue: Double = 0.15
    var fontSizeUCMValue: CGFloat = 44
    var angleUCMValue: Double = 30
    var tileUCMValue = false
    var colorUCMValue: UIColor = .darkGray
}

struct PageManagerSheet: View {
    @Binding var pagesUCMValue: [UCMEditorPage]
    @Binding var selectedIndexUCMValue: Int
    @Environment(\.dismiss) private var dismissUCMValue

    var body: some View {
        NavigationStack {
            List {
                ForEach(Array(pagesUCMValue.enumerated()), id: \.element.id) { indexUCMValue, pageUCMValue in
                    HStack(spacing: 12) {
                        Image(uiImage: pageUCMValue.renderedUCMValue)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 44, height: 58)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                        Text("第 \(indexUCMValue + 1) 页")
                            .font(.system(size: 14))
                        Spacer()
                    }
                }
                .onMove { sourceUCMValue, destinationUCMValue in
                    pagesUCMValue.move(fromOffsets: sourceUCMValue, toOffset: destinationUCMValue)
                }
                .onDelete { offsetsUCMValue in
                    pagesUCMValue.remove(atOffsets: offsetsUCMValue)
                    selectedIndexUCMValue = min(selectedIndexUCMValue, max(0, pagesUCMValue.count - 1))
                }
            }
            .navigationTitle("页面管理")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismissUCMValue() }
                }
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                }
            }
        }
    }
}

struct PrintUCMFeature {
    static let shared = PrintUCMFeature()

    @MainActor
    func ucmPrint(imagesUCMValue: [UIImage], jobNameUCMValue: String) {
        let infoUCMValue = UIPrintInfo.printInfo()
        infoUCMValue.jobName = jobNameUCMValue
        infoUCMValue.outputType = .general
        let controllerUCMValue = UIPrintInteractionController.shared
        controllerUCMValue.printInfo = infoUCMValue
        controllerUCMValue.printingItems = imagesUCMValue
        guard let sceneUCMValue = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let windowUCMValue = sceneUCMValue.keyWindow ?? sceneUCMValue.windows.first else { return }
        controllerUCMValue.present(from: windowUCMValue.rootViewController?.view.bounds ?? .zero, in: windowUCMValue, animated: true)
    }
}

extension UIWindowScene {
    var keyWindow: UIWindow? {
        windows.first { $0.isKeyWindow }
    }
}
