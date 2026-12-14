// Architecture: MicrokernelModules
// Layer: Data / Networking
import Foundation

struct UCMTranslationClient: Sendable {
    let networkUCMValue: UCMNetworkClient

    init(networkUCMValue: UCMNetworkClient = UCMNetworkClient()) {
        self.networkUCMValue = networkUCMValue
    }

    /// POST /ai/trans，签名 MD5(guid + ts + 编码后的 to + 去换行 word + 固定密钥)。
    func ucmTranslate(
        textUCMValue: String,
        fromUCMValue: String,
        toUCMValue: String,
        modelUCMValue: String = "gpt4omini"
    ) async throws -> String {
        let trimmedUCMValue = textUCMValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedUCMValue.isEmpty else { throw AppUCMError.invalidUCMRequest }
        let guidUCMValue = UCMServiceConfiguration.deviceGUIDUCMValue
        let tsUCMValue = Int(Date().timeIntervalSince1970)
        let processedUCMValue = trimmedUCMValue
            .replacingOccurrences(of: "\r", with: " ")
            .replacingOccurrences(of: "\n", with: " ")
        let toEncodedUCMValue = toUCMValue.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? toUCMValue
        let signUCMValue = UCMServiceConfiguration.md5UCMValue(
            "\(guidUCMValue)\(tsUCMValue)\(toEncodedUCMValue)\(processedUCMValue)O6CaXkLB"
        )
        guard let baseURLUCMValue = UCMServiceConfiguration.urlUCMValue(portUCMValue: 8089, pathUCMValue: "/ai/trans"),
              var componentsUCMValue = URLComponents(url: baseURLUCMValue, resolvingAgainstBaseURL: false) else {
            throw AppUCMError.invalidUCMRequest
        }
        componentsUCMValue.queryItems = [
            URLQueryItem(name: "guid", value: guidUCMValue),
            URLQueryItem(name: "ts", value: "\(tsUCMValue)"),
            URLQueryItem(name: "bid", value: UCMServiceConfiguration.bundleIdentifierUCMValue),
            URLQueryItem(name: "version", value: UCMServiceConfiguration.versionUCMValue),
            URLQueryItem(name: "from", value: fromUCMValue),
            URLQueryItem(name: "to", value: toUCMValue),
            URLQueryItem(name: "word", value: trimmedUCMValue),
            URLQueryItem(name: "locale", value: UCMServiceConfiguration.localeUCMValue),
            URLQueryItem(name: "systemVer", value: UCMServiceConfiguration.systemVersionUCMValue),
            URLQueryItem(name: "device_lang", value: fromUCMValue),
            URLQueryItem(name: "lang", value: toUCMValue),
            URLQueryItem(name: "sign", value: signUCMValue),
            URLQueryItem(name: "model", value: modelUCMValue)
        ]
        guard let urlUCMValue = componentsUCMValue.url else { throw AppUCMError.invalidUCMRequest }
        let (dataUCMValue, httpUCMValue) = try await networkUCMValue.ucmPostRaw(
            urlUCMValue,
            bodyUCMValue: Data(trimmedUCMValue.utf8),
            contentTypeUCMValue: "application/json"
        )
        guard (200..<300).contains(httpUCMValue.statusCode) else {
            throw AppUCMError.serverUCMFailure("翻译服务返回异常（\(httpUCMValue.statusCode)）")
        }
        struct ResponseUCMValue: Decodable {
            struct PayloadUCMValue: Decodable { let result: String? }
            let code: Int
            let data: PayloadUCMValue?
            let msg: String?
        }
        guard let responseUCMValue = try? JSONDecoder().decode(ResponseUCMValue.self, from: dataUCMValue) else {
            throw AppUCMError.serverUCMFailure("翻译服务响应无法解析")
        }
        guard responseUCMValue.code == 0,
              let resultUCMValue = responseUCMValue.data?.result?.trimmingCharacters(in: .whitespacesAndNewlines),
              !resultUCMValue.isEmpty else {
            throw AppUCMError.serverUCMFailure(responseUCMValue.msg ?? "翻译失败，请稍后重试")
        }
        return resultUCMValue
    }
}

struct UCMTranslationParagraph: Identifiable, Sendable {
    let idUCMValue: UUID
    var sourceUCMValue: String
    var translatedUCMValue: String
    var failedUCMValue: Bool

    init(idUCMValue: UUID = UUID(), sourceUCMValue: String, translatedUCMValue: String = "", failedUCMValue: Bool = false) {
        self.idUCMValue = idUCMValue
        self.sourceUCMValue = sourceUCMValue
        self.translatedUCMValue = translatedUCMValue
        self.failedUCMValue = failedUCMValue
    }

    var id: UUID { idUCMValue }
}

struct UCMTranslationFeature: FeatureUCMServiceAPI, Sendable {
    let clientUCMValue: UCMTranslationClient
    var serviceUCMIdentifier: String { "translation" }

    init(clientUCMValue: UCMTranslationClient = UCMTranslationClient()) {
        self.clientUCMValue = clientUCMValue
    }

    static func ucmParagraphs(from textUCMValue: String) -> [UCMTranslationParagraph] {
        textUCMValue
            .components(separatedBy: "\n")
            .flatMap { lineUCMValue -> [String] in
                let trimmedUCMValue = lineUCMValue.trimmingCharacters(in: .whitespaces)
                guard trimmedUCMValue.count > 180 else { return [trimmedUCMValue] }
                var chunksUCMValue: [String] = []
                var startUCMValue = trimmedUCMValue.startIndex
                while startUCMValue < trimmedUCMValue.endIndex {
                    let endUCMValue = trimmedUCMValue.index(startUCMValue, offsetBy: 180, limitedBy: trimmedUCMValue.endIndex) ?? trimmedUCMValue.endIndex
                    chunksUCMValue.append(String(trimmedUCMValue[startUCMValue..<endUCMValue]))
                    startUCMValue = endUCMValue
                }
                return chunksUCMValue
            }
            .filter { !$0.isEmpty }
            .map { UCMTranslationParagraph(sourceUCMValue: $0) }
    }

    /// 逐段翻译，保持并发上限 2；单段失败不影响其他段。
    func ucmTranslateParagraphs(
        _ paragraphsUCMValue: [UCMTranslationParagraph],
        fromUCMValue: String,
        toUCMValue: String
    ) async -> [UCMTranslationParagraph] {
        var resultsUCMValue = paragraphsUCMValue
        var nextIndexUCMValue = 0
        var completedUCMValue = 0
        let totalUCMValue = paragraphsUCMValue.count
        await withTaskGroup(of: (Int, Result<String, Error>).self) { groupUCMValue in
            func addNextUCMValue() {
                guard nextIndexUCMValue < totalUCMValue else { return }
                let indexUCMValue = nextIndexUCMValue
                nextIndexUCMValue += 1
                let sourceUCMValue = paragraphsUCMValue[indexUCMValue].sourceUCMValue
                groupUCMValue.addTask {
                    do {
                        let translatedUCMValue = try await clientUCMValue.ucmTranslate(
                            textUCMValue: sourceUCMValue,
                            fromUCMValue: fromUCMValue,
                            toUCMValue: toUCMValue
                        )
                        return (indexUCMValue, .success(translatedUCMValue))
                    } catch {
                        return (indexUCMValue, .failure(error))
                    }
                }
            }
            addNextUCMValue()
            addNextUCMValue()
            for await resultUCMValue in groupUCMValue {
                completedUCMValue += 1
                switch resultUCMValue.1 {
                case .success(let translatedUCMValue):
                    resultsUCMValue[resultUCMValue.0].translatedUCMValue = translatedUCMValue
                    resultsUCMValue[resultUCMValue.0].failedUCMValue = false
                case .failure:
                    resultsUCMValue[resultUCMValue.0].failedUCMValue = true
                }
                _ = completedUCMValue
                addNextUCMValue()
            }
        }
        return resultsUCMValue
    }
}
