import UIKit

/// 从活跃场景首个窗口递归查找可见页面。
extension UIViewController {

    /// 从指定页面依次遍历导航、标签及模态容器并返回可见页面；起点为空时查找根页面。
    static func currentViewController_base_one(view_base_one: UIViewController? = nil) -> UIViewController? {
        var baseViewController_base_one = view_base_one
        if baseViewController_base_one == nil {
            if #available(iOS 13.0, *) {
                let windowScene_base_one =
                    UIApplication.shared.connectedScenes
                    .first { $0.activationState == .foregroundActive } as? UIWindowScene
                baseViewController_base_one = windowScene_base_one?.windows.first?.rootViewController
            } else {
                baseViewController_base_one = UIApplication.shared.keyWindow?.rootViewController
            }
        }

        if let navigationController_base_one = baseViewController_base_one as? UINavigationController {
            return currentViewController_base_one(view_base_one: navigationController_base_one.visibleViewController)
        } else if let tabBarController_base_one = baseViewController_base_one as? UITabBarController {
            return currentViewController_base_one(view_base_one: tabBarController_base_one.selectedViewController)
        } else if let presentedViewController_base_one = baseViewController_base_one?.presentedViewController {
            return currentViewController_base_one(view_base_one: presentedViewController_base_one)
        }
        return baseViewController_base_one
    }
}
