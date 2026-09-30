import Foundation

/// 本地数据单例，管理预制用户、帖子和商品并提供查询。
final class LocalData_base_one {

    static let shared_base_one = LocalData_base_one()

    /// 用户列表
    var userList_base_one: [PrewUserModel_base_one] = []

    /// 帖子列表
    var titleList_base_one: [TitleModel_base_one] = []

    /// 礼物、订阅商品。
    lazy var subscriptionGoods_base_one: [StoreModel_base_one] = [
        // 礼物
        StoreModel_base_one(
            id_base_one: 1,
            goodsId_base_one: "maki.pur.x1.1_9",
            goodsName_base_one: "1x",
            goodsPrice_base_one: "$4.99",
        ),
        StoreModel_base_one(
            id_base_one: 2,
            goodsId_base_one: "maki.pur.x5.6_9",
            goodsName_base_one: "5x",
            goodsPrice_base_one: "$6.99",
        ),
        StoreModel_base_one(
            id_base_one: 3,
            goodsId_base_one: "maki.pur.x10.9_9",
            goodsName_base_one: "10x",
            goodsPrice_base_one: "$9.99",
        ),
        StoreModel_base_one(
            id_base_one: 4,
            goodsId_base_one: "maki.pur.x30.19_9",
            goodsName_base_one: "30x",
            goodsPrice_base_one: "$19.99",
        ),
        StoreModel_base_one(
            id_base_one: 5,
            goodsId_base_one: "maki.pur.x50.29_9",
            goodsName_base_one: "50x",
            goodsPrice_base_one: "$29.99",
        ),
        StoreModel_base_one(
            id_base_one: 6,
            goodsId_base_one: "maki.pur.x100.49_9",
            goodsName_base_one: "100x",
            goodsPrice_base_one: "$49.99",
        ),
        StoreModel_base_one(
            id_base_one: 7,
            goodsId_base_one: "maki.pur.x200.99_9",
            goodsName_base_one: "200x",
            goodsPrice_base_one: "$99.99",
        ),

        // 会员订阅
        StoreModel_base_one(
            id_base_one: 9,
            goodsId_base_one: "praise.sub.1w.9_9",
            goodsName_base_one: "Premium (1w.)",
            goodsPrice_base_one: "$9.99",
            goodIsVIP_base_one: true
        ),
        StoreModel_base_one(
            id_base_one: 10,
            goodsId_base_one: "praise.sub.1m.19_9",
            goodsName_base_one: "Premium (1m.)",
            goodsPrice_base_one: "$19.99",
            goodIsVIP_base_one: true
        ),
        StoreModel_base_one(
            id_base_one: 11,
            goodsId_base_one: "praise.sub.3m.29_9",
            goodsName_base_one: "Premium (3m.)",
            goodsPrice_base_one: "$29.99",
            goodIsVIP_base_one: true
        ),
        StoreModel_base_one(
            id_base_one: 12,
            goodsId_base_one: "praise.sub.1y.69_9",
            goodsName_base_one: "Premium (1y.)",
            goodsPrice_base_one: "$69.99",
            goodIsVIP_base_one: true
        ),
    ]

    /// 限制为单例访问。
    private init() {}

    /// 生成用户、帖子及随机点赞关系。
    func initData_base_one() {
        initUsers_base_one()
        initPosts_base_one()
        setUserLikes_base_one()
    }

    /// 返回排除指定用户编号后的帖子，保留原顺序。
    func getPostsExcludingUser_base_one(userId_base_one: Int) -> [TitleModel_base_one] {
        titleList_base_one.filter { $0.titleUserId_base_one != userId_base_one }
    }

    /// 返回可评论用户，排除指定帖子作者编号。
    func getAvailableCommenters_base_one(postAuthorUserId_base_one: Int) -> [PrewUserModel_base_one] {
        userList_base_one.filter { $0.userId_base_one != postAuthorUserId_base_one }
    }
}

// MARK: - 静态数据源

/// 预制用户与帖子原始数据
private enum DataSource_base_one {

    /// 用户信息列表 (用户名, 简介, 头像URL, 相册URL)
    static let usersInfo_base_one: [(String, String, String, String)] = [
        ("EmberSeeker", "Love exploring around bonfires", "head1", "head1"),
        ("ForestWhisper", "Nature enthusiast and storyteller", "head2", "head2"),
        ("FlameJumper", "Adventure seeker and fire dancer", "head3", "head3"),
        ("AshesToArt", "Turning moments into memories", "head4", "head4"),
        ("NightGlow", "Capturing the magic of firelight", "head5", "head5"),
    ]

    /// 帖子信息列表 (标题, 内容, 媒体URL)
    static let postsInfo_base_one: [(String, String, String)] = [
        (
            "Perfect Bonfire Night",
            "The bonfire crackles softly, wrapping every face in warm light; we pass around s'mores, and stories flow as freely as the laughter. This is the kind of night that stays with you long after the embers fade.",
            "title1"
        ),
        (
            "Magical Firelight",
            "There's something magical about firelight—it turns ordinary moments into treasures. Sitting here, feeling the warmth on my hands and listening to friends chat, I realize happiness is just this simple.",
            "title2"
        ),
        (
            "Dancing Flames",
            "The flames dance and flicker, casting gentle shadows on the grass. No loud noises, no rush—just the glow of fire, the breeze, and people who make the night feel like home.",
            "title3"
        ),
        (
            "Warm Hearts",
            "As the night grows darker, the bonfire burns brighter. It's not just the fire that warms us, but the company, the shared smiles, and the quiet connection between every heart here.",
            "title4"
        ),
        (
            "Glowing Memories",
            "Look at this glowing fire and the grinning faces around it—this is what good nights are made of! Tag the person you'd drag to sit with you by such a bonfire.",
            "title5"
        ),
        (
            "Absolute Perfection",
            "Last night's bonfire was absolute perfection: great friends, crispy marshmallows, and a fire that burned steady till midnight. Who's got a bonfire story to top this?",
            "title6"
        ),
        (
            "Fire Family",
            "I used to think bonfires were just about fire, but now I know it's about the people. This crew turned a simple fire into an unforgettable night.",
            "title7"
        ),
        (
            "Fun Activities",
            "We spent hours around this bonfire: singing off-key, playing silly games, and even debating whether the fire is orange or red. What's your go-to bonfire activity?",
            "title8"
        ),
        (
            "Stars and Fire",
            "Above us, the sky is dotted with stars; below us, the bonfire paints the night in warm hues. The universe feels so big, yet this little circle of fire and friends makes everything feel so close.",
            "title8"
        ),
        (
            "Peaceful Embers",
            "Embers drift up like tiny fireflies, mixing with the stars in the dark. I sit here, quiet, and let the warmth seep into my bones—this is the peace I've been craving.",
            "title10"
        ),
    ]

    /// 评论列表 (评论1, 评论2)
    static let comments_base_one: [(String, String)] = [
        (
            "This looks absolutely magical! Nothing beats a bonfire with good friends",
            "S'mores and stories by the fire—that's the perfect night right there!"
        ),
        (
            "You captured the essence of what makes bonfires special! Love this vibe",
            "The simplicity of firelight and friendship is truly magical. Beautiful moment!"
        ),
        (
            "Those dancing flames and peaceful vibes—I can feel the warmth through the screen!",
            "This is exactly what I needed to see today. Time to plan a bonfire night!"
        ),
        (
            "The connection between hearts around a fire is something special. Beautifully said!",
            "Love how you describe the warmth coming from both the fire and the company"
        ),
        (
            "Already know who I'd tag for this! Nothing beats bonfire nights with the right people",
            "First thing I'd share? Probably my terrible ghost stories! Who's with me?"
        ),
        (
            "Our bonfire story: We accidentally used green wood and it wouldn't stop smoking!",
            "Crispy marshmallows till midnight sounds perfect! Need to organize one soon"
        ),
        (
            "Your fire family sounds amazing! Count me in for round two",
            "It really is all about the people. The fire is just an excuse to gather!"
        ),
        (
            "Off-key singing is mandatory at our bonfires too! Also love the fire color debate",
            "My go-to activity: trying to roast the perfect marshmallow"
        ),
        (
            "The stars above and fire below—this is poetry in real life!",
            "That feeling of the universe being big yet feeling so close... perfectly captured!"
        ),
        (
            "The embers mixing with stars is such a beautiful image. Pure peace",
            "Sometimes we just need warmth seeping into our bones and quiet moments"
        ),
    ]
}

// MARK: - 数据生成

private extension LocalData_base_one {

    /// 生成用户，随机设置关注数与粉丝数。
    func initUsers_base_one() {
        userList_base_one = DataSource_base_one.usersInfo_base_one.enumerated().map {
            index_base_one, info_base_one in
            let (name_base_one, intro_base_one, head_base_one, album_base_one) = info_base_one
            let user_base_one = PrewUserModel_base_one()
            user_base_one.userId_base_one = index_base_one + 10
            user_base_one.userName_base_one = name_base_one
            user_base_one.userIntroduce_base_one = intro_base_one
            user_base_one.userHead_base_one = head_base_one
            user_base_one.userMedia_base_one = [album_base_one]
            user_base_one.userLike_base_one = []
            user_base_one.userFollow_base_one = 15 + Int.random(in: 1...50)
            user_base_one.userFans_base_one = 20 + Int.random(in: 1...50)
            return user_base_one
        }
    }

    /// 循环分配帖子作者；没有用户时清空帖子。
    func initPosts_base_one() {
        let users_base_one = userList_base_one
        guard !users_base_one.isEmpty else {
            titleList_base_one = []
            return
        }

        titleList_base_one = DataSource_base_one.postsInfo_base_one.enumerated().map {
            index_base_one, info_base_one in
            let (title_base_one, content_base_one, media_base_one) = info_base_one
            let author_base_one = users_base_one[index_base_one % users_base_one.count]
            let authorId_base_one = author_base_one.userId_base_one ?? 0

            return TitleModel_base_one(
                titleId_base_one: index_base_one + 20,
                titleUserId_base_one: authorId_base_one,
                titleUserName_base_one: author_base_one.userName_base_one ?? "",
                titleMeidas_base_one: [media_base_one],
                title_base_one: title_base_one,
                titleContent_base_one: content_base_one,
                reviews_base_one: generateComments_base_one(
                    postIndex_base_one: index_base_one, postAuthorUserId_base_one: authorId_base_one),
                likes_base_one: Int.random(in: 10..<160)
            )
        }
    }

    /// 按帖子索引返回两条评论，排除帖子作者；可用用户不足两人时返回空数组。
    func generateComments_base_one(postIndex_base_one: Int, postAuthorUserId_base_one: Int)
        -> [Comment_base_one]
    {
        let available_base_one = getAvailableCommenters_base_one(
            postAuthorUserId_base_one: postAuthorUserId_base_one)
        guard available_base_one.count >= 2 else { return [] }

        let commenter1_base_one = available_base_one[postIndex_base_one % available_base_one.count]
        let commenter2_base_one = available_base_one[(postIndex_base_one + 1) % available_base_one.count]
        let (text1_base_one, text2_base_one) = DataSource_base_one.comments_base_one[
            postIndex_base_one % DataSource_base_one.comments_base_one.count]

        return [
            makeComment_base_one(
                id_base_one: postIndex_base_one * 2 + 1, user_base_one: commenter1_base_one,
                content_base_one: text1_base_one),
            makeComment_base_one(
                id_base_one: postIndex_base_one * 2 + 2, user_base_one: commenter2_base_one,
                content_base_one: text2_base_one),
        ]
    }

    /// 随机分配两篇非本人帖子，数量不足时保留原顺序。
    func setUserLikes_base_one() {
        for user_base_one in userList_base_one {
            let posts_base_one = getPostsExcludingUser_base_one(userId_base_one: user_base_one.userId_base_one ?? 0)
            user_base_one.userLike_base_one =
                posts_base_one.count > 2
                ? Array(posts_base_one.shuffled().prefix(2)) : posts_base_one
        }
    }

    /// 使用评论编号、作者和正文构建评论模型。
    func makeComment_base_one(id_base_one: Int, user_base_one: PrewUserModel_base_one, content_base_one: String)
        -> Comment_base_one
    {
        Comment_base_one(
            commentId_base_one: id_base_one,
            commentUserId_base_one: user_base_one.userId_base_one ?? 0,
            commentUserName_base_one: user_base_one.userName_base_one ?? "",
            commentContent_base_one: content_base_one
        )
    }
}
