import Foundation
import RMStore

/// 统一处理礼物、会员购买和交易恢复，成功后发送对应刷新通知。
final class Subscribe_base_one: NSObject {

    static let shared_base_one = Subscribe_base_one()

    var isVIP_base_one = false
    var isPur_base_one = false

    /// 限制为单例访问。
    private override init() {
        super.init()
    }

    /// 购买指定礼物，成功后更新状态并执行回调。
    func purchaseStoreGift_base_one(gid_base_one: String, completion_base_one: @escaping () -> Void) {
        purchase_base_one(
            productId_base_one: gid_base_one, isVIP_base_one: false, completion_base_one: completion_base_one)
    }

    /// 购买指定会员套餐，成功后执行回调。
    func purchaseStoreVIP_base_one(vipId_base_one: String, completion_base_one: @escaping () -> Void) {
        purchase_base_one(
            productId_base_one: vipId_base_one, isVIP_base_one: true, completion_base_one: completion_base_one)
    }

    /// 校验商品并支付；成功时依次更新状态、通知页面和回调，失败时显示提示。
    private func purchase_base_one(
        productId_base_one: String,
        isVIP_base_one: Bool,
        completion_base_one: @escaping () -> Void
    ) {
        Load_base_one.showLoading_base_one()
        RMStore.default().requestProducts(Set([productId_base_one])) { _, _ in
            RMStore.default().addPayment(productId_base_one) { transaction_base_one in
                Load_base_one.dismissLoading_base_one()
                guard transaction_base_one?.transactionState == .purchased else {
                    print(isVIP_base_one ? "取消会员支付" : "取消支付")
                    Load_base_one.showError_base_one(message_base_one: "User cancels payment")
                    return
                }
                print(isVIP_base_one ? "会员支付成功" : "支付成功")
                Load_base_one.showSuccess_base_one(message_base_one: "Payment successful")
                if !isVIP_base_one && productId_base_one.contains("praise.gift.x5.3_9") {
                    self.isPur_base_one = true
                }
                NotificationCenter.default.post(
                    name: Notification.Name(isVIP_base_one ? "PaneRefreshVIP" : "DazzlRefreshGifts"),
                    object: nil
                )
                completion_base_one()
            } failure: { _, _ in
                self.reportInvalidProduct_base_one(isVIP_base_one: isVIP_base_one)
            }
        } failure: { _ in
            self.reportInvalidProduct_base_one(isVIP_base_one: isVIP_base_one)
        }
    }

    /// 统一提示商品请求或交易失败。
    private func reportInvalidProduct_base_one(isVIP_base_one: Bool) {
        print(isVIP_base_one ? "会员商品信息无效" : "商品信息无效")
        Load_base_one.showError_base_one(message_base_one: "Invalid product information")
    }

    /// 恢复已有交易，成功后通知并回调；无可恢复商品或失败时提示原因。
    func restorePurchase_base_one(completion_base_one: @escaping () -> Void) {
        Load_base_one.showLoading_base_one()
        RMStore.default().restoreTransactions(
            onSuccess: { transactions_base_one in
                Load_base_one.dismissLoading_base_one()
                if transactions_base_one?.count == 0 {
                    print("当前没有可恢复的商品")
                    Load_base_one.showError_base_one(message_base_one: "There are currently no items to restore")
                } else {
                    print("恢复购买成功")
                    Load_base_one.showSuccess_base_one(message_base_one: "Restore purchase successfully")
                    NotificationCenter.default.post(name: Notification.Name("PaneRefreshVIP"), object: nil)
                    completion_base_one()
                }
            },
            failure: { _ in
                print("取消恢复购买")
                Load_base_one.showError_base_one(message_base_one: "Cancel restore purchase")
            })
    }
}
