import UIKit

/// 展示礼物和选择状态，购买交由视图模型处理。
final class GiftPage_base_one: UIViewController {

    private let viewModel_base_one = GiftViewModel_base_one()
    private var giftCells_base_one: [GiftItemView_base_one] = []
    private let dimView_base_one = UIView()
    private let cardView_base_one = UIView()
    private let backgroundImage_base_one = UIImageView(
        image: UIImage(named: "gift_bg")?.withRenderingMode(.alwaysOriginal))
    private let featuredGiftView_base_one = UIView()
    private let featuredPriceLabel_base_one = UILabel()
    private let featuredSubtitleLabel_base_one = UILabel()
    private let giftGridView_base_one = UIView()
    private let buyButton_base_one = UIButton(type: .custom)

    /// 加载商品，搭建界面并监听选择状态。
    override func viewDidLoad() {
        super.viewDidLoad()
        viewModel_base_one.loadGifts_base_one()
        setupUI_base_one()
        buildFeaturedGift_base_one()
        buildGiftGrid_base_one()
        setupConstraints_base_one()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(refreshSelectionUI_base_one),
            name: GiftViewModel_base_one.selectionDidChange_base_one,
            object: viewModel_base_one
        )
    }

    /// 移除选择通知监听。
    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    /// 配置遮罩、背景和购买按钮。
    private func setupUI_base_one() {
        view.backgroundColor = .clear
        dimView_base_one.backgroundColor = UIColor(hexstring_base_one: "#000000", alpha_base_one: 0.50)
        dimView_base_one.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(dismiss_base_one)))
        view.addSubview(dimView_base_one)
        view.addSubview(cardView_base_one)
        cardView_base_one.clipsToBounds = true
        backgroundImage_base_one.contentMode = .scaleAspectFit
        backgroundImage_base_one.clipsToBounds = true
        [backgroundImage_base_one, featuredGiftView_base_one, giftGridView_base_one, buyButton_base_one].forEach {
            cardView_base_one.addSubview($0)
        }
        buyButton_base_one.setImage(UIImage(named: "gift_buy")?.withRenderingMode(.alwaysOriginal), for: .normal)
        buyButton_base_one.imageView?.contentMode = .scaleAspectFill
        buyButton_base_one.imageView?.clipsToBounds = true
        buyButton_base_one.clipsToBounds = true
        buyButton_base_one.addTarget(self, action: #selector(buyTapped_base_one), for: .touchUpInside)
    }

    /// 存在顶部礼物时展示价格、提示和图标。
    private func buildFeaturedGift_base_one() {
        guard let gift_base_one = viewModel_base_one.topGift_base_one else { return }
        featuredGiftView_base_one.backgroundColor = UIColor(hexstring_base_one: "#2353E4")
        featuredGiftView_base_one.layer.cornerRadius = 15
        featuredGiftView_base_one.clipsToBounds = true
        featuredPriceLabel_base_one.text = gift_base_one.goodsPrice_base_one ?? ""
        featuredPriceLabel_base_one.font = .systemFont(ofSize: 14, weight: .regular)
        featuredPriceLabel_base_one.textColor = .white
        featuredSubtitleLabel_base_one.text = "Can only be purchased once"
        featuredSubtitleLabel_base_one.font = .systemFont(ofSize: 10, weight: .regular)
        featuredSubtitleLabel_base_one.textColor = .white

        let textStack_base_one = UIStackView(arrangedSubviews: [
            featuredPriceLabel_base_one, featuredSubtitleLabel_base_one,
        ])
        textStack_base_one.axis = .vertical
        textStack_base_one.spacing = 5
        textStack_base_one.alignment = .leading

        let iconView_base_one = UIImageView(image: UIImage(named: "gift_one")?.withRenderingMode(.alwaysOriginal))
        iconView_base_one.contentMode = .scaleAspectFit
        iconView_base_one.constrainSize_base_one(width_base_one: 72)

        let contentStack_base_one = UIStackView(arrangedSubviews: [textStack_base_one, iconView_base_one])
        contentStack_base_one.axis = .horizontal
        contentStack_base_one.spacing = 8
        contentStack_base_one.alignment = .center
        featuredGiftView_base_one.addSubview(contentStack_base_one)
        contentStack_base_one.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            contentStack_base_one.centerXAnchor.constraint(equalTo: featuredGiftView_base_one.centerXAnchor),
            contentStack_base_one.centerYAnchor.constraint(equalTo: featuredGiftView_base_one.centerYAnchor),
            contentStack_base_one.leadingAnchor.constraint(
                greaterThanOrEqualTo: featuredGiftView_base_one.leadingAnchor, constant: 16),
            contentStack_base_one.trailingAnchor.constraint(
                lessThanOrEqualTo: featuredGiftView_base_one.trailingAnchor, constant: -8),
        ])
    }

    /// 展示两行礼物，每行最多四个。
    private func buildGiftGrid_base_one() {
        let gifts_base_one = viewModel_base_one.normalGifts_base_one
        let rows_base_one = [
            buildGridRow_base_one(gifts_base_one: Array(gifts_base_one.prefix(4)), iconName_base_one: "gift_two"),
            buildGridRow_base_one(
                gifts_base_one: Array(gifts_base_one.dropFirst(4).prefix(4)), iconName_base_one: "gift_three"),
        ]
        let stack_base_one = UIStackView(arrangedSubviews: rows_base_one)
        stack_base_one.axis = .vertical
        stack_base_one.spacing = 12
        stack_base_one.distribution = .fillEqually
        giftGridView_base_one.addSubview(stack_base_one)
        stack_base_one.pinEdges_base_one(to: giftGridView_base_one)
    }

    /// 根据商品和图标创建一行视图，返回补齐四列的横向布局。
    private func buildGridRow_base_one(gifts_base_one: [StoreModel_base_one], iconName_base_one: String) -> UIStackView
    {
        let items_base_one: [UIView] = (0..<4).map { index_base_one in
            guard index_base_one < gifts_base_one.count else {
                let placeholder_base_one = UIView()
                placeholder_base_one.isUserInteractionEnabled = false
                return placeholder_base_one
            }
            let cell_base_one = GiftItemView_base_one(
                gift_base_one: gifts_base_one[index_base_one], iconName_base_one: iconName_base_one)
            cell_base_one.onTap_base_one = { [weak self] gift_base_one in
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                self?.viewModel_base_one.selectGift_base_one(gift_base_one)
            }
            giftCells_base_one.append(cell_base_one)
            return cell_base_one
        }
        let stack_base_one = UIStackView(arrangedSubviews: items_base_one)
        stack_base_one.axis = .horizontal
        stack_base_one.spacing = 5
        stack_base_one.distribution = .fillEqually
        return stack_base_one
    }

    /// 配置弹窗、顶部礼物、网格和购买按钮约束。
    private func setupConstraints_base_one() {
        let screen_base_one = UIScreen.main.bounds
        [
            cardView_base_one, buyButton_base_one, giftGridView_base_one, featuredGiftView_base_one,
        ].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
        dimView_base_one.pinEdges_base_one(to: view)
        backgroundImage_base_one.pinEdges_base_one(to: cardView_base_one)
        NSLayoutConstraint.activate([
            cardView_base_one.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            cardView_base_one.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            cardView_base_one.widthAnchor.constraint(equalToConstant: screen_base_one.width - 32),
            cardView_base_one.heightAnchor.constraint(equalToConstant: screen_base_one.height * 0.65),
            buyButton_base_one.leadingAnchor.constraint(equalTo: cardView_base_one.leadingAnchor),
            buyButton_base_one.trailingAnchor.constraint(equalTo: cardView_base_one.trailingAnchor),
            buyButton_base_one.heightAnchor.constraint(equalToConstant: 62),
            buyButton_base_one.bottomAnchor.constraint(equalTo: cardView_base_one.bottomAnchor, constant: -50),
            giftGridView_base_one.leadingAnchor.constraint(equalTo: cardView_base_one.leadingAnchor, constant: 18),
            giftGridView_base_one.trailingAnchor.constraint(equalTo: cardView_base_one.trailingAnchor, constant: -18),
            giftGridView_base_one.heightAnchor.constraint(equalToConstant: 109 * 2 + 12),
            giftGridView_base_one.bottomAnchor.constraint(equalTo: buyButton_base_one.topAnchor, constant: -10),
            featuredGiftView_base_one.leadingAnchor.constraint(equalTo: cardView_base_one.leadingAnchor, constant: 18),
            featuredGiftView_base_one.trailingAnchor.constraint(
                equalTo: cardView_base_one.trailingAnchor, constant: -18),
            featuredGiftView_base_one.heightAnchor.constraint(equalToConstant: 72),
            featuredGiftView_base_one.bottomAnchor.constraint(equalTo: giftGridView_base_one.topAnchor, constant: -10),
        ])
    }

    /// 通过导航管理器关闭弹窗。
    @objc private func dismiss_base_one() {
        Navigation_base_one.dismiss_base_one(from: self)
    }

    /// 购买当前礼物，成功后关闭弹窗。
    @objc private func buyTapped_base_one() {
        viewModel_base_one.purchaseSelectedGift_base_one { [weak self] in
            self?.dismiss_base_one()
        }
    }

    /// 根据模型通知刷新顶部礼物和网格选中样式。
    @objc private func refreshSelectionUI_base_one() {
        let selectedId_base_one = viewModel_base_one.selectedGift_base_one?.goodsId_base_one
        UIView.animate(withDuration: 0.18) {
            if let gift_base_one = self.viewModel_base_one.topGift_base_one {
                let selected_base_one = gift_base_one.goodsId_base_one == selectedId_base_one
                self.featuredGiftView_base_one.backgroundColor =
                    selected_base_one ? .white : UIColor(hexstring_base_one: "#2353E4")
                self.featuredPriceLabel_base_one.textColor = selected_base_one ? .black : .white
                self.featuredSubtitleLabel_base_one.textColor = self.featuredPriceLabel_base_one.textColor
            }
            self.giftCells_base_one.forEach {
                $0.setSelected_base_one($0.gift_base_one.goodsId_base_one == selectedId_base_one)
            }
        }
    }
}

/// 礼物单元，绑定商品、维护选中样式并回传点击。
private final class GiftItemView_base_one: UIView {

    let gift_base_one: StoreModel_base_one
    var onTap_base_one: ((StoreModel_base_one) -> Void)?
    private let nameLabel_base_one = UILabel()
    private let priceLabel_base_one = UILabel()

    /// 使用商品和图标名称创建礼物单元。
    init(gift_base_one: StoreModel_base_one, iconName_base_one: String) {
        self.gift_base_one = gift_base_one
        super.init(frame: .zero)
        layer.cornerRadius = 15
        clipsToBounds = true
        nameLabel_base_one.text = gift_base_one.goodsName_base_one ?? ""
        nameLabel_base_one.font = .systemFont(ofSize: 10, weight: .regular)
        nameLabel_base_one.textAlignment = .center
        priceLabel_base_one.text = gift_base_one.goodsPrice_base_one ?? ""
        priceLabel_base_one.font = .systemFont(ofSize: 14, weight: .regular)
        priceLabel_base_one.textAlignment = .center
        setSelected_base_one(false)

        let iconView_base_one = UIImageView(
            image: UIImage(named: iconName_base_one)?.withRenderingMode(.alwaysOriginal))
        iconView_base_one.contentMode = .scaleAspectFit
        iconView_base_one.constrainSize_base_one(width_base_one: 60)

        let stack_base_one = UIStackView(arrangedSubviews: [iconView_base_one, nameLabel_base_one, priceLabel_base_one])
        stack_base_one.axis = .vertical
        stack_base_one.spacing = 5
        stack_base_one.alignment = .center
        addSubview(stack_base_one)
        stack_base_one.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack_base_one.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack_base_one.centerYAnchor.constraint(equalTo: centerYAnchor),
            stack_base_one.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 4),
            stack_base_one.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -4),
        ])
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap_base_one)))
    }

    /// 不支持归档初始化，调用时终止。
    required init?(coder coder_base_one: NSCoder) {
        fatalError("此视图仅支持代码初始化")
    }

    /// 按选中状态更新背景和文字颜色。
    func setSelected_base_one(_ selected_base_one: Bool) {
        backgroundColor = selected_base_one ? .white : UIColor(hexstring_base_one: "#2353E4")
        nameLabel_base_one.textColor = selected_base_one ? .black : .white
        priceLabel_base_one.textColor = nameLabel_base_one.textColor
    }

    /// 回传当前商品。
    @objc private func handleTap_base_one() {
        onTap_base_one?(gift_base_one)
    }
}
