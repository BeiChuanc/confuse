import UIKit

/// 统一从十六进制字符串和透明度创建颜色。
extension UIColor {

    /// 去除空白和井号后按六位十六进制及指定透明度创建颜色；长度不符时返回不透明黑色。
    convenience init(hexstring_base_one: String, alpha_base_one: CGFloat = 1.0) {

        var colorString_base_one =
            hexstring_base_one
            .trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
            .uppercased()

        if colorString_base_one.hasPrefix("#") {
            colorString_base_one = String(colorString_base_one.dropFirst())
        }

        guard colorString_base_one.count == 6 else {
            self.init(red: 0.0, green: 0.0, blue: 0.0, alpha: 1.0)
            return
        }

        var rgbValue_base_one: UInt64 = 0
        Scanner(string: colorString_base_one).scanHexInt64(&rgbValue_base_one)

        let red_base_one = CGFloat((rgbValue_base_one & 0xFF0000) >> 16) / 255.0
        let green_base_one = CGFloat((rgbValue_base_one & 0x00FF00) >> 8) / 255.0
        let blue_base_one = CGFloat(rgbValue_base_one & 0x0000FF) / 255.0

        self.init(red: red_base_one, green: green_base_one, blue: blue_base_one, alpha: alpha_base_one)
    }
}
