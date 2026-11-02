import UIKit

/// 主页面容器，以系统选中索引管理五个子页面，并集中配置自定义底部按钮。
class TabBar_base_one: UITabBarController {

    private let tabBgView_base_one = UIView()
    private let tabStackView_base_one = UIStackView()
    private let btnHome_base_one = UIButton(type: .custom)
    private let btnDiscover_base_one = UIButton(type: .custom)
    private let btnRelease_base_one = UIButton(type: .custom)
    private let btnMessage_base_one = UIButton(type: .custom)
    private let btnMe_base_one = UIButton(type: .custom)

    /// 按照子页面顺序排列按钮，作为样式、尺寸与选中态更新的共同入口。
    private var tabButtons_base_one: [UIButton] {
        [btnHome_base_one, btnDiscover_base_one, btnRelease_base_one, btnMessage_base_one, btnMe_base_one]
    }

    /// 初始化子页面和底部导航视图。
    override func viewDidLoad() {
        super.viewDidLoad()
        viewControllers = [
            Home_base_one(), Discover_base_one(), Release_base_one(), MessageList_base_one(), Me_base_one(),
        ]
        setupUI_base_one()
        setupConstraints_base_one()
    }

    /// 页面显示前隐藏系统导航栏与标签栏。
    override func viewWillAppear(_ animated_base_one: Bool) {
        super.viewWillAppear(animated_base_one)
        navigationController?.navigationBar.isHidden = true
        tabBar.isHidden = true
    }

    /// 配置底部容器，并复用同一方法设置各按钮的原有图标与交互。
    private func setupUI_base_one() {
        tabBgView_base_one.backgroundColor = UIColor(hexstring_base_one: "#FFD700")
        tabBgView_base_one.layer.masksToBounds = true
        view.addSubview(tabBgView_base_one)

        tabStackView_base_one.axis = .horizontal
        tabStackView_base_one.distribution = .equalSpacing
        tabStackView_base_one.alignment = .center
        tabStackView_base_one.spacing = 20
        view.addSubview(tabStackView_base_one)

        let images_base_one = ["front_select", "pu_select", "publish", "mes_select", "me_select"]
        for (index_base_one, button_base_one) in tabButtons_base_one.enumerated() {
            configureButton_base_one(
                button_base_one: button_base_one,
                imageName_base_one: images_base_one[index_base_one], index_base_one: index_base_one)
        }
        btnHome_base_one.isSelected = true
    }

    /// 设置单个导航按钮，发布按钮使用原始图片，其余按钮保留灰色未选中样式。
    private func configureButton_base_one(button_base_one: UIButton, imageName_base_one: String, index_base_one: Int) {
        let image_base_one = UIImage(named: imageName_base_one)
        if index_base_one == 2 {
            button_base_one.setImage(image_base_one, for: .normal)
        } else {
            button_base_one.setImage(image_base_one, for: .selected)
            button_base_one.setImage(image_base_one?.withRenderingMode(.alwaysTemplate), for: .normal)
            button_base_one.tintColor = .gray
        }
        button_base_one.tag = index_base_one
        button_base_one.addTarget(self, action: #selector(tabButtonTapped_base_one(_:)), for: .touchUpInside)
        tabStackView_base_one.addArrangedSubview(button_base_one)
    }

    /// 配置原有底部位置、按钮尺寸与背景圆角。
    private func setupConstraints_base_one() {
        tabStackView_base_one.translatesAutoresizingMaskIntoConstraints = false
        tabBgView_base_one.pinEdges_base_one(
            to: tabStackView_base_one, insets_base_one: UIEdgeInsets(top: -15, left: 0, bottom: -15, right: 0))
        NSLayoutConstraint.activate([
            tabStackView_base_one.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            tabStackView_base_one.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            tabStackView_base_one.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            tabStackView_base_one.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -50),
            tabStackView_base_one.heightAnchor.constraint(equalToConstant: 50),
        ])
        for button_base_one in tabButtons_base_one {
            let size_base_one: CGFloat = button_base_one === btnRelease_base_one ? 45 : 40
            button_base_one.constrainSize_base_one(width_base_one: size_base_one)
        }
        tabBgView_base_one.layoutIfNeeded()
        tabBgView_base_one.layer.cornerRadius = 40
    }

    /// 切换子页面并同步所有自定义按钮的选中状态。
    @objc private func tabButtonTapped_base_one(_ sender_base_one: UIButton) {
        selectedIndex = sender_base_one.tag
        for button_base_one in tabButtons_base_one {
            button_base_one.isSelected = button_base_one.tag == sender_base_one.tag
        }
    }
}
