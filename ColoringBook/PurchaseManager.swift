import StoreKit
import SwiftUI

@MainActor
class PurchaseManager: ObservableObject {
    nonisolated static let productID = "com.diamand.coloringbook.unlockall"

    @Published var isUnlocked: Bool = false
    @Published var product: Product?
    @Published var isPurchasing: Bool = false

    private var transactionListener: Task<Void, Never>?

    init() {
        // Check cached state first for instant UI
        isUnlocked = UserDefaults.standard.bool(forKey: "com.diamand.coloringbook.unlocked")

        transactionListener = listenForTransactions()

        Task {
            await loadProduct()
            await checkEntitlements()
        }
    }

    deinit {
        transactionListener?.cancel()
    }

    // MARK: - Load Product

    func loadProduct() async {
        do {
            let products = try await Product.products(for: [Self.productID])
            product = products.first
        } catch {
            print("Failed to load products: \(error)")
        }
    }

    // MARK: - Purchase

    func purchase() async {
        guard let product, !isPurchasing else { return }

        isPurchasing = true
        defer { isPurchasing = false }

        do {
            let result = try await product.purchase()

            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await transaction.finish()
                unlock()

            case .userCancelled:
                break

            case .pending:
                break

            @unknown default:
                break
            }
        } catch {
            print("Purchase failed: \(error)")
        }
    }

    // MARK: - Restore

    func restorePurchases() async {
        try? await AppStore.sync()
        await checkEntitlements()
    }

    // MARK: - Check Entitlements

    func checkEntitlements() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == Self.productID {
                unlock()
                return
            }
        }
    }

    // MARK: - Transaction Listener

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await transaction.finish()
                    if transaction.productID == PurchaseManager.productID {
                        await self?.unlock()
                    }
                }
            }
        }
    }

    // MARK: - Helpers

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }

    private func unlock() {
        isUnlocked = true
        UserDefaults.standard.set(true, forKey: "com.diamand.coloringbook.unlocked")
    }

    var displayPrice: String {
        product?.displayPrice ?? ""
    }
}

enum StoreError: Error {
    case failedVerification
}
