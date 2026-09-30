import UIKit

/// 接管侧滑返回代理，仅允许多页面导航栈返回。
extension UINavigationController: @retroactive UIGestureRecognizerDelegate {

    /// 页面加载后接管系统侧滑手势代理。
    override open func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
    }

    /// 返回导航栈是否包含多个页面，以决定是否允许侧滑返回。
    public func gestureRecognizerShouldBegin(_ gestureRecognizer_base_one: UIGestureRecognizer) -> Bool {
        viewControllers.count > 1
    }
}
