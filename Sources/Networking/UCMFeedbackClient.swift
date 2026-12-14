// Architecture: MicrokernelModules
// Layer: Data / Networking
import Foundation

struct UCMFeedbackMessage: Identifiable, Sendable {
    let idUCMValue: String
    let contentUCMValue: String
    var id: String { idUCMValue }
}

struct UCMFeedbackClient: Sendable {
    let networkUCMValue: UCMNetworkClient

    init(networkUCMValue: UCMNetworkClient = UCMNetworkClient()) {
        self.networkUCMValue = networkUCMValue
    }

    private var baseQueryUCMValue: [URLQueryItem] {
        [
            URLQueryItem(name: "guid", value: UCMServiceConfiguration.deviceGUIDUCMValue),
            URLQueryItem(name: "bid", value: UCMServiceConfiguration.bundleIdentifierUCMValue)
        ]
    }

    @discardableResult
    func ucmSend(contentUCMValue: String) async throws -> String {
        let trimmedUCMValue = contentUCMValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedUCMValue.isEmpty else { throw AppUCMError.invalidUCMRequest }
        guard let urlUCMValue = UCMServiceConfiguration.urlUCMValue(
            portUCMValue: 8090,
            pathUCMValue: "/storekit/feedback/chat"
        ) else { throw AppUCMError.invalidUCMRequest }
        let bodyUCMValue: [String: Any] = [
            "guid": UCMServiceConfiguration.deviceGUIDUCMValue,
            "bid": UCMServiceConfiguration.bundleIdentifierUCMValue,
            "version": UCMServiceConfiguration.versionUCMValue,
            "content": trimmedUCMValue
        ]
        let (dataUCMValue, httpUCMValue) = try await networkUCMValue.ucmPostJSON(urlUCMValue, bodyUCMValue: bodyUCMValue)
        guard (200..<300).contains(httpUCMValue.statusCode) else {
            throw AppUCMError.serverUCMFailure("反馈提交失败，请稍后重试")
        }
        guard let jsonUCMValue = try? JSONSerialization.jsonObject(with: dataUCMValue) as? [String: Any],
              let codeUCMValue = jsonUCMValue["code"] as? Int, codeUCMValue == 0,
              let payloadUCMValue = jsonUCMValue["data"] as? [String: Any],
              let identifierUCMValue = payloadUCMValue["id"] as? NSNumber else {
            throw AppUCMError.serverUCMFailure("反馈提交失败，请稍后重试")
        }
        return identifierUCMValue.stringValue
    }

    func ucmHistory() async throws -> [UCMFeedbackMessage] {
        guard let baseURLUCMValue = UCMServiceConfiguration.urlUCMValue(
            portUCMValue: 8090,
            pathUCMValue: "/storekit/feedback/chat/list"
        ), var componentsUCMValue = URLComponents(url: baseURLUCMValue, resolvingAgainstBaseURL: false) else {
            throw AppUCMError.invalidUCMRequest
        }
        componentsUCMValue.queryItems = baseQueryUCMValue + [
            URLQueryItem(name: "page", value: "1"),
            URLQueryItem(name: "pageSize", value: "100")
        ]
        guard let urlUCMValue = componentsUCMValue.url else { throw AppUCMError.invalidUCMRequest }
        let (dataUCMValue, httpUCMValue) = try await networkUCMValue.ucmGet(urlUCMValue)
        guard (200..<300).contains(httpUCMValue.statusCode) else {
            throw AppUCMError.serverUCMFailure("反馈记录加载失败")
        }
        guard let jsonUCMValue = try? JSONSerialization.jsonObject(with: dataUCMValue) as? [String: Any],
              let codeUCMValue = jsonUCMValue["code"] as? Int, codeUCMValue == 0,
              let payloadUCMValue = jsonUCMValue["data"] as? [String: Any],
              let listUCMValue = payloadUCMValue["list"] as? [[String: Any]] else {
            throw AppUCMError.serverUCMFailure("反馈记录加载失败")
        }
        return listUCMValue.compactMap { itemUCMValue in
            guard let idUCMValue = itemUCMValue["id"] as? NSNumber,
                  let contentUCMValue = itemUCMValue["content"] as? String else { return nil }
            return UCMFeedbackMessage(idUCMValue: idUCMValue.stringValue, contentUCMValue: contentUCMValue)
        }
    }
}
