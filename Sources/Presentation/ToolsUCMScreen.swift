// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

struct UCMToolEntry: Identifiable {
    enum ActionUCMValue {
        case scan
        case importFile
        case importPhotos
        case route(UCMRoute)
    }

    let id: String
    let titleUCMValue: String
    let iconUCMValue: String
    let actionUCMValue: ActionUCMValue
}

struct UCMToolGroup: Identifiable {
    let id: String
    let titleUCMValue: String
    let entriesUCMValue: [UCMToolEntry]
}

struct ToolsUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @State private var showsImporterUCMValue = false
    @State private var selectedPhotosUCMValue: [PhotosPickerItem] = []
    @State private var importErrorUCMValue: String?
    @State private var showsPhotosPickerUCMValue = false

    private var groupsUCMValue: [UCMToolGroup] {
        [
            UCMToolGroup(id: "scan", titleUCMValue: "扫描与识别", entriesUCMValue: [
                .init(id: "scan", titleUCMValue: "扫描文档", iconUCMValue: "doc.viewfinder", actionUCMValue: .scan),
                .init(id: "import", titleUCMValue: "导入文件", iconUCMValue: "square.and.arrow.down", actionUCMValue: .importFile),
                .init(id: "photos", titleUCMValue: "相册导入", iconUCMValue: "photo.on.rectangle.angled", actionUCMValue: .importPhotos),
                .init(id: "ocr", titleUCMValue: "文字识别", iconUCMValue: "text.viewfinder", actionUCMValue: .route(.ocr(nil))),
                .init(id: "idphoto", titleUCMValue: "证件照", iconUCMValue: "person.crop.rectangle", actionUCMValue: .route(.idPhoto))
            ]),
            UCMToolGroup(id: "pdf", titleUCMValue: "PDF 与文档", entriesUCMValue: [
                .init(id: "pdf", titleUCMValue: "PDF 工具", iconUCMValue: "doc.richtext", actionUCMValue: .route(.pdfTools)),
                .init(id: "markdown", titleUCMValue: "Markdown", iconUCMValue: "text.alignleft", actionUCMValue: .route(.markdownNew)),
                .init(id: "print", titleUCMValue: "打印", iconUCMValue: "printer", actionUCMValue: .route(.print(nil))),
                .init(id: "watermark", titleUCMValue: "水印", iconUCMValue: "drop.triangle", actionUCMValue: .route(.watermark(nil))),
                .init(id: "signature", titleUCMValue: "签名", iconUCMValue: "signature", actionUCMValue: .route(.signature(nil)))
            ]),
            UCMToolGroup(id: "smart", titleUCMValue: "智能处理", entriesUCMValue: [
                .init(id: "translate", titleUCMValue: "翻译", iconUCMValue: "character.bubble", actionUCMValue: .route(.translation(nil))),
                .init(id: "redaction", titleUCMValue: "隐私打码", iconUCMValue: "eye.slash", actionUCMValue: .route(.redaction(nil))),
                .init(id: "ai", titleUCMValue: "AI 助手", iconUCMValue: "sparkles", actionUCMValue: .route(.aiChat))
            ]),
            UCMToolGroup(id: "account", titleUCMValue: "账户与支持", entriesUCMValue: [
                .init(id: "membership", titleUCMValue: "会员中心", iconUCMValue: "crown", actionUCMValue: .route(.membership)),
                .init(id: "settings", titleUCMValue: "设置", iconUCMValue: "gearshape", actionUCMValue: .route(.settings)),
                .init(id: "feedback", titleUCMValue: "意见反馈", iconUCMValue: "bubble.left.and.bubble.right", actionUCMValue: .route(.feedback))
            ])
        ]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                scanBanner
                ForEach(groupsUCMValue) { groupUCMValue in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(groupUCMValue.titleUCMValue)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(UCMTheme.textPrimary)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 16) {
                            ForEach(groupUCMValue.entriesUCMValue) { entryUCMValue in
                                entryView(entryUCMValue)
                            }
                        }
                        .padding(14)
                        .background(UCMTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 90)
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .fileImporter(
            isPresented: $showsImporterUCMValue,
            allowedContentTypes: [.pdf, .image, .plainText, .init(filenameExtension: "md") ?? .plainText],
            allowsMultipleSelection: false
        ) { resultUCMValue in
            guard case .success(let urlsUCMValue) = resultUCMValue, let urlUCMValue = urlsUCMValue.first else { return }
            Task {
                do {
                    _ = try await contextUCMValue.ucmImportFile(urlUCMValue: urlUCMValue)
                    UCMToastCenter.shared.showUCMToast("导入成功")
                } catch {
                    importErrorUCMValue = (error as? LocalizedError)?.errorDescription ?? "导入失败"
                }
            }
        }
        .photosPicker(
            isPresented: $showsPhotosPickerUCMValue,
            selection: $selectedPhotosUCMValue,
            maxSelectionCount: 30,
            matching: .images
        )
        .onChange(of: selectedPhotosUCMValue) { itemsUCMValue in
            guard !itemsUCMValue.isEmpty else { return }
            Task {
                var imagesUCMValue: [UIImage] = []
                for itemUCMValue in itemsUCMValue {
                    if let dataUCMValue = try? await itemUCMValue.loadTransferable(type: Data.self),
                       let imageUCMValue = UIImage(data: dataUCMValue) {
                        imagesUCMValue.append(imageUCMValue)
                    }
                }
                selectedPhotosUCMValue = []
                guard !imagesUCMValue.isEmpty else { return }
                do {
                    try await contextUCMValue.ucmImportImages(imagesUCMValue)
                    UCMToastCenter.shared.showUCMToast("已导入 \(imagesUCMValue.count) 张图片")
                } catch {
                    importErrorUCMValue = (error as? LocalizedError)?.errorDescription ?? "导入失败"
                }
            }
        }
        .alert("导入失败", isPresented: Binding(
            get: { importErrorUCMValue != nil },
            set: { if !$0 { importErrorUCMValue = nil } }
        )) {
            Button("好", role: .cancel) {}
        } message: {
            Text(importErrorUCMValue ?? "")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("工具")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(UCMTheme.textPrimary)
            Text("拍照、识别、转换与处理，一站完成")
                .font(.system(size: 12))
                .foregroundStyle(UCMTheme.textTertiary)
        }
        .padding(.top, 6)
    }

    private var scanBanner: some View {
        Button {
            contextUCMValue.ucmPresentScan()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "doc.viewfinder")
                    .font(.system(size: 30, weight: .light))
                    .foregroundStyle(.white)
                    .frame(width: 54, height: 54)
                    .background(Color.white.opacity(0.18))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text("扫描文档")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                    Text("自动裁边、增强与多页连拍")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.85))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(.white.opacity(0.85))
            }
            .padding(16)
            .background(UCMTheme.brand)
            .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func entryView(_ entryUCMValue: UCMToolEntry) -> some View {
        switch entryUCMValue.actionUCMValue {
        case .scan:
            Button { contextUCMValue.ucmPresentScan() } label: { entryLabel(entryUCMValue) }
                .buttonStyle(.plain)
        case .importFile:
            Button { showsImporterUCMValue = true } label: { entryLabel(entryUCMValue) }
                .buttonStyle(.plain)
        case .importPhotos:
            Button { showsPhotosPickerUCMValue = true } label: { entryLabel(entryUCMValue) }
                .buttonStyle(.plain)
        case .route(let routeUCMValue):
            NavigationLink(value: routeUCMValue) { entryLabel(entryUCMValue) }
                .buttonStyle(.plain)
        }
    }

    private func entryLabel(_ entryUCMValue: UCMToolEntry) -> some View {
        VStack(spacing: 7) {
            Image(systemName: entryUCMValue.iconUCMValue)
                .font(.system(size: 21, weight: .light))
                .foregroundStyle(UCMTheme.brand)
                .frame(width: 46, height: 46)
                .background(UCMTheme.brand.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
            Text(entryUCMValue.titleUCMValue)
                .font(.system(size: 10.5, weight: .medium))
                .foregroundStyle(UCMTheme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }
}
