import Foundation
import UIKit

// MARK: - 用户头像组件

/// 通过共享加载器渲染用户头像，监听用户状态通知并提供默认占位图。
class UserAvatarView_base_one: UIView {

    // MARK: - 静态常量

    /// 用户默认头像颜色数组
    static let defaultAvatarColors_base_one: [UIColor] = [
        UIColor(hexstring_base_one: "#B794F6"),
        UIColor(hexstring_base_one: "#FBB6CE"),
        UIColor(hexstring_base_one: "#63B3ED"),
        UIColor(hexstring_base_one: "#F6AD55"),
        UIColor(hexstring_base_one: "#FC8181"),
    ]

    // MARK: - UI组件

    /// 头像图片视图
    let imageView_base_one: UIImageView = {
        let imageView_base_one = UIImageView()
        imageView_base_one.contentMode = .scaleAspectFill
        imageView_base_one.clipsToBounds = true
        imageView_base_one.backgroundColor = UIColor(hexstring_base_one: "#F7FAFC")
        return imageView_base_one
    }()

    // MARK: - 属性

    var userId_base_one: Int?
    var isCurrentUser_base_one: Bool = false
    private let imageLoader_base_one = ImageLoader_base_one()

    // MARK: - 初始化

    /// 按指定位置和尺寸创建头像视图。
    override init(frame frame_base_one: CGRect) {
        super.init(frame: frame_base_one)
        setupUI_base_one()
        observeUserState_base_one()
    }

    /// 仅支持代码创建；归档初始化时终止运行。
    required init?(coder coder_base_one: NSCoder) {
        fatalError("不支持通过归档初始化此视图")
    }

    /// 布局变化后同步圆角或渐变图层尺寸。
    override func layoutSubviews() {
        super.layoutSubviews()
        // 设置圆形
        imageView_base_one.layer.cornerRadius = bounds.width / 2
    }

    // MARK: - UI设置

    /// 设置基础UI布局，子类可重写以自定义布局
    func setupUI_base_one() {
        addSubview(imageView_base_one)

        imageView_base_one.pinEdges_base_one(to: self)
    }

    /// 监听用户状态变化
    func observeUserState_base_one() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleUserStateChange_base_one),
            name: UserViewModel_base_one.userStateDidChangeNotification_base_one,
            object: nil
        )
    }

    // MARK: - 公共方法

    /// 绑定指定用户并更新头像。
    func configure_base_one(userId_base_one: Int) {
        self.userId_base_one = userId_base_one

        let currentUser_base_one = UserViewModel_base_one.shared_base_one.getCurrentUser_base_one()
        isCurrentUser_base_one = (currentUser_base_one.userId_base_one == userId_base_one)
        if isCurrentUser_base_one {
            loadCurrentUserAvatar_base_one(user_base_one: currentUser_base_one)
        } else {
            let user_base_one = UserViewModel_base_one.shared_base_one.getUserById_base_one(
                userId_base_one: userId_base_one)
            let color_base_one = Self.defaultAvatarColors_base_one[
                userId_base_one % Self.defaultAvatarColors_base_one.count]
            loadAvatar_base_one(path_base_one: user_base_one.userHead_base_one, defaultColor_base_one: color_base_one)
        }
    }

    /// 加载当前登录用户头像
    fileprivate func loadCurrentUserAvatar_base_one(user_base_one: LoginUserModel_base_one) {
        loadAvatar_base_one(
            path_base_one: user_base_one.userHead_base_one, defaultColor_base_one: Self.defaultAvatarColors_base_one[0])
    }

    /// 统一校验头像路径，缺失时使用指定颜色的默认头像。
    private func loadAvatar_base_one(path_base_one: String?, defaultColor_base_one: UIColor) {
        guard let path_base_one, !path_base_one.isEmpty else {
            setDefaultAvatar_base_one(color_base_one: defaultColor_base_one)
            return
        }
        loadAvatarFromPath_base_one(path_base_one: path_base_one, defaultColor_base_one: defaultColor_base_one)
    }

    /// 按路径显示头像；资源不可用时使用指定颜色的默认头像。
    func loadAvatarFromPath_base_one(path_base_one: String, defaultColor_base_one: UIColor) {
        imageLoader_base_one.cancel_base_one()
        switch MediaResourceLoader_base_one.avatarSource_base_one(path_base_one: path_base_one) {
        case .image_base_one(let image_base_one):
            imageView_base_one.image = image_base_one
            imageView_base_one.contentMode = .scaleAspectFill
        case .network_base_one(let url_base_one?):
            imageView_base_one.image = createPlaceholderImage_base_one(color_base_one: defaultColor_base_one)
            imageLoader_base_one.load_base_one(url_base_one: url_base_one) { [weak self] image_base_one in
                guard let self else { return }
                guard let image_base_one else {
                    self.setDefaultAvatar_base_one(color_base_one: defaultColor_base_one)
                    return
                }
                self.imageView_base_one.contentMode = .scaleAspectFill
                UIView.transition(with: self.imageView_base_one, duration: 0.2, options: .transitionCrossDissolve) {
                    self.imageView_base_one.image = image_base_one
                }
            }
        default:
            setDefaultAvatar_base_one(color_base_one: defaultColor_base_one)
        }
    }

    /// 设置默认头像（系统图标）
    func setDefaultAvatar_base_one(color_base_one: UIColor) {
        imageLoader_base_one.cancel_base_one()
        imageView_base_one.image = UIImage(systemName: "person.circle.fill")
        imageView_base_one.tintColor = color_base_one
        imageView_base_one.contentMode = .scaleAspectFit
    }

    /// 按指定颜色创建占位图片；图形上下文不可用时返回 nil。
    func createPlaceholderImage_base_one(color_base_one: UIColor) -> UIImage? {
        let size_base_one = CGSize(width: 100, height: 100)
        UIGraphicsBeginImageContextWithOptions(size_base_one, false, 0)

        // 绘制圆形背景
        color_base_one.withAlphaComponent(0.2).setFill()
        let circlePath_base_one = UIBezierPath(ovalIn: CGRect(origin: .zero, size: size_base_one))
        circlePath_base_one.fill()

        // 绘制人物图标
        if let icon_base_one = UIImage(systemName: "person.fill") {
            color_base_one.setFill()
            icon_base_one.draw(in: CGRect(x: 25, y: 25, width: 50, height: 50))
        }

        let image_base_one = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image_base_one
    }

    // MARK: - 事件处理

    /// 处理用户状态变化，子类可重写以自定义行为
    @objc func handleUserStateChange_base_one() {
        if let userId_base_one = userId_base_one {
            configure_base_one(userId_base_one: userId_base_one)
        }
    }

    // MARK: - 析构

    /// 对象销毁时移除用户状态通知观察者。
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - 登录用户头像组件

/// 登录用户头像组件，复用状态监听并提供点击回调和渐变占位图。
class CurrentUserAvatarView_base_one: UserAvatarView_base_one {

    // MARK: - 属性

    /// 点击回调
    var onTapped_base_one: (() -> Void)?

    // MARK: - 初始化

    /// 按指定位置和尺寸创建登录用户头像视图。
    override init(frame frame_base_one: CGRect) {
        super.init(frame: frame_base_one)
        loadCurrentUserAvatar_base_one()
    }

    /// 仅支持代码创建；归档初始化时终止运行。
    required init?(coder coder_base_one: NSCoder) {
        fatalError("不支持通过归档初始化此视图")
    }

    // MARK: - UI设置（重写）

    /// 搭建当前组件的控件层级与布局。
    override func setupUI_base_one() {
        super.setupUI_base_one()

        // 启用用户交互
        isUserInteractionEnabled = true
        imageView_base_one.isUserInteractionEnabled = true

        // 添加点击手势（绑定到整个头像组件，避免局部区域点击失效）
        let tapSelfGesture_base_one = UITapGestureRecognizer(target: self, action: #selector(handleTap_base_one))
        addGestureRecognizer(tapSelfGesture_base_one)
        let tapGesture_base_one = UITapGestureRecognizer(target: self, action: #selector(handleTap_base_one))
        imageView_base_one.addGestureRecognizer(tapGesture_base_one)
    }

    // MARK: - 加载头像

    /// 加载当前登录用户头像
    func loadCurrentUserAvatar_base_one() {
        let currentUser_base_one = UserViewModel_base_one.shared_base_one.getCurrentUser_base_one()
        isCurrentUser_base_one = true
        userId_base_one = currentUser_base_one.userId_base_one

        loadCurrentUserAvatar_base_one(user_base_one: currentUser_base_one)
    }

    /// 重写父类方法以返回渐变占位图片；图形上下文不可用时返回 nil。
    override func createPlaceholderImage_base_one(color_base_one: UIColor) -> UIImage? {
        let size_base_one = CGSize(width: 100, height: 100)
        UIGraphicsBeginImageContextWithOptions(size_base_one, false, 0)

        // 绘制渐变背景
        let context_base_one = UIGraphicsGetCurrentContext()
        let colors_base_one = [
            UIColor(hexstring_base_one: "#B794F6").cgColor,
            UIColor(hexstring_base_one: "#90CDF4").cgColor,
        ]
        let colorSpace_base_one = CGColorSpaceCreateDeviceRGB()
        let gradient_base_one = CGGradient(
            colorsSpace: colorSpace_base_one, colors: colors_base_one as CFArray, locations: nil)

        context_base_one?.drawLinearGradient(
            gradient_base_one!,
            start: CGPoint(x: 0, y: 0),
            end: CGPoint(x: size_base_one.width, y: size_base_one.height),
            options: []
        )

        // 绘制人物图标
        if let icon_base_one = UIImage(systemName: "person.fill") {
            UIColor.white.setFill()
            icon_base_one.draw(in: CGRect(x: 25, y: 25, width: 50, height: 50))
        }

        let image_base_one = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image_base_one
    }

    // MARK: - 事件处理

    /// 处理头像点击事件
    @objc private func handleTap_base_one() {

        // 触觉反馈
        let generator_base_one = UIImpactFeedbackGenerator(style: .light)
        generator_base_one.impactOccurred()

        // 触发回调
        onTapped_base_one?()
    }

    /// 重写用户状态变化处理（重新加载当前用户头像）
    @objc override func handleUserStateChange_base_one() {
        loadCurrentUserAvatar_base_one()
    }
}
