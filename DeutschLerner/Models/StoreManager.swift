import Foundation
import StoreKit

@Observable
final class StoreManager {
    var isPro: Bool
    var proProduct: Product?
    var purchaseState: PurchaseState = .idle

    private var updateListenerTask: Task<Void, Never>?

    enum PurchaseState {
        case idle, purchasing, purchased, failed(String), restored
    }

    static let productID = "com.jundong.lingualens.pro"

    init() {
        isPro = UserDefaults.standard.bool(forKey: "isProUser")
        updateListenerTask = listenForTransactions()
        Task { await loadProduct() }
        Task { await verifyEntitlement() }
    }

    func loadProduct() async {
        do {
            let products = try await Product.products(for: [Self.productID])
            proProduct = products.first
        } catch {
            print("[VocabLens] Failed to load products: \(error)")
        }
    }

    func purchase() async {
        guard let product = proProduct else { return }
        purchaseState = .purchasing
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await transaction.finish()
                setProStatus(true)
                purchaseState = .purchased
            case .userCancelled:
                purchaseState = .idle
            case .pending:
                purchaseState = .idle
            @unknown default:
                purchaseState = .idle
            }
        } catch {
            purchaseState = .failed(error.localizedDescription)
        }
    }

    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await verifyEntitlement()
            if isPro {
                purchaseState = .restored
            }
        } catch {
            purchaseState = .failed("Restore failed: \(error.localizedDescription)")
        }
    }

    private func verifyEntitlement() async {
        guard let result = await Transaction.currentEntitlement(for: Self.productID) else {
            setProStatus(false)
            return
        }
        do {
            let transaction = try checkVerified(result)
            setProStatus(transaction.revocationDate == nil)
        } catch {
            setProStatus(false)
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .verified(let value):
            return value
        case .unverified(_, let error):
            throw error
        }
    }

    private func setProStatus(_ pro: Bool) {
        isPro = pro
        UserDefaults.standard.set(pro, forKey: "isProUser")
    }

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard let self else { return }
                do {
                    let transaction = try self.checkVerified(result)
                    if transaction.productID == Self.productID {
                        self.setProStatus(transaction.revocationDate == nil)
                    }
                    await transaction.finish()
                } catch {
                    print("[VocabLens] Transaction verification failed: \(error)")
                }
            }
        }
    }
}
