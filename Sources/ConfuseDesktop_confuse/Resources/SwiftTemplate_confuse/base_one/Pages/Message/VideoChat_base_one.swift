import Foundation
import UIKit
import SnapKit

// MARK: - 视频通话界面

/// 视频通话页面，展示用户与呼叫动画，并响应会话结束通知。
class VideoChat_base_one: UIViewController {

    // MARK: - 属性

    /// 通话用户
    var userModel_base_one: PrewUserModel_base_one?

    /// 同心圆细纹水波纹图层数组（由内向外排列）
    private var rippleAnimationLayers_base_one: [CAShapeLayer] = []

    /// 通话会话负责随机场景、自动挂断计时器和结束通知。
    private let callSession_base_one = VideoCallSession_base_one()

    // MARK: - UI 组件

    /// 头像容器视图（300×300，承载头像及同心圆水波纹图层）
    private let avatarContainerView_base_one: UIView = {
        let view_base_one = UIView()
        view_base_one.backgroundColor = .clear
        return view_base_one
    }()

    /// 用户头像
    private let avatarImageView_base_one: UIImageView = {
        let imageView_base_one = UIImageView()
        imageView_base_one.contentMode = .scaleAspectFill
        imageView_base_one.clipsToBounds = true
        imageView_base_one.layer.cornerRadius = 63
        imageView_base_one.layer.borderWidth = 3
        imageView_base_one.layer.borderColor = UIColor.white.withAlphaComponent(0.6).cgColor
        return imageView_base_one
    }()

    /// 用户名标签
    private let usernameLabel_base_one: UILabel = {
        let label_base_one = UILabel()
        label_base_one.textColor = .white
        label_base_one.textAlignment = .center
        label_base_one.font = UIFont.boldSystemFont(ofSize: 26)
        return label_base_one
    }()

    /// 通话状态标签
    private let statusLabel_base_one: UILabel = {
        let label_base_one = UILabel()
        label_base_one.text = "Calling..."
        label_base_one.textColor = UIColor.white.withAlphaComponent(0.6)
        label_base_one.textAlignment = .center
        label_base_one.font = UIFont.systemFont(ofSize: 16)
        return label_base_one
    }()

    /// 挂断按钮
    private let hangUpButton_base_one: UIButton = {
        let button_base_one = UIButton(type: .system)
        button_base_one.backgroundColor = UIColor(hexstring_base_one: "#BE92FD")
        button_base_one.layer.cornerRadius = 25
        button_base_one.layer.shadowColor = UIColor(hexstring_base_one: "#FF6B9D").cgColor
        button_base_one.layer.shadowOffset = CGSize(width: 0, height: 8)
        button_base_one.layer.shadowOpacity = 0.4
        button_base_one.layer.shadowRadius = 16

        let config_base_one = UIImage.SymbolConfiguration(pointSize: 32, weight: .bold)
        let image_base_one = UIImage(systemName: "phone.down.fill", withConfiguration: config_base_one)
        button_base_one.setImage(image_base_one, for: .normal)
        button_base_one.tintColor = .white

        return button_base_one
    }()

    /// 举报按钮
    private lazy var reportButton_base_one: UIButton = {
        let button_base_one = ReportDeleteHelper_base_one.createUserReportButton_base_one(
            size_base_one: 44,
            backgroundColor_base_one: UIColor.white.withAlphaComponent(0.15),
            tintColor_base_one: .white,
            withShadow_base_one: true
        )
        return button_base_one
    }()

    // MARK: - 生命周期

    /// 首次加载页面时搭建界面、绑定交互和状态通知。
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupUI_base_one()
        setupActions_base_one()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleCallEnded_base_one),
            name: VideoCallSession_base_one.didEnd_base_one,
            object: callSession_base_one
        )
        setupAnimations_base_one()
    }

    /// 页面显示后启动原有动画或会话流程。
    override func viewDidAppear(_ animated_base_one: Bool) {
        super.viewDidAppear(animated_base_one)
        startRippleAnimation_base_one()
        startSwayAnimation_base_one()
        callSession_base_one.start_base_one()
    }

    /// 页面即将离开时停止动画与自动挂断计时器。
    override func viewWillDisappear(_ animated_base_one: Bool) {
        super.viewWillDisappear(animated_base_one)
        stopAnimations_base_one()
        callSession_base_one.cancel_base_one()
    }

    /// 对象销毁时取消自动挂断计时器并移除会话通知观察者。
    deinit {
        NotificationCenter.default.removeObserver(self)
        callSession_base_one.cancel_base_one()
    }

    // MARK: - UI 设置

    /// 构建界面布局
    private func setupUI_base_one() {
        view.addSubview(avatarContainerView_base_one)
        view.addSubview(usernameLabel_base_one)
        view.addSubview(statusLabel_base_one)
        view.addSubview(hangUpButton_base_one)

        setupAvatarWithRipples_base_one()

        view.addSubview(reportButton_base_one)

        // 填充用户数据
        if let userModel_base_one = userModel_base_one {
            usernameLabel_base_one.text = userModel_base_one.userName_base_one
            if let imageName_base_one = userModel_base_one.userHead_base_one {
                avatarImageView_base_one.image = UIImage(named: imageName_base_one)
            }
        }

        setupConstraints_base_one()
    }

    /// 构建头像与同心圆水波纹图层
    private func setupAvatarWithRipples_base_one() {
        avatarContainerView_base_one.addSubview(avatarImageView_base_one)

        // 容器中心坐标（300/2 = 150）
        let center_base_one = CGPoint(x: 150, y: 150)

        // 头像半径 63，从外缘起步每隔 18pt 创建一圈细纹，共 5 圈
        let avatarRadius_base_one: CGFloat = 63
        let ringSpacing_base_one: CGFloat = 18
        let ringCount_base_one = 5

        for index_base_one in 0..<ringCount_base_one {
            let radius_base_one = avatarRadius_base_one + CGFloat(index_base_one + 1) * ringSpacing_base_one

            let rippleLayer_base_one = CAShapeLayer()
            let circlePath_base_one = UIBezierPath(
                arcCenter: center_base_one,
                radius: radius_base_one,
                startAngle: 0,
                endAngle: CGFloat.pi * 2,
                clockwise: true
            )
            rippleLayer_base_one.path = circlePath_base_one.cgPath
            rippleLayer_base_one.strokeColor = UIColor.white.withAlphaComponent(0.75).cgColor
            rippleLayer_base_one.fillColor = UIColor.clear.cgColor
            rippleLayer_base_one.lineWidth = 1.0
            rippleLayer_base_one.opacity = 0

            // 插入到头像视图层级之下
            avatarContainerView_base_one.layer.insertSublayer(rippleLayer_base_one, at: 0)
            rippleAnimationLayers_base_one.append(rippleLayer_base_one)
        }

        avatarImageView_base_one.snp.makeConstraints { constraints_base_one in
            constraints_base_one.center.equalToSuperview()
            constraints_base_one.width.height.equalTo(126)
        }
    }

    /// 设置约束
    private func setupConstraints_base_one() {
        // 头像容器：300×300，水波纹在此范围内完整展示
        avatarContainerView_base_one.snp.makeConstraints { constraints_base_one in
            constraints_base_one.centerX.equalToSuperview()
            constraints_base_one.top.equalTo(view.safeAreaLayoutGuide).offset(80)
            constraints_base_one.width.height.equalTo(300)
        }

        // 用户名
        usernameLabel_base_one.snp.makeConstraints { constraints_base_one in
            constraints_base_one.top.equalTo(avatarContainerView_base_one.snp.bottom).offset(16)
            constraints_base_one.left.right.equalToSuperview().inset(40)
        }

        // 状态标签
        statusLabel_base_one.snp.makeConstraints { constraints_base_one in
            constraints_base_one.top.equalTo(usernameLabel_base_one.snp.bottom).offset(8)
            constraints_base_one.left.right.equalToSuperview().inset(40)
        }

        // 挂断按钮
        hangUpButton_base_one.snp.makeConstraints { constraints_base_one in
            constraints_base_one.centerX.equalToSuperview()
            constraints_base_one.bottom.equalTo(view.safeAreaLayoutGuide).offset(-60)
            constraints_base_one.width.equalTo(120)
            constraints_base_one.height.equalTo(70)
        }

        // 举报按钮
        reportButton_base_one.snp.makeConstraints { constraints_base_one in
            constraints_base_one.top.equalTo(view.safeAreaLayoutGuide).offset(20)
            constraints_base_one.right.equalToSuperview().offset(-20)
            constraints_base_one.width.height.equalTo(44)
        }
    }

    /// 绑定按钮事件
    private func setupActions_base_one() {
        hangUpButton_base_one.addTarget(self, action: #selector(hangUpCall_base_one), for: .touchUpInside)
        reportButton_base_one.addTarget(self, action: #selector(reportTapped_base_one), for: .touchUpInside)
    }

    // MARK: - 动画设置

    /// 设置进场动画
    private func setupAnimations_base_one() {
        // 头像容器弹性进场
        avatarContainerView_base_one.alpha = 0
        avatarContainerView_base_one.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
        UIView.animate(withDuration: 0.6, delay: 0.2, usingSpringWithDamping: 0.7, initialSpringVelocity: 0) {
            self.avatarContainerView_base_one.alpha = 1
            self.avatarContainerView_base_one.transform = .identity
        }

        // 文字淡入
        usernameLabel_base_one.alpha = 0
        statusLabel_base_one.alpha = 0
        UIView.animate(withDuration: 0.5, delay: 0.4) {
            self.usernameLabel_base_one.alpha = 1
            self.statusLabel_base_one.alpha = 1
        }

        // 挂断按钮从下方滑入
        hangUpButton_base_one.alpha = 0
        hangUpButton_base_one.transform = CGAffineTransform(translationX: 0, y: 50)
        UIView.animate(withDuration: 0.5, delay: 0.6, usingSpringWithDamping: 0.8, initialSpringVelocity: 0) {
            self.hangUpButton_base_one.alpha = 1
            self.hangUpButton_base_one.transform = .identity
        }
    }

    /// 启动水波纹动画：由内向外依次对各圈细纹做透明度脉冲
    private func startRippleAnimation_base_one() {
        let cycleDuration_base_one: Double = 2.5
        let staggerInterval_base_one: Double = 0.5

        for (index_base_one, layer_base_one) in rippleAnimationLayers_base_one.enumerated() {
            // 透明度关键帧：快速亮起 → 缓慢消散
            let opacityAnim_base_one = CAKeyframeAnimation(keyPath: "opacity")
            opacityAnim_base_one.values = [0, 0.55, 0.22, 0]
            opacityAnim_base_one.keyTimes = [0, 0.2, 0.65, 1.0]
            opacityAnim_base_one.duration = cycleDuration_base_one
            opacityAnim_base_one.repeatCount = .infinity
            opacityAnim_base_one.beginTime = CACurrentMediaTime() + Double(index_base_one) * staggerInterval_base_one
            opacityAnim_base_one.isRemovedOnCompletion = false

            layer_base_one.add(opacityAnim_base_one, forKey: "rippleOpacity_Base_one")
        }
    }

    /// 启动挂断按钮左右摇摆动画
    private func startSwayAnimation_base_one() {
        let swayAnimation_base_one = CABasicAnimation(keyPath: "transform.rotation")
        swayAnimation_base_one.fromValue = -0.05
        swayAnimation_base_one.toValue = 0.05
        swayAnimation_base_one.duration = 0.8
        swayAnimation_base_one.autoreverses = true
        swayAnimation_base_one.repeatCount = .infinity
        swayAnimation_base_one.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        hangUpButton_base_one.layer.add(swayAnimation_base_one, forKey: "sway")
    }

    /// 停止所有图层动画
    private func stopAnimations_base_one() {
        for layer_base_one in rippleAnimationLayers_base_one {
            layer_base_one.removeAllAnimations()
        }
        hangUpButton_base_one.layer.removeAllAnimations()
    }

    // MARK: - 自动挂断

    /// 接收会话结束通知，并展示原有挂断提示。
    @objc private func handleCallEnded_base_one() {
        guard let reason_base_one = callSession_base_one.endReason_base_one else { return }
        autoHangUp_base_one(reason_base_one: reason_base_one)
    }

    /// 自动挂断并展示提示弹窗
    private func autoHangUp_base_one(reason_base_one: String) {
        callSession_base_one.cancel_base_one()
        stopAnimations_base_one()

        let alert_base_one = UIAlertController(title: nil, message: reason_base_one, preferredStyle: .alert)
        let okAction_base_one = UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            self?.dismiss(animated: true)
        }
        alert_base_one.addAction(okAction_base_one)
        present(alert_base_one, animated: true)
    }

    // MARK: - 事件处理

    /// 手动挂断通话
    @objc private func hangUpCall_base_one() {
        callSession_base_one.cancel_base_one()

        // 按钮点击缩放反馈
        UIView.animate(
            withDuration: 0.1,
            animations: {
                self.hangUpButton_base_one.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
            }
        ) { _ in
            UIView.animate(withDuration: 0.1) {
                self.hangUpButton_base_one.transform = .identity
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.dismiss(animated: true)
        }
    }

    /// 举报按钮点击：拉黑该用户并清除导航堆栈中所有与该用户相关的页面
    @objc private func reportTapped_base_one() {
        guard let userModel_base_one = userModel_base_one else { return }

        // 先取消自动挂断，避免与举报流程冲突
        callSession_base_one.cancel_base_one()

        ReportDeleteHelper_base_one.block_base_one(
            user_base_one: userModel_base_one,
            from: self
        ) { [weak self] in
            guard let self = self else { return }
            // 拉黑成功：dismiss 当前视图并清除导航栈中的相关页面
            Navigation_base_one.popToSafeStateAfterBlock_base_one(from: self)
        }
    }
}
