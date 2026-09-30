import SnapKit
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

        configureButton_base_one(
            button_base_one: btnHome_base_one, imageName_base_one: "front_select", index_base_one: 0)
        configureButton_base_one(
            button_base_one: btnDiscover_base_one, imageName_base_one: "pu_select", index_base_one: 1)
        configureButton_base_one(button_base_one: btnRelease_base_one, imageName_base_one: "publish", index_base_one: 2)
        configureButton_base_one(
            button_base_one: btnMessage_base_one, imageName_base_one: "mes_select", index_base_one: 3)
        configureButton_base_one(button_base_one: btnMe_base_one, imageName_base_one: "me_select", index_base_one: 4)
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
        tabStackView_base_one.snp.makeConstraints { make_base_one in
            make_base_one.centerX.equalToSuperview()
            make_base_one.leading.equalToSuperview().offset(30)
            make_base_one.trailing.equalToSuperview().offset(-30)
            make_base_one.bottom.equalToSuperview().offset(-50)
            make_base_one.height.equalTo(50)
        }
        for button_base_one in tabButtons_base_one {
            button_base_one.snp.makeConstraints { make_base_one in
                make_base_one.width.height.equalTo(button_base_one === btnRelease_base_one ? 45 : 40)
            }
        }
        tabBgView_base_one.snp.makeConstraints { make_base_one in
            make_base_one.leading.trailing.equalTo(tabStackView_base_one)
            make_base_one.top.equalTo(tabStackView_base_one).offset(-15)
            make_base_one.bottom.equalTo(tabStackView_base_one).offset(15)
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
