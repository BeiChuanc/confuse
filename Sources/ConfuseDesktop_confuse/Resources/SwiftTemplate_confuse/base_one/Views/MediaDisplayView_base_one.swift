import Foundation
import UIKit

// MARK: 媒体展示组件

/// 媒体展示视图，通过共享加载器渲染图片或视频封面，并提供占位状态。
class MediaDisplayView_base_one: UIView {

    // MARK: - 静态常量

    /// 渐变色配置（用于 SF Symbols 背景，按哈希值循环选取）
    private static let gradientColors_base_one: [(UIColor, UIColor)] = [
        (UIColor(hexstring_base_one: "#667eea"), UIColor(hexstring_base_one: "#764ba2")),
        (UIColor(hexstring_base_one: "#f093fb"), UIColor(hexstring_base_one: "#f5576c")),
        (UIColor(hexstring_base_one: "#4facfe"), UIColor(hexstring_base_one: "#00f2fe")),
        (UIColor(hexstring_base_one: "#43e97b"), UIColor(hexstring_base_one: "#38f9d7")),
        (UIColor(hexstring_base_one: "#fa709a"), UIColor(hexstring_base_one: "#fee140")),
    ]

    /// 占位符渐变色
    private static let placeholderGradientColors_base_one: [CGColor] = [
        UIColor(hexstring_base_one: "#667eea", alpha_base_one: 0.3).cgColor,
        UIColor(hexstring_base_one: "#764ba2", alpha_base_one: 0.3).cgColor,
    ]

    // MARK: - UI组件

    private let imageView_base_one: UIImageView = {
        let view_base_one = UIImageView()
        view_base_one.contentMode = .scaleAspectFill
        view_base_one.clipsToBounds = true
        view_base_one.backgroundColor = UIColor(hexstring_base_one: "#F7FAFC")
        view_base_one.isUserInteractionEnabled = true
        return view_base_one
    }()

    /// 系统图标容器（不拦截触摸）
    private let iconContainerView_base_one: UIView = {
        let view_base_one = UIView()
        view_base_one.isUserInteractionEnabled = false
        return view_base_one
    }()

    /// 视频播放遮罩
    private let playIconView_base_one: UIView = {
        let view_base_one = UIView()
        view_base_one.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        view_base_one.layer.cornerRadius = 30
        view_base_one.isHidden = true
        return view_base_one
    }()

    private let playIconImageView_base_one: UIImageView = {
        let view_base_one = UIImageView()
        view_base_one.image = UIImage(systemName: "play.fill")
        view_base_one.tintColor = .white
        view_base_one.contentMode = .scaleAspectFit
        return view_base_one
    }()

    /// 无媒体时的占位图标
    private let placeholderIconView_base_one: UIImageView = {
        let view_base_one = UIImageView()
        view_base_one.image = UIImage(systemName: "photo.on.rectangle.angled")
        view_base_one.tintColor = UIColor(hexstring_base_one: "#A0AEC0")
        view_base_one.contentMode = .scaleAspectFit
        return view_base_one
    }()

    // MARK: - 属性

    private var mediaType_base_one: MediaType_base_one = .none_base_one
    private let imageLoader_base_one = ImageLoader_base_one()
    private var contentId_base_one = UUID()

    // MARK: - 初始化

    /// 按指定位置和尺寸创建媒体视图。
    override init(frame frame_base_one: CGRect) {
        super.init(frame: frame_base_one)
        setupUI_base_one()
    }

    /// 仅支持代码创建；归档初始化时终止运行。
    required init?(coder coder_base_one: NSCoder) {
        fatalError("不支持通过归档初始化此视图")
    }

    // MARK: - UI设置

    /// 搭建当前组件的控件层级与布局。
    private func setupUI_base_one() {
        layer.cornerRadius = 12
        clipsToBounds = true

        addSubview(imageView_base_one)
        addSubview(iconContainerView_base_one)
        addSubview(placeholderIconView_base_one)
        addSubview(playIconView_base_one)
        playIconView_base_one.addSubview(playIconImageView_base_one)

        imageView_base_one.pinEdges_base_one(to: self)
        iconContainerView_base_one.pinEdges_base_one(to: self)
        placeholderIconView_base_one.constrainSize_base_one(width_base_one: 48)
        playIconView_base_one.constrainSize_base_one(width_base_one: 60)
        playIconImageView_base_one.constrainSize_base_one(width_base_one: 28)
        NSLayoutConstraint.activate([
            placeholderIconView_base_one.centerXAnchor.constraint(equalTo: centerXAnchor),
            placeholderIconView_base_one.centerYAnchor.constraint(equalTo: centerYAnchor),
            playIconView_base_one.centerXAnchor.constraint(equalTo: centerXAnchor),
            playIconView_base_one.centerYAnchor.constraint(equalTo: centerYAnchor),
            playIconImageView_base_one.centerXAnchor.constraint(equalTo: playIconView_base_one.centerXAnchor),
            playIconImageView_base_one.centerYAnchor.constraint(equalTo: playIconView_base_one.centerYAnchor),
        ])
    }

    // MARK: - 公共方法

    /// 直接展示 UIImage（相册选图后使用，无需路径）
    func configureWithImage_base_one(image_base_one: UIImage) {
        mediaType_base_one = .image_base_one
        clearOldContent_base_one()
        imageView_base_one.image = image_base_one
        placeholderIconView_base_one.isHidden = true
        playIconView_base_one.isHidden = true
    }

    /// 按媒体路径和视频标记配置展示；路径为空时显示占位符。
    func configure_base_one(mediaPath_base_one: String?, isVideo_base_one: Bool = false) {
        clearOldContent_base_one()
        guard let path_base_one = mediaPath_base_one, !path_base_one.isEmpty else {
            showPlaceholder_base_one()
            return
        }
        mediaType_base_one = isVideo_base_one ? .video_base_one : .image_base_one
        playIconView_base_one.isHidden = !isVideo_base_one
        switch MediaResourceLoader_base_one.displaySource_base_one(path_base_one: path_base_one) {
        case .systemIcon_base_one(let image_base_one):
            loadSystemIcon_base_one(image_base_one: image_base_one, path_base_one: path_base_one)
        case .image_base_one(let image_base_one):
            loadImageSuccess_base_one(image_base_one: image_base_one)
        case .network_base_one(let url_base_one):
            loadNetworkImage_base_one(url_base_one: url_base_one)
        case .video_base_one(let url_base_one):
            generateVideoThumbnail_base_one(url_base_one: url_base_one)
        case .unavailable_base_one:
            showPlaceholder_base_one()
        }
    }

    // MARK: - 私有方法 - 媒体加载

    /// 清理旧内容（图片、渐变图层、图标子视图）
    private func clearOldContent_base_one() {
        contentId_base_one = UUID()
        imageLoader_base_one.cancel_base_one()
        imageView_base_one.image = nil
        imageView_base_one.layer.sublayers?.removeAll()
        iconContainerView_base_one.subviews.forEach { $0.removeFromSuperview() }
    }

    /// 展示 SF Symbol 图标（带哈希选色渐变背景）
    private func loadSystemIcon_base_one(image_base_one: UIImage, path_base_one: String) {
        let gradient_base_one = Self.gradientColors_base_one[
            abs(path_base_one.hashValue) % Self.gradientColors_base_one.count]
        addGradientLayer_base_one(colors_base_one: [gradient_base_one.0.cgColor, gradient_base_one.1.cgColor])

        let icon_base_one = UIImageView(image: image_base_one)
        icon_base_one.tintColor = .white
        icon_base_one.contentMode = .scaleAspectFit
        icon_base_one.alpha = 0.9
        iconContainerView_base_one.addSubview(icon_base_one)
        icon_base_one.constrainSize_base_one(width_base_one: 80)
        NSLayoutConstraint.activate([
            icon_base_one.centerXAnchor.constraint(equalTo: iconContainerView_base_one.centerXAnchor),
            icon_base_one.centerYAnchor.constraint(equalTo: iconContainerView_base_one.centerYAnchor),
        ])
        placeholderIconView_base_one.isHidden = true
    }

    /// 加载网络图片，以背景色占位，失败时显示图标。
    private func loadNetworkImage_base_one(url_base_one: URL?) {
        guard let url_base_one else {
            placeholderIconView_base_one.isHidden = false
            return
        }
        imageLoader_base_one.load_base_one(url_base_one: url_base_one) { [weak self] image_base_one in
            guard let self else { return }
            guard let image_base_one else {
                self.placeholderIconView_base_one.isHidden = false
                return
            }
            UIView.transition(with: self.imageView_base_one, duration: 0.3, options: .transitionCrossDissolve) {
                self.imageView_base_one.image = image_base_one
            }
        }
        placeholderIconView_base_one.isHidden = true
    }

    /// 图片加载成功后更新 imageView
    private func loadImageSuccess_base_one(image_base_one: UIImage) {
        imageView_base_one.image = image_base_one
        placeholderIconView_base_one.isHidden = true
    }

    /// 在 imageView 下方插入渐变图层
    private func addGradientLayer_base_one(colors_base_one: [CGColor]) {
        let layer_base_one = CAGradientLayer()
        layer_base_one.frame = bounds
        layer_base_one.colors = colors_base_one
        layer_base_one.startPoint = CGPoint(x: 0, y: 0)
        layer_base_one.endPoint = CGPoint(x: 1, y: 1)
        imageView_base_one.layer.insertSublayer(layer_base_one, at: 0)
    }

    /// 显示占位符状态（带渐变背景）
    private func showPlaceholder_base_one() {
        mediaType_base_one = .none_base_one
        placeholderIconView_base_one.isHidden = false
        playIconView_base_one.isHidden = true
        addGradientLayer_base_one(colors_base_one: Self.placeholderGradientColors_base_one)
    }

    /// 布局变化后同步圆角或渐变图层尺寸。
    override func layoutSubviews() {
        super.layoutSubviews()
        if mediaType_base_one == .none_base_one {
            imageView_base_one.layer.sublayers?.first?.frame = bounds
        }
    }

    // MARK: - 视频工具方法

    /// 通过共享加载器生成视频封面；失败时显示占位符。
    private func generateVideoThumbnail_base_one(url_base_one: URL) {
        mediaType_base_one = .video_base_one
        playIconView_base_one.isHidden = false
        let contentId_base_one = contentId_base_one
        MediaResourceLoader_base_one.thumbnail_base_one(url_base_one: url_base_one) { [weak self] image_base_one in
            guard let self, self.contentId_base_one == contentId_base_one else { return }
            if let image_base_one {
                self.loadImageSuccess_base_one(image_base_one: image_base_one)
                self.playIconView_base_one.isHidden = false
            } else {
                self.showPlaceholder_base_one()
            }
        }
    }
}
