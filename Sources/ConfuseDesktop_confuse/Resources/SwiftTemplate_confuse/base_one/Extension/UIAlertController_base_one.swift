import UIKit

/// 复用按钮构建账号确认及举报弹窗，通过导航管理器展示。
extension UIAlertController {

    /// 展示登出确认弹窗，确认后回调；无当前页面时忽略。
    static func logout_base_one(completion_base_one: @escaping () -> Void) {
        showAccountConfirmation_base_one(
            message_base_one: "Are you sure you want to log out of the current account?",
            completion_base_one: completion_base_one
        )
    }

    /// 展示删除账号确认弹窗，确认后回调；无当前页面时忽略。
    static func delete_base_one(completion_base_one: @escaping () -> Void) {
        showAccountConfirmation_base_one(
            message_base_one: "Are you sure you want to delete the current account?",
            completion_base_one: completion_base_one
        )
    }

    /// 按固定按钮顺序展示账号确认弹窗，确认后执行回调。
    private static func showAccountConfirmation_base_one(
        message_base_one: String,
        completion_base_one: @escaping () -> Void
    ) {
        let alert_base_one = UIAlertController(title: "Prompt", message: message_base_one, preferredStyle: .alert)
        alert_base_one.addAction(
            UIAlertAction(title: "Confirm", style: .default) { _ in
                completion_base_one()
            })
        alert_base_one.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        Navigation_base_one.present_base_one(viewController: alert_base_one)
    }

    /// 根据是否为用户展示举报或拉黑选项，各选项共用回调；无当前页面时忽略。
    static func report_base_one(
        with isUser_base_one: Bool = false, completeBlock completion_base_one: @escaping () -> Void
    ) {
        let alert_base_one = UIAlertController(title: "More", message: nil, preferredStyle: .actionSheet)
        let titles_base_one = [
            "Report Sexually Explicit Material",
            "Report spam",
            "Report something else",
            "Block",
            "Report",
        ]
        for title_base_one in titles_base_one {
            alert_base_one.addAction(
                UIAlertAction(title: NSLocalizedString(title_base_one, comment: ""), style: .default) { _ in
                    completion_base_one()
                })
        }
        alert_base_one.addAction(UIAlertAction(title: NSLocalizedString("Cancel", comment: ""), style: .cancel))
        alert_base_one.modalPresentationStyle = .overFullScreen
        Navigation_base_one.present_base_one(viewController: alert_base_one)
    }
}
