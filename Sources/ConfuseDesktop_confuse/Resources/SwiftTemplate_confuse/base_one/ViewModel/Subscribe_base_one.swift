import Foundation
import StoreKit

/// 统一处理礼物、会员购买与恢复，使用 StoreKit 2 完成交易验证并发送刷新通知。
@MainActor
final class Subscribe_base_one: NSObject {

    static let shared_base_one = Subscribe_base_one()

    var isVIP_base_one = false
    var isPur_base_one = false

    /// 保存支付开始时间和一次性成功回调，避免旧交易消费当前请求。
    private struct PurchaseContext_base_one {
        let id_base_one = UUID()
        let startedAt_base_one: Date
        let completion_base_one: () -> Void
    }

    /// 区分查询、取消和交易失败，统一收尾提示。
    private enum PurchaseError_base_one: Error {
        case invalidProduct_base_one, cancelled_base_one, failed_base_one
    }

    private var transactionUpdatesTask_base_one: Task<Void, Never>?
    private var processedTransactionIds_base_one: Set<UInt64> = []
    private var purchasingProductIds_base_one: Set<String> = []
    private var purchaseContexts_base_one: [String: PurchaseContext_base_one] = [:]

    /// 限制为单例访问并启动未完成交易监听。
    private override init() {
        super.init()
        transactionUpdatesTask_base_one = Task { [weak self] in
            for await result_base_one in Transaction.updates {
                await self?.handleTransactionUpdate_base_one(result_base_one)
            }
        }
        Task { [weak self] in
            for await result_base_one in Transaction.unfinished {
                await self?.handleTransactionUpdate_base_one(result_base_one)
            }
        }
    }

    deinit {
        transactionUpdatesTask_base_one?.cancel()
    }

    /// 购买指定礼物，成功后更新状态并执行回调。
    func purchaseStoreGift_base_one(
        gid_base_one: String,
        completion_base_one: @escaping () -> Void
    ) {
        purchase_base_one(
            productId_base_one: gid_base_one,
            isVIP_base_one: false,
            completion_base_one: completion_base_one
        )
    }

    /// 购买指定会员套餐，成功后执行回调。
    func purchaseStoreVIP_base_one(
        vipId_base_one: String,
        completion_base_one: @escaping () -> Void
    ) {
        purchase_base_one(
            productId_base_one: vipId_base_one,
            isVIP_base_one: true,
            completion_base_one: completion_base_one
        )
    }

    /// 查询商品并发起支付，完成后统一处理结果。
    private func purchase_base_one(
        productId_base_one: String,
        isVIP_base_one: Bool,
        completion_base_one: @escaping () -> Void
    ) {
        guard !productId_base_one.isEmpty else {
            reportPurchaseError_base_one(.invalidProduct_base_one, isVIP_base_one: isVIP_base_one)
            return
        }
        guard purchasingProductIds_base_one.insert(productId_base_one).inserted else { return }

        Load_base_one.showLoading_base_one()
        Task { [weak self] in
            await self?.performPurchase_base_one(
                productId_base_one: productId_base_one,
                isVIP_base_one: isVIP_base_one,
                completion_base_one: completion_base_one
            )
        }
    }

    /// 使用 StoreKit 2 查询并购买商品。
    private func performPurchase_base_one(
        productId_base_one: String,
        isVIP_base_one: Bool,
        completion_base_one: @escaping () -> Void
    ) async {
        defer { purchasingProductIds_base_one.remove(productId_base_one) }
        var didStartPurchase_base_one = false
        do {
            let products_base_one = try await Product.products(for: [productId_base_one])
            guard
                let product_base_one = products_base_one.first(where: {
                    $0.id == productId_base_one
                })
            else {
                throw PurchaseError_base_one.invalidProduct_base_one
            }

            purchaseContexts_base_one[productId_base_one] = PurchaseContext_base_one(
                startedAt_base_one: Date(timeIntervalSince1970: floor(Date().timeIntervalSince1970 * 1000) / 1000),
                completion_base_one: completion_base_one
            )
            didStartPurchase_base_one = true
            let purchaseResult_base_one = try await product_base_one.purchase()

            switch purchaseResult_base_one {
            case .success(let verificationResult_base_one):
                guard let transaction_base_one = verifiedTransaction_base_one(verificationResult_base_one),
                    await processTransaction_base_one(
                        transaction_base_one,
                        isVIP_base_one: isVIP_base_one
                    )
                else {
                    throw PurchaseError_base_one.failed_base_one
                }
                completePurchase_base_one(productId_base_one: productId_base_one, isVIP_base_one: isVIP_base_one)
            case .userCancelled:
                throw PurchaseError_base_one.cancelled_base_one
            case .pending:
                if purchaseContexts_base_one[productId_base_one] != nil {
                    Load_base_one.dismissLoading_base_one()
                    print(isVIP_base_one ? "会员支付等待处理" : "支付等待处理")
                    Load_base_one.showInfo_base_one(message_base_one: "Payment is pending")
                }
            @unknown default:
                throw PurchaseError_base_one.failed_base_one
            }
        } catch {
            if !didStartPurchase_base_one || purchaseContexts_base_one.removeValue(forKey: productId_base_one) != nil {
                reportPurchaseError_base_one(
                    error as? PurchaseError_base_one ?? .invalidProduct_base_one,
                    isVIP_base_one: isVIP_base_one
                )
            }
        }
    }

    /// 监听应用外或挂起后完成的交易，并确认已验证交易。
    private func handleTransactionUpdate_base_one(
        _ verificationResult_base_one: VerificationResult<Transaction>
    ) async {
        guard let transaction_base_one = verifiedTransaction_base_one(verificationResult_base_one),
            let isVIP_base_one = isVIPProduct_base_one(transaction_base_one.productID)
        else { return }
        let wasProcessed_base_one = processedTransactionIds_base_one.contains(transaction_base_one.id)
        let context_base_one = purchaseContexts_base_one[transaction_base_one.productID]
        let isCurrent_base_one = await processTransaction_base_one(
            transaction_base_one,
            isVIP_base_one: isVIP_base_one
        )
        // 重复交易或等待确认期间被替换的请求不能触发当前购买回调。
        guard !wasProcessed_base_one, let context_base_one,
            transaction_base_one.purchaseDate >= context_base_one.startedAt_base_one,
            purchaseContexts_base_one[transaction_base_one.productID]?.id_base_one == context_base_one.id_base_one
        else { return }
        completePurchase_base_one(
            productId_base_one: transaction_base_one.productID,
            isVIP_base_one: isVIP_base_one,
            isCurrent_base_one: isCurrent_base_one
        )
    }

    /// 校验交易签名，未通过时记录中文日志并返回空值。
    private func verifiedTransaction_base_one(
        _ verificationResult_base_one: VerificationResult<Transaction>
    ) -> Transaction? {
        switch verificationResult_base_one {
        case .verified(let transaction_base_one):
            return transaction_base_one
        case .unverified:
            print("交易验证失败")
            return nil
        }
    }

    /// 一次性消费购买上下文，成功时回调，失败时显示对应提示。
    private func completePurchase_base_one(
        productId_base_one: String, isVIP_base_one: Bool, isCurrent_base_one: Bool = true
    ) {
        guard let context_base_one = purchaseContexts_base_one.removeValue(forKey: productId_base_one) else { return }
        guard isCurrent_base_one else {
            reportPurchaseError_base_one(.failed_base_one, isVIP_base_one: isVIP_base_one)
            return
        }
        Load_base_one.dismissLoading_base_one()
        print(isVIP_base_one ? "会员支付成功" : "支付成功")
        Load_base_one.showSuccess_base_one(message_base_one: "Payment successful")
        context_base_one.completion_base_one()
    }

    /// 同一交易只发一次刷新通知，业务处理完成后确认交易。
    private func processTransaction_base_one(
        _ transaction_base_one: Transaction,
        isVIP_base_one: Bool
    ) async -> Bool {
        let isCurrent_base_one = isCurrentTransaction_base_one(transaction_base_one)
        guard processedTransactionIds_base_one.insert(transaction_base_one.id).inserted else {
            return isCurrent_base_one
        }
        if isCurrent_base_one && !isVIP_base_one && transaction_base_one.productID.contains("praise.gift.x5.3_9") {
            isPur_base_one = true
        }
        postRefreshNotification_base_one(isVIP_base_one: isVIP_base_one)
        await transaction_base_one.finish()
        return isCurrent_base_one
    }

    /// 排除被撤销、升级替代或已过期的交易。
    private func isCurrentTransaction_base_one(_ transaction_base_one: Transaction) -> Bool {
        transaction_base_one.revocationDate == nil
            && !transaction_base_one.isUpgraded
            && (transaction_base_one.expirationDate.map { $0 > Date() } ?? true)
    }

    /// 发送礼物或会员刷新通知。
    private func postRefreshNotification_base_one(isVIP_base_one: Bool) {
        NotificationCenter.default.post(
            name: Notification.Name(isVIP_base_one ? "PaneRefreshVIP" : "DazzlRefreshGifts"),
            object: nil
        )
    }

    /// 统一关闭加载、记录日志并显示支付结果。
    private func reportPurchaseError_base_one(_ error_base_one: PurchaseError_base_one, isVIP_base_one: Bool) {
        let (message_base_one, log_base_one): (String, String) =
            switch error_base_one {
            case .invalidProduct_base_one:
                ("Invalid product information", isVIP_base_one ? "会员商品信息无效" : "商品信息无效")
            case .cancelled_base_one:
                ("User cancels payment", isVIP_base_one ? "取消会员支付" : "取消支付")
            case .failed_base_one:
                ("Payment failed", isVIP_base_one ? "会员支付失败" : "支付失败")
            }
        Load_base_one.dismissLoading_base_one()
        print(log_base_one)
        Load_base_one.showError_base_one(message_base_one: message_base_one)
    }

    /// 恢复已有订阅，成功后通知并回调。
    func restorePurchase_base_one(completion_base_one: @escaping () -> Void) {
        Load_base_one.showLoading_base_one()
        Task { [weak self] in
            await self?.performRestore_base_one(completion_base_one: completion_base_one)
        }
    }

    /// 同步 App Store 交易并检查当前会员权益。
    private func performRestore_base_one(completion_base_one: @escaping () -> Void) async {
        do {
            try await AppStore.sync()
            let hasRestoredSubscription_base_one = await hasRestoredSubscription_base_one()
            Load_base_one.dismissLoading_base_one()

            guard hasRestoredSubscription_base_one else {
                print("当前没有可恢复的商品")
                Load_base_one.showError_base_one(message_base_one: "There are currently no items to restore")
                return
            }

            print("恢复购买成功")
            Load_base_one.showSuccess_base_one(message_base_one: "Restore purchase successfully")
            postRefreshNotification_base_one(isVIP_base_one: true)
            completion_base_one()
        } catch {
            Load_base_one.dismissLoading_base_one()
            print("取消恢复购买")
            Load_base_one.showError_base_one(message_base_one: "Cancel restore purchase")
        }
    }

    /// 判断当前账户是否有已验证的会员权益。
    private func hasRestoredSubscription_base_one() async -> Bool {
        for await verificationResult_base_one in Transaction.currentEntitlements {
            if let transaction_base_one = verifiedTransaction_base_one(verificationResult_base_one),
                isVIPProduct_base_one(transaction_base_one.productID) == true,
                isCurrentTransaction_base_one(transaction_base_one)
            {
                return true
            }
        }
        return false
    }

    /// 返回已配置商品的会员标识，未知商品返回空值。
    private func isVIPProduct_base_one(_ productId_base_one: String) -> Bool? {
        LocalData_base_one.shared_base_one.subscriptionGoods_base_one
            .first { $0.goodsId_base_one == productId_base_one }
            .map { $0.goodIsVIP_base_one == true }
    }
}
