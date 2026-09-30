import UIKit

// MARK: - 举报/删除助手类

/// 统一确认举报、删除及拉黑操作，通过状态管理器处理并复用按钮外观。
final class ReportDeleteHelper_base_one {

    // MARK: - 常量

    /// 操作延迟时间（秒）
    private static let actionDelay_base_one: TimeInterval = 0.5

    /// 按钮点击动画时长
    private static let animationDuration_base_one: TimeInterval = 0.1

    /// 按钮点击缩放比例
    private static let animationScale_base_one: CGFloat = 0.85

    // MARK: - 用户操作

    /// 确认后异步拉黑指定用户并立即回调，不等待拉黑完成；取消时忽略。
    static func block_base_one(
        user_base_one: PrewUserModel_base_one,
        from viewController_base_one: UIViewController,
        completion_base_one: (() -> Void)? = nil
    ) {
        UIAlertController.report_base_one(
            with: true,
            completeBlock: {
                performBlockUser_base_one(user_base_one: user_base_one)
                completion_base_one?()
            })
    }

    // MARK: - 举报

    /// 确认后举报指定帖子，完成后在主线程回调；取消时忽略。
    static func report_base_one(
        post_base_one: TitleModel_base_one,
        from viewController_base_one: UIViewController,
        completion_base_one: (() -> Void)? = nil
    ) {
        UIAlertController.report_base_one(
            with: false,
            completeBlock: {
                performPostAction_base_one(
                    post_base_one: post_base_one, isDelete_base_one: false, completion_base_one: completion_base_one)
            })
    }

    /// 确认后举报指定帖子下的评论，完成后在主线程回调；取消时忽略。
    static func report_base_one(
        comment_base_one: Comment_base_one,
        post_base_one: TitleModel_base_one,
        from viewController_base_one: UIViewController,
        completion_base_one: (() -> Void)? = nil
    ) {
        UIAlertController.report_base_one(
            with: false,
            completeBlock: {
                performCommentAction_base_one(
                    comment_base_one: comment_base_one,
                    post_base_one: post_base_one,
                    isDelete_base_one: false,
                    completion_base_one: completion_base_one
                )
            })
    }

    // MARK: - 删除

    /// 确认后删除指定帖子，完成后在主线程回调；取消时忽略。
    static func delete_base_one(
        post_base_one: TitleModel_base_one,
        from viewController_base_one: UIViewController,
        completion_base_one: (() -> Void)? = nil
    ) {
        showDeleteConfirmAlert_base_one(
            title_base_one: DeleteAlertConfig_base_one.postTitle_base_one,
            message_base_one: DeleteAlertConfig_base_one.postMessage_base_one,
            from: viewController_base_one
        ) {
            performPostAction_base_one(
                post_base_one: post_base_one, isDelete_base_one: true, completion_base_one: completion_base_one)
        }
    }

    /// 确认后删除指定帖子下的评论，完成后在主线程回调；取消时忽略。
    static func delete_base_one(
        comment_base_one: Comment_base_one,
        post_base_one: TitleModel_base_one,
        from viewController_base_one: UIViewController,
        completion_base_one: (() -> Void)? = nil
    ) {
        showDeleteConfirmAlert_base_one(
            title_base_one: DeleteAlertConfig_base_one.commentTitle_base_one,
            message_base_one: DeleteAlertConfig_base_one.commentMessage_base_one,
            from: viewController_base_one
        ) {
            performCommentAction_base_one(
                comment_base_one: comment_base_one,
                post_base_one: post_base_one,
                isDelete_base_one: true,
                completion_base_one: completion_base_one
            )
        }
    }

    /// 通过导航管理器展示删除确认，保持按钮顺序；仅确认后回调。
    private static func showDeleteConfirmAlert_base_one(
        title_base_one: String,
        message_base_one: String,
        from viewController_base_one: UIViewController,
        completion_base_one: @escaping () -> Void
    ) {
        let alert_base_one = UIAlertController(title: title_base_one, message: message_base_one, preferredStyle: .alert)
        alert_base_one.addAction(
            UIAlertAction(title: DeleteAlertConfig_base_one.cancelButtonTitle_base_one, style: .cancel))
        alert_base_one.addAction(
            UIAlertAction(title: DeleteAlertConfig_base_one.deleteButtonTitle_base_one, style: .destructive) { _ in
                completion_base_one()
            })
        Navigation_base_one.present_base_one(viewController: alert_base_one, from: viewController_base_one)
    }

    // MARK: - 执行操作

    /// 延迟后在主执行器更新状态并回调；等待取消时仍继续操作。
    private static func performAsyncAction_base_one(
        action_base_one: @escaping @MainActor () -> Void,
        completion_base_one: (() -> Void)? = nil
    ) {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(actionDelay_base_one * 1_000_000_000))
            action_base_one()
            completion_base_one?()
        }
    }

    /// 延迟拉黑指定用户并记录日志；等待取消时仍继续操作。
    private static func performBlockUser_base_one(user_base_one: PrewUserModel_base_one) {
        performAsyncAction_base_one(action_base_one: {
            UserViewModel_base_one.shared_base_one.reportUser_base_one(user_base_one: user_base_one)
            print("已拉黑用户: \(user_base_one.userName_base_one ?? "未知用户")")
        })
    }

    /// 按删除标记延迟删除或举报帖子，完成后在主线程回调；等待取消时仍继续操作。
    private static func performPostAction_base_one(
        post_base_one: TitleModel_base_one,
        isDelete_base_one: Bool,
        completion_base_one: (() -> Void)? = nil
    ) {
        performAsyncAction_base_one(
            action_base_one: {
                TitleViewModel_base_one.shared_base_one.deletePost_base_one(
                    post_base_one: post_base_one,
                    isDelete_base_one: isDelete_base_one
                )
                let actionDescription_base_one = isDelete_base_one ? "已删除帖子" : "已举报帖子"
                print("\(actionDescription_base_one): \(post_base_one.title_base_one)")
            }, completion_base_one: completion_base_one)
    }

    /// 按删除标记延迟删除或举报评论，完成后在主线程回调；等待取消时仍继续操作。
    private static func performCommentAction_base_one(
        comment_base_one: Comment_base_one,
        post_base_one: TitleModel_base_one,
        isDelete_base_one: Bool,
        completion_base_one: (() -> Void)? = nil
    ) {
        performAsyncAction_base_one(
            action_base_one: {
                TitleViewModel_base_one.shared_base_one.deleteComment_base_one(
                    post_base_one: post_base_one,
                    comment_base_one: comment_base_one,
                    isDelete_base_one: isDelete_base_one
                )
                let actionDescription_base_one = isDelete_base_one ? "已删除评论" : "已举报评论"
                print("\(actionDescription_base_one): \(comment_base_one.commentContent_base_one)")
            }, completion_base_one: completion_base_one)
    }

    // MARK: - 按钮创建

    /// 返回帖子操作按钮：本人帖子删除，否则举报；完成后在主线程回调。
    @MainActor static func createPostReportButton_base_one(
        post_base_one: TitleModel_base_one,
        size_base_one: CGFloat = 25,
        color_base_one: UIColor = .black,
        from viewController_base_one: UIViewController,
        completion_base_one: (() -> Void)? = nil
    ) -> UIButton {
        createContentReportButton_base_one(
            ownerUserId_base_one: post_base_one.titleUserId_base_one,
            size_base_one: size_base_one,
            color_base_one: color_base_one,
            from: viewController_base_one
        ) { vc_base_one, isMine_base_one in
            if isMine_base_one {
                delete_base_one(
                    post_base_one: post_base_one, from: vc_base_one, completion_base_one: completion_base_one)
            } else {
                report_base_one(
                    post_base_one: post_base_one, from: vc_base_one, completion_base_one: completion_base_one)
            }
        }
    }

    /// 返回评论操作按钮：本人评论删除，否则举报；完成后在主线程回调。
    @MainActor static func createCommentReportButton_base_one(
        comment_base_one: Comment_base_one,
        post_base_one: TitleModel_base_one,
        size_base_one: CGFloat = 25,
        color_base_one: UIColor = .black,
        from viewController_base_one: UIViewController,
        completion_base_one: (() -> Void)? = nil
    ) -> UIButton {
        createContentReportButton_base_one(
            ownerUserId_base_one: comment_base_one.commentUserId_base_one,
            size_base_one: size_base_one,
            color_base_one: color_base_one,
            from: viewController_base_one
        ) { vc_base_one, isMine_base_one in
            if isMine_base_one {
                delete_base_one(
                    comment_base_one: comment_base_one,
                    post_base_one: post_base_one,
                    from: vc_base_one,
                    completion_base_one: completion_base_one
                )
            } else {
                report_base_one(
                    comment_base_one: comment_base_one,
                    post_base_one: post_base_one,
                    from: vc_base_one,
                    completion_base_one: completion_base_one
                )
            }
        }
    }

    /// 按尺寸、颜色及阴影配置返回用户操作按钮；默认背景为半透明白色。
    static func createUserReportButton_base_one(
        size_base_one: CGFloat = 44,
        backgroundColor_base_one: UIColor? = nil,
        tintColor_base_one: UIColor = .white,
        withShadow_base_one: Bool = false
    ) -> UIButton {
        let button_base_one = UIButton(type: .system)
        let iconSize_base_one = size_base_one * 0.5
        button_base_one.setImage(
            UIImage(
                systemName: "ellipsis",
                withConfiguration: UIImage.SymbolConfiguration(pointSize: iconSize_base_one, weight: .semibold)),
            for: .normal
        )
        button_base_one.tintColor = tintColor_base_one
        button_base_one.backgroundColor =
            backgroundColor_base_one ?? UIColor(hexstring_base_one: "#FFFFFF", alpha_base_one: 0.2)
        button_base_one.layer.cornerRadius = size_base_one / 2

        if withShadow_base_one {
            button_base_one.layer.shadowColor = UIColor.black.cgColor
            button_base_one.layer.shadowOffset = CGSize(width: 0, height: 4)
            button_base_one.layer.shadowOpacity = 0.15
            button_base_one.layer.shadowRadius = 8
        }
        return button_base_one
    }

    // MARK: - 私有辅助方法

    /// 返回按内容归属配置的操作按钮，点击时回传控制器及归属状态；控制器释放后忽略。
    @MainActor
    private static func createContentReportButton_base_one(
        ownerUserId_base_one: Int,
        size_base_one: CGFloat,
        color_base_one: UIColor,
        from viewController_base_one: UIViewController,
        onTap_base_one: @escaping (UIViewController, Bool) -> Void
    ) -> UIButton {
        let button_base_one = UIButton(type: .system)
        let isMine_base_one = UserViewModel_base_one.shared_base_one.isCurrentUser_base_one(
            userId_base_one: ownerUserId_base_one)
        configureButtonIcon_base_one(
            button_base_one: button_base_one,
            iconName_base_one: isMine_base_one ? "trash" : "ellipsis",
            size_base_one: size_base_one,
            color_base_one: color_base_one
        )
        button_base_one.addAction(
            UIAction { [weak button_base_one, weak viewController_base_one] _ in
                guard let button_base_one, let vc_base_one = viewController_base_one else { return }
                addButtonAnimation_base_one(button_base_one: button_base_one)
                onTap_base_one(vc_base_one, isMine_base_one)
            }, for: .touchUpInside)
        return button_base_one
    }

    /// 按原有时长执行按钮缩小和恢复动画。
    private static func addButtonAnimation_base_one(button_base_one: UIButton) {
        UIView.animate(
            withDuration: animationDuration_base_one,
            animations: {
                button_base_one.transform = CGAffineTransform(
                    scaleX: animationScale_base_one, y: animationScale_base_one)
            }
        ) { _ in
            UIView.animate(withDuration: animationDuration_base_one) { button_base_one.transform = .identity }
        }
    }

    /// 配置按钮的系统符号图标及着色颜色。
    private static func configureButtonIcon_base_one(
        button_base_one: UIButton,
        iconName_base_one: String,
        size_base_one: CGFloat,
        color_base_one: UIColor
    ) {
        let config_base_one = UIImage.SymbolConfiguration(pointSize: size_base_one, weight: .semibold)
        button_base_one.setImage(
            UIImage(systemName: iconName_base_one, withConfiguration: config_base_one), for: .normal)
        button_base_one.tintColor = color_base_one
    }
}
