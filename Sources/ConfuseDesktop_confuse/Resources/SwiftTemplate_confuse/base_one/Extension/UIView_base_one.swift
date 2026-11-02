import UIKit

/// 复用原生边缘和尺寸约束，减少页面布局中的重复代码。
extension UIView {

    /// 将四边约束到目标视图，内边距默认均为零。
    func pinEdges_base_one(to view_base_one: UIView, insets_base_one: UIEdgeInsets = .zero) {
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            leadingAnchor.constraint(equalTo: view_base_one.leadingAnchor, constant: insets_base_one.left),
            trailingAnchor.constraint(equalTo: view_base_one.trailingAnchor, constant: -insets_base_one.right),
            topAnchor.constraint(equalTo: view_base_one.topAnchor, constant: insets_base_one.top),
            bottomAnchor.constraint(equalTo: view_base_one.bottomAnchor, constant: -insets_base_one.bottom),
        ])
    }

    /// 设置固定宽高，省略高度时使用正方形尺寸。
    func constrainSize_base_one(width_base_one: CGFloat, height_base_one: CGFloat? = nil) {
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: width_base_one),
            heightAnchor.constraint(equalToConstant: height_base_one ?? width_base_one),
        ])
    }
}
