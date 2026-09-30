import UIKit

// MARK: - 导航管理

/// 页面跳转方式。
enum NavigationStyle_base_one {
    /// 推入导航栈。
    case push_base_one
    /// 模态展示。
    case present_base_one
    /// 替换当前页面。
    case replace_base_one
}

/// 导航管理器，统一页面跳转、来源解析和根页面切换。
class Navigation_base_one: NSObject {

    // MARK: - 基础导航方法

    /// 返回按窗口和容器层级查找的当前页面。
    static func currentViewController_base_one() -> UIViewController? {
        UIViewController.currentViewController_base_one()
    }

    /// 返回指定来源页面；为空时查找当前顶层页面。
    private static func resolveSourceVC_base_one(from source_base_one: UIViewController?) -> UIViewController? {
        source_base_one ?? currentViewController_base_one()
    }

    /// 推入目标页面；未指定来源时自动查找，无导航控制器时忽略。
    static func push_base_one(
        to viewController_base_one: UIViewController,
        animated animated_base_one: Bool = true,
        from source_base_one: UIViewController? = nil
    ) {
        resolveSourceVC_base_one(from: source_base_one)?.navigationController?.pushViewController(
            viewController_base_one,
            animated: animated_base_one
        )
    }

    /// 模态展示目标页面并在完成后回调；找不到来源时忽略。
    static func present_base_one(
        viewController viewController_base_one: UIViewController,
        animated animated_base_one: Bool = true,
        completion completion_base_one: (() -> Void)? = nil,
        from source_base_one: UIViewController? = nil
    ) {
        resolveSourceVC_base_one(from: source_base_one)?.present(
            viewController_base_one,
            animated: animated_base_one,
            completion: completion_base_one
        )
    }

    /// 返回上一页；未指定来源时自动查找，无导航控制器时忽略。
    static func pop_base_one(animated animated_base_one: Bool = true, from source_base_one: UIViewController? = nil) {
        resolveSourceVC_base_one(from: source_base_one)?.navigationController?.popViewController(
            animated: animated_base_one)
    }

    /// 返回根页面；未指定来源时自动查找，无导航控制器时忽略。
    static func popToRoot_base_one(
        animated animated_base_one: Bool = true, from source_base_one: UIViewController? = nil
    ) {
        resolveSourceVC_base_one(from: source_base_one)?.navigationController?.popToRootViewController(
            animated: animated_base_one)
    }

    /// 关闭模态页面并在完成后回调；找不到来源时忽略。
    static func dismiss_base_one(
        animated animated_base_one: Bool = true,
        completion completion_base_one: (() -> Void)? = nil,
        from source_base_one: UIViewController? = nil
    ) {
        resolveSourceVC_base_one(from: source_base_one)?.dismiss(
            animated: animated_base_one, completion: completion_base_one)
    }

    /// 替换当前页面；空栈改为推入，无导航控制器时记录日志。
    static func replace_base_one(
        to viewController_base_one: UIViewController,
        animated animated_base_one: Bool = true,
        from source_base_one: UIViewController? = nil
    ) {
        guard let nav_base_one = resolveSourceVC_base_one(from: source_base_one)?.navigationController else {
            print("⚠️ 警告：当前视图控制器没有导航控制器，无法替换")
            return
        }

        var stack_base_one = nav_base_one.viewControllers
        if stack_base_one.isEmpty {
            nav_base_one.pushViewController(viewController_base_one, animated: animated_base_one)
        } else {
            stack_base_one[stack_base_one.count - 1] = viewController_base_one
            nav_base_one.setViewControllers(stack_base_one, animated: animated_base_one)
        }
    }

    // MARK: - 通用导航方法

    /// 按指定方式跳转；未指定包装方式时，模态展示默认包装导航控制器。
    /// 推入或替换后立即回调，模态展示完成后回调。
    static func navigateToViewController_base_one(
        viewController_base_one: UIViewController,
        style_base_one: NavigationStyle_base_one,
        wrapInNavigation_base_one: Bool? = nil,
        animated_base_one: Bool = true,
        completion_base_one: (() -> Void)? = nil
    ) {
        switch style_base_one {
        case .push_base_one:
            push_base_one(to: viewController_base_one, animated: animated_base_one)
            completion_base_one?()

        case .present_base_one:
            let targetVC_base_one =
                (wrapInNavigation_base_one ?? true)
                ? UINavigationController(rootViewController: viewController_base_one)
                : viewController_base_one
            targetVC_base_one.modalPresentationStyle = .fullScreen
            present_base_one(
                viewController: targetVC_base_one, animated: animated_base_one, completion: completion_base_one)

        case .replace_base_one:
            replace_base_one(to: viewController_base_one, animated: animated_base_one)
            completion_base_one?()
        }
    }

    // MARK: - 主导航

    /// 返回有效窗口；窗口为空时记录日志并返回 nil。
    private static func validateWindow_base_one(_ window_base_one: UIWindow?) -> UIWindow? {
        guard let window_base_one else {
            print("❌ 错误：Window为空，无法设置根视图控制器")
            return nil
        }
        return window_base_one
    }

    /// 将指定窗口根页面设为主标签页；窗口为空时忽略。
    static func setRootToTabbar_base_one(window targetWindow_base_one: UIWindow?) {
        guard let window_base_one = validateWindow_base_one(targetWindow_base_one) else { return }

        let nav_base_one = UINavigationController(rootViewController: TabBar_base_one())
        nav_base_one.navigationBar.isHidden = true
        setRootViewController_base_one(viewController: nav_base_one, window: window_base_one)
    }

    /// 切换指定窗口的根页面，可选淡入淡出动画；窗口为空时忽略。
    static func setRootViewController_base_one(
        viewController viewController_base_one: UIViewController,
        window targetWindow_base_one: UIWindow?,
        animated animated_base_one: Bool = false
    ) {
        guard let window_base_one = validateWindow_base_one(targetWindow_base_one) else { return }

        let applyRoot_base_one = { window_base_one.rootViewController = viewController_base_one }
        if animated_base_one {
            UIView.transition(
                with: window_base_one, duration: 0.3, options: .transitionCrossDissolve, animations: applyRoot_base_one)
        } else {
            applyRoot_base_one()
        }
        window_base_one.makeKeyAndVisible()
    }

    /// 返回应用代理持有的窗口；代理类型不符或窗口不存在时返回 nil。
    static func getAppWindow_base_one() -> UIWindow? {
        (UIApplication.shared.delegate as? AppDelegate_base_one)?.window
    }

    /// 自动获取窗口并切换主标签页，可选透明度动画。
    static func switchToTabbar_base_one(animated animated_base_one: Bool = true) {
        let window_base_one = getAppWindow_base_one()
        setRootToTabbar_base_one(window: window_base_one)

        guard animated_base_one else { return }
        window_base_one?.alpha = 0
        UIView.animate(withDuration: 0.3) { window_base_one?.alpha = 1 }
    }

    // MARK: - 登录注册

    /// 打开登录页面。
    static func toLogin_base_one(
        style_base_one: NavigationStyle_base_one = .present_base_one,
        animated_base_one: Bool = true,
        completion_base_one: (() -> Void)? = nil
    ) {
        navigateToViewController_base_one(
            viewController_base_one: Login_base_one(), style_base_one: style_base_one,
            animated_base_one: animated_base_one,
            completion_base_one: completion_base_one)
    }

    /// 打开注册页面。
    static func toRegister_base_one(
        style_base_one: NavigationStyle_base_one = .present_base_one,
        animated_base_one: Bool = true,
        completion_base_one: (() -> Void)? = nil
    ) {
        navigateToViewController_base_one(
            viewController_base_one: Register_base_one(), style_base_one: style_base_one,
            animated_base_one: animated_base_one,
            completion_base_one: completion_base_one)
    }

    // MARK: - 首页 / 发现

    /// 打开首页。
    static func toHome_base_one(
        style_base_one: NavigationStyle_base_one = .push_base_one, animated_base_one: Bool = true
    ) {
        navigateToViewController_base_one(
            viewController_base_one: Home_base_one(), style_base_one: style_base_one,
            animated_base_one: animated_base_one)
    }

    /// 打开发现页面。
    static func toDiscover_base_one(
        style_base_one: NavigationStyle_base_one = .push_base_one, animated_base_one: Bool = true
    ) {
        navigateToViewController_base_one(
            viewController_base_one: Discover_base_one(), style_base_one: style_base_one,
            animated_base_one: animated_base_one)
    }

    /// 打开指定帖子的详情页面。
    static func toTitleDetail_base_one(
        titleModel_base_one: TitleModel_base_one,
        style_base_one: NavigationStyle_base_one = .push_base_one,
        animated_base_one: Bool = true
    ) {
        let detailVC_base_one = Detail_base_one()
        detailVC_base_one.titleModel_base_one = titleModel_base_one
        navigateToViewController_base_one(
            viewController_base_one: detailVC_base_one, style_base_one: style_base_one,
            animated_base_one: animated_base_one)
    }

    // MARK: - 发布

    /// 打开帖子发布页面。
    static func toRelease_base_one(
        style_base_one: NavigationStyle_base_one = .present_base_one,
        animated_base_one: Bool = true,
        completion_base_one: (() -> Void)? = nil
    ) {
        navigateToViewController_base_one(
            viewController_base_one: Release_base_one(), style_base_one: style_base_one,
            animated_base_one: animated_base_one,
            completion_base_one: completion_base_one)
    }

    // MARK: - 消息

    /// 打开消息列表页面。
    static func toMessageList_base_one(
        style_base_one: NavigationStyle_base_one = .push_base_one, animated_base_one: Bool = true
    ) {
        navigateToViewController_base_one(
            viewController_base_one: MessageList_base_one(), style_base_one: style_base_one,
            animated_base_one: animated_base_one)
    }

    /// 打开与指定用户的聊天页面。
    static func toMessageUser_base_one(
        with userModel_base_one: PrewUserModel_base_one,
        style_base_one: NavigationStyle_base_one = .push_base_one,
        animated_base_one: Bool = true,
        completion_base_one: (() -> Void)? = nil
    ) {
        let messageUserVC_base_one = MessageUser_base_one()
        messageUserVC_base_one.userModel_base_one = userModel_base_one
        navigateToViewController_base_one(
            viewController_base_one: messageUserVC_base_one, style_base_one: style_base_one,
            animated_base_one: animated_base_one,
            completion_base_one: completion_base_one)
    }

    // MARK: - 个人中心

    /// 打开默认个人中心页面。
    static func toMe_base_one(style_base_one: NavigationStyle_base_one = .push_base_one, animated_base_one: Bool = true)
    {
        navigateToViewController_base_one(
            viewController_base_one: Me_base_one(), style_base_one: style_base_one, animated_base_one: animated_base_one
        )
    }

    /// 打开展示指定登录用户的个人中心页面。
    static func toMe_base_one(
        with userModel_base_one: LoginUserModel_base_one,
        style_base_one: NavigationStyle_base_one = .push_base_one,
        animated_base_one: Bool = true
    ) {
        let meVC_base_one = Me_base_one()
        meVC_base_one.meModel_base_one = userModel_base_one
        navigateToViewController_base_one(
            viewController_base_one: meVC_base_one, style_base_one: style_base_one, animated_base_one: animated_base_one
        )
    }

    /// 打开指定用户的资料页面。
    static func toUserInfo_base_one(
        with userModel_base_one: PrewUserModel_base_one,
        style_base_one: NavigationStyle_base_one = .push_base_one,
        animated_base_one: Bool = true,
        completion_base_one: (() -> Void)? = nil
    ) {
        let userInfoVC_base_one = UserInfo_base_one()
        userInfoVC_base_one.userModel_base_one = userModel_base_one
        navigateToViewController_base_one(
            viewController_base_one: userInfoVC_base_one, style_base_one: style_base_one,
            animated_base_one: animated_base_one,
            completion_base_one: completion_base_one)
    }

    /// 打开个人资料编辑页面。
    static func toEditInfo_base_one(
        style_base_one: NavigationStyle_base_one = .push_base_one, animated_base_one: Bool = true
    ) {
        navigateToViewController_base_one(
            viewController_base_one: EditInfo_base_one(), style_base_one: style_base_one,
            animated_base_one: animated_base_one)
    }

    /// 打开设置页面。
    static func toSetting_base_one(
        style_base_one: NavigationStyle_base_one = .push_base_one, animated_base_one: Bool = true
    ) {
        navigateToViewController_base_one(
            viewController_base_one: Setting_base_one(), style_base_one: style_base_one,
            animated_base_one: animated_base_one)
    }
}

// MARK: - 举报拉黑后安全导航

/// 封装举报或拉黑后的安全返回，复用导航栈排除规则。
extension Navigation_base_one {

    /// 举报或拉黑后返回安全页面；模态页面先关闭，再处理来源导航栈。
    static func popToSafeStateAfterBlock_base_one(from viewController_base_one: UIViewController) {
        if let presentingVC_base_one = viewController_base_one.presentingViewController {
            viewController_base_one.dismiss(animated: true) {
                let nav_base_one =
                    (presentingVC_base_one as? UINavigationController) ?? presentingVC_base_one.navigationController
                nav_base_one.map { popStackToSafeVC_base_one(nav: $0) }
            }
        } else {
            viewController_base_one.navigationController.map { popStackToSafeVC_base_one(nav: $0) }
        }
    }

    /// 从栈顶查找安全页面，排除帖子详情、聊天和五个标签页；无匹配时返回根页面。
    /// 安全页面已位于栈顶时不执行操作。
    private static func popStackToSafeVC_base_one(nav navigationController_base_one: UINavigationController) {
        let excludedTypes_base_one: [AnyClass] = [
            Detail_base_one.self, MessageUser_base_one.self,
            Home_base_one.self, Discover_base_one.self, Release_base_one.self,
            MessageList_base_one.self, Me_base_one.self,
        ]

        if let safeVC_base_one = navigationController_base_one.viewControllers.reversed().first(where: {
            viewController_base_one in
            !excludedTypes_base_one.contains { viewController_base_one.isKind(of: $0) }
        }) {
            guard safeVC_base_one !== navigationController_base_one.topViewController else { return }
            navigationController_base_one.popToViewController(safeVC_base_one, animated: true)
        } else {
            print("⚠️ 导航堆栈中无安全 VC，已返回根视图控制器")
            navigationController_base_one.popToRootViewController(animated: true)
        }
    }
}
