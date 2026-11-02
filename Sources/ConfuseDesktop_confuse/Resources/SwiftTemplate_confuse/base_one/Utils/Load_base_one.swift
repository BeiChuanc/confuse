import Foundation
import UIKit

/// 使用 UIKit 提供加载、进度、成功失败和横幅提示。
final class Load_base_one: NSObject {
    private static var hudView_base_one: HUDView_base_one?
    private static var dismissWorkItem_base_one: DispatchWorkItem?
    private static var font_base_one = UIFont.systemFont(ofSize: 16, weight: .semibold)

    /// 配置提示文字样式。
    static func setupHUDConfig_base_one(fontSize_base_one: CGFloat = 25) {
        runOnMain_base_one {
            self.font_base_one =
                UIFont(name: "AvenirNext-Medium", size: fontSize_base_one)
                ?? UIFont(name: "Helvetica Neue", size: fontSize_base_one)
                ?? UIFont.systemFont(ofSize: fontSize_base_one, weight: .semibold)
        }
    }

    /// 显示加载动画和可选文案。
    static func showLoading_base_one(message_base_one: String? = nil) {
        present_base_one(style_base_one: .loading_base_one, message_base_one: message_base_one)
    }

    /// 显示进度和可选文案。
    static func showProgress_base_one(progress_base_one: CGFloat, message_base_one: String? = nil) {
        present_base_one(
            style_base_one: .progress_base_one,
            message_base_one: message_base_one,
            progress_base_one: progress_base_one
        )
    }

    /// 移除当前提示。
    static func dismissLoading_base_one() {
        runOnMain_base_one { removeHUD_base_one() }
    }

    /// 延迟移除当前提示。
    static func dismissLoadingWithDelay_base_one(delay_base_one: TimeInterval = 0.5) {
        runOnMain_base_one { scheduleDismiss_base_one(delay_base_one: delay_base_one) }
    }

    /// 显示成功提示并延迟移除。
    static func showSuccess_base_one(
        message_base_one: String = "Success",
        image_base_one: UIImage? = nil,
        delay_base_one: TimeInterval = 1.5
    ) {
        present_base_one(
            style_base_one: .success_base_one,
            message_base_one: message_base_one,
            delay_base_one: delay_base_one
        )
    }

    /// 显示错误提示并延迟移除。
    static func showError_base_one(
        message_base_one: String = "Error",
        image_base_one: UIImage? = nil,
        delay_base_one: TimeInterval = 2.0
    ) {
        present_base_one(
            style_base_one: .error_base_one,
            message_base_one: message_base_one,
            delay_base_one: delay_base_one
        )
    }

    /// 显示普通文字提示。
    static func showMessage_base_one(message_base_one: String, delay_base_one: TimeInterval = 1.5) {
        showBanner_base_one(message_base_one: message_base_one, delay_base_one: delay_base_one)
    }

    /// 显示普通文字提示，图片参数仅为兼容旧调用。
    static func showMessageWithImage_base_one(
        message_base_one: String,
        image_base_one: UIImage,
        delay_base_one: TimeInterval = 1.5
    ) {
        showMessage_base_one(message_base_one: message_base_one, delay_base_one: delay_base_one)
    }

    /// 显示系统图标和文字提示。
    static func showMessageWithSymbol_base_one(
        message_base_one: String,
        symbolName_base_one: String,
        delay_base_one: TimeInterval = 1.5
    ) {
        present_base_one(
            style_base_one: .symbol_base_one,
            message_base_one: message_base_one,
            symbolName_base_one: symbolName_base_one,
            delay_base_one: delay_base_one
        )
    }

    /// 显示警告提示。
    static func showWarning_base_one(message_base_one: String, delay_base_one: TimeInterval = 2.0) {
        showMessageWithSymbol_base_one(
            message_base_one: message_base_one,
            symbolName_base_one: "exclamationmark.triangle.fill",
            delay_base_one: delay_base_one
        )
    }

    /// 显示信息提示。
    static func showInfo_base_one(message_base_one: String, delay_base_one: TimeInterval = 1.5) {
        showMessageWithSymbol_base_one(
            message_base_one: message_base_one,
            symbolName_base_one: "info.circle.fill",
            delay_base_one: delay_base_one
        )
    }

    /// 显示带标题的顶部横幅。
    static func showBanner_base_one(
        title_base_one: String = "",
        message_base_one: String,
        delay_base_one: TimeInterval = 2.0
    ) {
        let messageWithTitle_base_one =
            title_base_one.isEmpty
            ? message_base_one
            : "\(title_base_one)\n\(message_base_one)"
        present_base_one(
            style_base_one: .banner_base_one,
            message_base_one: messageWithTitle_base_one,
            delay_base_one: delay_base_one
        )
    }

    /// 移除所有提示。
    static func removeAll_base_one() {
        dismissLoading_base_one()
    }
}

private extension Load_base_one {
    /// 在主线程执行界面操作。
    static func runOnMain_base_one(_ action_base_one: @escaping () -> Void) {
        if Thread.isMainThread {
            action_base_one()
        } else {
            DispatchQueue.main.async(execute: action_base_one)
        }
    }

    /// 创建或更新提示界面。
    static func present_base_one(
        style_base_one: HUDStyle_base_one,
        message_base_one: String?,
        progress_base_one: CGFloat = 0,
        symbolName_base_one: String? = nil,
        delay_base_one: TimeInterval? = nil
    ) {
        runOnMain_base_one {
            guard let window_base_one = self.hostWindow_base_one() else { return }
            let hudView_base_one = self.hudView_base_one ?? HUDView_base_one(font_base_one: self.font_base_one)
            if hudView_base_one.superview !== window_base_one {
                hudView_base_one.removeFromSuperview()
                hudView_base_one.frame = window_base_one.bounds
                window_base_one.addSubview(hudView_base_one)
            }
            self.hudView_base_one = hudView_base_one
            hudView_base_one.update_base_one(
                style_base_one: style_base_one,
                message_base_one: message_base_one,
                progress_base_one: progress_base_one,
                symbolName_base_one: symbolName_base_one,
                font_base_one: self.font_base_one
            )
            self.scheduleDismiss_base_one(delay_base_one: delay_base_one)
        }
    }

    /// 查找当前应用窗口。
    static func hostWindow_base_one() -> UIWindow? {
        let windows_base_one = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        return windows_base_one.first(where: \.isKeyWindow)
            ?? windows_base_one.first { !$0.isHidden }
            ?? Navigation_base_one.getAppWindow_base_one()
    }

    /// 替换关闭定时；延迟为空时只取消旧任务。
    static func scheduleDismiss_base_one(delay_base_one: TimeInterval?) {
        dismissWorkItem_base_one?.cancel()
        dismissWorkItem_base_one = nil
        guard let delay_base_one else { return }
        let workItem_base_one = DispatchWorkItem { removeHUD_base_one() }
        dismissWorkItem_base_one = workItem_base_one
        DispatchQueue.main.asyncAfter(
            deadline: .now() + max(0, delay_base_one),
            execute: workItem_base_one
        )
    }

    /// 移除提示视图并释放引用。
    static func removeHUD_base_one() {
        scheduleDismiss_base_one(delay_base_one: nil)
        hudView_base_one?.removeFromSuperview()
        hudView_base_one = nil
    }
}
