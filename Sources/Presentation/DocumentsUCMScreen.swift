// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

enum UCMDocumentSort: String, CaseIterable, Identifiable {
    case newest
    case oldest
    case title

    var id: String { rawValue }

    var ucmTitle: String {
        switch self {
        case .newest: "最新优先"
        case .oldest: "最旧优先"
        case .title: "标题 A→Z"
        }
    }
}

struct DocumentsUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @State private var sortUCMValue: UCMDocumentSort = .newest
    @State private var showsNewFolderUCMValue = false
    @State private var newFolderNameUCMValue = ""
    @State private var folderErrorUCMValue: String?
    @State private var showsImporterUCMValue = false
    @State private var selectedPhotosUCMValue: [PhotosPickerItem] = []
    @State private var showsPhotosPickerUCMValue = false
    @State private var deleteTargetUCMValue: RecordsUCMRecord?
    @State private var errorUCMValue: String?

    private var rootFoldersUCMValue: [RecordsUCMFolder] {
        contextUCMValue.ucmChildFolders(of: nil)
    }

    private var rootRecordsUCMValue: [RecordsUCMRecord] {
        let recordsUCMValue = contextUCMValue.ucmRecords(inFolderUCMValue: nil)
        switch sortUCMValue {
        case .newest: return recordsUCMValue.sorted { $0.recordUCMUpdatedAt > $1.recordUCMUpdatedAt }
        case .oldest: return recordsUCMValue.sorted { $0.recordUCMUpdatedAt < $1.recordUCMUpdatedAt }
        case .title: return recordsUCMValue.sorted { $0.recordUCMTitle.localizedStandardCompare($1.recordUCMTitle) == .orderedAscending }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                summaryCard
                if !rootFoldersUCMValue.isEmpty {
                    folderSection
                }
                documentSection
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 90)
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .alert("新建文件夹", isPresented: $showsNewFolderUCMValue) {
            TextField("文件夹名称", text: $newFolderNameUCMValue)
            Button("取消", role: .cancel) { newFolderNameUCMValue = "" }
            Button("创建") {
                let nameUCMValue = newFolderNameUCMValue
                newFolderNameUCMValue = ""
                Task {
                    do {
                        try await contextUCMValue.ucmCreateFolder(nameUCMValue: nameUCMValue, parentUCMValue: nil)
                    } catch {
                        folderErrorUCMValue = (error as? LocalizedError)?.errorDescription ?? "创建失败"
                    }
                }
            }
        } message: {
            Text("文件夹只保存在本机，可逐级嵌套。")
        }
        .alert("无法创建文件夹", isPresented: Binding(
            get: { folderErrorUCMValue != nil },
            set: { if !$0 { folderErrorUCMValue = nil } }
        )) {
            Button("好", role: .cancel) {}
        } message: {
            Text(folderErrorUCMValue ?? "")
        }
        .alert("删除文档？", isPresented: Binding(
            get: { deleteTargetUCMValue != nil },
            set: { if !$0 { deleteTargetUCMValue = nil } }
        )) {
            Button("取消", role: .cancel) { deleteTargetUCMValue = nil }
            Button("删除", role: .destructive) {
                guard let recordUCMValue = deleteTargetUCMValue else { return }
                deleteTargetUCMValue = nil
                Task {
                    do {
                        try await contextUCMValue.ucmDelete(recordUCMValue)
                        UCMToastCenter.shared.showUCMToast("已删除")
                    } catch {
                        errorUCMValue = (error as? LocalizedError)?.errorDescription ?? "删除失败"
                    }
                }
            }
        } message: {
            Text("删除后不可恢复，文档中的图片也会一并删除。")
        }
        .alert("操作失败", isPresented: Binding(
            get: { errorUCMValue != nil },
            set: { if !$0 { errorUCMValue = nil } }
        )) {
            Button("好", role: .cancel) {}
        } message: {
            Text(errorUCMValue ?? "")
        }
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
                    errorUCMValue = (error as? LocalizedError)?.errorDescription ?? "导入失败"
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
                    errorUCMValue = (error as? LocalizedError)?.errorDescription ?? "导入失败"
                }
            }
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 3) {
                Text("文档")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(UCMTheme.textPrimary)
                Text("共 \(contextUCMValue.recordsUCMValue.count) 份文档")
                    .font(.system(size: 12))
                    .foregroundStyle(UCMTheme.textTertiary)
            }
            Spacer()
            Button {
                showsNewFolderUCMValue = true
            } label: {
                Image(systemName: "folder.badge.plus")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(UCMTheme.textPrimary)
                    .frame(width: 38, height: 38)
                    .background(UCMTheme.cardBackground)
                    .clipShape(Circle())
            }
            .accessibilityLabel("新建文件夹")
            NavigationLink(value: UCMRoute.search) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(UCMTheme.textPrimary)
                    .frame(width: 38, height: 38)
                    .background(UCMTheme.cardBackground)
                    .clipShape(Circle())
            }
        }
        .padding(.top, 6)
    }

    private var summaryCard: some View {
        HStack(spacing: 12) {
            Button {
                showsImporterUCMValue = true
            } label: {
                summaryAction(titleUCMValue: "导入文件", iconUCMValue: "square.and.arrow.down")
            }
            .buttonStyle(.plain)
            Button {
                showsPhotosPickerUCMValue = true
            } label: {
                summaryAction(titleUCMValue: "导入图片", iconUCMValue: "photo")
            }
            .buttonStyle(.plain)
            Menu {
                ForEach(UCMDocumentSort.allCases) { sortCaseUCMValue in
                    Button(sortCaseUCMValue.ucmTitle) { sortUCMValue = sortCaseUCMValue }
                }
            } label: {
                summaryAction(titleUCMValue: sortUCMValue.ucmTitle, iconUCMValue: "arrow.up.arrow.down")
            }
        }
        .padding(14)
        .background(UCMTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
    }

    private func summaryAction(titleUCMValue: String, iconUCMValue: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: iconUCMValue)
                .font(.system(size: 19, weight: .light))
                .foregroundStyle(UCMTheme.brand)
            Text(titleUCMValue)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(UCMTheme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
    }

    private var folderSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("文件夹")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(UCMTheme.textPrimary)
            VStack(spacing: 0) {
                ForEach(rootFoldersUCMValue) { folderUCMValue in
                    NavigationLink(value: UCMRoute.folder(folderUCMValue.id)) {
                        HStack(spacing: 12) {
                            Image(systemName: "folder.fill")
                                .font(.system(size: 19, weight: .light))
                                .foregroundStyle(UCMTheme.brand)
                            Text(folderUCMValue.folderUCMName)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(UCMTheme.textPrimary)
                            Spacer()
                            Text("\(contextUCMValue.ucmRecords(inFolderUCMValue: folderUCMValue.id).count)")
                                .font(.system(size: 12))
                                .foregroundStyle(UCMTheme.textTertiary)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12))
                                .foregroundStyle(UCMTheme.textTertiary)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 13)
                    }
                    .buttonStyle(.plain)
                    if folderUCMValue.id != rootFoldersUCMValue.last?.id {
                        Divider().padding(.leading, 46)
                    }
                }
            }
            .background(UCMTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
        }
    }

    private var documentSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("文档")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(UCMTheme.textPrimary)
            if rootRecordsUCMValue.isEmpty {
                UCMEmptyState(
                    iconUCMValue: "doc.text",
                    titleUCMValue: "此文件夹为空",
                    messageUCMValue: "扫描或导入文件后，文档会显示在这里。"
                )
                .frame(height: 220)
                .background(UCMTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(rootRecordsUCMValue) { recordUCMValue in
                        NavigationLink(value: UCMRoute.document(recordUCMValue.id)) {
                            documentRow(recordUCMValue)
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button {
                                deleteTargetUCMValue = recordUCMValue
                            } label: {
                                Label("删除", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
    }

    private func documentRow(_ recordUCMValue: RecordsUCMRecord) -> some View {
        HStack(spacing: 12) {
            Group {
                if let pageUCMValue = recordUCMValue.recordUCMPages.first,
                   let imageUCMValue = contextUCMValue.libraryUCMValue.ucmThumbnail(for: pageUCMValue) {
                    Image(uiImage: imageUCMValue)
                        .resizable()
                        .scaledToFill()
                } else {
                    ZStack {
                        UCMTheme.listBackground
                        Image(systemName: recordUCMValue.recordUCMKind == .markdown ? "text.alignleft" : "doc.text")
                            .font(.system(size: 18, weight: .light))
                            .foregroundStyle(UCMTheme.textTertiary)
                    }
                }
            }
            .frame(width: 46, height: 60)
            .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(recordUCMValue.recordUCMTitle)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(UCMTheme.textPrimary)
                    .lineLimit(1)
                Text(recordUCMValue.ucmSubtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(UCMTheme.textTertiary)
                if !recordUCMValue.recordUCMTags.isEmpty {
                    Text(recordUCMValue.recordUCMTags.joined(separator: " · "))
                        .font(.system(size: 10))
                        .foregroundStyle(UCMTheme.brand)
                        .lineLimit(1)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundStyle(UCMTheme.textTertiary)
        }
        .padding(12)
        .background(UCMTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
    }
}

struct FolderUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    let folderUCMValue: RecordsUCMFolder?
    @State private var showsNewFolderUCMValue = false
    @State private var newFolderNameUCMValue = ""

    private var childFoldersUCMValue: [RecordsUCMFolder] {
        contextUCMValue.ucmChildFolders(of: folderUCMValue?.id)
    }

    private var recordsUCMValue: [RecordsUCMRecord] {
        contextUCMValue.ucmRecords(inFolderUCMValue: folderUCMValue?.id)
    }

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(
                titleUCMValue: folderUCMValue?.folderUCMName ?? "文件夹",
                subtitleUCMValue: "\(recordsUCMValue.count) 份文档",
                trailingUCMValue: AnyView(
                    Button { showsNewFolderUCMValue = true } label: {
                        Image(systemName: "folder.badge.plus")
                            .foregroundStyle(UCMTheme.textPrimary)
                    }
                )
            )
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if folderUCMValue == nil {
                        UCMEmptyState(iconUCMValue: "folder", titleUCMValue: "文件夹不存在", messageUCMValue: "可能已被删除，请返回文档库刷新。")
                            .frame(height: 300)
                    } else {
                        if !childFoldersUCMValue.isEmpty {
                            VStack(spacing: 0) {
                                ForEach(childFoldersUCMValue) { childUCMValue in
                                    NavigationLink(value: UCMRoute.folder(childUCMValue.id)) {
                                        HStack(spacing: 12) {
                                            Image(systemName: "folder.fill")
                                                .foregroundStyle(UCMTheme.brand)
                                            Text(childUCMValue.folderUCMName)
                                                .font(.system(size: 15, weight: .medium))
                                                .foregroundStyle(UCMTheme.textPrimary)
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .font(.system(size: 12))
                                                .foregroundStyle(UCMTheme.textTertiary)
                                        }
                                        .padding(14)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .background(UCMTheme.cardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
                        }
                        if recordsUCMValue.isEmpty {
                            UCMEmptyState(iconUCMValue: "doc.text", titleUCMValue: "此文件夹为空", messageUCMValue: "扫描或导入文件后会显示在这里。")
                                .frame(height: 260)
                                .background(UCMTheme.cardBackground)
                                .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
                        } else {
                            VStack(spacing: 8) {
                                ForEach(recordsUCMValue) { recordUCMValue in
                                    NavigationLink(value: UCMRoute.document(recordUCMValue.id)) {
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
                                        }
                                        .padding(12)
                                        .background(UCMTheme.cardBackground)
                                        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
                .padding(16)
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .alert("新建文件夹", isPresented: $showsNewFolderUCMValue) {
            TextField("文件夹名称", text: $newFolderNameUCMValue)
            Button("取消", role: .cancel) { newFolderNameUCMValue = "" }
            Button("创建") {
                let nameUCMValue = newFolderNameUCMValue
                newFolderNameUCMValue = ""
                Task {
                    try? await contextUCMValue.ucmCreateFolder(nameUCMValue: nameUCMValue, parentUCMValue: folderUCMValue?.id)
                }
            }
        }
    }
}

struct SearchUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @State private var queryUCMValue = ""

    private var resultsUCMValue: [RecordsUCMRecord] {
        contextUCMValue.ucmSearch(queryUCMValue)
    }

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(titleUCMValue: "搜索")
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(UCMTheme.textTertiary)
                TextField("搜索标题、标签或识别文字", text: $queryUCMValue)
                    .textFieldStyle(.plain)
                    .autocorrectionDisabled()
                if !queryUCMValue.isEmpty {
                    Button {
                        queryUCMValue = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(UCMTheme.textTertiary)
                    }
                }
            }
            .padding(12)
            .background(UCMTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .padding(16)

            if resultsUCMValue.isEmpty {
                UCMEmptyState(iconUCMValue: "magnifyingglass", titleUCMValue: "未找到匹配项", messageUCMValue: "试试其他关键词，或先识别文档中的文字。")
            } else {
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(resultsUCMValue) { recordUCMValue in
                            NavigationLink(value: UCMRoute.document(recordUCMValue.id)) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(recordUCMValue.recordUCMTitle)
                                            .font(.system(size: 15, weight: .medium))
                                            .foregroundStyle(UCMTheme.textPrimary)
                                        Text(recordUCMValue.ucmSubtitle)
                                            .font(.system(size: 11))
                                            .foregroundStyle(UCMTheme.textTertiary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundStyle(UCMTheme.textTertiary)
                                }
                                .padding(14)
                                .background(UCMTheme.cardBackground)
                                .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
}
