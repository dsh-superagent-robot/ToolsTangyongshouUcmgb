// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI
import PhotosUI
import AVFoundation
import Photos
import UserNotifications
import CoreLocation
import CoreBluetooth
import LocalAuthentication
import AppTrackingTransparency
import Intents
import UIKit

private struct UCMPermissionRow: Identifiable {
    let idUCMValue: String
    let titleUCMValue: String
    let detailUCMValue: String
    let iconUCMValue: String
    var statusUCMValue: String

    var id: String { idUCMValue }
}

struct PermissionsUCMScreen: View {
    @State private var rowsUCMValue: [UCMPermissionRow] = []
    @State private var notificationStatusUCMValue = "读取中"

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(titleUCMValue: "权限管理", subtitleUCMValue: "仅展示系统权限状态，不修改授权结果")
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(rowsUCMValue) { rowUCMValue in
                        HStack(spacing: 12) {
                            Image(systemName: rowUCMValue.iconUCMValue)
                                .foregroundStyle(UCMTheme.brand)
                                .frame(width: 26)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(rowUCMValue.titleUCMValue)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(UCMTheme.textPrimary)
                                Text(rowUCMValue.detailUCMValue)
                                    .font(.system(size: 10))
                                    .foregroundStyle(UCMTheme.textTertiary)
                            }
                            Spacer()
                            Text(rowUCMValue.statusUCMValue)
                                .font(.system(size: 11))
                                .foregroundStyle(rowUCMValue.statusUCMValue == "已授权" ? UCMTheme.brand : UCMTheme.textTertiary)
                            Button("去设置") {
                                if let urlUCMValue = URL(string: UIApplication.openSettingsURLString) {
                                    UIApplication.shared.open(urlUCMValue)
                                }
                            }
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(UCMTheme.brand)
                        }
                        .padding(14)
                        .background(UCMTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
                    }
                    Text("相机、相册等权限仅在你主动使用对应功能时申请；拒绝授权不会影响其他本地功能。")
                        .font(.system(size: 11))
                        .foregroundStyle(UCMTheme.textTertiary)
                        .padding(.top, 4)
                }
                .padding(16)
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await refreshUCMValue()
        }
    }

    private func refreshUCMValue() async {
        let notificationSettingsUCMValue = await UNUserNotificationCenter.current().notificationSettings()
        notificationStatusUCMValue = statusTextUCMValue(notificationSettingsUCMValue.authorizationStatus)
        rowsUCMValue = [
            .init(idUCMValue: "camera", titleUCMValue: "相机", detailUCMValue: "扫描文档与拍摄签名", iconUCMValue: "camera", statusUCMValue: cameraStatusUCMValue()),
            .init(idUCMValue: "photos", titleUCMValue: "相册", detailUCMValue: "导入图片与保存扫描件", iconUCMValue: "photo", statusUCMValue: photoStatusUCMValue()),
            .init(idUCMValue: "notice", titleUCMValue: "通知", detailUCMValue: "文档提醒与服务通知", iconUCMValue: "bell", statusUCMValue: notificationStatusUCMValue),
            .init(idUCMValue: "location", titleUCMValue: "位置", detailUCMValue: "拍摄时标记位置（可选）", iconUCMValue: "location", statusUCMValue: locationStatusUCMValue()),
            .init(idUCMValue: "bluetooth", titleUCMValue: "蓝牙", detailUCMValue: "连接附近设备（当前版本未启用）", iconUCMValue: "wave.3.right", statusUCMValue: bluetoothStatusUCMValue()),
            .init(idUCMValue: "faceid", titleUCMValue: "面容 ID", detailUCMValue: "本机文档保护", iconUCMValue: "faceid", statusUCMValue: faceIDStatusUCMValue()),
            .init(idUCMValue: "tracking", titleUCMValue: "追踪授权", detailUCMValue: "本应用不进行广告追踪", iconUCMValue: "hand.raised", statusUCMValue: trackingStatusUCMValue())
        ]
    }

    private func statusTextUCMValue(_ statusUCMValue: UNAuthorizationStatus) -> String {
        switch statusUCMValue {
        case .authorized, .provisional, .ephemeral: "已授权"
        case .denied: "未授权"
        case .notDetermined: "未授权"
        @unknown default: "未授权"
        }
    }

    private func cameraStatusUCMValue() -> String {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: "已授权"
        case .denied, .restricted: "未授权"
        case .notDetermined: "未授权"
        @unknown default: "未授权"
        }
    }

    private func photoStatusUCMValue() -> String {
        switch PHPhotoLibrary.authorizationStatus(for: .readWrite) {
        case .authorized, .limited: "已授权"
        case .denied, .restricted: "未授权"
        case .notDetermined: "未授权"
        @unknown default: "未授权"
        }
    }

    private func locationStatusUCMValue() -> String {
        switch CLLocationManager().authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse: "已授权"
        case .denied, .restricted: "未授权"
        case .notDetermined: "未授权"
        @unknown default: "未授权"
        }
    }

    private func bluetoothStatusUCMValue() -> String {
        switch CBCentralManager.authorization {
        case .allowedAlways: "已授权"
        case .denied, .restricted: "未授权"
        case .notDetermined: "未授权"
        @unknown default: "未授权"
        }
    }

    private func faceIDStatusUCMValue() -> String {
        let contextUCMValue = LAContext()
        var errorUCMValue: NSError?
        return contextUCMValue.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &errorUCMValue) ? "已授权" : "未授权"
    }

    private func trackingStatusUCMValue() -> String {
        switch ATTrackingManager.trackingAuthorizationStatus {
        case .authorized: "已授权"
        case .denied, .restricted: "未授权"
        case .notDetermined: "未授权"
        @unknown default: "未授权"
        }
    }
}

struct PrivacyUCMScreen: View {
    @EnvironmentObject private var settingsUCMValue: UCMSettingsStore
    @State private var showsWithdrawUCMValue = false

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(titleUCMValue: "隐私与用户协议")
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    section(titleUCMValue: "我们收集什么", bodyUCMValue: "文档扫描不要求账号。应用不收集手机号、邮箱或身份证信息。扫描件、图片与 OCR 结果默认保存在本机；只有你主动使用 AI 或在线翻译时，才会发送完成任务所必需的文字或图片内容。")
                    section(titleUCMValue: "权限用途", bodyUCMValue: "相机用于取景与拍摄；相册用于导入与保存图片；通知用于文档提醒；位置与蓝牙仅在你主动开启相关能力时使用。你可以随时在系统设置中关闭权限。")
                    section(titleUCMValue: "第三方服务", bodyUCMValue: "在线翻译与 AI 问答会调用项目配置的第三方服务，仅传输当次请求内容，不建立用户画像，不用于广告。撤回 AI 数据授权后，相关功能将不可用。")
                    section(titleUCMValue: "数据保留与删除", bodyUCMValue: "本地文档由你完全控制，可随时删除。卸载应用会删除应用沙箱内的数据。已发送至第三方服务的请求按对应服务商的保留策略处理。")
                    section(titleUCMValue: "隐私政策外链", bodyUCMValue: "隐私政策、儿童隐私保护指引、数据安全表等外链页面地址由项目方统一配置；当前版本尚未配置外部地址，相关入口暂不可用。")
                    Link(destination: URL(string: "https://jo-fitness.net/wendangsaomiao/privacy.html")!) {
                        HStack {
                            Text("查看网页版隐私政策")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(UCMTheme.brand)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.system(size: 12))
                                .foregroundStyle(UCMTheme.textTertiary)
                        }
                        .padding(14)
                        .background(UCMTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
                    }
                    Button {
                        showsWithdrawUCMValue = true
                    } label: {
                        Text("撤回隐私政策同意")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(UCMTheme.cardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
                    }
                }
                .padding(16)
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .alert("撤回隐私政策同意？", isPresented: $showsWithdrawUCMValue) {
            Button("取消", role: .cancel) {}
            Button("撤回并退出", role: .destructive) {
                settingsUCMValue.hasAcceptedPrivacyUCMValue = false
            }
        } message: {
            Text("撤回后应用将回到隐私同意页，需重新同意才能继续使用。")
        }
    }

    private func section(titleUCMValue: String, bodyUCMValue: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(titleUCMValue)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(UCMTheme.textPrimary)
            Text(bodyUCMValue)
                .font(.system(size: 12))
                .foregroundStyle(UCMTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(UCMTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
    }
}

struct FeedbackUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @State private var textUCMValue = ""
    @State private var selectedPhotosUCMValue: [PhotosPickerItem] = []
    @State private var imageCountUCMValue = 0
    @State private var isSendingUCMValue = false
    @State private var messageUCMValue: String?
    @State private var showsMessageUCMValue = false

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(titleUCMValue: "意见反馈")
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("反馈内容")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(UCMTheme.textPrimary)
                        TextEditor(text: $textUCMValue)
                            .font(.system(size: 14))
                            .frame(minHeight: 160)
                            .scrollContentBackground(.hidden)
                            .padding(8)
                            .background(UCMTheme.cardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: UCMTheme.cornerMedium, style: .continuous))
                            .onChange(of: textUCMValue) { valueUCMValue in
                                if valueUCMValue.count > 2000 {
                                    textUCMValue = String(valueUCMValue.prefix(2000))
                                }
                            }
                        Text("\(textUCMValue.count)/2000")
                            .font(.system(size: 10))
                            .foregroundStyle(UCMTheme.textTertiary)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        PhotosPicker(
                            selection: $selectedPhotosUCMValue,
                            maxSelectionCount: 9,
                            matching: .images
                        ) {
                            Label("添加图片（最多 9 张）", systemImage: "photo.badge.plus")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(UCMTheme.brand)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(UCMTheme.brand.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        if imageCountUCMValue > 0 {
                            Text("已选择 \(imageCountUCMValue) 张图片")
                                .font(.system(size: 11))
                                .foregroundStyle(UCMTheme.textTertiary)
                        }
                        Text("图片上传依赖项目对象存储配置；未配置时图片不会发送，文字反馈仍可正常提交。")
                            .font(.system(size: 10))
                            .foregroundStyle(UCMTheme.textTertiary)
                    }

                    Button {
                        submitUCMValue()
                    } label: {
                        Text(isSendingUCMValue ? "发送中…" : "提交反馈")
                    }
                    .buttonStyle(UCMPrimaryButtonStyle(enabledUCMValue: !textUCMValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isSendingUCMValue))
                    .disabled(textUCMValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSendingUCMValue)

                    Text("我们会在收到反馈后尽快处理。请勿在反馈中填写密码、证件号码等敏感信息。")
                        .font(.system(size: 10))
                        .foregroundStyle(UCMTheme.textTertiary)
                }
                .padding(16)
            }
        }
        .background(UCMTheme.settingsBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onChange(of: selectedPhotosUCMValue) { itemsUCMValue in
            imageCountUCMValue = itemsUCMValue.count
        }
        .alert("提示", isPresented: $showsMessageUCMValue) {
            Button("好", role: .cancel) {}
        } message: {
            Text(messageUCMValue ?? "")
        }
    }

    private func submitUCMValue() {
        let trimmedUCMValue = textUCMValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedUCMValue.isEmpty, !isSendingUCMValue else { return }
        isSendingUCMValue = true
        Task {
            defer { isSendingUCMValue = false }
            do {
                try await contextUCMValue.feedbackUCMValue.ucmSend(contentUCMValue: trimmedUCMValue)
                textUCMValue = ""
                selectedPhotosUCMValue = []
                imageCountUCMValue = 0
                messageUCMValue = "反馈已提交，感谢你的建议。"
            } catch {
                messageUCMValue = (error as? LocalizedError)?.errorDescription ?? "发送失败，请稍后重试"
            }
            showsMessageUCMValue = true
        }
    }
}
