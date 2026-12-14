// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI
import UIKit

struct SettingsUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @EnvironmentObject private var settingsUCMValue: UCMSettingsStore
    @State private var showsClearConfirmUCMValue = false
    @State private var cacheBytesUCMValue: Int64 = 0

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(titleUCMValue: "设置")
            ScrollView {
                VStack(spacing: 16) {
                    settingsSection(titleUCMValue: "通用") {
                        NavigationLink(value: UCMRoute.scanSettings) {
                            settingsRow(titleUCMValue: "扫描设置", iconUCMValue: "camera.viewfinder", detailUCMValue: nil)
                        }
                        Divider().padding(.leading, 46)
                        NavigationLink(value: UCMRoute.theme) {
                            settingsRow(titleUCMValue: "深色模式", iconUCMValue: "moon", detailUCMValue: settingsUCMValue.appearanceUCMValue.ucmTitle)
                        }
                        Divider().padding(.leading, 46)
                        NavigationLink(value: UCMRoute.permissions) {
                            settingsRow(titleUCMValue: "权限管理", iconUCMValue: "hand.raised", detailUCMValue: nil)
                        }
                        Divider().padding(.leading, 46)
                        NavigationLink(value: UCMRoute.offlineLanguages) {
                            settingsRow(
                                titleUCMValue: "离线翻译",
                                iconUCMValue: "arrow.down.circle",
                                detailUCMValue: settingsUCMValue.offlineTranslationEnabledUCMValue ? "已开启" : "已关闭"
                            )
                        }
                        Divider().padding(.leading, 46)
                        Toggle(isOn: $settingsUCMValue.remindersEnabledUCMValue) {
                            HStack(spacing: 12) {
                                Image(systemName: "bell")
                                    .foregroundStyle(UCMTheme.brand)
                                    .frame(width: 24)
                                Text("文档提醒")
                                    .font(.system(size: 14))
                                    .foregroundStyle(UCMTheme.textPrimary)
                            }
                        }
                        .tint(UCMTheme.brand)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                    }

                    settingsSection(titleUCMValue: "隐私") {
                        Toggle(isOn: $settingsUCMValue.aiConsentUCMValue) {
                            HStack(spacing: 12) {
                                Image(systemName: "sparkles")
                                    .foregroundStyle(UCMTheme.brand)
                                    .frame(width: 24)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("AI 服务数据授权")
                                        .font(.system(size: 14))
                                        .foregroundStyle(UCMTheme.textPrimary)
                                    Text("允许将问题与附件发送至 AI 服务")
                                        .font(.system(size: 10))
                                        .foregroundStyle(UCMTheme.textTertiary)
                                }
                            }
                        }
                        .tint(UCMTheme.brand)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        Divider().padding(.leading, 46)
                        Toggle(isOn: $settingsUCMValue.shareConsumedInfoUCMValue) {
                            HStack(spacing: 12) {
                                Image(systemName: "person.2")
                                    .foregroundStyle(UCMTheme.brand)
                                    .frame(width: 24)
                                Text("与第三方共享增值服务信息")
                                    .font(.system(size: 14))
                                    .foregroundStyle(UCMTheme.textPrimary)
                            }
                        }
                        .tint(UCMTheme.brand)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        Divider().padding(.leading, 46)
                        NavigationLink(value: UCMRoute.privacy) {
                            settingsRow(titleUCMValue: "隐私与用户协议", iconUCMValue: "lock.shield", detailUCMValue: nil)
                        }
                    }

                    settingsSection(titleUCMValue: "存储") {
                        Button {
                            showsClearConfirmUCMValue = true
                        } label: {
                            settingsRow(
                                titleUCMValue: "清理缓存",
                                iconUCMValue: "trash",
                                detailUCMValue: ByteCountFormatter.string(fromByteCount: cacheBytesUCMValue, countStyle: .file)
                            )
                        }
                        .buttonStyle(.plain)
                        Text("清理临时文件不会删除文档与图片。")
                            .font(.system(size: 10))
                            .foregroundStyle(UCMTheme.textTertiary)
                            .padding(.horizontal, 14)
                            .padding(.bottom, 10)
                    }

                    settingsSection(titleUCMValue: "支持") {
                        NavigationLink(value: UCMRoute.feedback) {
                            settingsRow(titleUCMValue: "意见反馈", iconUCMValue: "bubble.left.and.bubble.right", detailUCMValue: nil)
                        }
                        Divider().padding(.leading, 46)
                        NavigationLink(value: UCMRoute.about) {
                            settingsRow(titleUCMValue: "关于", iconUCMValue: "info.circle", detailUCMValue: "1.0.0")
                        }
                    }
                }
                .padding(16)
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            cacheBytesUCMValue = ucmTemporaryBytes()
        }
        .alert("清理缓存？", isPresented: $showsClearConfirmUCMValue) {
            Button("取消", role: .cancel) {}
            Button("清理", role: .destructive) {
                ucmClearTemporary()
                cacheBytesUCMValue = ucmTemporaryBytes()
                UCMToastCenter.shared.showUCMToast("缓存已清理")
            }
        } message: {
            Text("将删除导入与导出产生的临时文件，文档数据不受影响。")
        }
    }

    private func settingsSection<Content: View>(titleUCMValue: String, @ViewBuilder contentUCMValue: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titleUCMValue)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(UCMTheme.textTertiary)
                .padding(.leading, 4)
            VStack(spacing: 0) { contentUCMValue() }
                .background(UCMTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
        }
    }

    private func settingsRow(titleUCMValue: String, iconUCMValue: String, detailUCMValue: String?) -> some View {
        HStack(spacing: 12) {
            Image(systemName: iconUCMValue)
                .foregroundStyle(UCMTheme.brand)
                .frame(width: 24)
            Text(titleUCMValue)
                .font(.system(size: 14))
                .foregroundStyle(UCMTheme.textPrimary)
            Spacer()
            if let detailUCMValue {
                Text(detailUCMValue)
                    .font(.system(size: 12))
                    .foregroundStyle(UCMTheme.textTertiary)
            }
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundStyle(UCMTheme.textTertiary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .contentShape(Rectangle())
    }

    private func ucmTemporaryBytes() -> Int64 {
        let temporaryUCMURL = FileManager.default.temporaryDirectory
        guard let enumeratorUCMValue = FileManager.default.enumerator(
            at: temporaryUCMURL,
            includingPropertiesForKeys: [.fileSizeKey]
        ) else { return 0 }
        var totalUCMValue: Int64 = 0
        for case let fileUCMURL as URL in enumeratorUCMValue {
            let valuesUCMValue = try? fileUCMURL.resourceValues(forKeys: [.fileSizeKey])
            totalUCMValue += Int64(valuesUCMValue?.fileSize ?? 0)
        }
        return totalUCMValue
    }

    private func ucmClearTemporary() {
        let temporaryUCMURL = FileManager.default.temporaryDirectory
        guard let contentsUCMValue = try? FileManager.default.contentsOfDirectory(
            at: temporaryUCMURL,
            includingPropertiesForKeys: nil
        ) else { return }
        for fileUCMURL in contentsUCMValue {
            try? FileManager.default.removeItem(at: fileUCMURL)
        }
    }
}

struct ThemeUCMScreen: View {
    @EnvironmentObject private var settingsUCMValue: UCMSettingsStore

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(titleUCMValue: "深色模式")
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(UCMAppearanceMode.allCases) { modeUCMValue in
                        Button {
                            settingsUCMValue.appearanceUCMValue = modeUCMValue
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: modeUCMValue == .system ? "circle.lefthalf.filled" : (modeUCMValue == .light ? "sun.max" : "moon"))
                                    .foregroundStyle(UCMTheme.brand)
                                    .frame(width: 26)
                                Text(modeUCMValue.ucmTitle)
                                    .font(.system(size: 15))
                                    .foregroundStyle(UCMTheme.textPrimary)
                                Spacer()
                                if settingsUCMValue.appearanceUCMValue == modeUCMValue {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(UCMTheme.brand)
                                }
                            }
                            .padding(14)
                            .background(UCMTheme.cardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                    Text("深色模式使用深海军蓝背景，而不是纯黑。")
                        .font(.system(size: 11))
                        .foregroundStyle(UCMTheme.textTertiary)
                        .padding(.top, 4)
                }
                .padding(16)
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct ScanSettingsUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @EnvironmentObject private var settingsUCMValue: UCMSettingsStore
    @EnvironmentObject private var subscriptionUCMValue: UCMSubscriptionStore

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(titleUCMValue: "扫描设置")
            ScrollView {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("扫描画质")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(UCMTheme.textPrimary)
                        ForEach([0, 1], id: \.self) { qualityUCMValue in
                            Button {
                                if qualityUCMValue == 1 && !subscriptionUCMValue.isPremiumUCMValue {
                                    contextUCMValue.ucmPresentPaywall()
                                } else {
                                    settingsUCMValue.scanQualityUCMValue = qualityUCMValue
                                }
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(qualityUCMValue == 0 ? "标准画质" : "高清画质")
                                            .font(.system(size: 14))
                                            .foregroundStyle(UCMTheme.textPrimary)
                                        Text(qualityUCMValue == 0 ? "约 1440×1920 像素，体积更小" : "约 2048×2732 像素，细节更清晰")
                                            .font(.system(size: 10))
                                            .foregroundStyle(UCMTheme.textTertiary)
                                    }
                                    Spacer()
                                    if qualityUCMValue == 1 && !subscriptionUCMValue.isPremiumUCMValue {
                                        Text("会员")
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundStyle(.white)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(UCMTheme.brand)
                                            .clipShape(Capsule())
                                    }
                                    Image(systemName: settingsUCMValue.scanQualityUCMValue == qualityUCMValue ? "checkmark" : "")
                                        .foregroundStyle(UCMTheme.brand)
                                }
                                .padding(14)
                                .background(UCMTheme.cardBackground)
                                .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    VStack(spacing: 0) {
                        toggleRow(titleUCMValue: "自动快门", bindingUCMValue: $settingsUCMValue.autoCaptureUCMValue)
                        Divider().padding(.leading, 14)
                        toggleRow(titleUCMValue: "自动裁切", bindingUCMValue: $settingsUCMValue.autoCropUCMValue)
                        Divider().padding(.leading, 14)
                        toggleRow(titleUCMValue: "自动增强色彩", bindingUCMValue: $settingsUCMValue.autoEnhanceUCMValue)
                        Divider().padding(.leading, 14)
                        toggleRow(titleUCMValue: "显示网格", bindingUCMValue: $settingsUCMValue.showGridUCMValue)
                        Divider().padding(.leading, 14)
                        toggleRow(titleUCMValue: "保存扫描件到相册", bindingUCMValue: $settingsUCMValue.saveScansToPhotosUCMValue)
                    }
                    .background(UCMTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))

                    VStack(alignment: .leading, spacing: 8) {
                        Text("默认滤镜")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(UCMTheme.textTertiary)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                            ForEach(UCMFilter.allCases) { filterUCMValue in
                                Button {
                                    settingsUCMValue.defaultFilterUCMValue = filterUCMValue.rawValue
                                } label: {
                                    Text(filterUCMValue.ucmTitle)
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(
                                            settingsUCMValue.defaultFilterUCMValue == filterUCMValue.rawValue
                                            ? .white : UCMTheme.textSecondary
                                        )
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 9)
                                        .background(
                                            settingsUCMValue.defaultFilterUCMValue == filterUCMValue.rawValue
                                            ? UCMTheme.brand : UCMTheme.cardBackground
                                        )
                                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(16)
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func toggleRow(titleUCMValue: String, bindingUCMValue: Binding<Bool>) -> some View {
        Toggle(isOn: bindingUCMValue) {
            Text(titleUCMValue)
                .font(.system(size: 14))
                .foregroundStyle(UCMTheme.textPrimary)
        }
        .tint(UCMTheme.brand)
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
    }
}

struct AboutUCMScreen: View {
    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(titleUCMValue: "关于")
            ScrollView {
                VStack(spacing: 16) {
                    VStack(spacing: 8) {
                        Image(systemName: "doc.viewfinder")
                            .font(.system(size: 46, weight: .light))
                            .foregroundStyle(UCMTheme.brand)
                        Text("文档扫描")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(UCMTheme.textPrimary)
                        Text("版本 1.0.0（1）")
                            .font(.system(size: 12))
                            .foregroundStyle(UCMTheme.textTertiary)
                        Text("本地优先的文档扫描与处理工具")
                            .font(.system(size: 11))
                            .foregroundStyle(UCMTheme.textTertiary)
                    }
                    .padding(.vertical, 24)
                    .frame(maxWidth: .infinity)
                    .background(UCMTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))

                    VStack(spacing: 0) {
                        infoRow(labelUCMValue: "应用标识", valueUCMValue: "com.scanner.merge.drift")
                        Divider().padding(.leading, 14)
                        infoRow(labelUCMValue: "服务主机", valueUCMValue: UCMServiceConfiguration.hostUCMValue)
                        Divider().padding(.leading, 14)
                        infoRow(labelUCMValue: "设备标识", valueUCMValue: "匿名设备标识")
                    }
                    .background(UCMTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))

                    Text("本应用不提供账号注册与登录。扫描、编辑、OCR、翻译与 PDF 处理均优先在本地完成；使用 AI 与翻译服务时，仅发送完成任务所需的内容。")
                        .font(.system(size: 11))
                        .foregroundStyle(UCMTheme.textSecondary)
                        .padding(.horizontal, 6)
                }
                .padding(16)
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func infoRow(labelUCMValue: String, valueUCMValue: String) -> some View {
        HStack {
            Text(labelUCMValue)
                .font(.system(size: 13))
                .foregroundStyle(UCMTheme.textSecondary)
            Spacer()
            Text(valueUCMValue)
                .font(.system(size: 12))
                .foregroundStyle(UCMTheme.textTertiary)
        }
        .padding(14)
    }
}
