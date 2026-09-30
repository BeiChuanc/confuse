import Foundation
import UIKit

/// 在主线程管理帖子、评论和点赞，同步用户记录并发送状态通知。
@MainActor
class TitleViewModel_base_one {

    /// 单例
    static let shared_base_one = TitleViewModel_base_one()

    /// 帖子状态更新通知
    static let titleStateDidChangeNotification_base_one = Notification.Name("TitleStateDidChange_Base_one")

    /// 帖子列表
    private var posts_base_one: [TitleModel_base_one] = []

    /// 创建帖子状态管理单例。
    private init() {}

    // MARK: - 公共方法 - 获取数据

    /// 返回当前帖子列表。
    func getPosts_base_one() -> [TitleModel_base_one] {
        posts_base_one
    }

    /// 载入本地帖子并通知界面刷新。
    func initPosts_base_one() {
        posts_base_one = LocalData_base_one.shared_base_one.titleList_base_one
        notifyStateChange_base_one()
    }

    /// 返回目标用户的帖子，缺少用户编号时返回空数组。
    /// 帖子类型参数仅用于兼容，不参与筛选。
    func getUserPosts_base_one(
        user_base_one: PrewUserModel_base_one,
        type_base_one: Int? = nil
    ) -> [TitleModel_base_one] {
        guard let userId_base_one = user_base_one.userId_base_one else { return [] }
        return posts_base_one.filter { $0.titleUserId_base_one == userId_base_one }
    }

    /// 返回当前用户是否已点赞指定帖子。
    func isLikedPost_base_one(post_base_one: TitleModel_base_one) -> Bool {
        UserViewModel_base_one.shared_base_one.isLikedByCurrentUser_base_one(post_base_one: post_base_one)
    }

    // MARK: - 公共方法 - 发布帖子

    /// 使用标题、正文和媒体路径发布帖子，同步当前用户记录。
    /// 帖子类型参数仅用于兼容；未登录时引导登录。
    func releasePost_base_one(
        title_base_one: String,
        content_base_one: String,
        media_base_one: String,
        type_base_one: Int = 0
    ) {
        let userViewModel_base_one = UserViewModel_base_one.shared_base_one
        guard userViewModel_base_one.requireLogin_base_one() else { return }

        let currentUser_base_one = userViewModel_base_one.getCurrentUser_base_one()
        let newPost_base_one = TitleModel_base_one(
            titleId_base_one: posts_base_one.count + 21,
            titleUserId_base_one: currentUser_base_one.userId_base_one ?? 0,
            titleUserName_base_one: currentUser_base_one.userName_base_one ?? "User",
            titleMeidas_base_one: [media_base_one],
            title_base_one: title_base_one,
            titleContent_base_one: content_base_one,
            reviews_base_one: [],
            likes_base_one: 0
        )

        posts_base_one.append(newPost_base_one)
        userViewModel_base_one.addPostToCurrentUser_base_one(post_base_one: newPost_base_one)
        Load_base_one.showSuccess_base_one(
            message_base_one: "Published successfully.",
            image_base_one: UIImage(systemName: "checkmark.circle.fill")
        )
        notifyStateChange_base_one()
    }

    // MARK: - 公共方法 - 删除帖子

    /// 移除目标帖子和用户记录，按删除或屏蔽类型显示提示。
    func deletePost_base_one(post_base_one: TitleModel_base_one, isDelete_base_one: Bool = false) {
        let userVM_base_one = UserViewModel_base_one.shared_base_one
        userVM_base_one.removePostFromCurrentUser_base_one(post_base_one: post_base_one)
        userVM_base_one.removeLikeFromCurrentUser_base_one(post_base_one: post_base_one)
        posts_base_one.removeAll { $0.titleId_base_one == post_base_one.titleId_base_one }

        Load_base_one.showSuccess_base_one(
            message_base_one: isDelete_base_one ? "Deleted successfully." : "This post will no longer appear.",
            image_base_one: UIImage(systemName: "trash.fill"),
            delay_base_one: 1.5
        )
        notifyStateChange_base_one()
    }

    /// 按用户编号移除其全部帖子。
    func deleteUserPosts_base_one(userId_base_one: Int) {
        posts_base_one.removeAll { $0.titleUserId_base_one == userId_base_one }
        notifyStateChange_base_one()
    }

    // MARK: - 公共方法 - 评论管理

    /// 将评论内容追加到目标帖子，未登录时引导登录。
    func releaseComment_base_one(post_base_one: TitleModel_base_one, content_base_one: String) {
        let userViewModel_base_one = UserViewModel_base_one.shared_base_one
        guard userViewModel_base_one.requireLogin_base_one() else { return }

        let currentUser_base_one = userViewModel_base_one.getCurrentUser_base_one()
        let newComment_base_one = Comment_base_one(
            commentId_base_one: post_base_one.reviews_base_one.count + 1,
            commentUserId_base_one: currentUser_base_one.userId_base_one ?? 0,
            commentUserName_base_one: currentUser_base_one.userName_base_one ?? "User",
            commentContent_base_one: content_base_one
        )

        if let index_base_one = postIndex_base_one(for: post_base_one) {
            posts_base_one[index_base_one].reviews_base_one.append(newComment_base_one)
        }
        notifyStateChange_base_one()
    }

    /// 移除目标帖子的指定评论，按删除或屏蔽类型显示提示。
    func deleteComment_base_one(
        post_base_one: TitleModel_base_one,
        comment_base_one: Comment_base_one,
        isDelete_base_one: Bool = false
    ) {
        if let index_base_one = postIndex_base_one(for: post_base_one) {
            posts_base_one[index_base_one].reviews_base_one.removeAll {
                $0.commentId_base_one == comment_base_one.commentId_base_one
            }
        }

        Load_base_one.showSuccess_base_one(
            message_base_one: isDelete_base_one ? "Deleted successfully." : "This comment will no longer appear.",
            delay_base_one: 1.5
        )
        notifyStateChange_base_one()
    }

    // MARK: - 公共方法 - 点赞管理

    /// 切换目标帖子的点赞状态并同步计数，未登录时引导登录。
    func likePost_base_one(post_base_one: TitleModel_base_one) {
        let userVM_base_one = UserViewModel_base_one.shared_base_one
        guard userVM_base_one.requireLogin_base_one() else { return }
        guard let index_base_one = postIndex_base_one(for: post_base_one) else {
            notifyStateChange_base_one()
            return
        }

        if isLikedPost_base_one(post_base_one: post_base_one) {
            userVM_base_one.removeLikeFromCurrentUser_base_one(post_base_one: post_base_one)
            posts_base_one[index_base_one].likes_base_one = max(0, posts_base_one[index_base_one].likes_base_one - 1)
        } else {
            userVM_base_one.addLikeToCurrentUser_base_one(post_base_one: post_base_one)
            posts_base_one[index_base_one].likes_base_one += 1
        }
        notifyStateChange_base_one()
    }

    /// 按帖子编号返回列表下标，未找到时返回空值。
    private func postIndex_base_one(for post_base_one: TitleModel_base_one) -> Int? {
        posts_base_one.firstIndex { $0.titleId_base_one == post_base_one.titleId_base_one }
    }

    /// 发送状态更新通知。
    private func notifyStateChange_base_one() {
        NotificationCenter.default.post(
            name: TitleViewModel_base_one.titleStateDidChangeNotification_base_one,
            object: nil
        )
    }
}
