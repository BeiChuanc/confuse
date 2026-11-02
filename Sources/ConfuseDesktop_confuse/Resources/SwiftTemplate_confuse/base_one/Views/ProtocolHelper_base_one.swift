import Foundation
import UIKit
import WebKit

// MARK: - 协议助手类

/// 统一配置协议链接并展示网页内容。
final class ProtocolHelper_base_one {

    /// 协议类型及对应网页地址。
    enum ProtocolType_base_one: String {
        case terms_base_one = "https://www.freeprivacypolicy.com/live/a7e65524-d33d-4148-be21-a3eae0e0febd"
        case privacy_base_one = "https://telegra.ph/Privacy-Policy-for-Goze-10-15"
        case eula_base_one = "https://www.freeprivacypolicy.com/live/c9c9e3e2-9aee-4549-b881-a6f43a64d113"

        /// 协议标题
        var title_base_one: String {
            switch self {
            case .terms_base_one: return "Terms of Service"
            case .privacy_base_one: return "Privacy Policy"
            case .eula_base_one: return "EULA"
            }
        }

        /// 协议网页地址。
        var url_base_one: URL { URL(string: rawValue)! }
    }

    // MARK: - 公共方法

    /// 从指定页面跳转协议网页。
    static func showProtocol_base_one(
        type_base_one: ProtocolType_base_one,
        from viewController_base_one: UIViewController
    ) {
        let vc_base_one = ProtocolViewController_base_one(type_base_one: type_base_one)
        Navigation_base_one.push_base_one(to: vc_base_one, from: viewController_base_one)
    }

    /// 按两组协议类型及样式创建可点击的富文本标签。
    static func createProtocolTextLabel_base_one(
        firstProtocol_base_one: ProtocolType_base_one = .terms_base_one,
        secondProtocol_base_one: ProtocolType_base_one = .privacy_base_one,
        config_base_one: ProtocolTextConfig_base_one = .light_base_one(),
        from viewController_base_one: UIViewController
    ) -> UILabel {
        let label_base_one = UILabel()
        label_base_one.numberOfLines = 0
        label_base_one.textAlignment = .center
        label_base_one.isUserInteractionEnabled = true

        // 共享字体（前缀、分隔符、链接均使用同一字体）
        let font_base_one = UIFont.systemFont(
            ofSize: config_base_one.fontSize_base_one, weight: config_base_one.fontWeight_base_one)

        let prefixAttrs_base_one: [NSAttributedString.Key: Any] = [
            .font: font_base_one,
            .foregroundColor: config_base_one.textColor_base_one,
        ]

        var linkAttrs_base_one: [NSAttributedString.Key: Any] = [
            .font: font_base_one,
            .foregroundColor: config_base_one.linkColor_base_one,
        ]
        if config_base_one.hasUnderline_base_one {
            linkAttrs_base_one[.underlineStyle] = NSUnderlineStyle.single.rawValue
            linkAttrs_base_one[.underlineColor] = config_base_one.linkColor_base_one
        }

        let text_base_one = NSMutableAttributedString(
            string: config_base_one.prefixText_base_one, attributes: prefixAttrs_base_one)
        let firstStart_base_one = text_base_one.length
        text_base_one.append(
            NSAttributedString(string: firstProtocol_base_one.title_base_one, attributes: linkAttrs_base_one))
        let firstRange_base_one = NSRange(
            location: firstStart_base_one, length: text_base_one.length - firstStart_base_one)
        text_base_one.append(
            NSAttributedString(string: config_base_one.separatorText_base_one, attributes: prefixAttrs_base_one))
        let secondStart_base_one = text_base_one.length
        text_base_one.append(
            NSAttributedString(string: secondProtocol_base_one.title_base_one + ".", attributes: linkAttrs_base_one))
        let secondRange_base_one = NSRange(
            location: secondStart_base_one, length: text_base_one.length - secondStart_base_one)
        label_base_one.attributedText = text_base_one

        label_base_one.addGestureRecognizer(
            ProtocolTextTapGesture_base_one(
                firstRange_base_one: firstRange_base_one, secondRange_base_one: secondRange_base_one
            ) {
                [weak viewController_base_one] isFirst_base_one in
                guard let viewController_base_one else { return }
                showProtocol_base_one(
                    type_base_one: isFirst_base_one ? firstProtocol_base_one : secondProtocol_base_one,
                    from: viewController_base_one
                )
            })
        return label_base_one
    }
}

// MARK: - 协议链接手势

/// 识别两个链接的字符区间，通过回调交由助手处理导航。
private final class ProtocolTextTapGesture_base_one: UITapGestureRecognizer {

    private let firstRange_base_one: NSRange
    private let secondRange_base_one: NSRange
    private let onTap_base_one: (Bool) -> Void

    /// 保存链接区间；回调参数为 true 时表示点击第一个链接。
    init(firstRange_base_one: NSRange, secondRange_base_one: NSRange, onTap_base_one: @escaping (Bool) -> Void) {
        self.firstRange_base_one = firstRange_base_one
        self.secondRange_base_one = secondRange_base_one
        self.onTap_base_one = onTap_base_one
        super.init(target: nil, action: nil)
        addTarget(self, action: #selector(handleTap_base_one(_:)))
    }

    /// 按文本布局匹配链接，字符区间统一使用 UTF-16 长度。
    @objc private func handleTap_base_one(_ gesture_base_one: UITapGestureRecognizer) {
        guard let label_base_one = gesture_base_one.view as? UILabel,
            let text_base_one = label_base_one.attributedText
        else { return }

        let storage_base_one = NSTextStorage(attributedString: text_base_one)
        let layout_base_one = NSLayoutManager()
        let container_base_one = NSTextContainer(size: label_base_one.bounds.size)
        container_base_one.lineFragmentPadding = 0
        container_base_one.maximumNumberOfLines = label_base_one.numberOfLines
        container_base_one.lineBreakMode = label_base_one.lineBreakMode
        layout_base_one.addTextContainer(container_base_one)
        storage_base_one.addLayoutManager(layout_base_one)

        let index_base_one = layout_base_one.characterIndex(
            for: gesture_base_one.location(in: label_base_one),
            in: container_base_one,
            fractionOfDistanceBetweenInsertionPoints: nil
        )
        if NSLocationInRange(index_base_one, firstRange_base_one) {
            onTap_base_one(true)
        } else if NSLocationInRange(index_base_one, secondRange_base_one) {
            onTap_base_one(false)
        }
    }
}

// MARK: - 协议视图控制器

/// 协议详情只负责网页展示与加载状态。
private final class ProtocolViewController_base_one: UIViewController {

    private let protocolType_base_one: ProtocolHelper_base_one.ProtocolType_base_one
    private lazy var activityIndicator_base_one = UIActivityIndicatorView(style: .large)

    /// 保存协议类型。
    init(type_base_one: ProtocolHelper_base_one.ProtocolType_base_one) {
        protocolType_base_one = type_base_one
        super.init(nibName: nil, bundle: nil)
    }

    /// 仅支持代码创建。
    required init?(coder coder_base_one: NSCoder) {
        fatalError("此组件仅支持代码初始化")
    }

    /// 配置导航栏并加载协议网页。
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        title = protocolType_base_one.title_base_one
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "arrow.left"), style: .plain, target: self,
            action: #selector(backTapped_base_one)
        )
        navigationItem.leftBarButtonItem?.tintColor = .black
        loadWebContent_base_one()
    }

    /// 展示协议页时显示导航栏。
    override func viewWillAppear(_ animated_base_one: Bool) {
        super.viewWillAppear(animated_base_one)
        navigationController?.setNavigationBarHidden(false, animated: true)
    }

    /// 创建网页与加载指示器。
    private func loadWebContent_base_one() {
        let webView_base_one = WKWebView()
        webView_base_one.navigationDelegate = self
        view.addSubview(webView_base_one)
        webView_base_one.pinEdges_base_one(to: view)

        activityIndicator_base_one.color = .gray
        activityIndicator_base_one.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(activityIndicator_base_one)
        NSLayoutConstraint.activate([
            activityIndicator_base_one.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator_base_one.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
        activityIndicator_base_one.startAnimating()
        webView_base_one.load(URLRequest(url: protocolType_base_one.url_base_one))
    }

    /// 通过导航管理器返回上一页。
    @objc private func backTapped_base_one() {
        Navigation_base_one.pop_base_one(from: self)
    }
}

// MARK: - 网页导航状态回调

extension ProtocolViewController_base_one: WKNavigationDelegate {

    /// 网页开始加载时显示加载指示器。
    func webView(_ webView_base_one: WKWebView, didStartProvisionalNavigation navigation_base_one: WKNavigation!) {
        activityIndicator_base_one.startAnimating()
    }

    /// 网页加载完成后隐藏加载指示器。
    func webView(_ webView_base_one: WKWebView, didFinish navigation_base_one: WKNavigation!) {
        activityIndicator_base_one.stopAnimating()
    }

    /// 网页内容加载失败时结束加载状态。
    func webView(
        _ webView_base_one: WKWebView, didFail navigation_base_one: WKNavigation!, withError error_base_one: Error
    ) {
        handleLoadFailure_base_one(error_base_one: error_base_one)
    }

    /// 连接或重定向失败时同样结束加载状态。
    func webView(
        _ webView_base_one: WKWebView, didFailProvisionalNavigation navigation_base_one: WKNavigation!,
        withError error_base_one: Error
    ) {
        handleLoadFailure_base_one(error_base_one: error_base_one)
    }

    /// 隐藏加载指示器并提示失败，主动取消请求时不提示。
    private func handleLoadFailure_base_one(error_base_one: Error) {
        activityIndicator_base_one.stopAnimating()
        let error_base_one = error_base_one as NSError
        guard error_base_one.domain != NSURLErrorDomain || error_base_one.code != NSURLErrorCancelled else { return }
        Load_base_one.showError_base_one(message_base_one: "Failed to load content")
    }
}
