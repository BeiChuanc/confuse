import Foundation

/// 集中配置举报及删除文案，保留助手的嵌套访问方式。
extension ReportDeleteHelper_base_one {
    /// 统一配置帖子及评论的删除确认文案和按钮标题。
    enum DeleteAlertConfig_base_one {
        static let postTitle_base_one = "Delete Post"
        static let postMessage_base_one = "Are you sure you want to delete this post? This action cannot be undone."
        static let commentTitle_base_one = "Delete Comment"
        static let commentMessage_base_one =
            "Are you sure you want to delete this comment? This action cannot be undone."
        static let deleteButtonTitle_base_one = "Delete"
        static let cancelButtonTitle_base_one = "Cancel"
    }
}
