import Foundation
import UIKit

// MARK: - Apple登录按钮组件

/// 封装苹果登录按钮外观和点击动画，通过回调传递登录操作。
class AppleLoginBt_base_one: UIView {

    // MARK: - 回调闭包

    /// 点击回调
    private var onTap_base_one: (() -> Void)?

    // MARK: - UI组件

    /// 容器视图
    private let containerView_base_one: UIView = {
        let view_base_one = UIView()
        view_base_one.backgroundColor = .black
        view_base_one.layer.cornerRadius = 12
        view_base_one.layer.masksToBounds = true
        return view_base_one
    }()

    /// 苹果图标
    private let appleIconView_base_one: UIImageView = {
        let imageView_base_one = UIImageView()
        imageView_base_one.image = UIImage(systemName: "apple.logo")
        imageView_base_one.tintColor = .white
        imageView_base_one.contentMode = .scaleAspectFit
        return imageView_base_one
    }()

    /// 文字标签
    private let titleLabel_base_one: UILabel = {
        let label_base_one = UILabel()
        label_base_one.text = "Continue with Apple"
        label_base_one.textColor = .white
        label_base_one.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label_base_one.textAlignment = .center
        return label_base_one
    }()

    /// 图标+文字水平居中容器
    private let contentStack_base_one: UIStackView = {
        let stack_base_one = UIStackView()
        stack_base_one.axis = .horizontal
        stack_base_one.alignment = .center
        stack_base_one.spacing = 10
        stack_base_one.isUserInteractionEnabled = false
        return stack_base_one
    }()

    // MARK: - 初始化

    /// 创建登录按钮并绑定点击回调。
    init(onTap_base_one: @escaping () -> Void) {
        self.onTap_base_one = onTap_base_one
        super.init(frame: .zero)
        setupUI_base_one()
        setupGesture_base_one()
    }

    /// 仅支持代码创建；归档初始化时终止运行。
    required init?(coder coder_base_one: NSCoder) {
        fatalError("此组件仅支持代码初始化")
    }

    // MARK: - UI设置

    /// 配置按钮布局。
    private func setupUI_base_one() {
        addSubview(containerView_base_one)
        containerView_base_one.pinEdges_base_one(to: self)
        containerView_base_one.heightAnchor.constraint(equalToConstant: 50).isActive = true
        appleIconView_base_one.constrainSize_base_one(width_base_one: 22)
        [appleIconView_base_one, titleLabel_base_one].forEach(contentStack_base_one.addArrangedSubview)
        containerView_base_one.addSubview(contentStack_base_one)
        contentStack_base_one.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            contentStack_base_one.centerXAnchor.constraint(equalTo: containerView_base_one.centerXAnchor),
            contentStack_base_one.centerYAnchor.constraint(equalTo: containerView_base_one.centerYAnchor),
        ])
    }

    /// 设置手势
    private func setupGesture_base_one() {
        let tapGesture_base_one = UITapGestureRecognizer(target: self, action: #selector(handleTap_base_one))
        containerView_base_one.addGestureRecognizer(tapGesture_base_one)
    }

    // MARK: - 事件处理

    /// 处理点击事件
    @objc private func handleTap_base_one() {
        // 添加点击动画
        UIView.animate(
            withDuration: 0.1,
            animations: {
                self.containerView_base_one.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            }
        ) { _ in
            UIView.animate(withDuration: 0.1) {
                self.containerView_base_one.transform = .identity
            }
        }

        // 调用回调
        onTap_base_one?()
    }
}
