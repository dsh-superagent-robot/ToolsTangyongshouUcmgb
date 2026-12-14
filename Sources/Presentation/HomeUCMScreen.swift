// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI

struct HomeUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @EnvironmentObject private var subscriptionUCMValue: UCMSubscriptionStore
    @State private var showsImporterUCMValue = false
    @State private var importErrorUCMValue: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                membershipBanner
                quickActions
                recentDocuments
                recentScans
                tipCard
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 96)
        }
        .background(UCMTheme.pageBackground.ignoresSafeArea())
        .overlay(alignment: .bottom) {
            Button {
                contextUCMValue.ucmPresentScan()
            } label: {
                ZStack {
                    Circle()
                        .fill(UCMTheme.brand)
                        .frame(width: 60, height: 60)
                        .shadow(color: UCMTheme.brand.opacity(0.3), radius: 8, y: 3)
                    Image(systemName: "doc.viewfinder")
                        .font(.system(size: 26, weight: .medium))
                        .foregroundStyle(.white)
                }
            }
            .accessibilityLabel("扫描文档")
            .padding(.bottom, 70)
        }
        .fileImporter(
            isPresented: $showsImporterUCMValue,
            allowedContentTypes: [.pdf, .image, .plainText, .init(filenameExtension: "md") ?? .plainText],
            allowsMultipleSelection: false
        ) { resultUCMValue in
            switch resultUCMValue {
            case .success(let urlsUCMValue):
                guard let urlUCMValue = urlsUCMValue.first else { return }
                Task {
                    do {
                        _ = try await contextUCMValue.ucmImportFile(urlUCMValue: urlUCMValue)
                        UCMToastCenter.shared.showUCMToast("导入成功")
                    } catch {
                        importErrorUCMValue = (error as? LocalizedError)?.errorDescription ?? "导入失败"
                    }
                }
            case .failure(let errorUCMValue):
                importErrorUCMValue = errorUCMValue.localizedDescription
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
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 3) {
                Text("文档扫描")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(UCMTheme.textPrimary)
                Text(Date().ucmChineseDateText)
                    .font(.system(size: 12))
                    .foregroundStyle(UCMTheme.textTertiary)
            }
            Spacer()
            NavigationLink(value: UCMRoute.search) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(UCMTheme.textPrimary)
                    .frame(width: 38, height: 38)
                    .background(UCMTheme.cardBackground)
                    .clipShape(Circle())
            }
            NavigationLink(value: UCMRoute.settings) {
                Image(systemName: "gearshape")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(UCMTheme.textPrimary)
                    .frame(width: 38, height: 38)
                    .background(UCMTheme.cardBackground)
                    .clipShape(Circle())
            }
        }
        .padding(.top, 6)
    }

    private var membershipBanner: some View {
        Button {
            contextUCMValue.ucmPresentPaywall()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: subscriptionUCMValue.isPremiumUCMValue ? "crown.fill" : "crown")
                    .font(.system(size: 28, weight: .light))
                    .foregroundStyle(subscriptionUCMValue.isPremiumUCMValue ? UCMTheme.brand : UCMTheme.brand)
                    .frame(width: 44, height: 44)
                    .background(Color.white.opacity(0.16))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text(subscriptionUCMValue.isPremiumUCMValue ? "高级会员已生效" : "升级高级会员，解锁全部能力")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(subscriptionUCMValue.isPremiumUCMValue ? "无水印导出、批量扫描与全部 PDF 工具" : "无限扫描、OCR 批量识别与无水印导出")
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.8))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.8))
            }
            .padding(16)
            .background(UCMTheme.brand)
            .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("快捷入口")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(UCMTheme.textPrimary)
            HStack(spacing: 0) {
                quickAction(titleUCMValue: "扫描", iconUCMValue: "doc.viewfinder") {
                    contextUCMValue.ucmPresentScan()
                }
                quickAction(titleUCMValue: "导入", iconUCMValue: "square.and.arrow.down") {
                    showsImporterUCMValue = true
                }
                NavigationLink(value: UCMRoute.ocr(nil)) {
                    quickActionLabel(titleUCMValue: "识别", iconUCMValue: "text.viewfinder")
                }
                .buttonStyle(.plain)
                NavigationLink(value: UCMRoute.pdfTools) {
                    quickActionLabel(titleUCMValue: "PDF", iconUCMValue: "doc.richtext")
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, 14)
            .background(UCMTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
        }
    }

    private func quickAction(titleUCMValue: String, iconUCMValue: String, actionUCMValue: @escaping () -> Void) -> some View {
        Button(action: actionUCMValue) {
            quickActionLabel(titleUCMValue: titleUCMValue, iconUCMValue: iconUCMValue)
        }
        .buttonStyle(.plain)
    }

    private func quickActionLabel(titleUCMValue: String, iconUCMValue: String) -> some View {
        VStack(spacing: 7) {
            Image(systemName: iconUCMValue)
                .font(.system(size: 21, weight: .light))
                .foregroundStyle(UCMTheme.brand)
                .frame(width: 44, height: 44)
                .background(UCMTheme.brand.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            Text(titleUCMValue)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(UCMTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var recentDocuments: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("最近文档")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(UCMTheme.textPrimary)
                Spacer()
                NavigationLink(value: UCMRoute.search) {
                    Text("全部")
                        .font(.system(size: 12))
                        .foregroundStyle(UCMTheme.textTertiary)
                }
            }
            if contextUCMValue.recordsUCMValue.isEmpty {
                UCMEmptyState(iconUCMValue: "doc.text", titleUCMValue: "还没有文档", messageUCMValue: "点击下方扫描按钮，开始你的第一份文档。")
                    .frame(height: 160)
                    .background(UCMTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(contextUCMValue.recordsUCMValue.prefix(8)) { recordUCMValue in
                            NavigationLink(value: UCMRoute.document(recordUCMValue.id)) {
                                VStack(alignment: .leading, spacing: 6) {
                                    documentThumbnail(recordUCMValue)
                                        .frame(width: 108, height: 140)
                                        .background(UCMTheme.listBackground)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    Text(recordUCMValue.recordUCMTitle)
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(UCMTheme.textPrimary)
                                        .lineLimit(1)
                                    Text(recordUCMValue.ucmSubtitle)
                                        .font(.system(size: 10))
                                        .foregroundStyle(UCMTheme.textTertiary)
                                        .lineLimit(1)
                                }
                                .frame(width: 108, alignment: .leading)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }

    private var recentScans: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("最近扫描")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(UCMTheme.textPrimary)
            let scansUCMValue = contextUCMValue.recordsUCMValue.filter { $0.recordUCMKind == .scan }.prefix(3)
            if scansUCMValue.isEmpty {
                Text("扫描完成的文档会出现在这里。")
                    .font(.system(size: 12))
                    .foregroundStyle(UCMTheme.textTertiary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(UCMTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(scansUCMValue)) { recordUCMValue in
                        NavigationLink(value: UCMRoute.document(recordUCMValue.id)) {
                            HStack(spacing: 12) {
                                documentThumbnail(recordUCMValue)
                                    .frame(width: 40, height: 52)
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
                                    .font(.system(size: 12))
                                    .foregroundStyle(UCMTheme.textTertiary)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                        }
                        .buttonStyle(.plain)
                        if recordUCMValue.id != scansUCMValue.last?.id {
                            Divider().padding(.leading, 66)
                        }
                    }
                }
                .background(UCMTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
            }
        }
    }

    private var tipCard: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lightbulb")
                .font(.system(size: 14))
                .foregroundStyle(UCMTheme.brand)
            Text("拍摄时保持纸张平整、光线均匀，自动裁切与增强的效果会更好。")
                .font(.system(size: 12))
                .foregroundStyle(UCMTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(UCMTheme.brand.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
    }

    @ViewBuilder
    private func documentThumbnail(_ recordUCMValue: RecordsUCMRecord) -> some View {
        if let pageUCMValue = recordUCMValue.recordUCMPages.first,
           let imageUCMValue = contextUCMValue.libraryUCMValue.ucmThumbnail(for: pageUCMValue) {
            Image(uiImage: imageUCMValue)
                .resizable()
                .scaledToFill()
                .clipped()
        } else {
            ZStack {
                UCMTheme.listBackground
                Image(systemName: recordUCMValue.recordUCMKind == .markdown ? "text.alignleft" : "doc.text")
                    .font(.system(size: 22, weight: .light))
                    .foregroundStyle(UCMTheme.textTertiary)
            }
        }
    }
}

extension Date {
    var ucmChineseDateText: String {
        let formatterUCMValue = DateFormatter()
        formatterUCMValue.locale = Locale(identifier: "zh_Hans_CN")
        formatterUCMValue.dateFormat = "yyyy 年 M 月 d 日 EEEE"
        return formatterUCMValue.string(from: self)
    }
}
