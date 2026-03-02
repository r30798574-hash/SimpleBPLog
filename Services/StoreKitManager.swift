import Foundation
import StoreKit

@MainActor
class StoreKitManager: ObservableObject {
    @Published var products: [Product] = []
    @Published var purchasedProductIDs: Set<String> = []
    @Published var isPurchasing: Bool = false
    @Published var errorMessage: String?
    
    // プロダクトID（App Store Connectで設定）
    private let premiumProductID = "com.simplebplog.premium"
    
    // トランザクションリスナー
    private var updateListenerTask: Task<Void, Error>?
    
    init() {
        // トランザクション更新リスナー開始
        updateListenerTask = listenForTransactions()
        
        // 製品情報と購入状態を取得
        Task {
            await loadProducts()
            await updatePurchasedProducts()
        }
    }
    
    deinit {
        updateListenerTask?.cancel()
    }
    
    // MARK: - Products
    
    func loadProducts() async {
        do {
            let storeProducts = try await Product.products(for: [premiumProductID])
            products = storeProducts
            
            #if DEBUG
            print("Loaded \(storeProducts.count) products")
            for product in storeProducts {
                print("- \(product.id): \(product.displayPrice)")
            }
            #endif
        } catch {
            print("Failed to load products: \(error)")
            errorMessage = "製品情報の取得に失敗しました"
        }
    }
    
    // MARK: - Purchase
    
    func purchase() async {
        guard let product = products.first(where: { $0.id == premiumProductID }) else {
            errorMessage = "製品が見つかりません"
            return
        }
        
        isPurchasing = true
        defer { isPurchasing = false }
        
        do {
            let result = try await product.purchase()
            
            switch result {
            case .success(let verification):
                // トランザクション検証
                let transaction = try checkVerified(verification)
                
                // 購入完了
                await updatePurchasedProducts()
                await transaction.finish()
                
                // 設定を更新
                var settings = AppSettings.shared
                settings.isPurchased = true
                settings.save()
                
                print("Purchase successful!")
                
            case .userCancelled:
                print("User cancelled purchase")
                
            case .pending:
                print("Purchase pending")
                errorMessage = "購入が保留中です"
                
            @unknown default:
                print("Unknown purchase result")
            }
        } catch {
            print("Purchase failed: \(error)")
            errorMessage = "購入に失敗しました: \(error.localizedDescription)"
        }
    }
    
    // MARK: - Restore
    
    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await updatePurchasedProducts()
            
            print("Purchases restored")
        } catch {
            print("Failed to restore purchases: \(error)")
            errorMessage = "復元に失敗しました"
        }
    }
    
    // MARK: - Transaction Listening
    
    private func listenForTransactions() -> Task<Void, Error> {
        return Task.detached {
            // 継続的にトランザクションを監視
            for await result in Transaction.updates {
                do {
                    let transaction = try self.checkVerified(result)
                    
                    await self.updatePurchasedProducts()
                    await transaction.finish()
                } catch {
                    print("Transaction verification failed: \(error)")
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
    
    private func updatePurchasedProducts() async {
        var purchasedIDs: Set<String> = []
        
        // 現在の購入状態を確認
        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)
                
                if transaction.revocationDate == nil {
                    purchasedIDs.insert(transaction.productID)
                }
            } catch {
                print("Failed to verify transaction: \(error)")
            }
        }
        
        purchasedProductIDs = purchasedIDs
        
        // 設定を更新
        var settings = AppSettings.shared
        settings.isPurchased = purchasedProductIDs.contains(premiumProductID)
        settings.save()
    }
    
    var isPremiumPurchased: Bool {
        purchasedProductIDs.contains(premiumProductID) || AppSettings.shared.isPurchased
    }
}

// MARK: - Errors

enum StoreError: Error, LocalizedError {
    case failedVerification
    case productNotFound
    case purchaseFailed
    
    var errorDescription: String? {
        switch self {
        case .failedVerification:
            return "購入の検証に失敗しました"
        case .productNotFound:
            return "製品が見つかりません"
        case .purchaseFailed:
            return "購入に失敗しました"
        }
    }
}
