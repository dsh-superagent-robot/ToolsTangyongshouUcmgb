// Architecture: MicrokernelModules
// Layer: Application
import Foundation
import SwiftUI

@MainActor
final class UCMPointsStore: ObservableObject {
    @Published private(set) var balanceUCMValue: Int?
    @Published private(set) var isLoadingUCMValue = false
    @Published var errorUCMValue: String?

    private let clientUCMValue = UCMPointsClient()

    func ucmRefresh() async {
        guard !isLoadingUCMValue else { return }
        isLoadingUCMValue = true
        defer { isLoadingUCMValue = false }
        do {
            balanceUCMValue = try await clientUCMValue.ucmRegister()
            errorUCMValue = nil
        } catch {
            errorUCMValue = (error as? LocalizedError)?.errorDescription ?? "积分余额获取失败"
        }
    }

    @discardableResult
    func ucmConsume(_ pointsUCMValue: Int) async -> Bool {
        guard let balanceUCMValue, balanceUCMValue >= pointsUCMValue else {
            errorUCMValue = "积分余额不足"
            return false
        }
        isLoadingUCMValue = true
        defer { isLoadingUCMValue = false }
        do {
            self.balanceUCMValue = try await clientUCMValue.ucmConsume(pointsUCMValue: pointsUCMValue)
            errorUCMValue = nil
            return true
        } catch {
            errorUCMValue = (error as? LocalizedError)?.errorDescription ?? "积分扣减失败"
            return false
        }
    }
}
