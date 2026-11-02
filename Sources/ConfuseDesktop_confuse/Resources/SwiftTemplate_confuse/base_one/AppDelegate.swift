import UIKit

/// 应用启动入口，初始化提示、业务状态并设置根页面。
@main
class AppDelegate_base_one: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    /// 配置应用基础组件与业务状态，并设置根页面。
    func application(
        _ application_base_one: UIApplication,
        didFinishLaunchingWithOptions launchOptions_base_one: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        // 配置HUD全局样式
        Load_base_one.setupHUDConfig_base_one(fontSize_base_one: 16)

        // 初始化本地数据
        LocalData_base_one.shared_base_one.initData_base_one()

        // 启动交易监听，处理挂起或应用外完成的购买
        _ = Subscribe_base_one.shared_base_one

        // 初始化用户模块
        Task { @MainActor in
            UserViewModel_base_one.shared_base_one.initUser_base_one()
        }

        // 初始化帖子模块
        Task { @MainActor in
            TitleViewModel_base_one.shared_base_one.initPosts_base_one()
        }

        // 设置窗口
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.backgroundColor = .clear
        Navigation_base_one.setRootToTabbar_base_one(window: window)

        return true
    }

}
