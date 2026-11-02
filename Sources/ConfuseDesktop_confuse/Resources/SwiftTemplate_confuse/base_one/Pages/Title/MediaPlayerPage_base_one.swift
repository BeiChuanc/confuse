import UIKit
import AVFoundation

// MARK: - 全屏媒体浏览页

/// 全屏展示图片或视频，支持缩放、播放控制及下滑关闭。
class MediaPlayerPage_base_one: UIViewController {

    // MARK: - 对外属性

    /// 媒体路径（支持 Assets 名 / https URL / Documents 文件名 / Bundle 资源名）
    var mediaPath_base_one: String?

    /// 是否强制当作视频处理（false 时由加载流程自动检测）
    var isVideo_base_one: Bool = false

    // MARK: - 私有属性

    /// 当前实际媒体类型（加载后确定）
    private var resolvedType_base_one: MediaType_base_one = .none_base_one

    /// 避免关闭动画重复执行的状态标记
    private var isDismissing_base_one = false
    /// 图片原始尺寸（缩放布局用）
    private var imageSize_base_one: CGSize = .zero
    private let imageLoader_base_one = ImageLoader_base_one()

    // MARK: - AVPlayer（视频）

    private let playback_base_one = MediaPlaybackController_base_one()
    private var playerLayer_base_one: AVPlayerLayer?

    // MARK: - UI：黑色背景

    private let backgroundView_base_one: UIView = {
        let view_base_one = UIView()
        view_base_one.backgroundColor = .black
        return view_base_one
    }()

    // MARK: - UI：图片模式

    private let scrollView_base_one: UIScrollView = {
        let scrollView_base_one = UIScrollView()
        scrollView_base_one.showsVerticalScrollIndicator = false
        scrollView_base_one.showsHorizontalScrollIndicator = false
        scrollView_base_one.contentInsetAdjustmentBehavior = .never
        scrollView_base_one.bouncesZoom = true
        scrollView_base_one.minimumZoomScale = 1.0
        scrollView_base_one.maximumZoomScale = 4.0
        scrollView_base_one.backgroundColor = .clear
        return scrollView_base_one
    }()

    private let imageView_base_one: UIImageView = {
        let imageView_base_one = UIImageView()
        imageView_base_one.contentMode = .scaleAspectFit
        imageView_base_one.clipsToBounds = true
        imageView_base_one.backgroundColor = .clear
        return imageView_base_one
    }()

    // MARK: - UI：视频模式

    /// 视频渲染容器（AVPlayerLayer 附着此 View）
    private let videoContainerView_base_one: UIView = {
        let view_base_one = UIView()
        view_base_one.backgroundColor = .black
        view_base_one.isHidden = true
        return view_base_one
    }()

    /// 播放/暂停中央大按钮（覆盖在视频上）
    private let playPauseButton_base_one: UIButton = {
        let button_base_one = UIButton(type: .custom)
        let cfg_base_one = UIImage.SymbolConfiguration(pointSize: 36, weight: .bold)
        button_base_one.setImage(UIImage(systemName: "play.circle.fill", withConfiguration: cfg_base_one), for: .normal)
        button_base_one.setImage(
            UIImage(systemName: "pause.circle.fill", withConfiguration: cfg_base_one), for: .selected)
        button_base_one.tintColor = .white
        button_base_one.backgroundColor = UIColor.black.withAlphaComponent(0.35)
        button_base_one.layer.cornerRadius = 40
        button_base_one.alpha = 0  // 初始隐藏，加载完成后淡入
        return button_base_one
    }()

    /// 底部进度条背景
    private let progressBg_base_one: UIView = {
        let view_base_one = UIView()
        view_base_one.backgroundColor = UIColor.white.withAlphaComponent(0.25)
        view_base_one.layer.cornerRadius = 2
        view_base_one.isHidden = true
        return view_base_one
    }()

    /// 底部进度条前景
    private let progressFill_base_one: UIView = {
        let view_base_one = UIView()
        view_base_one.backgroundColor = .white
        view_base_one.layer.cornerRadius = 2
        return view_base_one
    }()

    /// 进度条宽度约束（实时更新）
    private var progressWidthCon_base_one: NSLayoutConstraint?
    private var topBarHeightCon_base_one: NSLayoutConstraint?

    // MARK: - UI：共用

    private let loadingIndicator_base_one: UIActivityIndicatorView = {
        let indicator_base_one = UIActivityIndicatorView(style: .large)
        indicator_base_one.color = .white
        indicator_base_one.hidesWhenStopped = true
        return indicator_base_one
    }()

    private let topBar_base_one: UIView = {
        let view_base_one = UIView()
        view_base_one.backgroundColor = UIColor.black.withAlphaComponent(0.35)
        return view_base_one
    }()

    private let closeButton_base_one: UIButton = {
        let button_base_one = UIButton(type: .custom)
        let cfg_base_one = UIImage.SymbolConfiguration(pointSize: 15, weight: .bold)
        button_base_one.setImage(UIImage(systemName: "xmark", withConfiguration: cfg_base_one), for: .normal)
        button_base_one.tintColor = .white
        button_base_one.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        button_base_one.layer.cornerRadius = 18
        button_base_one.layer.borderWidth = 1
        button_base_one.layer.borderColor = UIColor.white.withAlphaComponent(0.25).cgColor
        return button_base_one
    }()

    private let mediaTypeLabel_base_one: UILabel = {
        let label_base_one = UILabel()
        label_base_one.font = .systemFont(ofSize: 12, weight: .semibold)
        label_base_one.textColor = UIColor.white.withAlphaComponent(0.75)
        label_base_one.textAlignment = .center
        return label_base_one
    }()

    private let bottomHint_base_one: UILabel = {
        let label_base_one = UILabel()
        label_base_one.text = "Swipe down to close"
        label_base_one.font = .systemFont(ofSize: 11, weight: .regular)
        label_base_one.textColor = UIColor.white.withAlphaComponent(0.45)
        label_base_one.textAlignment = .center
        return label_base_one
    }()

    // MARK: - 生命周期

    /// 首次加载页面时搭建界面、绑定交互和状态通知。
    override func viewDidLoad() {
        super.viewDidLoad()
        buildUI_base_one()
        buildConstraints_base_one()
        bindGestures_base_one()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(renderPlaybackState_base_one),
            name: MediaPlaybackController_base_one.stateDidChange_base_one,
            object: playback_base_one
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handlePlaybackFailure_base_one),
            name: MediaPlaybackController_base_one.failureDidOccur_base_one,
            object: playback_base_one
        )
        loadMedia_base_one()
    }

    /// 页面即将出现时设置进入动画的初始状态。
    override func viewWillAppear(_ animated_base_one: Bool) {
        super.viewWillAppear(animated_base_one)
        // 进场前预设透明，由 viewDidAppear 统一淡入，避免与系统转场动画叠加导致闪烁
        view.alpha = 0
    }

    /// 页面显示后启动原有动画或会话流程。
    override func viewDidAppear(_ animated_base_one: Bool) {
        super.viewDidAppear(animated_base_one)
        UIView.animate(withDuration: 0.25) { self.view.alpha = 1 }
    }

    /// 页面消失后释放不再使用的播放资源。
    override func viewDidDisappear(_ animated_base_one: Bool) {
        super.viewDidDisappear(animated_base_one)
        imageLoader_base_one.cancel_base_one()
        cleanupPlayer_base_one()
    }

    /// 对象销毁时释放计时器、播放器或状态通知观察者。
    deinit {
        cleanupPlayer_base_one()
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - UI 搭建

    /// 创建并组织媒体浏览页的图片、视频及通用控件。
    private func buildUI_base_one() {
        view.backgroundColor = .black

        [
            backgroundView_base_one, scrollView_base_one, videoContainerView_base_one,
            loadingIndicator_base_one, topBar_base_one, bottomHint_base_one,
        ].forEach(view.addSubview)
        scrollView_base_one.addSubview(imageView_base_one)
        scrollView_base_one.delegate = self
        [playPauseButton_base_one, progressBg_base_one].forEach(videoContainerView_base_one.addSubview)
        progressBg_base_one.addSubview(progressFill_base_one)
        [closeButton_base_one, mediaTypeLabel_base_one].forEach(topBar_base_one.addSubview)
    }

    /// 配置媒体浏览控件约束并保存进度宽度约束。
    private func buildConstraints_base_one() {
        [
            progressBg_base_one, progressFill_base_one, loadingIndicator_base_one,
            topBar_base_one, mediaTypeLabel_base_one, bottomHint_base_one,
        ].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
        backgroundView_base_one.pinEdges_base_one(to: view)
        scrollView_base_one.pinEdges_base_one(to: view)
        videoContainerView_base_one.pinEdges_base_one(to: view)
        playPauseButton_base_one.constrainSize_base_one(width_base_one: 80)
        closeButton_base_one.constrainSize_base_one(width_base_one: 36)
        NSLayoutConstraint.activate([
            playPauseButton_base_one.centerXAnchor.constraint(equalTo: videoContainerView_base_one.centerXAnchor),
            playPauseButton_base_one.centerYAnchor.constraint(equalTo: videoContainerView_base_one.centerYAnchor),
            progressBg_base_one.leadingAnchor.constraint(
                equalTo: videoContainerView_base_one.leadingAnchor, constant: 20),
            progressBg_base_one.trailingAnchor.constraint(
                equalTo: videoContainerView_base_one.trailingAnchor, constant: -20),
            progressBg_base_one.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -60),
            progressBg_base_one.heightAnchor.constraint(equalToConstant: 4),
            progressFill_base_one.leadingAnchor.constraint(equalTo: progressBg_base_one.leadingAnchor),
            progressFill_base_one.topAnchor.constraint(equalTo: progressBg_base_one.topAnchor),
            progressFill_base_one.bottomAnchor.constraint(equalTo: progressBg_base_one.bottomAnchor),
            loadingIndicator_base_one.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator_base_one.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            topBar_base_one.topAnchor.constraint(equalTo: view.topAnchor),
            topBar_base_one.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topBar_base_one.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            closeButton_base_one.trailingAnchor.constraint(equalTo: topBar_base_one.trailingAnchor, constant: -20),
            closeButton_base_one.bottomAnchor.constraint(equalTo: topBar_base_one.bottomAnchor, constant: -12),
            mediaTypeLabel_base_one.centerXAnchor.constraint(equalTo: topBar_base_one.centerXAnchor),
            mediaTypeLabel_base_one.bottomAnchor.constraint(equalTo: topBar_base_one.bottomAnchor, constant: -14),
            bottomHint_base_one.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            bottomHint_base_one.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
        ])
        imageView_base_one.frame = view.bounds
        progressWidthCon_base_one = progressFill_base_one.widthAnchor.constraint(equalToConstant: 0)
        progressWidthCon_base_one?.isActive = true
        topBarHeightCon_base_one = topBar_base_one.heightAnchor.constraint(
            equalToConstant: view.safeAreaInsets.top + 58)
        topBarHeightCon_base_one?.isActive = true
    }

    /// 布局变化后同步安全区、视频图层和图片尺寸。
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        topBarHeightCon_base_one?.constant = view.safeAreaInsets.top + 58
        playerLayer_base_one?.frame = videoContainerView_base_one.bounds
        updateImageLayout_base_one()
    }

    // MARK: - 手势

    /// 绑定图片缩放、点击、下拉关闭和播放按钮事件。
    private func bindGestures_base_one() {
        // 双击缩放（图片）
        let doubleTap_base_one = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap_base_one(_:)))
        doubleTap_base_one.numberOfTapsRequired = 2
        scrollView_base_one.addGestureRecognizer(doubleTap_base_one)

        // 单击关闭 / 视频播放切换
        let singleTap_base_one = UITapGestureRecognizer(target: self, action: #selector(handleSingleTap_base_one))
        singleTap_base_one.numberOfTapsRequired = 1
        singleTap_base_one.require(toFail: doubleTap_base_one)
        scrollView_base_one.addGestureRecognizer(singleTap_base_one)

        // 视频区单击切换播放/暂停
        let videoTap_base_one = UITapGestureRecognizer(target: self, action: #selector(handleVideoTap_base_one))
        videoContainerView_base_one.addGestureRecognizer(videoTap_base_one)

        // 下滑关闭
        let pan_base_one = UIPanGestureRecognizer(target: self, action: #selector(handlePan_base_one(_:)))
        pan_base_one.delegate = self
        view.addGestureRecognizer(pan_base_one)

        // 播放/暂停按钮
        playPauseButton_base_one.addTarget(self, action: #selector(togglePlayPause_base_one), for: .touchUpInside)
        closeButton_base_one.addTarget(self, action: #selector(closeTapped_base_one), for: .touchUpInside)
    }

    // MARK: - 媒体加载

    /// 解析媒体路径并渲染对应的图片或视频。
    private func loadMedia_base_one() {
        guard let path_base_one = mediaPath_base_one, !path_base_one.isEmpty else {
            showEmpty_base_one()
            return
        }
        loadingIndicator_base_one.startAnimating()
        switch MediaResourceLoader_base_one.fullScreenSource_base_one(path_base_one: path_base_one) {
        case .video_base_one(let url_base_one):
            setupVideoPlayer_base_one(url_base_one: url_base_one)
        case .systemIcon_base_one(let image_base_one), .image_base_one(let image_base_one):
            resolvedType_base_one = .image_base_one
            applyImage_base_one(image_base_one)
        case .network_base_one(let url_base_one):
            resolvedType_base_one = .image_base_one
            guard let url_base_one else { showEmpty_base_one(); return }
            imageLoader_base_one.load_base_one(url_base_one: url_base_one) { [weak self] image_base_one in
                guard let self else { return }
                self.loadingIndicator_base_one.stopAnimating()
                if let image_base_one {
                    UIView.transition(with: self.imageView_base_one, duration: 0.3, options: .transitionCrossDissolve) {
                        self.imageView_base_one.image = image_base_one
                    }
                    self.onImageLoaded_base_one(image_base_one)
                } else {
                    self.showEmpty_base_one()
                }
            }
        case .unavailable_base_one:
            resolvedType_base_one = .image_base_one
            showEmpty_base_one()
        }
    }

    // MARK: - 视频播放器

    /// 初始化并启动 AVPlayer
    private func setupVideoPlayer_base_one(url_base_one: URL) {
        resolvedType_base_one = .video_base_one

        // 切换到视频容器
        scrollView_base_one.isHidden = true
        videoContainerView_base_one.isHidden = false
        progressBg_base_one.isHidden = false

        mediaTypeLabel_base_one.text = "Video"

        let player_base_one = playback_base_one.prepare_base_one(url_base_one: url_base_one)
        let layer_base_one = AVPlayerLayer(player: player_base_one)
        layer_base_one.videoGravity = .resizeAspect
        layer_base_one.frame = videoContainerView_base_one.bounds
        layer_base_one.backgroundColor = UIColor.black.cgColor
        videoContainerView_base_one.layer.insertSublayer(layer_base_one, at: 0)
        playerLayer_base_one = layer_base_one

        loadingIndicator_base_one.stopAnimating()
        playback_base_one.play_base_one()
        UIView.animate(withDuration: 0.3) { self.playPauseButton_base_one.alpha = 1 }
    }

    /// 将播放器通知中的状态更新到播放按钮和进度条。
    @objc private func renderPlaybackState_base_one() {
        playPauseButton_base_one.isSelected = playback_base_one.isPlaying_base_one
        progressWidthCon_base_one?.constant =
            progressBg_base_one.bounds.width * CGFloat(playback_base_one.progress_base_one)
    }

    /// 响应播放器失败事件，保持每次失败回调只更新一次空状态。
    @objc private func handlePlaybackFailure_base_one() {
        showEmpty_base_one()
    }

    /// 清理播放资源及界面持有的渲染图层。
    private func cleanupPlayer_base_one() {
        playback_base_one.cleanup_base_one()
        playerLayer_base_one?.removeFromSuperlayer()
        playerLayer_base_one = nil
    }

    // MARK: - 图片辅助

    /// 将已加载图片应用到视图并刷新原始尺寸和布局。
    private func applyImage_base_one(_ image_base_one: UIImage) {
        loadingIndicator_base_one.stopAnimating()
        imageView_base_one.image = image_base_one
        imageSize_base_one = image_base_one.size
        mediaTypeLabel_base_one.text = "Photo"
        updateImageLayout_base_one()
    }

    /// 网络图片加载成功后刷新媒体标签及缩放布局。
    private func onImageLoaded_base_one(_ image_base_one: UIImage) {
        imageSize_base_one = image_base_one.size
        mediaTypeLabel_base_one.text = "Photo"
        updateImageLayout_base_one()
    }

    /// 停止加载提示并展示原有资源不可用图标。
    private func showEmpty_base_one() {
        loadingIndicator_base_one.stopAnimating()
        imageView_base_one.image = UIImage(systemName: "photo.slash")
        imageView_base_one.tintColor = UIColor.white.withAlphaComponent(0.4)
        imageView_base_one.contentMode = .center
    }

    /// 按图片原始比例计算显示区域并重置缩放比例。
    private func updateImageLayout_base_one() {
        guard imageSize_base_one != .zero else {
            imageView_base_one.frame = view.bounds
            scrollView_base_one.contentSize = view.bounds.size
            return
        }
        let screenW_base_one = view.bounds.width
        let screenH_base_one = view.bounds.height
        let ratio_base_one = imageSize_base_one.height / imageSize_base_one.width
        let imgH_base_one = screenW_base_one * ratio_base_one
        let y_base_one = max(0, (screenH_base_one - imgH_base_one) / 2)
        imageView_base_one.frame = CGRect(x: 0, y: y_base_one, width: screenW_base_one, height: imgH_base_one)
        scrollView_base_one.contentSize = CGSize(
            width: screenW_base_one,
            height: max(imgH_base_one + y_base_one * 2, screenH_base_one))
        scrollView_base_one.zoomScale = 1.0
        centerImageIfNeeded_base_one()
    }

    /// 根据滚动内容尺寸调整图片中心位置。
    private func centerImageIfNeeded_base_one() {
        let offX_base_one = max(0, (scrollView_base_one.bounds.width - scrollView_base_one.contentSize.width) / 2)
        let offY_base_one = max(0, (scrollView_base_one.bounds.height - scrollView_base_one.contentSize.height) / 2)
        imageView_base_one.center = CGPoint(
            x: scrollView_base_one.contentSize.width / 2 + offX_base_one,
            y: scrollView_base_one.contentSize.height / 2 + offY_base_one
        )
    }

    // MARK: - 手势响应

    /// 处理图片双击，在原始比例与指定放大比例间切换。
    @objc private func handleDoubleTap_base_one(_ gesture_base_one: UITapGestureRecognizer) {
        guard resolvedType_base_one == .image_base_one else { return }
        if scrollView_base_one.zoomScale > 1.0 {
            scrollView_base_one.setZoomScale(1.0, animated: true)
        } else {
            let pt_base_one = gesture_base_one.location(in: imageView_base_one)
            let rect_base_one = zoomRect_base_one(scale_base_one: 2.5, center_base_one: pt_base_one)
            scrollView_base_one.zoom(to: rect_base_one, animated: true)
        }
    }

    /// 在图片未放大时响应单击关闭页面。
    @objc private func handleSingleTap_base_one() {
        guard resolvedType_base_one != .video_base_one,
            scrollView_base_one.zoomScale <= 1.01
        else { return }
        dismissPage_base_one(velocity_base_one: 0)
    }

    /// 视频区点击：切换播放/暂停
    @objc private func handleVideoTap_base_one() {
        togglePlayPause_base_one()
    }

    /// 播放/暂停切换
    @objc private func togglePlayPause_base_one() {
        guard playback_base_one.player_base_one != nil else { return }
        playback_base_one.toggle_base_one()
        // 短暂显示后淡出按钮
        UIView.animate(withDuration: 0.2) { self.playPauseButton_base_one.alpha = 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            guard self.playback_base_one.isPlaying_base_one else { return }
            UIView.animate(withDuration: 0.4) { self.playPauseButton_base_one.alpha = 0.2 }
        }
    }

    /// 响应关闭按钮并执行页面退出动画。
    @objc private func closeTapped_base_one() {
        dismissPage_base_one(velocity_base_one: 0)
    }

    /// 根据下拉手势更新页面透明度和位移，并决定关闭或回弹。
    @objc private func handlePan_base_one(_ gesture_base_one: UIPanGestureRecognizer) {
        guard scrollView_base_one.zoomScale <= 1.01 else { return }
        let translation_base_one = gesture_base_one.translation(in: view)
        let velocity_base_one = gesture_base_one.velocity(in: view).y
        switch gesture_base_one.state {
        case .changed:
            let progress_base_one = max(0, translation_base_one.y / view.bounds.height)
            backgroundView_base_one.alpha = max(0, 1 - progress_base_one * 1.5)
            topBar_base_one.alpha = max(0, 1 - progress_base_one * 2)
            bottomHint_base_one.alpha = max(0, 1 - progress_base_one * 2)
            let activeView_base_one: UIView =
                resolvedType_base_one == .video_base_one
                ? videoContainerView_base_one : scrollView_base_one
            activeView_base_one.transform = CGAffineTransform(
                translationX: translation_base_one.x * 0.3,
                y: max(0, translation_base_one.y)
            )
        case .ended, .cancelled:
            let shouldDismiss_base_one = translation_base_one.y > view.bounds.height * 0.25 || velocity_base_one > 900
            if shouldDismiss_base_one {
                dismissPage_base_one(velocity_base_one: velocity_base_one)
            } else {
                UIView.animate(
                    withDuration: 0.3,
                    delay: 0,
                    usingSpringWithDamping: 0.85,
                    initialSpringVelocity: 0.5
                ) {
                    self.scrollView_base_one.transform = .identity
                    self.videoContainerView_base_one.transform = .identity
                    self.backgroundView_base_one.alpha = 1
                    self.topBar_base_one.alpha = 1
                    self.bottomHint_base_one.alpha = 1
                }
            }
        default: break
        }
    }

    // MARK: - 关闭页面

    /// 执行关闭动画并 dismiss（暂停视频）
    private func dismissPage_base_one(velocity_base_one: CGFloat) {
        guard !isDismissing_base_one else { return }
        isDismissing_base_one = true
        playback_base_one.pauseForDismissal_base_one()
        let duration_base_one = velocity_base_one > 1200 ? 0.2 : 0.3
        UIView.animate(
            withDuration: duration_base_one,
            animations: {
                self.view.alpha = 0
                let activeView_base_one: UIView =
                    self.resolvedType_base_one == .video_base_one
                    ? self.videoContainerView_base_one : self.scrollView_base_one
                activeView_base_one.transform = CGAffineTransform(translationX: 0, y: self.view.bounds.height)
            }
        ) { _ in
            self.dismiss(animated: false)
        }
    }

    // MARK: - 工具

    /// 根据缩放比例和点击位置计算需要放大的图片区域。
    private func zoomRect_base_one(scale_base_one: CGFloat, center_base_one: CGPoint) -> CGRect {
        let w_base_one = scrollView_base_one.bounds.width / scale_base_one
        let h_base_one = scrollView_base_one.bounds.height / scale_base_one
        return CGRect(
            x: center_base_one.x - w_base_one / 2,
            y: center_base_one.y - h_base_one / 2,
            width: w_base_one, height: h_base_one)
    }
}

// MARK: - UIScrollViewDelegate（图片缩放）

extension MediaPlayerPage_base_one: UIScrollViewDelegate {
    /// 提供滚动视图用于缩放的图片控件。
    func viewForZooming(in scrollView_base_one: UIScrollView) -> UIView? { imageView_base_one }
    /// 缩放完成一帧后重新居中图片。
    func scrollViewDidZoom(_ scrollView_base_one: UIScrollView) { centerImageIfNeeded_base_one() }
}

// MARK: - UIGestureRecognizerDelegate（下拉与缩放共存）

extension MediaPlayerPage_base_one: UIGestureRecognizerDelegate {
    /// 判断是否允许当前下拉手势与图片缩放共同工作。
    func gestureRecognizerShouldBegin(_ gestureRecognizer_base_one: UIGestureRecognizer) -> Bool {
        guard let pan_base_one = gestureRecognizer_base_one as? UIPanGestureRecognizer else { return true }
        guard scrollView_base_one.zoomScale <= 1.01 else { return false }
        let vel_base_one = pan_base_one.velocity(in: view)
        return abs(vel_base_one.y) > abs(vel_base_one.x) && vel_base_one.y > 0
    }
}
