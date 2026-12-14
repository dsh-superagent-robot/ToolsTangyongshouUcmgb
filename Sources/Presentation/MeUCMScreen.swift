// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI

struct MeUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @EnvironmentObject private var subscriptionUCMValue: UCMSubscriptionStore
    @EnvironmentObject private var pointsUCMValue: UCMPointsStore
    @EnvironmentObject private var settingsUCMValue: UCMSettingsStore
    @State private var restoreMessageUCMValue: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                membershipCard
                pointsCard
                settingsList
                footer
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 90)
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .alert("恢复购买", isPresented: Binding(
            get: { restoreMessageUCMValue != nil },
            set: { if !$0 { restoreMessageUCMValue = nil } }
        )) {
            Button("好", role: .cancel) {}
        } message: {
            Text(restoreMessageUCMValue ?? "")
        }
    }

    private var header: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(UCMTheme.brand.opacity(0.12))
                    .frame(width: 58, height: 58)
                Image(systemName: "person.crop.circle")
                    .font(.system(size: 30, weight: .light))
                    .foregroundStyle(UCMTheme.brand)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("本机用户")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(UCMTheme.textPrimary)
                Text("文档只保存在本机，无需登录")
                    .font(.system(size: 12))
                    .foregroundStyle(UCMTheme.textTertiary)
            }
            Spacer()
        }
        .padding(.top, 8)
    }

    private var membershipCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "crown.fill")
                    .foregroundStyle(UCMTheme.brand)
                Text(subscriptionUCMValue.isPremiumUCMValue ? "高级会员" : "免费版")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(UCMTheme.textPrimary)
                Spacer()
                Text(subscriptionUCMValue.isPremiumUCMValue ? "已开通" : "未开通")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(subscriptionUCMValue.isPremiumUCMValue ? UCMTheme.brand : UCMTheme.textTertiary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(UCMTheme.brand.opacity(0.1))
                    .clipShape(Capsule())
            }
            Text(subscriptionUCMValue.isPremiumUCMValue
                 ? "已解锁全部 22 项会员权益，导出无水印。"
                 : "升级后解锁无水印导出、批量 OCR、全部 PDF 工具与证件照导出。")
                .font(.system(size: 12))
                .foregroundStyle(UCMTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 10) {
                Button {
                    contextUCMValue.ucmPresentPaywall()
                } label: {
                    Text(subscriptionUCMValue.isPremiumUCMValue ? "管理订阅" : "升级会员")
                }
                .buttonStyle(UCMPrimaryButtonStyle())
                NavigationLink(value: UCMRoute.benefits) {
                    Text("全部权益")
                }
                .buttonStyle(UCMSecondaryButtonStyle())
            }
        }
        .padding(16)
        .background(UCMTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
    }

    private var pointsCard: some View {
        NavigationLink(value: UCMRoute.points) {
            HStack(spacing: 12) {
                Image(systemName: "circle.hexagongrid")
                    .font(.system(size: 20, weight: .light))
                    .foregroundStyle(UCMTheme.brand)
                    .frame(width: 40, height: 40)
                    .background(UCMTheme.brand.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text("我的积分")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(UCMTheme.textPrimary)
                    Text(pointsUCMValue.balanceUCMValue.map { "可用 \($0) 积分" } ?? "点击刷新积分余额")
                        .font(.system(size: 11))
                        .foregroundStyle(UCMTheme.textTertiary)
                }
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

    private var settingsList: some View {
        VStack(spacing: 0) {
            NavigationLink(value: UCMRoute.membership) {
                settingsRow(titleUCMValue: "会员中心", iconUCMValue: "crown")
            }
            Divider().padding(.leading, 48)
            NavigationLink(value: UCMRoute.scanSettings) {
                settingsRow(titleUCMValue: "扫描设置", iconUCMValue: "camera.viewfinder")
            }
            Divider().padding(.leading, 48)
            NavigationLink(value: UCMRoute.theme) {
                settingsRow(titleUCMValue: "深色模式", iconUCMValue: "moon")
            }
            Divider().padding(.leading, 48)
            NavigationLink(value: UCMRoute.offlineLanguages) {
                settingsRow(titleUCMValue: "离线翻译语言包", iconUCMValue: "arrow.down.circle")
            }
            Divider().padding(.leading, 48)
            NavigationLink(value: UCMRoute.permissions) {
                settingsRow(titleUCMValue: "权限管理", iconUCMValue: "hand.raised")
            }
            Divider().padding(.leading, 48)
            NavigationLink(value: UCMRoute.settings) {
                settingsRow(titleUCMValue: "更多设置", iconUCMValue: "gearshape")
            }
            Divider().padding(.leading, 48)
            Button {
                Task {
                    await subscriptionUCMValue.ucmRestore()
                    restoreMessageUCMValue = subscriptionUCMValue.errorUCMValue
                        ?? subscriptionUCMValue.noticeUCMValue
                        ?? "恢复流程已完成"
                }
            } label: {
                settingsRow(titleUCMValue: "恢复已购项目", iconUCMValue: "arrow.clockwise")
            }
            .buttonStyle(.plain)
            Divider().padding(.leading, 48)
            NavigationLink(value: UCMRoute.feedback) {
                settingsRow(titleUCMValue: "意见反馈", iconUCMValue: "bubble.left.and.bubble.right")
            }
            Divider().padding(.leading, 48)
            NavigationLink(value: UCMRoute.privacy) {
                settingsRow(titleUCMValue: "隐私与用户协议", iconUCMValue: "lock.shield")
            }
            Divider().padding(.leading, 48)
            NavigationLink(value: UCMRoute.about) {
                settingsRow(titleUCMValue: "关于", iconUCMValue: "info.circle")
            }
        }
        .background(UCMTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))
    }

    private func settingsRow(titleUCMValue: String, iconUCMValue: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: iconUCMValue)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(UCMTheme.brand)
                .frame(width: 24)
            Text(titleUCMValue)
                .font(.system(size: 14))
                .foregroundStyle(UCMTheme.textPrimary)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundStyle(UCMTheme.textTertiary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .contentShape(Rectangle())
    }

    private var footer: some View {
        VStack(spacing: 4) {
            Text("文档扫描 1.0.0")
                .font(.system(size: 11))
                .foregroundStyle(UCMTheme.textTertiary)
            Text("本地优先 · 无账号 · 无广告")
                .font(.system(size: 10))
                .foregroundStyle(UCMTheme.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 6)
    }
}

struct MembershipCenterUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @EnvironmentObject private var subscriptionUCMValue: UCMSubscriptionStore

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(titleUCMValue: "会员中心")
            ScrollView {
                VStack(spacing: 16) {
                    VStack(spacing: 10) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 34, weight: .light))
                            .foregroundStyle(UCMTheme.brand)
                        Text(subscriptionUCMValue.isPremiumUCMValue ? "你已是 高级会员" : "升级高级会员")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(UCMTheme.textPrimary)
                        Text(subscriptionUCMValue.isPremiumUCMValue
                             ? "全部 22 项权益已解锁，感谢你的支持。"
                             : "解锁无水印导出、批量 OCR、全部 PDF 工具与证件照导出。")
                            .font(.system(size: 12))
                            .foregroundStyle(UCMTheme.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.vertical, 24)
                    .frame(maxWidth: .infinity)
                    .background(UCMTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))

                    VStack(alignment: .leading, spacing: 10) {
                        Text("会员权益")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(UCMTheme.textPrimary)
                        ForEach(UCMPrivilegesUCMValue.all.prefix(6)) { privilegeUCMValue in
                            HStack(spacing: 10) {
                                Image(systemName: privilegeUCMValue.iconUCMValue)
                                    .font(.system(size: 15))
                                    .foregroundStyle(UCMTheme.brand)
                                    .frame(width: 26)
                                Text(privilegeUCMValue.titleUCMValue)
                                    .font(.system(size: 13))
                                    .foregroundStyle(UCMTheme.textPrimary)
                                Spacer()
                            }
                        }
                        NavigationLink(value: UCMRoute.benefits) {
                            Text("查看全部 22 项权益")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(UCMTheme.brand)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(UCMTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))

                    Button {
                        contextUCMValue.ucmPresentPaywall()
                    } label: {
                        Text(subscriptionUCMValue.isPremiumUCMValue ? "管理订阅" : "查看订阅方案")
                    }
                    .buttonStyle(UCMPrimaryButtonStyle())

                    Button {
                        Task { await subscriptionUCMValue.ucmRestore() }
                    } label: {
                        Text("恢复购买")
                    }
                    .buttonStyle(UCMSecondaryButtonStyle())
                }
                .padding(16)
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct UCMPrivilege: Identifiable {
    let idUCMValue: String
    let titleUCMValue: String
    let detailUCMValue: String
    let iconUCMValue: String

    var id: String { idUCMValue }
}

enum UCMPrivilegesUCMValue {
    static let all: [UCMPrivilege] = [
        .init(idUCMValue: "hd", titleUCMValue: "高清分辨率", detailUCMValue: "导出更高像素的扫描件与 PDF。", iconUCMValue: "rectangle.expand.vertical"),
        .init(idUCMValue: "cloud", titleUCMValue: "云空间", detailUCMValue: "会员专属云空间额度。", iconUCMValue: "icloud"),
        .init(idUCMValue: "folders", titleUCMValue: "创建文件夹", detailUCMValue: "使用多级文件夹整理论文。", iconUCMValue: "folder"),
        .init(idUCMValue: "credits", titleUCMValue: "积分", detailUCMValue: "每月获得云端能力积分。", iconUCMValue: "circle.hexagongrid"),
        .init(idUCMValue: "nowatermark", titleUCMValue: "无水印分享 PDF", detailUCMValue: "分享与导出的 PDF 不带品牌水印。", iconUCMValue: "drop.triangle"),
        .init(idUCMValue: "pdftools", titleUCMValue: "9+ 专属 PDF 工具", detailUCMValue: "合并、拆分、压缩、加密等全部工具。", iconUCMValue: "doc.richtext"),
        .init(idUCMValue: "sign", titleUCMValue: "电子签名", detailUCMValue: "在文档中添加手写签名与印章。", iconUCMValue: "signature"),
        .init(idUCMValue: "excel", titleUCMValue: "图片转 Excel", detailUCMValue: "把表格图片导出为 Excel 文件。", iconUCMValue: "tablecells"),
        .init(idUCMValue: "idphoto", titleUCMValue: "证件照制作", detailUCMValue: "每月导出无水印证件照。", iconUCMValue: "person.crop.rectangle"),
        .init(idUCMValue: "question", titleUCMValue: "题目集", detailUCMValue: "整理试卷与题目集。", iconUCMValue: "list.bullet.rectangle"),
        .init(idUCMValue: "noads", titleUCMValue: "无广告无水印", detailUCMValue: "全程无广告，导出无品牌水印。", iconUCMValue: "sparkles"),
        .init(idUCMValue: "cloudocr", titleUCMValue: "云端 OCR 额度", detailUCMValue: "每月 1000 次高精度识别额度。", iconUCMValue: "text.viewfinder"),
        .init(idUCMValue: "translate", titleUCMValue: "文档翻译额度", detailUCMValue: "每月翻译额度，逐页保留版式。", iconUCMValue: "character.bubble"),
        .init(idUCMValue: "convert", titleUCMValue: "PDF 转换", detailUCMValue: "PDF 与图片互转、长图导出。", iconUCMValue: "arrow.left.arrow.right"),
        .init(idUCMValue: "removewatermark", titleUCMValue: "移除水印", detailUCMValue: "批量移除文档中的水印。", iconUCMValue: "eraser"),
        .init(idUCMValue: "reorder", titleUCMValue: "页面重排", detailUCMValue: "拖拽排序、旋转与删除页面。", iconUCMValue: "rectangle.3.group"),
        .init(idUCMValue: "compress", titleUCMValue: "强力压缩", detailUCMValue: "把 PDF 压缩至更小体积。", iconUCMValue: "arrow.down.right.and.arrow.up.left"),
        .init(idUCMValue: "forms", titleUCMValue: "PDF 表单填写", detailUCMValue: "查看并填写 PDF 表单字段。", iconUCMValue: "list.bullet.rectangle.portrait"),
        .init(idUCMValue: "quality", titleUCMValue: "扫描画质", detailUCMValue: "解锁高清与超高清扫描档位。", iconUCMValue: "camera.aperture"),
        .init(idUCMValue: "batch", titleUCMValue: "批量扫描", detailUCMValue: "单次连拍更多页面。", iconUCMValue: "square.stack.3d.up"),
        .init(idUCMValue: "support", titleUCMValue: "优先客服", detailUCMValue: "问题反馈优先处理。", iconUCMValue: "headphones"),
        .init(idUCMValue: "sync", titleUCMValue: "多设备同步", detailUCMValue: "跨设备同步文档（需服务端支持）。", iconUCMValue: "arrow.triangle.2.circlepath")
    ]
}

struct BenefitsUCMScreen: View {
    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(titleUCMValue: "会员权益", subtitleUCMValue: "共 22 项")
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(UCMPrivilegesUCMValue.all) { privilegeUCMValue in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: privilegeUCMValue.iconUCMValue)
                                .font(.system(size: 17, weight: .light))
                                .foregroundStyle(UCMTheme.brand)
                                .frame(width: 36, height: 36)
                                .background(UCMTheme.brand.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(privilegeUCMValue.titleUCMValue)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(UCMTheme.textPrimary)
                                Text(privilegeUCMValue.detailUCMValue)
                                    .font(.system(size: 11))
                                    .foregroundStyle(UCMTheme.textSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer()
                        }
                        .padding(12)
                        .background(UCMTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
                    }
                }
                .padding(16)
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct PointsUCMScreen: View {
    @EnvironmentObject private var pointsUCMValue: UCMPointsStore

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(titleUCMValue: "我的积分")
            ScrollView {
                VStack(spacing: 16) {
                    VStack(spacing: 8) {
                        Text(pointsUCMValue.balanceUCMValue.map { "\($0)" } ?? "—")
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundStyle(UCMTheme.brand)
                        Text("可用积分")
                            .font(.system(size: 12))
                            .foregroundStyle(UCMTheme.textTertiary)
                        Button {
                            Task { await pointsUCMValue.ucmRefresh() }
                        } label: {
                            Text(pointsUCMValue.isLoadingUCMValue ? "刷新中…" : "刷新余额")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(UCMTheme.brand)
                        }
                        .disabled(pointsUCMValue.isLoadingUCMValue)
                    }
                    .padding(.vertical, 28)
                    .frame(maxWidth: .infinity)
                    .background(UCMTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))

                    VStack(alignment: .leading, spacing: 10) {
                        Text("积分说明")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(UCMTheme.textPrimary)
                        Text("积分用于云端 OCR、翻译、文档转换等按次能力，由服务端统一记账。当前版本的核心能力均可在本地完成，不消耗积分。")
                            .font(.system(size: 12))
                            .foregroundStyle(UCMTheme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("积分余额与消耗以下发值为准，客户端不本地推算。")
                            .font(.system(size: 11))
                            .foregroundStyle(UCMTheme.textTertiary)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(UCMTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerLarge, style: .continuous))

                    if let errorUCMValue = pointsUCMValue.errorUCMValue {
                        Text(errorUCMValue)
                            .font(.system(size: 12))
                            .foregroundStyle(.red)
                    }
                }
                .padding(16)
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
}
