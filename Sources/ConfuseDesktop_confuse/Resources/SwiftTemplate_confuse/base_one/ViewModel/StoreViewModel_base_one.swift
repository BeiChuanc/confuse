import Foundation

/// 管理礼物数据、选择和购买校验，通过通知驱动页面。
@MainActor
final class GiftViewModel_base_one: NSObject {

    static let selectionDidChange_base_one = Notification.Name("GiftSelectionDidChange_base_one")

    private(set) var topGift_base_one: StoreModel_base_one?
    private(set) var normalGifts_base_one: [StoreModel_base_one] = []
    private(set) var selectedGift_base_one: StoreModel_base_one?

    /// 从统一商品列表筛选礼物，保留顶部商品和最多八个普通商品。
    func loadGifts_base_one() {
        let availableGifts_base_one = LocalData_base_one.shared_base_one.subscriptionGoods_base_one
            .filter { $0.goodIsVIP_base_one != true }
        topGift_base_one = availableGifts_base_one.first { $0.goodIsTop_base_one == true }
        normalGifts_base_one = Array(
            availableGifts_base_one.filter { $0.goodIsTop_base_one != true }.prefix(8)
        )
    }

    /// 保存礼物选择并同步发送通知，由页面负责渲染选中样式。
    func selectGift_base_one(_ gift_base_one: StoreModel_base_one) {
        selectedGift_base_one = gift_base_one
        NotificationCenter.default.post(name: Self.selectionDidChange_base_one, object: self)
    }

    /// 校验当前礼物并发起购买。
    func purchaseSelectedGift_base_one(completion_base_one: @escaping () -> Void) {
        guard let productIdentifier_base_one = selectedGift_base_one?.goodsId_base_one else {
            Load_base_one.showWarning_base_one(message_base_one: "Please select a gift first")
            return
        }
        Subscribe_base_one.shared_base_one.purchaseStoreGift_base_one(
            gid_base_one: productIdentifier_base_one,
            completion_base_one: completion_base_one
        )
    }
}

/// 管理会员套餐、选择和购买校验，通过通知驱动页面。
@MainActor
final class SubscriptionViewModel_base_one: NSObject {

    static let selectionDidChange_base_one = Notification.Name("SubscriptionSelectionDidChange_base_one")

    private(set) var vipItems_base_one: [StoreModel_base_one] = []
    private(set) var selectedItem_base_one: StoreModel_base_one?

    /// 从统一商品列表筛选会员套餐。
    func loadSubscriptions_base_one() {
        vipItems_base_one = LocalData_base_one.shared_base_one.subscriptionGoods_base_one
            .filter { $0.goodIsVIP_base_one == true }
    }

    /// 默认选择第一个套餐；没有套餐时保持未选择状态。
    func selectFirstSubscription_base_one() {
        guard let firstItem_base_one = vipItems_base_one.first else { return }
        selectSubscription_base_one(firstItem_base_one)
    }

    /// 保存套餐选择并同步通知页面刷新样式。
    func selectSubscription_base_one(_ item_base_one: StoreModel_base_one) {
        selectedItem_base_one = item_base_one
        NotificationCenter.default.post(name: Self.selectionDidChange_base_one, object: self)
    }

    /// 校验当前套餐并发起订阅购买。
    func purchaseSelectedSubscription_base_one(completion_base_one: @escaping () -> Void) {
        guard let productIdentifier_base_one = selectedItem_base_one?.goodsId_base_one else {
            Load_base_one.showWarning_base_one(message_base_one: "Please select a subscription plan.")
            return
        }
        Subscribe_base_one.shared_base_one.purchaseStoreVIP_base_one(
            vipId_base_one: productIdentifier_base_one,
            completion_base_one: completion_base_one
        )
    }

    /// 恢复已有订阅交易，成功通知由原有订阅服务发送。
    func restorePurchases_base_one() {
        Subscribe_base_one.shared_base_one.restorePurchase_base_one {}
    }
}
