import UIKit

/// 集中配置协议文字样式，保留协议助手的嵌套类型接口。
extension ProtocolHelper_base_one {
    // MARK: - 协议文本配置

    /// 协议文本、链接外观及分隔文案配置。
    struct ProtocolTextConfig_base_one {
        var textColor_base_one: UIColor = .gray
        var linkColor_base_one: UIColor = .black
        var fontSize_base_one: CGFloat = 12
        var fontWeight_base_one: UIFont.Weight = .regular
        var hasUnderline_base_one: Bool = true
        var prefixText_base_one: String = "By continuing you agree with "
        var separatorText_base_one: String = " & "

        /// 返回浅色主题的协议文字样式。
        static func light_base_one() -> ProtocolTextConfig_base_one {
            ProtocolTextConfig_base_one(
                textColor_base_one: UIColor(white: 0.2, alpha: 0.6),
                linkColor_base_one: UIColor(white: 0.2, alpha: 1.0)
            )
        }

        /// 返回深色主题的协议文字样式。
        static func dark_base_one() -> ProtocolTextConfig_base_one {
            ProtocolTextConfig_base_one(
                textColor_base_one: UIColor(white: 1.0, alpha: 0.6),
                linkColor_base_one: UIColor(white: 1.0, alpha: 1.0)
            )
        }
    }
}
