// Architecture: MicrokernelModules
// Layer: Data / Networking
import Foundation

struct UCMPointsClient: Sendable {
    let networkUCMValue: UCMNetworkClient

    init(networkUCMValue: UCMNetworkClient = UCMNetworkClient()) {
        self.networkUCMValue = networkUCMValue
    }

    func ucmRegister() async throws -> Int {
        guard let urlUCMValue = UCMServiceConfiguration.urlUCMValue(
            portUCMValue: 8089,
            pathUCMValue: "/aivideo/v1/subscription/register"
        ) else { throw AppUCMError.invalidUCMRequest }
        let bodyUCMValue: [String: Any] = [
            "guid": UCMServiceConfiguration.deviceGUIDUCMValue,
            "bid": UCMServiceConfiguration.bundleIdentifierUCMValue,
            "version": UCMServiceConfiguration.versionUCMValue
        ]
        let (dataUCMValue, httpUCMValue) = try await networkUCMValue.ucmPostJSON(urlUCMValue, bodyUCMValue: bodyUCMValue)
        guard (200..<300).contains(httpUCMValue.statusCode) else {
            throw AppUCMError.serverUCMFailure("积分服务返回异常")
        }
        return try ucmParseCoins(from: dataUCMValue)
    }

    func ucmConsume(pointsUCMValue: Int) async throws -> Int {
        guard pointsUCMValue > 0 else { throw AppUCMError.invalidUCMRequest }
        guard let urlUCMValue = UCMServiceConfiguration.urlUCMValue(
            portUCMValue: 8089,
            pathUCMValue: "/aivideo/v1/subscription/use-points"
        ) else { throw AppUCMError.invalidUCMRequest }
        let bodyUCMValue: [String: Any] = [
            "guid": UCMServiceConfiguration.deviceGUIDUCMValue,
            "bid": UCMServiceConfiguration.bundleIdentifierUCMValue,
            "version": UCMServiceConfiguration.versionUCMValue,
            "points": pointsUCMValue
        ]
        let (dataUCMValue, httpUCMValue) = try await networkUCMValue.ucmPostJSON(urlUCMValue, bodyUCMValue: bodyUCMValue)
        guard (200..<300).contains(httpUCMValue.statusCode) else {
            throw AppUCMError.serverUCMFailure("积分扣减失败")
        }
        return try ucmParseCoins(from: dataUCMValue)
    }

    private func ucmParseCoins(from dataUCMValue: Data) throws -> Int {
        struct ResponseUCMValue: Decodable {
            struct PayloadUCMValue: Decodable {
                struct UserUCMValue: Decodable { let coins: Int }
                let user: UserUCMValue?
            }
            let code: Int
            let msg: String?
            let data: PayloadUCMValue?
        }
        guard let responseUCMValue = try? JSONDecoder().decode(ResponseUCMValue.self, from: dataUCMValue),
              responseUCMValue.code == 0,
              let coinsUCMValue = responseUCMValue.data?.user?.coins else {
            throw AppUCMError.serverUCMFailure("积分数据解析失败")
        }
        return coinsUCMValue
    }
}
