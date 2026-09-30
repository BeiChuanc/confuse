import Foundation
import ProgressHUD
import UIKit

// MARK: 工具类

/// 统一配置提示库外观，封装加载、进度和消息提示。
final class Load_base_one: NSObject {

    // MARK: - HUD配置

    /// 按指定字号配置全局提示样式。
    static func setupHUDConfig_base_one(fontSize_base_one: CGFloat = 25) {
        ProgressHUD.fontStatus =
            UIFont(name: "AvenirNext-Medium", size: fontSize_base_one)
            ?? UIFont(name: "Helvetica Neue", size: fontSize_base_one)
            ?? UIFont.systemFont(ofSize: fontSize_base_one, weight: .semibold)

        // 设置文字颜色（深色，确保清晰可见）
        ProgressHUD.colorStatus = .label

        // 设置动画类型
        ProgressHUD.animationType = .circleStrokeSpin

        // 设置媒体大小（与字体大小成比例）
        ProgressHUD.mediaSize = 40

        // 设置HUD背景和边距，让文字有更好的展示空间
        ProgressHUD.colorBackground = .systemBackground.withAlphaComponent(0.95)
        ProgressHUD.colorHUD = .systemGray6.withAlphaComponent(0.98)
        ProgressHUD.marginSize = CGFloat(20)
    }

    // MARK: - 加载动画

    /// 显示加载动画；文案为空时仅显示动画。
    static func showLoading_base_one(message_base_one: String? = nil) {
        if let message_base_one = message_base_one, !message_base_one.isEmpty {
            ProgressHUD.animate(message_base_one)
        } else {
            ProgressHUD.animate()
        }
    }

    /// 显示指定进度和可选文案；文案为空时仅显示进度。
    static func showProgress_base_one(
        progress_base_one: CGFloat,
        message_base_one: String? = nil
    ) {
        if let message_base_one = message_base_one, !message_base_one.isEmpty {
            ProgressHUD.progress(message_base_one, progress_base_one)
        } else {
            ProgressHUD.progress(progress_base_one)
        }
    }

    /// 取消加载动画
    static func dismissLoading_base_one() {
        ProgressHUD.dismiss()
    }

    /// 按指定秒数在主线程延迟关闭加载动画。
    static func dismissLoadingWithDelay_base_one(delay_base_one: TimeInterval = 0.5) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay_base_one) {
            ProgressHUD.dismiss()
        }
    }

    // MARK: - 成功提示

    /// 显示成功提示并延迟关闭；图片参数仅用于兼容。
    static func showSuccess_base_one(
        message_base_one: String = "Success",
        image_base_one: UIImage? = nil,
        delay_base_one: TimeInterval = 1.5
    ) {
        ProgressHUD.succeed(message_base_one)
        dismissLoadingWithDelay_base_one(delay_base_one: delay_base_one)
    }

    // MARK: - 错误提示

    /// 显示错误提示并延迟关闭；图片参数仅用于兼容。
    static func showError_base_one(
        message_base_one: String = "Error",
        image_base_one: UIImage? = nil,
        delay_base_one: TimeInterval = 2.0
    ) {
        ProgressHUD.failed(message_base_one)
        dismissLoadingWithDelay_base_one(delay_base_one: delay_base_one)
    }

    // MARK: - 普通提示

    /// 按指定时长显示文字横幅。
    static func showMessage_base_one(
        message_base_one: String,
        delay_base_one: TimeInterval = 1.5
    ) {
        ProgressHUD.banner("", message_base_one, delay: delay_base_one)
    }

    /// 按指定时长显示文字横幅；保留图片参数但不使用。
    static func showMessageWithImage_base_one(
        message_base_one: String,
        image_base_one: UIImage,
        delay_base_one: TimeInterval = 1.5
    ) {
        showMessage_base_one(message_base_one: message_base_one, delay_base_one: delay_base_one)
    }

    /// 显示指定系统符号和文案，延迟关闭。
    static func showMessageWithSymbol_base_one(
        message_base_one: String,
        symbolName_base_one: String,
        delay_base_one: TimeInterval = 1.5
    ) {
        ProgressHUD.symbol(message_base_one, name: symbolName_base_one)
        dismissLoadingWithDelay_base_one(delay_base_one: delay_base_one)
    }

    // MARK: - 特殊提示

    /// 显示警告提示并延迟关闭。
    static func showWarning_base_one(
        message_base_one: String,
        delay_base_one: TimeInterval = 2.0
    ) {
        showMessageWithSymbol_base_one(
            message_base_one: message_base_one,
            symbolName_base_one: "exclamationmark.triangle.fill",
            delay_base_one: delay_base_one
        )
    }

    /// 显示信息提示并延迟关闭。
    static func showInfo_base_one(
        message_base_one: String,
        delay_base_one: TimeInterval = 1.5
    ) {
        showMessageWithSymbol_base_one(
            message_base_one: message_base_one,
            symbolName_base_one: "info.circle.fill",
            delay_base_one: delay_base_one
        )
    }

    // MARK: - 横幅提示

    /// 按指定时长显示含标题和文案的顶部横幅。
    static func showBanner_base_one(
        title_base_one: String = "",
        message_base_one: String,
        delay_base_one: TimeInterval = 2.0
    ) {
        ProgressHUD.banner(title_base_one, message_base_one, delay: delay_base_one)
    }

    // MARK: - 实用工具方法

    /// 移除所有加载提示。
    static func removeAll_base_one() {
        ProgressHUD.remove()
    }
}
