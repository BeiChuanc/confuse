import Foundation
import UIKit

// MARK: 数据模型定义

/// 预制用户模型，集中保存资料、社交计数及喜欢的帖子；显式编码键保持历史数据兼容。
class PrewUserModel_base_one: NSObject, Codable {

    /// 用户ID
    var userId_base_one: Int?

    /// 用户名字
    var userName_base_one: String?

    /// 用户简介
    var userIntroduce_base_one: String?

    /// 用户头像
    var userHead_base_one: String?

    /// 用户媒体
    var userMedia_base_one: [String]?

    /// 用户喜欢帖子列表
    var userLike_base_one: [TitleModel_base_one] = []

    /// 用户关注数
    var userFollow_base_one: Int?

    /// 用户粉丝数
    var userFans_base_one: Int?

    /// 创建空用户模型。
    override init() {
        super.init()
    }

    /// 按传入字段创建模型。
    init(
        userId_base_one: Int? = nil,
        userName_base_one: String? = nil,
        userIntroduce_base_one: String? = nil,
        userHead_base_one: String? = nil,
        userMedia_base_one: [String]? = nil,
        userLike_base_one: [TitleModel_base_one] = [],
        userFollow_base_one: Int? = nil,
        userFans_base_one: Int? = nil
    ) {
        self.userId_base_one = userId_base_one
        self.userName_base_one = userName_base_one
        self.userIntroduce_base_one = userIntroduce_base_one
        self.userHead_base_one = userHead_base_one
        self.userMedia_base_one = userMedia_base_one
        self.userLike_base_one = userLike_base_one
        self.userFollow_base_one = userFollow_base_one
        self.userFans_base_one = userFans_base_one
        super.init()
    }

    /// 保留历史编码字段。
    private enum CodingKeys: String, CodingKey {
        case userId_base_one = "userId_Base_one"
        case userName_base_one = "userName_Base_one"
        case userIntroduce_base_one = "userIntroduce_Base_one"
        case userHead_base_one = "userHead_Base_one"
        case userMedia_base_one = "userMedia_Base_one"
        case userLike_base_one = "userLike_Base_one"
        case userFollow_base_one = "userFollow_Base_one"
        case userFans_base_one = "userFans_Base_one"
    }
}

/// 帖子模型，聚合作者信息、媒体、评论和点赞数，由帖子状态管理器统一维护。
class TitleModel_base_one: NSObject, Codable {

    /// 帖子ID
    var titleId_base_one: Int

    /// 拥有者ID
    var titleUserId_base_one: Int

    /// 拥有者昵称
    var titleUserName_base_one: String

    /// 帖子媒体
    var titleMeidas_base_one: [String]

    /// 帖子标题
    var title_base_one: String

    /// 帖子内容
    var titleContent_base_one: String

    /// 帖子评论列表
    var reviews_base_one: [Comment_base_one]

    /// 喜欢个数
    var likes_base_one: Int

    /// 按传入字段创建模型。
    init(
        titleId_base_one: Int,
        titleUserId_base_one: Int,
        titleUserName_base_one: String,
        titleMeidas_base_one: [String],
        title_base_one: String,
        titleContent_base_one: String,
        reviews_base_one: [Comment_base_one],
        likes_base_one: Int
    ) {
        self.titleId_base_one = titleId_base_one
        self.titleUserId_base_one = titleUserId_base_one
        self.titleUserName_base_one = titleUserName_base_one
        self.titleMeidas_base_one = titleMeidas_base_one
        self.title_base_one = title_base_one
        self.titleContent_base_one = titleContent_base_one
        self.reviews_base_one = reviews_base_one
        self.likes_base_one = likes_base_one
    }

    /// 保留历史编码字段。
    private enum CodingKeys: String, CodingKey {
        case titleId_base_one = "titleId_Base_one"
        case titleUserId_base_one = "titleUserId_Base_one"
        case titleUserName_base_one = "titleUserName_Base_one"
        case titleMeidas_base_one = "titleMeidas_Base_one"
        case title_base_one = "title_Base_one"
        case titleContent_base_one = "titleContent_Base_one"
        case reviews_base_one = "reviews_Base_one"
        case likes_base_one = "likes_Base_one"
    }
}

/// 当前用户模型，集中保存账号资料、发布内容与关注关系，由用户状态管理器驱动变更。
class LoginUserModel_base_one: NSObject, Codable {

    /// 用户ID
    var userId_base_one: Int?

    /// 用户密码
    var userPwd_base_one: String?

    /// 用户名称
    var userName_base_one: String?

    /// 用户自我介绍
    var userIntroduce_base_one: String?

    /// 用户头像
    var userHead_base_one: String?

    /// 用户发布帖子列表
    var userPosts_base_one: [TitleModel_base_one]

    /// 用户喜欢帖子列表
    var userLike_base_one: [TitleModel_base_one]

    /// 用户关注列表
    var userFollow_base_one: [PrewUserModel_base_one]

    /// 按传入字段创建模型。
    init(
        userId_base_one: Int? = nil,
        userPwd_base_one: String? = nil,
        userName_base_one: String? = nil,
        userIntroduce_base_one: String? = nil,
        userHead_base_one: String? = nil,
        userPosts_base_one: [TitleModel_base_one],
        userLike_base_one: [TitleModel_base_one],
        userFollow_base_one: [PrewUserModel_base_one]
    ) {
        self.userId_base_one = userId_base_one
        self.userPwd_base_one = userPwd_base_one
        self.userName_base_one = userName_base_one
        self.userIntroduce_base_one = userIntroduce_base_one
        self.userHead_base_one = userHead_base_one
        self.userPosts_base_one = userPosts_base_one
        self.userLike_base_one = userLike_base_one
        self.userFollow_base_one = userFollow_base_one
    }

    /// 保留历史编码字段。
    private enum CodingKeys: String, CodingKey {
        case userId_base_one = "userId_Base_one"
        case userPwd_base_one = "userPwd_Base_one"
        case userName_base_one = "userName_Base_one"
        case userIntroduce_base_one = "userIntroduce_Base_one"
        case userHead_base_one = "userHead_Base_one"
        case userPosts_base_one = "userPosts_Base_one"
        case userLike_base_one = "userLike_Base_one"
        case userFollow_base_one = "userFollow_Base_one"
    }
}

/// 消息模型，保存会话内容、发送方向和展示时间，以可选字段兼容原有数据。
class MessageModel_base_one: Codable {

    /// 消息ID
    var messageId_base_one: Int?

    /// 消息内容
    var content_base_one: String?

    /// 用户头像
    var userHead_base_one: String?

    /// 是否是我发送的
    var isMine_base_one: Bool?

    /// 消息时间
    var time_base_one: String?

    /// 按传入字段创建模型。
    init(
        messageId_base_one: Int? = nil,
        content_base_one: String? = nil,
        userHead_base_one: String? = nil,
        isMine_base_one: Bool? = nil,
        time_base_one: String? = nil
    ) {
        self.messageId_base_one = messageId_base_one
        self.content_base_one = content_base_one
        self.userHead_base_one = userHead_base_one
        self.isMine_base_one = isMine_base_one
        self.time_base_one = time_base_one
    }

    /// 保留历史编码字段。
    private enum CodingKeys: String, CodingKey {
        case messageId_base_one = "messageId_Base_one"
        case content_base_one = "content_Base_one"
        case userHead_base_one = "userHead_Base_one"
        case isMine_base_one = "isMine_Base_one"
        case time_base_one = "time_Base_one"
    }
}

/// 评论模型，关联评论编号、作者身份与正文，支持随帖子一起编解码。
class Comment_base_one: NSObject, Codable {

    /// 评论ID
    var commentId_base_one: Int

    /// 评论用户uid
    var commentUserId_base_one: Int

    /// 评论用户昵称
    var commentUserName_base_one: String

    /// 评论内容
    var commentContent_base_one: String

    /// 按传入字段创建模型。
    init(
        commentId_base_one: Int,
        commentUserId_base_one: Int,
        commentUserName_base_one: String,
        commentContent_base_one: String
    ) {
        self.commentId_base_one = commentId_base_one
        self.commentUserId_base_one = commentUserId_base_one
        self.commentUserName_base_one = commentUserName_base_one
        self.commentContent_base_one = commentContent_base_one
    }

    /// 保留历史编码字段。
    private enum CodingKeys: String, CodingKey {
        case commentId_base_one = "commentId_Base_one"
        case commentUserId_base_one = "commentUserId_Base_one"
        case commentUserName_base_one = "commentUserName_Base_one"
        case commentContent_base_one = "commentContent_Base_one"
    }
}

/// 商品模型，保存购买标识、价格文本与展示标记，供商店服务和商品组件共同使用。
class StoreModel_base_one: NSObject {

    /// ID编号
    var id_base_one: Int?

    /// 商品ID
    var goodsId_base_one: String?

    /// 商品名字
    var goodsName_base_one: String?

    /// 商品价格
    var goodsPrice_base_one: String?

    /// 是否顶部商品
    var goodIsTop_base_one: Bool?

    /// 是否特殊商品
    var goodIsSpecial_base_one: Bool?

    /// 是否VIP商品
    var goodIsVIP_base_one: Bool?

    /// 按传入字段创建模型。
    init(
        id_base_one: Int? = nil,
        goodsId_base_one: String? = nil,
        goodsName_base_one: String? = nil,
        goodsPrice_base_one: String? = nil,
        goodIsTop_base_one: Bool? = false,
        goodIsLimit_base_one: Bool? = false,
        goodIsVIP_base_one: Bool? = false
    ) {
        self.id_base_one = id_base_one
        self.goodsId_base_one = goodsId_base_one
        self.goodsName_base_one = goodsName_base_one
        self.goodsPrice_base_one = goodsPrice_base_one
        self.goodIsTop_base_one = goodIsTop_base_one
        self.goodIsSpecial_base_one = goodIsLimit_base_one
        self.goodIsVIP_base_one = goodIsVIP_base_one
        super.init()
    }
}

/// 统一描述媒体展示方式，页面只根据类型选择相应布局。
enum MediaType_base_one {
    case image_base_one
    case video_base_one
    case none_base_one
}

/// 保存媒体路径解析结果，隔离资源查找与页面渲染。
enum MediaSource_base_one {
    case systemIcon_base_one(UIImage)
    case image_base_one(UIImage)
    case network_base_one(URL?)
    case video_base_one(URL)
    case unavailable_base_one
}

/// 媒体选择的数据契约，保留选择器原有的嵌套类型接口。
extension MediaPickerHelper_base_one {
    /// 描述允许选择的媒体范围，由工具层转换为系统过滤器。
    enum MediaType_base_one {
        case photo_base_one
        case video_base_one
        case photoAndVideo_base_one
    }

    /// 保存选择结果，分别承载图片、视频地址和取消状态。
    enum PickerResult_base_one {
        case photo_base_one(image_base_one: UIImage)
        case video_base_one(url_base_one: URL)
        case cancelled_base_one
    }
}

/// 消息类型枚举，用于选择个人会话映射或智能聊天列表。
enum ChatType_base_one {
    /// 个人聊天
    case personal_base_one
    /// AI聊天
    case ai_base_one
}

/// 登出类型枚举
enum LogOutType_base_one {
    /// 删除账号
    case delete_base_one
    /// 普通登出
    case logout_base_one
}
