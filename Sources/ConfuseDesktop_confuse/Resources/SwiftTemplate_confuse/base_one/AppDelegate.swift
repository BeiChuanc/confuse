import UIKit
import IQKeyboardManager

/// 应用启动入口，配置键盘、提示组件和各业务模块，并交由导航管理器设置根页面。
@main
class AppDelegate_base_one: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    /// 配置应用基础组件与业务状态，并设置根页面。
    func application(
        _ application_base_one: UIApplication,
        didFinishLaunchingWithOptions launchOptions_base_one: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        // 初始化键盘管理器
        IQKeyboardManager.shared().isEnabled = true
        IQKeyboardManager.shared().shouldResignOnTouchOutside = true

        // 配置HUD全局样式
        Load_base_one.setupHUDConfig_base_one(fontSize_base_one: 16)

        // 初始化本地数据
        LocalData_base_one.shared_base_one.initData_base_one()

        // 初始化用户模块
        Task { @MainActor in
            UserViewModel_base_one.shared_base_one.initUser_base_one()
        }

        // 初始化帖子模块
        Task { @MainActor in
            TitleViewModel_base_one.shared_base_one.initPosts_base_one()
        }

        // 初始化消息模块
        Task { @MainActor in
            MessageViewModel_base_one.shared_base_one.initChat_base_one()
        }

        // 设置窗口
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.backgroundColor = .clear
        Navigation_base_one.setRootToTabbar_base_one(window: window)

        return true
    }

}
