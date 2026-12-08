import SwiftUI

/// 应用入口，创建混淆机主窗口并设置默认尺寸。
@main
struct ConfuseApp_confuse: App {
    @NSApplicationDelegateAdaptor(AppDelegate_confuse.self) private var appDelegate_confuse
    @StateObject private var accountReserveViewModel_confuse = AccountReserveViewModel_confuse()
    @StateObject private var monitoringViewModel_confuse = MonitoringViewModel_confuse()

    /// 返回应用场景。
    var body: some Scene {
        WindowGroup {
            ContentView_confuse(
                monitoringViewModel_confuse: monitoringViewModel_confuse,
                accountReserveViewModel_confuse: accountReserveViewModel_confuse
            )
            .onAppear {
                accountReserveViewModel_confuse.startMonitoring_confuse { [weak monitoringViewModel_confuse = monitoringViewModel_confuse] in
                    monitoringViewModel_confuse?.configuration_confuse.feishuWebhook_confuse ?? ""
                }
            }
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 980, height: 760)
    }
}
