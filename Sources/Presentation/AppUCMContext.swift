// Architecture: MicrokernelModules
// Layer: Presentation / Application
import Foundation
import SwiftUI
import UIKit

enum UCMTab: String, CaseIterable, Identifiable, Hashable {
    case home
    case tools
    case documents
    case me

    var id: String { rawValue }

    var ucmTitle: String {
        switch self {
        case .home: "首页"
        case .tools: "工具"
        case .documents: "文档"
        case .me: "我的"
        }
    }

    var ucmIcon: String {
        switch self {
        case .home: "house"
        case .tools: "square.grid.2x2"
        case .documents: "folder"
        case .me: "person"
        }
    }
}

enum UCMPresentedScreen: String, Identifiable {
    case scan
    case subscription

    var id: String { rawValue }
}

enum UCMRoute: Hashable {
    case document(UUID)
    case folder(UUID)
    case editor(UUID)
    case ocr(UUID?)
    case translation(UUID?)
    case aiChat
    case pdfTools
    case pdfWorkbench(UUID)
    case markdown(UUID)
    case markdownNew
    case redaction(UUID?)
    case signature(UUID?)
    case watermark(UUID?)
    case idPhoto
    case print(UUID?)
    case settings
    case scanSettings
    case permissions
    case feedback
    case privacy
    case membership
    case benefits
    case points
    case offlineLanguages
    case search
    case about
    case theme
    case tools
}

@MainActor
final class AppUCMContext: ObservableObject {
    let fileUCMStore: UCMDocumentFileStore
    let libraryUCMValue: RecordsUCMFeature
    let settingsUCMValue: UCMSettingsStore
    let subscriptionUCMValue: UCMSubscriptionStore
    let pointsUCMValue: UCMPointsStore
    let ocrUCMValue: OCRUCMFeature
    let pdfUCMValue: PDFUCMFeature
    let translationUCMValue: UCMTranslationFeature
    let markdownUCMValue: MarkdownUCMRenderer
    let idPhotoUCMValue: IDPhotoUCMFeature
    let chatUCMValue = UCMChatClient()
    let feedbackUCMValue = UCMFeedbackClient()
    let kernelUCMValue: ModuleUCMKernel

    @Published var snapshotUCMValue = RecordsUCMSnapshot()
    @Published var isLoadingUCMValue = false
    @Published var loadErrorUCMValue: String?
    @Published var presentedScreenUCMValue: UCMPresentedScreen?
    @Published var showsShareSheetUCMValue = false
    @Published var shareItemsUCMValue: [Any] = []
    @Published var currentFolderIDUCMValue: UUID?
    @Published var searchTextUCMValue = ""

    init() throws {
        let storeUCMValue = try UCMDocumentFileStore.makeDefaultUCMStore()
        let supportUCMURL = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let identityUCMValue = Bundle.main.bundleIdentifier ?? "ToolsTangyongshouUcmgb"
        let dataFileUCMURL = supportUCMURL
            .appendingPathComponent(identityUCMValue, isDirectory: true)
            .appendingPathComponent("plan-n-records.json")
        let repositoryUCMValue = FileUCMStorage(fileUCMURL: dataFileUCMURL)
        let libraryUCMValue = RecordsUCMFeature(
            dataUCMRepository: repositoryUCMValue,
            fileUCMStore: storeUCMValue
        )
        self.fileUCMStore = storeUCMValue
        self.libraryUCMValue = libraryUCMValue
        self.settingsUCMValue = UCMSettingsStore()
        self.subscriptionUCMValue = UCMSubscriptionStore()
        self.pointsUCMValue = UCMPointsStore()
        self.ocrUCMValue = OCRUCMFeature()
        self.pdfUCMValue = PDFUCMFeature()
        self.translationUCMValue = UCMTranslationFeature()
        self.markdownUCMValue = MarkdownUCMRenderer()
        self.idPhotoUCMValue = IDPhotoUCMFeature()
        var kernelUCMValue = ModuleUCMKernel()
        try kernelUCMValue.registerUCMModule(FeatureUCMModule(
            moduleUCMIdentifier: "library",
            moduleUCMTitle: "文档库",
            activeUCMFeature: libraryUCMValue
        ))
        try kernelUCMValue.registerUCMModule(FeatureUCMModule(
            moduleUCMIdentifier: "ocr",
            moduleUCMTitle: "文字识别",
            activeUCMFeature: ocrUCMValue
        ))
        try kernelUCMValue.registerUCMModule(FeatureUCMModule(
            moduleUCMIdentifier: "pdf",
            moduleUCMTitle: "PDF 工具",
            activeUCMFeature: pdfUCMValue
        ))
        try kernelUCMValue.registerUCMModule(FeatureUCMModule(
            moduleUCMIdentifier: "translation",
            moduleUCMTitle: "文档翻译",
            activeUCMFeature: translationUCMValue
        ))
        try kernelUCMValue.registerUCMModule(FeatureUCMModule(
            moduleUCMIdentifier: "markdown",
            moduleUCMTitle: "Markdown",
            activeUCMFeature: markdownUCMValue
        ))
        try kernelUCMValue.registerUCMModule(FeatureUCMModule(
            moduleUCMIdentifier: "idPhoto",
            moduleUCMTitle: "证件照",
            activeUCMFeature: idPhotoUCMValue
        ))
        self.kernelUCMValue = kernelUCMValue
    }

    var recordsUCMValue: [RecordsUCMRecord] {
        snapshotUCMValue.storedUCMRecords.sorted { $0.recordUCMUpdatedAt > $1.recordUCMUpdatedAt }
    }

    var foldersUCMValue: [RecordsUCMFolder] {
        snapshotUCMValue.storedUCMFolders.sorted { $0.folderUCMCreatedAt < $1.folderUCMCreatedAt }
    }

    func ucmReload() async {
        guard !isLoadingUCMValue else { return }
        isLoadingUCMValue = true
        loadErrorUCMValue = nil
        defer { isLoadingUCMValue = false }
        do {
            snapshotUCMValue = try await libraryUCMValue.loadUCMSnapshot()
        } catch {
            loadErrorUCMValue = (error as? LocalizedError)?.errorDescription ?? "文档加载失败"
        }
    }

    func ucmRecord(_ identifierUCMValue: UUID) -> RecordsUCMRecord? {
        snapshotUCMValue.storedUCMRecords.first { $0.id == identifierUCMValue }
    }

    func ucmFolder(_ identifierUCMValue: UUID) -> RecordsUCMFolder? {
        snapshotUCMValue.storedUCMFolders.first { $0.id == identifierUCMValue }
    }

    func ucmChildFolders(of parentUCMValue: UUID?) -> [RecordsUCMFolder] {
        foldersUCMValue.filter { $0.folderUCMParentID == parentUCMValue }
    }

    func ucmRecords(inFolderUCMValue folderUCMValue: UUID?) -> [RecordsUCMRecord] {
        recordsUCMValue.filter { $0.recordUCMFolderID == folderUCMValue }
    }

    func ucmSearch(_ textUCMValue: String) -> [RecordsUCMRecord] {
        let queryUCMValue = textUCMValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !queryUCMValue.isEmpty else { return recordsUCMValue }
        return recordsUCMValue.filter { recordUCMValue in
            recordUCMValue.recordUCMTitle.localizedCaseInsensitiveContains(queryUCMValue)
                || recordUCMValue.recordUCMTags.contains { $0.localizedCaseInsensitiveContains(queryUCMValue) }
                || (recordUCMValue.recordUCMText?.localizedCaseInsensitiveContains(queryUCMValue) ?? false)
                || recordUCMValue.recordUCMPages.contains { $0.pageUCMOCRText?.localizedCaseInsensitiveContains(queryUCMValue) ?? false }
        }
    }

    func ucmApply(_ changeUCMValue: RecordsUCMChange) async throws {
        snapshotUCMValue = try await libraryUCMValue.applyUCMChange(changeUCMValue)
    }

    func ucmDelete(_ recordUCMValue: RecordsUCMRecord) async throws {
        try await libraryUCMValue.ucmDeleteRecord(recordUCMValue)
        snapshotUCMValue = try await libraryUCMValue.loadUCMSnapshot()
    }

    func ucmCreateFolder(nameUCMValue: String, parentUCMValue: UUID?) async throws {
        let trimmedUCMValue = nameUCMValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedUCMValue.isEmpty else { throw AppUCMError.emptyUCMTitle }
        let siblingsUCMValue = ucmChildFolders(of: parentUCMValue)
        guard !siblingsUCMValue.contains(where: { $0.folderUCMName == trimmedUCMValue }) else {
            throw AppUCMError.serverUCMFailure("已存在同名文件夹，请重新输入")
        }
        try await libraryUCMValue.ucmCreateFolder(nameUCMValue: trimmedUCMValue, parentIDUCMValue: parentUCMValue)
        snapshotUCMValue = try await libraryUCMValue.loadUCMSnapshot()
    }

    func ucmImportFile(urlUCMValue: URL) async throws -> RecordsUCMRecord {
        let accessedUCMValue = urlUCMValue.startAccessingSecurityScopedResource()
        defer { if accessedUCMValue { urlUCMValue.stopAccessingSecurityScopedResource() } }
        let extensionUCMValue = urlUCMValue.pathExtension.lowercased()
        let dataUCMValue = try Data(contentsOf: urlUCMValue)
        let titleUCMValue = urlUCMValue.deletingPathExtension().lastPathComponent
        switch extensionUCMValue {
        case "pdf":
            let imagesUCMValue: [UIImage] = pdfUCMValue.ucmPageImages(from: dataUCMValue)
            guard !imagesUCMValue.isEmpty else {
                throw AppUCMError.serverUCMFailure("无法读取该 PDF，文件可能已加密或损坏")
            }
            let recordUCMValue = try await libraryUCMValue.ucmSaveRecord(
                titleUCMValue: titleUCMValue,
                kindUCMValue: .pdf,
                folderIDUCMValue: currentFolderIDUCMValue,
                imagesUCMValue: imagesUCMValue,
                filterUCMValue: .original,
                metadataUCMValue: ["source": "pdf"]
            )
            snapshotUCMValue = try await libraryUCMValue.loadUCMSnapshot()
            return recordUCMValue
        case "jpg", "jpeg", "png", "heic", "heif", "webp":
            guard let imageUCMValue = UIImage(data: dataUCMValue) else {
                throw AppUCMError.serverUCMFailure("无法读取该图片")
            }
            let recordUCMValue = try await libraryUCMValue.ucmSaveRecord(
                titleUCMValue: titleUCMValue,
                kindUCMValue: .importedImage,
                folderIDUCMValue: currentFolderIDUCMValue,
                imagesUCMValue: [imageUCMValue],
                filterUCMValue: .original
            )
            snapshotUCMValue = try await libraryUCMValue.loadUCMSnapshot()
            return recordUCMValue
        case "md", "markdown":
            guard dataUCMValue.count <= 10 * 1024 * 1024 else {
                throw AppUCMError.serverUCMFailure("仅支持导入 10 MB 以内的 Markdown 文件。")
            }
            guard let textUCMValue = String(data: dataUCMValue, encoding: .utf8), !textUCMValue.isEmpty else {
                throw AppUCMError.serverUCMFailure("此 Markdown 文件无效，无法打开。")
            }
            let recordUCMValue = try await libraryUCMValue.ucmSaveTextRecord(
                titleUCMValue: titleUCMValue,
                kindUCMKind: .markdown,
                folderIDUCMValue: currentFolderIDUCMValue,
                textUCMValue: textUCMValue
            )
            snapshotUCMValue = try await libraryUCMValue.loadUCMSnapshot()
            return recordUCMValue
        case "txt":
            guard let textUCMValue = String(data: dataUCMValue, encoding: .utf8) else {
                throw AppUCMError.serverUCMFailure("无法读取该文本文件")
            }
            let recordUCMValue = try await libraryUCMValue.ucmSaveTextRecord(
                titleUCMValue: titleUCMValue,
                kindUCMKind: .text,
                folderIDUCMValue: currentFolderIDUCMValue,
                textUCMValue: textUCMValue
            )
            snapshotUCMValue = try await libraryUCMValue.loadUCMSnapshot()
            return recordUCMValue
        default:
            throw AppUCMError.serverUCMFailure("暂不支持该文件格式，可导入 JPG、PNG、HEIC、PDF 与 Markdown。")
        }
    }

    func ucmImportImages(_ imagesUCMValue: [UIImage]) async throws {
        guard !imagesUCMValue.isEmpty else { return }
        _ = try await libraryUCMValue.ucmSaveRecord(
            titleUCMValue: "导入的图片",
            kindUCMValue: .importedImage,
            folderIDUCMValue: currentFolderIDUCMValue,
            imagesUCMValue: imagesUCMValue,
            filterUCMValue: .original
        )
        snapshotUCMValue = try await libraryUCMValue.loadUCMSnapshot()
    }

    func ucmSaveScan(
        titleUCMValue: String,
        imagesUCMValue: [UIImage],
        folderIDUCMValue: UUID?,
        filterUCMValue: UCMFilter
    ) async throws {
        _ = try await libraryUCMValue.ucmSaveRecord(
            titleUCMValue: titleUCMValue,
            kindUCMValue: .scan,
            folderIDUCMValue: folderIDUCMValue,
            imagesUCMValue: imagesUCMValue,
            filterUCMValue: filterUCMValue
        )
        snapshotUCMValue = try await libraryUCMValue.loadUCMSnapshot()
    }

    func ucmPresentPaywall() {
        presentedScreenUCMValue = .subscription
    }

    func ucmPresentScan() {
        presentedScreenUCMValue = .scan
    }

    func ucmShare(_ itemsUCMValue: [Any]) {
        shareItemsUCMValue = itemsUCMValue
        showsShareSheetUCMValue = true
    }

    func ucmFileURL(for dataUCMValue: Data, fileNameUCMValue: String) -> URL? {
        let temporaryDirectoryUCMValue = FileManager.default.temporaryDirectory
        let fileURLUCMValue = temporaryDirectoryUCMValue.appendingPathComponent(fileNameUCMValue)
        do {
            try dataUCMValue.write(to: fileURLUCMValue, options: .atomic)
            return fileURLUCMValue
        } catch {
            return nil
        }
    }

    func ucmTotalMediaBytes() -> Int64 {
        fileUCMStore.ucmTotalBytes()
    }

    func ucmClearCache() {
        fileUCMStore.ucmRemoveAll()
    }
}
