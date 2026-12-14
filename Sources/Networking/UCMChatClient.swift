// Architecture: MicrokernelModules
// Layer: Data / Networking
import Foundation

struct UCMChatConfiguration: Sendable {
    let providerUCMValue: String
    let apiKeyUCMValue: String
    let modelUCMValue: String
}

struct UCMChatMessage: Identifiable, Sendable {
    enum RoleUCMValue: String, Sendable {
        case user
        case assistant
    }

    let id: UUID
    var roleUCMValue: RoleUCMValue
    var textUCMValue: String
    var imageURLsUCMValue: [String]
    var reasoningUCMValue: String
    var isFailedUCMValue: Bool

    init(
        id: UUID = UUID(),
        roleUCMValue: RoleUCMValue,
        textUCMValue: String,
        imageURLsUCMValue: [String] = [],
        reasoningUCMValue: String = "",
        isFailedUCMValue: Bool = false
    ) {
        self.id = id
        self.roleUCMValue = roleUCMValue
        self.textUCMValue = textUCMValue
        self.imageURLsUCMValue = imageURLsUCMValue
        self.reasoningUCMValue = reasoningUCMValue
        self.isFailedUCMValue = isFailedUCMValue
    }
}

enum UCMChatEvent: Sendable {
    case reasoningUCM(String)
    case contentUCM(String)
    case finishedUCM(finishReasonUCMValue: String)
}

actor UCMChatConfigurationCache {
    var valueUCMValue: UCMChatConfiguration?

    func updateUCMValue(_ configurationUCMValue: UCMChatConfiguration) {
        valueUCMValue = configurationUCMValue
    }
}

final class UCMChatClient: @unchecked Sendable {
    private let networkUCMValue = UCMNetworkClient()
    private let cacheUCMValue = UCMChatConfigurationCache()

    func ucmConfiguration() async throws -> UCMChatConfiguration {
        if let cachedConfigurationUCMValue = await cacheUCMValue.valueUCMValue {
            return cachedConfigurationUCMValue
        }
        guard let urlUCMValue = UCMServiceConfiguration.urlUCMValue(
            portUCMValue: 8089,
            pathUCMValue: "/common/security/third-party/config/deepseek"
        ) else { throw AppUCMError.invalidUCMRequest }
        let guidUCMValue = UCMServiceConfiguration.deviceGUIDUCMValue
        let tsUCMValue = "\(Int(Date().timeIntervalSince1970))"
        let signUCMValue = UCMServiceConfiguration.md5UCMValue(guidUCMValue + tsUCMValue)
        let (dataUCMValue, httpUCMValue) = try await networkUCMValue.ucmPostJSON(
            urlUCMValue,
            bodyUCMValue: ["guid": guidUCMValue, "ts": tsUCMValue, "sign": signUCMValue]
        )
        guard (200..<300).contains(httpUCMValue.statusCode) else {
            throw AppUCMError.serverUCMFailure("AI 服务配置获取失败（\(httpUCMValue.statusCode)）")
        }
        let rawUCMValue = String(decoding: dataUCMValue, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
        let jsonTextUCMValue: String
        if rawUCMValue.hasPrefix("{\"code\"") || rawUCMValue.hasPrefix("{\"msg\"") {
            jsonTextUCMValue = rawUCMValue
        } else if let decryptedUCMValue = UCMAESDecryptor.decryptUCMValue(rawUCMValue) {
            jsonTextUCMValue = decryptedUCMValue
        } else if rawUCMValue.hasPrefix("\""),
                  let decodedStringUCMValue = try? JSONDecoder().decode(String.self, from: Data(rawUCMValue.utf8)),
                  let decryptedUCMValue = UCMAESDecryptor.decryptUCMValue(decodedStringUCMValue) {
            jsonTextUCMValue = decryptedUCMValue
        } else {
            throw AppUCMError.serverUCMFailure("AI 服务配置解密失败")
        }
        struct ResponseUCMValue: Decodable {
            struct PayloadUCMValue: Decodable {
                let thirty_party_provider: String
                let thirty_party_api_key: String
                let thirty_party_default_model: String
            }
            let code: Int
            let msg: String?
            let data: PayloadUCMValue?
        }
        guard let responseUCMValue = try? JSONDecoder().decode(ResponseUCMValue.self, from: Data(jsonTextUCMValue.utf8)),
              responseUCMValue.code == 0,
              let payloadUCMValue = responseUCMValue.data,
              !payloadUCMValue.thirty_party_provider.isEmpty,
              !payloadUCMValue.thirty_party_api_key.isEmpty else {
            throw AppUCMError.serverUCMFailure("AI 服务配置不可用，请稍后重试")
        }
        let configurationUCMValue = UCMChatConfiguration(
            providerUCMValue: payloadUCMValue.thirty_party_provider,
            apiKeyUCMValue: payloadUCMValue.thirty_party_api_key,
            modelUCMValue: payloadUCMValue.thirty_party_default_model
        )
        await cacheUCMValue.updateUCMValue(configurationUCMValue)
        return configurationUCMValue
    }

    func ucmStream(messagesUCMValue: [UCMChatMessage]) -> AsyncThrowingStream<UCMChatEvent, Error> {
        AsyncThrowingStream { continuationUCMValue in
            let taskUCMValue = Task {
                do {
                    let configurationUCMValue = try await ucmConfiguration()
                    guard let urlUCMValue = URL(string: configurationUCMValue.providerUCMValue) else {
                        throw AppUCMError.invalidUCMRequest
                    }
                    var requestUCMValue = URLRequest(url: urlUCMValue)
                    requestUCMValue.httpMethod = "POST"
                    requestUCMValue.timeoutInterval = 120
                    requestUCMValue.setValue("application/json", forHTTPHeaderField: "Content-Type")
                    requestUCMValue.setValue("Bearer \(configurationUCMValue.apiKeyUCMValue)", forHTTPHeaderField: "Authorization")
                    let payloadUCMValue: [String: Any] = [
                        "model": configurationUCMValue.modelUCMValue,
                        "stream": true,
                        "messages": messagesUCMValue.map { messageUCMValue -> [String: Any] in
                            if messageUCMValue.imageURLsUCMValue.isEmpty {
                                return ["role": messageUCMValue.roleUCMValue.rawValue, "content": messageUCMValue.textUCMValue]
                            }
                            var contentUCMValue: [[String: Any]] = messageUCMValue.imageURLsUCMValue.map { urlUCMValue in
                                ["type": "image_url", "image_url": ["url": urlUCMValue]]
                            }
                            contentUCMValue.append(["type": "text", "text": messageUCMValue.textUCMValue])
                            return ["role": messageUCMValue.roleUCMValue.rawValue, "content": contentUCMValue]
                        }
                    ]
                    requestUCMValue.httpBody = try JSONSerialization.data(withJSONObject: payloadUCMValue)
                    let (bytesUCMValue, responseUCMValue) = try await URLSession.shared.bytes(for: requestUCMValue)
                    guard let httpUCMValue = responseUCMValue as? HTTPURLResponse,
                          (200..<300).contains(httpUCMValue.statusCode) else {
                        throw AppUCMError.serverUCMFailure("AI 服务返回异常")
                    }
                    var sawDoneUCMValue = false
                    var finishReasonUCMValue = ""
                    for try await lineUCMValue in bytesUCMValue.lines {
                        if Task.isCancelled { break }
                        guard lineUCMValue.hasPrefix("data:") else { continue }
                        let payloadTextUCMValue = lineUCMValue.dropFirst(5).trimmingCharacters(in: .whitespaces)
                        if payloadTextUCMValue == "[DONE]" {
                            sawDoneUCMValue = true
                            break
                        }
                        guard let dataUCMValue = payloadTextUCMValue.data(using: .utf8),
                              let jsonUCMValue = try? JSONSerialization.jsonObject(with: dataUCMValue) as? [String: Any],
                              let choicesUCMValue = jsonUCMValue["choices"] as? [[String: Any]],
                              let choiceUCMValue = choicesUCMValue.first else { continue }
                        if let finishUCMValue = choiceUCMValue["finish_reason"] as? String {
                            finishReasonUCMValue = finishUCMValue
                        }
                        if let deltaUCMValue = choiceUCMValue["delta"] as? [String: Any] {
                            if let reasoningUCMValue = deltaUCMValue["reasoning_content"] as? String, !reasoningUCMValue.isEmpty {
                                continuationUCMValue.yield(.reasoningUCM(reasoningUCMValue))
                            }
                            if let contentUCMValue = deltaUCMValue["content"] as? String, !contentUCMValue.isEmpty {
                                continuationUCMValue.yield(.contentUCM(contentUCMValue))
                            }
                        }
                    }
                    if !sawDoneUCMValue {
                        continuationUCMValue.yield(.finishedUCM(finishReasonUCMValue: finishReasonUCMValue.isEmpty ? "incomplete" : finishReasonUCMValue))
                    } else {
                        continuationUCMValue.yield(.finishedUCM(finishReasonUCMValue: finishReasonUCMValue))
                    }
                    continuationUCMValue.finish()
                } catch {
                    continuationUCMValue.finish(throwing: error)
                }
            }
            continuationUCMValue.onTermination = { _ in
                taskUCMValue.cancel()
            }
        }
    }
}
