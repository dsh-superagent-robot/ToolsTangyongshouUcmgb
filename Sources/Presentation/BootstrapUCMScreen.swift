// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI

struct BootstrapUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @EnvironmentObject private var settingsUCMValue: UCMSettingsStore
    @State private var showsSplashUCMValue = true

    var body: some View {
        Group {
            if showsSplashUCMValue {
                UCMSplashView()
            } else if !settingsUCMValue.hasAcceptedPrivacyUCMValue {
                UCMPrivacyConsentScreen()
            } else if !settingsUCMValue.hasCompletedOnboardingUCMValue {
                UCMOnboardingScreen()
            } else {
                ModuleUCMWorkspace()
            }
        }
        .preferredColorScheme(settingsUCMValue.appearanceUCMValue.ucmColorScheme)
        .task {
            await UCMDemoSeeder.seedUCMValueIfNeeded(contextUCMValue: contextUCMValue)
            await contextUCMValue.ucmReload()
            try? await Task.sleep(nanoseconds: 700_000_000)
            withAnimation(.easeOut(duration: 0.25)) {
                showsSplashUCMValue = false
            }
        }
        .onChange(of: settingsUCMValue.hasCompletedOnboardingUCMValue) { completedUCMValue in
            if completedUCMValue {
                Task { await contextUCMValue.ucmReload() }
            }
        }
    }
}

private struct UCMSplashView: View {
    var body: some View {
        ZStack {
            UCMTheme.pageBackground.ignoresSafeArea()
            VStack(spacing: 18) {
                Image(systemName: "doc.viewfinder")
                    .font(.system(size: 64, weight: .light))
                    .foregroundStyle(UCMTheme.brand)
                Text("文档扫描")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(UCMTheme.textPrimary)
                Text("把纸面内容变成可用文档")
                    .font(.system(size: 13))
                    .foregroundStyle(UCMTheme.textSecondary)
                ProgressView()
                    .tint(UCMTheme.brand)
                    .padding(.top, 8)
            }
        }
    }
}

struct UCMPrivacyConsentScreen: View {
    @EnvironmentObject private var settingsUCMValue: UCMSettingsStore
    @State private var showsDeclineUCMValue = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Image(systemName: "lock.shield")
                        .font(.system(size: 44, weight: .light))
                        .foregroundStyle(UCMTheme.brand)
                        .padding(.top, 28)
                    Text("隐私政策与用户协议")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(UCMTheme.textPrimary)
                    Text("欢迎使用文档扫描。使用前请阅读并同意以下条款。")
                        .font(.system(size: 15))
                        .foregroundStyle(UCMTheme.textSecondary)
                    VStack(alignment: .leading, spacing: 12) {
                        consentRow(iconUCMValue: "camera", titleUCMValue: "相机", detailUCMValue: "仅在拍摄文档时调用，用于取景与自动裁切。")
                        consentRow(iconUCMValue: "photo", titleUCMValue: "相册", detailUCMValue: "仅在导入图片或保存扫描件时访问。")
                        consentRow(iconUCMValue: "internaldrive", titleUCMValue: "本地存储", detailUCMValue: "文档与图片默认保存在本机，可随时删除。")
                        consentRow(iconUCMValue: "sparkles", titleUCMValue: "AI 与翻译服务", detailUCMValue: "仅在主动使用相关功能时，经你再次同意后发送最小必要内容。")
                        consentRow(iconUCMValue: "hand.raised", titleUCMValue: "信息收集", detailUCMValue: "不收集手机号、邮箱等账号信息；不接入第三方广告与追踪。")
                    }
                    .padding(16)
                    .background(UCMTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
                    Text("你可以随时在设置中撤回同意。撤回隐私政策同意后需重新同意才能继续使用。")
                        .font(.system(size: 12))
                        .foregroundStyle(UCMTheme.textTertiary)
                        .padding(.bottom, 24)
                }
                .padding(.horizontal, 24)
            }
            VStack(spacing: 10) {
                Button {
                    settingsUCMValue.hasAcceptedPrivacyUCMValue = true
                } label: {
                    Text("同意并继续")
                }
                .buttonStyle(UCMPrimaryButtonStyle())
                Button("暂不同意") {
                    showsDeclineUCMValue = true
                }
                .font(.system(size: 14))
                .foregroundStyle(UCMTheme.textSecondary)
                .padding(.bottom, 6)
            }
            .padding(24)
            .background(UCMTheme.barBackground)
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .alert("需要同意后才能使用", isPresented: $showsDeclineUCMValue) {
            Button("返回", role: .cancel) {}
            Button("同意并继续") {
                settingsUCMValue.hasAcceptedPrivacyUCMValue = true
            }
        } message: {
            Text("文档扫描依赖相机与本地文件才能提供服务。不同意隐私政策将无法进入应用。")
        }
    }

    private func consentRow(iconUCMValue: String, titleUCMValue: String, detailUCMValue: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: iconUCMValue)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(UCMTheme.brand)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 3) {
                Text(titleUCMValue)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(UCMTheme.textPrimary)
                Text(detailUCMValue)
                    .font(.system(size: 12))
                    .foregroundStyle(UCMTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

struct UCMOnboardingScreen: View {
    @EnvironmentObject private var settingsUCMValue: UCMSettingsStore
    @State private var pageUCMValue = 0

    var body: some View {
        ZStack(alignment: .topTrailing) {
            TabView(selection: $pageUCMValue) {
                onboardingPage(
                    iconUCMValue: "doc.viewfinder",
                    titleUCMValue: "扫描文档，自动裁边",
                    detailUCMValue: "对准纸张即可自动识别边框、校正透视，并支持多页连拍。",
                    buttonTitleUCMValue: "下一步"
                )
                .tag(0)
                onboardingPage(
                    iconUCMValue: "square.grid.2x2",
                    titleUCMValue: "识别、转换、处理一站完成",
                    detailUCMValue: "OCR 提取文字、PDF 工具箱、翻译与批注，全部本地完成。",
                    buttonTitleUCMValue: "开始使用"
                )
                .tag(1)
                SubscriptionUCMScreen(onboardingUCMValue: true) {
                    completeOnboarding()
                }
                .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()

            if pageUCMValue < 2 {
                Button("跳过") {
                    pageUCMValue = 2
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(UCMTheme.textSecondary)
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }
        }
        .background(UCMTheme.pageBackground.ignoresSafeArea())
    }

    private func onboardingPage(
        iconUCMValue: String,
        titleUCMValue: String,
        detailUCMValue: String,
        buttonTitleUCMValue: String
    ) -> some View {
        VStack(spacing: 0) {
            Spacer()
            ZStack {
                Circle()
                    .fill(UCMTheme.brand.opacity(0.1))
                    .frame(width: 220, height: 220)
                Image(systemName: iconUCMValue)
                    .font(.system(size: 82, weight: .light))
                    .foregroundStyle(UCMTheme.brand)
            }
            .padding(.bottom, 36)
            Text(titleUCMValue)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(UCMTheme.textPrimary)
                .multilineTextAlignment(.center)
            Text(detailUCMValue)
                .font(.system(size: 15))
                .foregroundStyle(UCMTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .padding(.top, 10)
            Spacer()
            Button {
                pageUCMValue = min(2, pageUCMValue + 1)
            } label: {
                Text(buttonTitleUCMValue)
            }
            .buttonStyle(UCMPrimaryButtonStyle())
            .padding(.horizontal, 28)
            .padding(.bottom, 40)
        }
        .background(UCMTheme.pageBackground)
    }

    private func completeOnboarding() {
        settingsUCMValue.hasCompletedOnboardingUCMValue = true
    }
}
