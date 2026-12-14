// Architecture: MicrokernelModules
// Layer: Presentation
import SwiftUI
import UIKit

struct AIChatUCMScreen: View {
    @EnvironmentObject private var contextUCMValue: AppUCMContext
    @EnvironmentObject private var settingsUCMValue: UCMSettingsStore
    @State private var messagesUCMValue: [UCMChatMessage] = []
    @State private var inputUCMValue = ""
    @State private var isStreamingUCMValue = false
    @State private var deepThinkingUCMValue = true
    @State private var streamTaskUCMValue: Task<Void, Never>?
    @State private var messageUCMValue: String?
    @State private var showsMessageUCMValue = false
    @State private var showsConsentUCMValue = false

    var body: some View {
        VStack(spacing: 0) {
            UCMTopBar(
                titleUCMValue: "AI 助手",
                subtitleUCMValue: deepThinkingUCMValue ? "深度思考已开启" : "快速回答",
                trailingUCMValue: AnyView(
                    HStack(spacing: 12) {
                        Button {
                            deepThinkingUCMValue.toggle()
                        } label: {
                            Image(systemName: deepThinkingUCMValue ? "brain.head.profile" : "bolt")
                                .foregroundStyle(deepThinkingUCMValue ? UCMTheme.brand : UCMTheme.textTertiary)
                        }
                        Button {
                            messagesUCMValue = []
                            streamTaskUCMValue?.cancel()
                            isStreamingUCMValue = false
                        } label: {
                            Image(systemName: "square.and.pencil")
                                .foregroundStyle(UCMTheme.textPrimary)
                        }
                        .accessibilityLabel("新对话")
                    }
                )
            )
            if !settingsUCMValue.aiConsentUCMValue {
                consentCard
            } else if messagesUCMValue.isEmpty {
                emptyState
            } else {
                ScrollViewReader { proxyUCMValue in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(messagesUCMValue) { messageUCMValue in
                                messageBubble(messageUCMValue)
                                    .id(messageUCMValue.id)
                            }
                        }
                        .padding(16)
                    }
                    .onChange(of: messagesUCMValue.count) { _ in
                        if let lastUCMValue = messagesUCMValue.last {
                            withAnimation { proxyUCMValue.scrollTo(lastUCMValue.id, anchor: .bottom) }
                        }
                    }
                }
            }
            inputBar
        }
        .background(UCMTheme.pageBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onDisappear { streamTaskUCMValue?.cancel() }
        .alert("提示", isPresented: $showsMessageUCMValue) {
            Button("好", role: .cancel) {}
        } message: {
            Text(messageUCMValue ?? "")
        }
    }

    private var consentCard: some View {
        VStack(spacing: 14) {
            Image(systemName: "sparkles")
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(UCMTheme.brand)
            Text("AI 服务数据授权")
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(UCMTheme.textPrimary)
            Text("使用 AI 助手前，需要将你的问题发送至项目配置的第三方 AI 服务。仅发送当次对话内容，不用于广告或用户画像。你可以随时在设置中撤回授权。")
                .font(.system(size: 12))
                .foregroundStyle(UCMTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
            Button {
                settingsUCMValue.aiConsentUCMValue = true
                settingsUCMValue.hasSeenAIConsentUCMValue = true
            } label: {
                Text("同意并继续")
            }
            .buttonStyle(UCMPrimaryButtonStyle())
            .padding(.horizontal, 32)
            Button("暂不同意") {
                showsConsentUCMValue = true
            }
            .font(.system(size: 12))
            .foregroundStyle(UCMTheme.textTertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(20)
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "sparkles")
                .font(.system(size: 42, weight: .light))
                .foregroundStyle(UCMTheme.brand)
            Text("你好！可以问我关于文档处理的问题")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(UCMTheme.textPrimary)
            VStack(alignment: .leading, spacing: 8) {
                ForEach(["帮我总结这份文档的要点", "如何把扫描件转成可编辑文字？", "PDF 太大，怎么压缩？"], id: \.self) { suggestionUCMValue in
                    Button {
                        inputUCMValue = suggestionUCMValue
                        sendUCMValue()
                    } label: {
                        HStack {
                            Text(suggestionUCMValue)
                                .font(.system(size: 12))
                                .foregroundStyle(UCMTheme.textSecondary)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.system(size: 10))
                                .foregroundStyle(UCMTheme.textTertiary)
                        }
                        .padding(12)
                        .background(UCMTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            Text("当前版本支持文字问答，图片附件需要对象存储配置后启用。")
                .font(.system(size: 10))
                .foregroundStyle(UCMTheme.textTertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(16)
    }

    private func messageBubble(_ messageUCMValue: UCMChatMessage) -> some View {
        VStack(alignment: messageUCMValue.roleUCMValue == .user ? .trailing : .leading, spacing: 6) {
            if messageUCMValue.roleUCMValue == .assistant, !messageUCMValue.reasoningUCMValue.isEmpty, deepThinkingUCMValue {
                DisclosureGroup {
                    Text(messageUCMValue.reasoningUCMValue)
                        .font(.system(size: 11))
                        .foregroundStyle(UCMTheme.textTertiary)
                        .padding(.top, 4)
                } label: {
                    Text("思考过程")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(UCMTheme.textTertiary)
                }
                .padding(10)
                .background(UCMTheme.cardBackground.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            HStack(alignment: .bottom, spacing: 6) {
                if messageUCMValue.roleUCMValue == .user { Spacer(minLength: 40) }
                Text(messageUCMValue.textUCMValue.isEmpty ? (messageUCMValue.isFailedUCMValue ? "回答失败" : "正在思考…") : messageUCMValue.textUCMValue)
                    .font(.system(size: 14))
                    .foregroundStyle(messageUCMValue.roleUCMValue == .user ? .white : UCMTheme.textPrimary)
                    .padding(12)
                    .background(messageUCMValue.roleUCMValue == .user ? UCMTheme.brand : UCMTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .fixedSize(horizontal: false, vertical: true)
                if messageUCMValue.roleUCMValue == .assistant { Spacer(minLength: 40) }
            }
            if messageUCMValue.roleUCMValue == .assistant && !messageUCMValue.textUCMValue.isEmpty {
                HStack(spacing: 12) {
                    Button {
                        UIPasteboard.general.string = messageUCMValue.textUCMValue
                        UCMToastCenter.shared.showUCMToast("已复制")
                    } label: {
                        Image(systemName: "doc.on.doc")
                    }
                    Button {
                        retryUCMValue(messageUCMValue)
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    Button {
                        contextUCMValue.ucmShare([messageUCMValue.textUCMValue])
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
                .font(.system(size: 12))
                .foregroundStyle(UCMTheme.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: messageUCMValue.roleUCMValue == .user ? .trailing : .leading)
    }

    private var inputBar: some View {
        VStack(spacing: 6) {
            HStack(spacing: 10) {
                TextField("描述任务或提出问题", text: $inputUCMValue, axis: .vertical)
                    .font(.system(size: 14))
                    .lineLimit(1...4)
                    .padding(10)
                    .background(UCMTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                if isStreamingUCMValue {
                    Button {
                        streamTaskUCMValue?.cancel()
                        isStreamingUCMValue = false
                        if let lastUCMValue = messagesUCMValue.last, lastUCMValue.roleUCMValue == .assistant {
                            messagesUCMValue[messagesUCMValue.count - 1].textUCMValue += "\n\n（已停止生成）"
                        }
                    } label: {
                        Image(systemName: "stop.circle.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(UCMTheme.textSecondary)
                    }
                    .accessibilityLabel("停止生成")
                } else {
                    Button {
                        sendUCMValue()
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(inputUCMValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? UCMTheme.textTertiary : UCMTheme.brand)
                    }
                    .disabled(inputUCMValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !settingsUCMValue.aiConsentUCMValue)
                    .accessibilityLabel("发送")
                }
            }
            Text("内容由 AI 生成，仅供参考。请勿输入密码、证件号等敏感信息。")
                .font(.system(size: 9))
                .foregroundStyle(UCMTheme.textTertiary)
        }
        .padding(12)
        .background(UCMTheme.barBackground)
    }

    private func sendUCMValue() {
        let trimmedUCMValue = inputUCMValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedUCMValue.isEmpty, !isStreamingUCMValue, settingsUCMValue.aiConsentUCMValue else { return }
        inputUCMValue = ""
        messagesUCMValue.append(UCMChatMessage(roleUCMValue: .user, textUCMValue: trimmedUCMValue))
        messagesUCMValue.append(UCMChatMessage(roleUCMValue: .assistant, textUCMValue: ""))
        let assistantIndexUCMValue = messagesUCMValue.count - 1
        let historyUCMValue = messagesUCMValue.dropLast().map { $0 }
        isStreamingUCMValue = true
        streamTaskUCMValue = Task {
            do {
                for try await eventUCMValue in contextUCMValue.chatUCMValue.ucmStream(messagesUCMValue: historyUCMValue) {
                    guard !Task.isCancelled else { break }
                    switch eventUCMValue {
                    case .reasoningUCM(let chunkUCMValue):
                        messagesUCMValue[assistantIndexUCMValue].reasoningUCMValue += chunkUCMValue
                    case .contentUCM(let chunkUCMValue):
                        messagesUCMValue[assistantIndexUCMValue].textUCMValue += chunkUCMValue
                    case .finishedUCM:
                        break
                    }
                }
                if messagesUCMValue[assistantIndexUCMValue].textUCMValue.isEmpty {
                    messagesUCMValue[assistantIndexUCMValue].textUCMValue = "本次没有收到有效回答，请重试。"
                    messagesUCMValue[assistantIndexUCMValue].isFailedUCMValue = true
                }
            } catch {
                if !Task.isCancelled {
                    messagesUCMValue[assistantIndexUCMValue].textUCMValue = "回答失败：\((error as? LocalizedError)?.errorDescription ?? "网络异常")"
                    messagesUCMValue[assistantIndexUCMValue].isFailedUCMValue = true
                }
            }
            isStreamingUCMValue = false
        }
    }

    private func retryUCMValue(_ messageUCMValue: UCMChatMessage) {
        guard !isStreamingUCMValue else { return }
        guard let assistantIndexUCMValue = messagesUCMValue.firstIndex(where: { $0.id == messageUCMValue.id }),
              assistantIndexUCMValue > 0 else { return }
        messagesUCMValue.removeSubrange(assistantIndexUCMValue..<messagesUCMValue.count)
        messagesUCMValue.append(UCMChatMessage(roleUCMValue: .assistant, textUCMValue: ""))
        let newAssistantIndexUCMValue = messagesUCMValue.count - 1
        let historyUCMValue = messagesUCMValue.dropLast().map { $0 }
        isStreamingUCMValue = true
        streamTaskUCMValue = Task {
            do {
                for try await eventUCMValue in contextUCMValue.chatUCMValue.ucmStream(messagesUCMValue: historyUCMValue) {
                    guard !Task.isCancelled else { break }
                    switch eventUCMValue {
                    case .reasoningUCM(let chunkUCMValue):
                        messagesUCMValue[newAssistantIndexUCMValue].reasoningUCMValue += chunkUCMValue
                    case .contentUCM(let chunkUCMValue):
                        messagesUCMValue[newAssistantIndexUCMValue].textUCMValue += chunkUCMValue
                    case .finishedUCM:
                        break
                    }
                }
                if messagesUCMValue[newAssistantIndexUCMValue].textUCMValue.isEmpty {
                    messagesUCMValue[newAssistantIndexUCMValue].textUCMValue = "本次没有收到有效回答，请重试。"
                    messagesUCMValue[newAssistantIndexUCMValue].isFailedUCMValue = true
                }
            } catch {
                messagesUCMValue[newAssistantIndexUCMValue].textUCMValue = "回答失败：\((error as? LocalizedError)?.errorDescription ?? "网络异常")"
                messagesUCMValue[newAssistantIndexUCMValue].isFailedUCMValue = true
            }
            isStreamingUCMValue = false
        }
    }
}
