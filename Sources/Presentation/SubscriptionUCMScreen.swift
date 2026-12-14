// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI
import StoreKit

struct SubscriptionUCMScreen: View {
    @EnvironmentObject private var subscriptionUCMValue: UCMSubscriptionStore
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    let onboardingUCMValue: Bool
    let onCloseUCMValue: () -> Void
    @State private var selectedYearUCMValue = true
    @State private var agreedUCMValue = false
    @State private var noticeUCMValue: String?
    @State private var showsNoticeUCMValue = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            UCMTheme.pageBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 18) {
                    hero
                    benefitList
                    planCards
                    agreement
                    actions
                    if let errorUCMValue = subscriptionUCMValue.errorUCMValue {
                        Text(errorUCMValue)
                            .font(.system(size: 12))
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, onboardingUCMValue ? 56 : 40)
                .padding(.bottom, 30)
            }
        }
        .overlay(alignment: .topTrailing) {
            Button(action: onCloseUCMValue) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(UCMTheme.textSecondary)
                    .frame(width: 32, height: 32)
                    .background(UCMTheme.cardBackground)
                    .clipShape(Circle())
            }
            .accessibilityLabel("关闭")
            .padding(16)
        }
        .task {
            if subscriptionUCMValue.productsUCMValue.isEmpty {
                await subscriptionUCMValue.ucmLoadProducts()
            }
        }
        .alert("提示", isPresented: $showsNoticeUCMValue) {
            Button("好", role: .cancel) {}
        } message: {
            Text(noticeUCMValue ?? "")
        }
    }

    private var hero: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(UCMTheme.brand.opacity(0.12))
                    .frame(width: 92, height: 92)
                Image(systemName: "crown.fill")
                    .font(.system(size: 42, weight: .light))
                    .foregroundStyle(UCMTheme.brand)
            }
            Text(subscriptionUCMValue.isPremiumUCMValue ? "你已是 高级会员" : "解锁 20+ 项高级会员权益")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(UCMTheme.textPrimary)
                .multilineTextAlignment(.center)
            Text(subscriptionUCMValue.isPremiumUCMValue
                 ? "全部会员能力已生效，感谢你的支持。"
                 : "无水印导出、无限扫描、批量 OCR 与全部 PDF 工具。")
                .font(.system(size: 13))
                .foregroundStyle(UCMTheme.textSecondary)
                .multilineTextAlignment(.center)
            if onboardingUCMValue && !subscriptionUCMValue.isPremiumUCMValue {
                Text("可随时取消，未开通不影响基础扫描与本地处理。")
                    .font(.system(size: 11))
                    .foregroundStyle(UCMTheme.textTertiary)
            }
        }
        .padding(.top, 8)
    }

    private var benefitList: some View {
        VStack(spacing: 10) {
            ForEach(UCMPrivilegesUCMValue.all.prefix(5)) { privilegeUCMValue in
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(UCMTheme.brand)
                    Text(privilegeUCMValue.titleUCMValue)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(UCMTheme.textPrimary)
                    Spacer()
                    Text(privilegeUCMValue.detailUCMValue)
                        .font(.system(size: 10))
                        .foregroundStyle(UCMTheme.textTertiary)
                        .lineLimit(1)
                        .frame(maxWidth: 150, alignment: .trailing)
                }
            }
        }
        .padding(16)
        .background(UCMTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
    }

    private var planCards: some View {
        VStack(spacing: 10) {
            planCard(
                titleUCMValue: "年度会员",
                subtitleUCMValue: "一次订阅，全年畅用",
                priceUCMValue: subscriptionUCMValue.ucmDisplayPrice(for: UCMSubscriptionStore.yearUCMProductID),
                badgeUCMValue: "推荐",
                selectedUCMValue: selectedYearUCMValue
            ) {
                selectedYearUCMValue = true
            }
            planCard(
                titleUCMValue: "周度会员",
                subtitleUCMValue: "短期使用更灵活",
                priceUCMValue: subscriptionUCMValue.ucmDisplayPrice(for: UCMSubscriptionStore.weekUCMProductID),
                badgeUCMValue: nil,
                selectedUCMValue: !selectedYearUCMValue
            ) {
                selectedYearUCMValue = false
            }
            Text("价格以 App Store 实际展示为准，自动续订，可随时在系统设置中取消。")
                .font(.system(size: 10))
                .foregroundStyle(UCMTheme.textTertiary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func planCard(
        titleUCMValue: String,
        subtitleUCMValue: String,
        priceUCMValue: String,
        badgeUCMValue: String?,
        selectedUCMValue: Bool,
        actionUCMValue: @escaping () -> Void
    ) -> some View {
        Button(action: actionUCMValue) {
            HStack(spacing: 12) {
                Image(systemName: selectedUCMValue ? "largecircle.fill.circle" : "circle")
                    .foregroundStyle(selectedUCMValue ? UCMTheme.brand : UCMTheme.textTertiary)
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(titleUCMValue)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(UCMTheme.textPrimary)
                        if let badgeUCMValue {
                            Text(badgeUCMValue)
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(UCMTheme.brand)
                                .clipShape(Capsule())
                        }
                    }
                    Text(subtitleUCMValue)
                        .font(.system(size: 11))
                        .foregroundStyle(UCMTheme.textTertiary)
                }
                Spacer()
                Text(priceUCMValue)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(UCMTheme.textPrimary)
            }
            .padding(14)
            .background(UCMTheme.cardBackground)
            .overlay(
                RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous)
                    .stroke(selectedUCMValue ? UCMTheme.brand : Color.clear, lineWidth: 1.5)
            )
            .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var agreement: some View {
        Button {
            agreedUCMValue.toggle()
        } label: {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: agreedUCMValue ? "checkmark.square.fill" : "square")
                    .foregroundStyle(agreedUCMValue ? UCMTheme.brand : UCMTheme.textTertiary)
                Text("我已阅读并同意《自动续订协议》与《隐私政策》，知悉到期自动续订，可随时取消。")
                    .font(.system(size: 11))
                    .foregroundStyle(UCMTheme.textSecondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .buttonStyle(.plain)
    }

    private var actions: some View {
        VStack(spacing: 10) {
            if subscriptionUCMValue.isPremiumUCMValue {
                Button {
                    onCloseUCMValue()
                } label: {
                    Text("完成")
                }
                .buttonStyle(UCMPrimaryButtonStyle())
            } else {
                Button {
                    purchaseUCMValue()
                } label: {
                    Text(subscriptionUCMValue.isLoadingUCMValue ? "处理中…" : "立即订阅")
                }
                .buttonStyle(UCMPrimaryButtonStyle(enabledUCMValue: agreedUCMValue && !subscriptionUCMValue.isLoadingUCMValue))
                .disabled(!agreedUCMValue || subscriptionUCMValue.isLoadingUCMValue)
                if onboardingUCMValue {
                    Button("暂不，继续使用免费版") {
                        onCloseUCMValue()
                    }
                    .font(.system(size: 13))
                    .foregroundStyle(UCMTheme.textSecondary)
                }
            }
            Button {
                Task {
                    await subscriptionUCMValue.ucmRestore()
                    if subscriptionUCMValue.isPremiumUCMValue {
                        noticeUCMValue = "已恢复购买。"
                    } else {
                        noticeUCMValue = subscriptionUCMValue.errorUCMValue ?? "未发现可恢复的购买。"
                    }
                    showsNoticeUCMValue = true
                }
            } label: {
                Text("恢复购买")
                    .font(.system(size: 12))
                    .foregroundStyle(UCMTheme.brand)
            }
            Button {
                onCloseUCMValue()
            } label: {
                Text("关闭")
                    .font(.system(size: 12))
                    .foregroundStyle(UCMTheme.textTertiary)
            }
        }
        .padding(.top, 4)
    }

    private func purchaseUCMValue() {
        guard agreedUCMValue else { return }
        let productUCMValue = selectedYearUCMValue
            ? subscriptionUCMValue.ucmYearProduct
            : subscriptionUCMValue.ucmWeekProduct
        guard let productUCMValue else {
            noticeUCMValue = "订阅商品暂时不可用，请稍后重试。"
            showsNoticeUCMValue = true
            return
        }
        Task {
            await subscriptionUCMValue.ucmPurchase(productUCMValue)
            if subscriptionUCMValue.isPremiumUCMValue {
                noticeUCMValue = "订阅已生效，全部会员权益已解锁。"
                showsNoticeUCMValue = true
            } else if let errorUCMValue = subscriptionUCMValue.errorUCMValue {
                noticeUCMValue = errorUCMValue
                showsNoticeUCMValue = true
            }
        }
    }
}
