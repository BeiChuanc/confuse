import UIKit

/// 会员页面，展示套餐并支持选择、订阅及恢复购买。
final class VIPSubscription_base_one: UIViewController {

    private let viewModel_base_one = SubscriptionViewModel_base_one()
    private var itemCells_base_one: [VIPItemCell_base_one] = []
    private let bgGradient_base_one = CAGradientLayer()
    private let navBar_base_one = UIView()

    private let backButton_base_one: UIButton = {
        let button_base_one = UIButton(type: .custom)
        let cfg_base_one = UIImage.SymbolConfiguration(pointSize: 14, weight: .semibold)
        button_base_one.setImage(
            UIImage(systemName: "chevron.left", withConfiguration: cfg_base_one)?
                .withRenderingMode(.alwaysTemplate),
            for: .normal
        )
        button_base_one.tintColor = .white
        button_base_one.backgroundColor = UIColor(hexstring_base_one: "#FFFFFF", alpha_base_one: 0.2)
        button_base_one.layer.cornerRadius = 18
        return button_base_one
    }()

    private let navTitleLabel_base_one: UILabel = {
        let label_base_one = UILabel()
        label_base_one.text = "Subscription"
        label_base_one.font = .systemFont(ofSize: 18, weight: .bold)
        label_base_one.textColor = .white
        return label_base_one
    }()

    private let scrollView_base_one: UIScrollView = {
        let container_base_one = UIScrollView()
        container_base_one.showsVerticalScrollIndicator = false
        container_base_one.alwaysBounceVertical = true
        container_base_one.contentInsetAdjustmentBehavior = .never
        return container_base_one
    }()

    private let contentView_base_one = UIView()

    private let vipTopImage_base_one: UIImageView = {
        let imageView_base_one = UIImageView()
        imageView_base_one.image = UIImage(named: "vip_top")
        imageView_base_one.contentMode = .scaleAspectFit
        imageView_base_one.clipsToBounds = true
        imageView_base_one.layer.cornerRadius = 16
        return imageView_base_one
    }()

    private let itemsVStack_base_one: UIStackView = {
        let container_base_one = UIStackView()
        container_base_one.axis = .vertical
        container_base_one.spacing = 12
        return container_base_one
    }()

    private let restoreButton_base_one: UIButton = {
        let button_base_one = UIButton(type: .system)
        let attrs_base_one: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14, weight: .regular),
            .foregroundColor: UIColor.black,
            .underlineStyle: NSUnderlineStyle.single.rawValue,
            .underlineColor: UIColor.black,
        ]
        let title_base_one = NSAttributedString(string: "Restore Purchases", attributes: attrs_base_one)
        button_base_one.setAttributedTitle(title_base_one, for: .normal)
        return button_base_one
    }()

    private let subscribeButton_base_one: UIButton = {
        let button_base_one = UIButton(type: .custom)
        button_base_one.setImage(UIImage(named: "vip_sub"), for: .normal)
        button_base_one.imageView?.contentMode = .scaleAspectFit
        button_base_one.clipsToBounds = true
        return button_base_one
    }()

    /// 加载页面数据并搭建界面、绑定交互。
    override func viewDidLoad() {
        super.viewDidLoad()
        viewModel_base_one.loadSubscriptions_base_one()
        setupUI_base_one()
        buildItemCells_base_one()
        setupActions_base_one()
        bindState_base_one()
        viewModel_base_one.selectFirstSubscription_base_one()
    }

    /// 按指定动画隐藏系统导航栏。
    override func viewWillAppear(_ animated_base_one: Bool) {
        super.viewWillAppear(animated_base_one)
        navigationController?.setNavigationBarHidden(true, animated: animated_base_one)
    }

    /// 出栈时按指定动画恢复导航栏。
    override func viewWillDisappear(_ animated_base_one: Bool) {
        super.viewWillDisappear(animated_base_one)
        if isMovingFromParent {
            navigationController?.setNavigationBarHidden(false, animated: animated_base_one)
        }
    }

    /// 布局完成后同步背景渐变图层尺寸。
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        bgGradient_base_one.frame = view.bounds
    }

    /// 移除选择通知监听。
    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    /// 绑定当前页面的套餐选择通知。
    private func bindState_base_one() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(selectionDidChange_base_one),
            name: SubscriptionViewModel_base_one.selectionDidChange_base_one,
            object: viewModel_base_one
        )
    }

    /// 创建子视图并配置既有外观与约束。
    private func setupUI_base_one() {
        setupBgGradient_base_one()

        view.addSubview(scrollView_base_one)
        scrollView_base_one.addSubview(contentView_base_one)

        contentView_base_one.addSubview(vipTopImage_base_one)
        contentView_base_one.addSubview(itemsVStack_base_one)
        contentView_base_one.addSubview(subscribeButton_base_one)

        let proto_base_one = ProtocolHelper_base_one.createProtocolTextLabel_base_one(
            firstProtocol_base_one: .terms_base_one,
            secondProtocol_base_one: .eula_base_one,
            config_base_one: ProtocolHelper_base_one.ProtocolTextConfig_base_one(
                textColor_base_one: UIColor(hexstring_base_one: "#111111"),
                linkColor_base_one: UIColor(hexstring_base_one: "#111111"),
                fontSize_base_one: 13,
                fontWeight_base_one: .regular,
                hasUnderline_base_one: true
            ),
            from: self
        )
        contentView_base_one.addSubview(proto_base_one)

        view.addSubview(navBar_base_one)
        navBar_base_one.addSubview(backButton_base_one)
        navBar_base_one.addSubview(navTitleLabel_base_one)
        navBar_base_one.addSubview(restoreButton_base_one)

        setupConstraints_base_one(protoLabel_base_one: proto_base_one)
    }

    /// 配置纵向渐变背景。
    private func setupBgGradient_base_one() {
        bgGradient_base_one.colors = [
            UIColor(hexstring_base_one: "#7297F9").cgColor,
            UIColor(hexstring_base_one: "#4A8EFF").cgColor,
        ]
        bgGradient_base_one.startPoint = CGPoint(x: 0.5, y: 0.0)
        bgGradient_base_one.endPoint = CGPoint(x: 0.5, y: 1.0)
        view.layer.insertSublayer(bgGradient_base_one, at: 0)
    }

    /// 创建套餐单元并绑定选择回调。
    private func buildItemCells_base_one() {
        viewModel_base_one.vipItems_base_one.forEach { model_base_one in
            let cell_base_one = VIPItemCell_base_one(model_base_one: model_base_one)
            cell_base_one.onTap_base_one = { [weak self] selected_base_one in
                self?.viewModel_base_one.selectSubscription_base_one(selected_base_one)
            }
            itemsVStack_base_one.addArrangedSubview(cell_base_one)
            cell_base_one.translatesAutoresizingMaskIntoConstraints = false
            cell_base_one.heightAnchor.constraint(equalToConstant: 50).isActive = true
            itemCells_base_one.append(cell_base_one)
        }
    }

    /// 配置页面及传入协议标签的约束。
    private func setupConstraints_base_one(protoLabel_base_one: UILabel) {
        let aspect_base_one = vipTopImage_base_one.image.map { $0.size.height / $0.size.width } ?? 0.75
        let imageHeight_base_one = (UIScreen.main.bounds.width - 40) * aspect_base_one

        [
            navBar_base_one, navTitleLabel_base_one, restoreButton_base_one,
            scrollView_base_one, contentView_base_one, vipTopImage_base_one, itemsVStack_base_one,
            subscribeButton_base_one, protoLabel_base_one,
        ].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
        let safeTop_base_one = view.safeAreaLayoutGuide.topAnchor
        backButton_base_one.constrainSize_base_one(width_base_one: 36)
        NSLayoutConstraint.activate([
            navBar_base_one.topAnchor.constraint(equalTo: view.topAnchor),
            navBar_base_one.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            navBar_base_one.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            navBar_base_one.bottomAnchor.constraint(equalTo: safeTop_base_one, constant: 56),
            backButton_base_one.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backButton_base_one.topAnchor.constraint(equalTo: safeTop_base_one, constant: 10),
            navTitleLabel_base_one.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            navTitleLabel_base_one.centerYAnchor.constraint(equalTo: backButton_base_one.centerYAnchor),
            restoreButton_base_one.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            restoreButton_base_one.centerYAnchor.constraint(equalTo: backButton_base_one.centerYAnchor),
            restoreButton_base_one.heightAnchor.constraint(equalToConstant: 22),
            scrollView_base_one.topAnchor.constraint(equalTo: navBar_base_one.bottomAnchor),
            scrollView_base_one.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView_base_one.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView_base_one.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            contentView_base_one.leadingAnchor.constraint(
                equalTo: scrollView_base_one.contentLayoutGuide.leadingAnchor),
            contentView_base_one.trailingAnchor.constraint(
                equalTo: scrollView_base_one.contentLayoutGuide.trailingAnchor),
            contentView_base_one.topAnchor.constraint(equalTo: scrollView_base_one.contentLayoutGuide.topAnchor),
            contentView_base_one.bottomAnchor.constraint(equalTo: scrollView_base_one.contentLayoutGuide.bottomAnchor),
            contentView_base_one.widthAnchor.constraint(equalTo: scrollView_base_one.frameLayoutGuide.widthAnchor),
            vipTopImage_base_one.topAnchor.constraint(equalTo: contentView_base_one.topAnchor, constant: 16),
            vipTopImage_base_one.leadingAnchor.constraint(equalTo: contentView_base_one.leadingAnchor, constant: 20),
            vipTopImage_base_one.trailingAnchor.constraint(equalTo: contentView_base_one.trailingAnchor, constant: -20),
            vipTopImage_base_one.heightAnchor.constraint(equalToConstant: imageHeight_base_one),
            itemsVStack_base_one.topAnchor.constraint(equalTo: vipTopImage_base_one.bottomAnchor, constant: 20),
            itemsVStack_base_one.leadingAnchor.constraint(equalTo: contentView_base_one.leadingAnchor, constant: 16),
            itemsVStack_base_one.trailingAnchor.constraint(equalTo: contentView_base_one.trailingAnchor, constant: -16),
            subscribeButton_base_one.topAnchor.constraint(equalTo: itemsVStack_base_one.bottomAnchor, constant: 20),
            subscribeButton_base_one.leadingAnchor.constraint(
                equalTo: contentView_base_one.leadingAnchor, constant: 16),
            subscribeButton_base_one.trailingAnchor.constraint(
                equalTo: contentView_base_one.trailingAnchor, constant: -16),
            subscribeButton_base_one.heightAnchor.constraint(equalToConstant: 62),
            protoLabel_base_one.topAnchor.constraint(equalTo: subscribeButton_base_one.bottomAnchor, constant: 15),
            protoLabel_base_one.leadingAnchor.constraint(equalTo: contentView_base_one.leadingAnchor, constant: 24),
            protoLabel_base_one.trailingAnchor.constraint(equalTo: contentView_base_one.trailingAnchor, constant: -24),
            protoLabel_base_one.bottomAnchor.constraint(equalTo: contentView_base_one.bottomAnchor, constant: -30),
        ])
    }

    /// 按当前套餐选择统一刷新单元格。
    @objc private func selectionDidChange_base_one() {
        itemCells_base_one.forEach { cell_base_one in
            cell_base_one.setSelected_base_one(
                cell_base_one.model_base_one.id_base_one == viewModel_base_one.selectedItem_base_one?.id_base_one
            )
        }
    }

    /// 绑定返回、恢复购买以及订阅按钮事件。
    private func setupActions_base_one() {
        backButton_base_one.addTarget(self, action: #selector(backTapped_base_one), for: .touchUpInside)
        restoreButton_base_one.addTarget(self, action: #selector(restoreTapped_base_one), for: .touchUpInside)
        subscribeButton_base_one.addTarget(self, action: #selector(subscribeTapped_base_one), for: .touchUpInside)
    }

    /// 通过项目导航管理器返回上一页。
    @objc private func backTapped_base_one() {
        Navigation_base_one.pop_base_one(from: self)
    }

    /// 恢复购买，错误提示由订阅服务处理。
    @objc private func restoreTapped_base_one() {
        viewModel_base_one.restorePurchases_base_one()
    }

    /// 发起订阅，成功后返回上一页。
    @objc private func subscribeTapped_base_one() {
        viewModel_base_one.purchaseSelectedSubscription_base_one { [weak self] in
            self?.backTapped_base_one()
        }
    }
}

/// 套餐单元，绑定商品、维护选中样式并回传点击。
private final class VIPItemCell_base_one: UIView {

    let model_base_one: StoreModel_base_one
    var onTap_base_one: ((StoreModel_base_one) -> Void)?
    private let selectCircle_base_one = UIView()
    private let selectInnerDot_base_one = UIView()
    private let priceLabel_base_one = UILabel()
    private let nameLabel_base_one = UILabel()

    /// 使用套餐商品创建单元视图。
    init(model_base_one: StoreModel_base_one) {
        self.model_base_one = model_base_one
        super.init(frame: .zero)
        setupUI_base_one()
    }

    /// 不支持归档初始化，调用时终止。
    required init?(coder coder_base_one: NSCoder) {
        fatalError("此视图仅支持代码初始化")
    }

    /// 配置商品文字、选择指示器与布局。
    private func setupUI_base_one() {
        layer.cornerRadius = 10
        clipsToBounds = true
        selectCircle_base_one.layer.cornerRadius = 12
        selectCircle_base_one.layer.borderWidth = 2
        selectInnerDot_base_one.layer.cornerRadius = 6
        priceLabel_base_one.font = .systemFont(ofSize: 20, weight: .bold)
        priceLabel_base_one.textAlignment = .right
        priceLabel_base_one.text = model_base_one.goodsPrice_base_one
        nameLabel_base_one.font = .systemFont(ofSize: 18, weight: .bold)
        nameLabel_base_one.textAlignment = .left
        nameLabel_base_one.text = model_base_one.goodsName_base_one
        setSelected_base_one(false)

        addSubview(selectCircle_base_one)
        selectCircle_base_one.addSubview(selectInnerDot_base_one)
        addSubview(nameLabel_base_one)
        addSubview(priceLabel_base_one)
        [nameLabel_base_one, priceLabel_base_one].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        selectCircle_base_one.constrainSize_base_one(width_base_one: 24)
        selectInnerDot_base_one.constrainSize_base_one(width_base_one: 12)
        NSLayoutConstraint.activate([
            selectCircle_base_one.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            selectCircle_base_one.centerYAnchor.constraint(equalTo: centerYAnchor),
            selectInnerDot_base_one.centerXAnchor.constraint(equalTo: selectCircle_base_one.centerXAnchor),
            selectInnerDot_base_one.centerYAnchor.constraint(equalTo: selectCircle_base_one.centerYAnchor),
            nameLabel_base_one.leadingAnchor.constraint(equalTo: selectCircle_base_one.trailingAnchor, constant: 12),
            nameLabel_base_one.centerYAnchor.constraint(equalTo: centerYAnchor),
            nameLabel_base_one.trailingAnchor.constraint(
                lessThanOrEqualTo: priceLabel_base_one.leadingAnchor, constant: -12),
            priceLabel_base_one.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            priceLabel_base_one.centerYAnchor.constraint(equalTo: centerYAnchor),
        ])
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap_base_one)))
    }

    /// 按选中状态更新颜色与指示器。
    func setSelected_base_one(_ selected_base_one: Bool) {
        let accentColor_base_one = UIColor(hexstring_base_one: "#2353E4")
        let foregroundColor_base_one = selected_base_one ? .white : accentColor_base_one
        backgroundColor = selected_base_one ? accentColor_base_one : .white
        nameLabel_base_one.textColor = foregroundColor_base_one
        priceLabel_base_one.textColor = foregroundColor_base_one
        selectCircle_base_one.layer.borderColor = foregroundColor_base_one.cgColor
        selectInnerDot_base_one.backgroundColor = foregroundColor_base_one
        selectCircle_base_one.isHidden = !selected_base_one
        selectInnerDot_base_one.isHidden = !selected_base_one
    }

    /// 回传当前套餐。
    @objc private func handleTap_base_one() {
        onTap_base_one?(model_base_one)
    }
}
