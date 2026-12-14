// Architecture: MicrokernelModules
// Layer: Application
import Foundation
import StoreKit
import SwiftUI

@MainActor
final class UCMSubscriptionStore: ObservableObject {
    static let weekUCMProductID = "com.scanner.merge.drift.week.yong"
    static let yearUCMProductID = "com.scanner.merge.drift.year.yong"

    @Published private(set) var productsUCMValue: [Product] = []
    @Published private(set) var isLoadingUCMValue = false
    @Published private(set) var isPremiumUCMValue: Bool
    @Published private(set) var activeProductIDUCMValue: String?
    @Published var errorUCMValue: String?
    @Published var noticeUCMValue: String?

    private var updatesTaskUCMValue: Task<Void, Never>?

    init() {
        isPremiumUCMValue = UserDefaults.standard.bool(forKey: "ucm.subscription.premium")
        activeProductIDUCMValue = UserDefaults.standard.string(forKey: "ucm.subscription.active")
        updatesTaskUCMValue = Task { [weak self] in
            for await updateUCMValue in StoreKit.Transaction.updates {
                await self?.ucmHandleTransaction(updateUCMValue)
            }
        }
        Task { await ucmRefreshEntitlement() }
    }

    var ucmWeekProduct: Product? {
        productsUCMValue.first { $0.id == Self.weekUCMProductID }
    }

    var ucmYearProduct: Product? {
        productsUCMValue.first { $0.id == Self.yearUCMProductID }
    }

    func ucmLoadProducts() async {
        guard !isLoadingUCMValue else { return }
        isLoadingUCMValue = true
        errorUCMValue = nil
        defer { isLoadingUCMValue = false }
        do {
            let productsUCMValue = try await Product.products(for: [Self.weekUCMProductID, Self.yearUCMProductID])
            self.productsUCMValue = productsUCMValue.sorted { $0.price < $1.price }
            if productsUCMValue.isEmpty {
                errorUCMValue = "暂时无法加载订阅商品，请稍后重试。"
            }
        } catch {
            errorUCMValue = "暂时无法加载订阅商品，请检查网络后重试。"
        }
    }

    func ucmPurchase(_ productUCMValue: Product) async {
        isLoadingUCMValue = true
        errorUCMValue = nil
        defer { isLoadingUCMValue = false }
        do {
            let resultUCMValue = try await productUCMValue.purchase()
            switch resultUCMValue {
            case .success(let verificationUCMValue):
                if case .verified(let transactionUCMValue) = verificationUCMValue {
                    await transactionUCMValue.finish()
                    await ucmRefreshEntitlement()
                    noticeUCMValue = "订阅已生效，感谢你的支持。"
                } else {
                    errorUCMValue = "购买校验未通过，请稍后重试。"
                }
            case .pending:
                noticeUCMValue = "购买等待批准，完成后会自动生效。"
            case .userCancelled:
                break
            @unknown default:
                break
            }
        } catch {
            errorUCMValue = "购买未完成，请稍后重试。"
        }
    }

    func ucmRestore() async {
        isLoadingUCMValue = true
        errorUCMValue = nil
        defer { isLoadingUCMValue = false }
        do {
            try await AppStore.sync()
            await ucmRefreshEntitlement()
            if isPremiumUCMValue {
                noticeUCMValue = "已恢复购买。"
            } else {
                errorUCMValue = "没有可恢复的订阅。"
            }
        } catch {
            errorUCMValue = "恢复购买失败，请稍后重试。"
        }
    }

    func ucmRefreshEntitlement() async {
        var activeUCMValue: String?
        for await resultUCMValue in StoreKit.Transaction.currentEntitlements {
            guard case .verified(let transactionUCMValue) = resultUCMValue else { continue }
            guard [Self.weekUCMProductID, Self.yearUCMProductID].contains(transactionUCMValue.productID) else { continue }
            if transactionUCMValue.revocationDate == nil,
               transactionUCMValue.expirationDate.map({ $0 > Date() }) ?? true {
                activeUCMValue = transactionUCMValue.productID
            }
        }
        activeProductIDUCMValue = activeUCMValue
        isPremiumUCMValue = activeUCMValue != nil
        UserDefaults.standard.set(isPremiumUCMValue, forKey: "ucm.subscription.premium")
        UserDefaults.standard.set(activeUCMValue, forKey: "ucm.subscription.active")
    }

    private func ucmHandleTransaction(_ resultUCMValue: VerificationResult<StoreKit.Transaction>) async {
        guard case .verified(let transactionUCMValue) = resultUCMValue else { return }
        await transactionUCMValue.finish()
        await ucmRefreshEntitlement()
    }

    func ucmDisplayPrice(for productIDUCMValue: String) -> String {
        if let productUCMValue = productsUCMValue.first(where: { $0.id == productIDUCMValue }) {
            return productUCMValue.displayPrice
        }
        return productIDUCMValue == Self.weekUCMProductID ? "$7.99" : "$39.99"
    }
}
