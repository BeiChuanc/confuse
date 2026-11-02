import UIKit

/// 区分加载、进度和消息提示样式。
enum HUDStyle_base_one {
    case loading_base_one
    case progress_base_one
    case success_base_one
    case error_base_one
    case symbol_base_one
    case banner_base_one

    /// 返回对应样式的默认系统图标。
    var symbolName_base_one: String? {
        switch self {
        case .success_base_one: "checkmark.circle.fill"
        case .error_base_one: "xmark.circle.fill"
        case .symbol_base_one: "info.circle.fill"
        default: nil
        }
    }
}

/// 使用 UIKit 承载统一提示，保持业务层原有调用接口。
final class HUDView_base_one: UIView {
    private let panelView_base_one = UIStackView()
    private let indicator_base_one = UIActivityIndicatorView(style: .medium)
    private let symbolView_base_one = UIImageView()
    private let titleLabel_base_one = UILabel()
    private let progressView_base_one = UIProgressView(progressViewStyle: .default)
    private var style_base_one: HUDStyle_base_one = .loading_base_one

    /// 创建提示视图和内部布局。
    init(font_base_one: UIFont) {
        super.init(frame: .zero)
        autoresizingMask = [.flexibleWidth, .flexibleHeight]
        backgroundColor = .clear

        panelView_base_one.backgroundColor = .systemBackground.withAlphaComponent(0.96)
        panelView_base_one.layer.cornerRadius = 14
        panelView_base_one.axis = .vertical
        panelView_base_one.alignment = .center
        panelView_base_one.spacing = 10
        panelView_base_one.isLayoutMarginsRelativeArrangement = true
        panelView_base_one.layoutMargins = UIEdgeInsets(top: 18, left: 20, bottom: 18, right: 20)
        addSubview(panelView_base_one)

        symbolView_base_one.translatesAutoresizingMaskIntoConstraints = false
        let symbolWidth_base_one = symbolView_base_one.widthAnchor.constraint(equalToConstant: 30)
        let symbolHeight_base_one = symbolView_base_one.heightAnchor.constraint(equalToConstant: 30)
        symbolWidth_base_one.priority = .init(999)
        symbolHeight_base_one.priority = .init(999)
        NSLayoutConstraint.activate([symbolWidth_base_one, symbolHeight_base_one])
        titleLabel_base_one.font = font_base_one
        titleLabel_base_one.textColor = .label
        titleLabel_base_one.textAlignment = .center
        titleLabel_base_one.numberOfLines = 0
        progressView_base_one.translatesAutoresizingMaskIntoConstraints = false
        progressView_base_one.widthAnchor.constraint(equalToConstant: 180).isActive = true
        [indicator_base_one, symbolView_base_one, titleLabel_base_one, progressView_base_one]
            .forEach(panelView_base_one.addArrangedSubview)
    }

    /// 仅支持代码创建。
    @available(*, unavailable)
    required init?(coder coder_base_one: NSCoder) {
        fatalError("不支持从归档创建提示视图")
    }

    /// 更新提示类型、文案和进度。
    func update_base_one(
        style_base_one: HUDStyle_base_one,
        message_base_one: String?,
        progress_base_one: CGFloat,
        symbolName_base_one: String?,
        font_base_one: UIFont
    ) {
        self.style_base_one = style_base_one
        isUserInteractionEnabled = style_base_one != .banner_base_one
        titleLabel_base_one.font = font_base_one
        titleLabel_base_one.text = message_base_one
        titleLabel_base_one.isHidden = message_base_one?.isEmpty ?? true
        if style_base_one == .loading_base_one {
            indicator_base_one.startAnimating()
        } else {
            indicator_base_one.stopAnimating()
        }
        progressView_base_one.isHidden = style_base_one != .progress_base_one
        progressView_base_one.progress = Float(min(max(progress_base_one, 0), 1))
        symbolView_base_one.isHidden = style_base_one.symbolName_base_one == nil
        symbolView_base_one.image = (symbolName_base_one ?? style_base_one.symbolName_base_one)
            .flatMap { UIImage(systemName: $0) }
        symbolView_base_one.tintColor = style_base_one == .error_base_one ? .systemRed : .systemBlue
        setNeedsLayout()
    }

    /// 根据提示类型更新面板位置。
    override func layoutSubviews() {
        super.layoutSubviews()
        let width_base_one = min(320, max(0, bounds.width - 40))
        let fittingSize_base_one = CGSize(width: width_base_one, height: UIView.noIntrinsicMetric)
        let height_base_one = panelView_base_one.systemLayoutSizeFitting(
            fittingSize_base_one,
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        ).height
        let x_base_one = (bounds.width - width_base_one) / 2
        let y_base_one =
            style_base_one == .banner_base_one
            ? safeAreaInsets.top + 12
            : (bounds.height - height_base_one) / 2
        panelView_base_one.frame = CGRect(
            x: x_base_one,
            y: max(12, y_base_one),
            width: width_base_one,
            height: height_base_one
        )
    }
}
