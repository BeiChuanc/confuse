import AuthenticationServices
import Foundation
import UIKit

/// 在主线程集中管理登录用户、资料和互动记录，修改后发送状态通知。
@MainActor
class UserViewModel_base_one {

    /// 单例
    static let shared_base_one = UserViewModel_base_one()

    /// 用户状态更新通知
    static let userStateDidChangeNotification_base_one = Notification.Name("UserStateDidChange_Base_one")

    /// 当前登录用户
    private var loggedUser_base_one: LoginUserModel_base_one?

    /// 默认用户（游客）
    private let defaultUser_base_one = LoginUserModel_base_one(
        userId_base_one: 0,
        userPwd_base_one: nil,
        userName_base_one: "Guest",
        userIntroduce_base_one: "Nothing yet.",
        userHead_base_one: "default_avatar",
        userPosts_base_one: [],
        userLike_base_one: [],
        userFollow_base_one: []
    )

    /// 创建用户状态管理单例。
    private init() {}

    /// 是否已登录
    var isLoggedIn_base_one: Bool {
        loggedUser_base_one?.userId_base_one != 0
    }

    /// 返回当前登录用户，未登录时返回游客。
    func getCurrentUser_base_one() -> LoginUserModel_base_one {
        loggedUser_base_one ?? defaultUser_base_one
    }

    /// 重置为游客并通知界面刷新。
    func initUser_base_one() {
        loggedUser_base_one = defaultUser_base_one
        notifyStateChange_base_one()
    }

    // MARK: - 登录 / 登出

    /// 按用户编号登录，延迟显示结果并跳转首页。
    func loginById_base_one(userId_base_one: Int) {
        Load_base_one.showLoading_base_one(message_base_one: "Logging in...")

        let localUser_base_one = LocalData_base_one.shared_base_one.userList_base_one.first {
            $0.userId_base_one == userId_base_one
        }

        loggedUser_base_one = LoginUserModel_base_one(
            userId_base_one: userId_base_one,
            userPwd_base_one: nil,
            userName_base_one: "Wanderer",
            userIntroduce_base_one: localUser_base_one?.userIntroduce_base_one ?? "Nothing yet.",
            userHead_base_one: "user_avatar",
            userPosts_base_one: [],
            userLike_base_one: [],
            userFollow_base_one: []
        )

        Task {
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            Load_base_one.dismissLoading_base_one()
            Load_base_one.showSuccess_base_one(message_base_one: "Login successful!")
            Navigation_base_one.switchToTabbar_base_one(animated: true)
            notifyStateChange_base_one()
        }
    }

    /// 按登出类型重置用户状态，未登录时引导登录。
    func logout_base_one(logoutType_base_one: LogOutType_base_one) {
        guard requireLogin_base_one() else { return }

        loggedUser_base_one = defaultUser_base_one
        MessageViewModel_base_one.shared_base_one.clearAiChat_base_one()
        LocalData_base_one.shared_base_one.initData_base_one()
        notifyStateChange_base_one()
        Navigation_base_one.switchToTabbar_base_one()

        Task {
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            if logoutType_base_one == .delete_base_one {
                Load_base_one.showInfo_base_one(
                    message_base_one:
                        "The account will be deleted after 24 hours. If you log in within 24 hours, it will be considered a logout failure.",
                    delay_base_one: 3.0
                )
            } else {
                Load_base_one.showSuccess_base_one(message_base_one: "Logout successful")
            }
        }
    }

    // MARK: - 用户信息更新

    /// 将头像路径更新为指定值。
    func updateHead_base_one(headUrl_base_one: String) {
        updateProfile_base_one(
            keyPath_base_one: \.userHead_base_one,
            value_base_one: headUrl_base_one,
            successMessage_base_one: "Avatar updated successfully"
        )
    }

    /// 将昵称更新为指定值。
    func updateName_base_one(userName_base_one: String) {
        updateProfile_base_one(
            keyPath_base_one: \.userName_base_one,
            value_base_one: userName_base_one,
            successMessage_base_one: "Name updated successfully"
        )
    }

    /// 将自我介绍更新为指定内容。
    func updateIntroduce_base_one(userIntroduce_base_one: String) {
        updateProfile_base_one(
            keyPath_base_one: \.userIntroduce_base_one,
            value_base_one: userIntroduce_base_one,
            successMessage_base_one: "Bio updated successfully"
        )
    }

    /// 显示封面更新提示并通知刷新；封面路径暂不保存。
    func uploadCover_base_one(coverUrl_base_one: String) {
        Load_base_one.showSuccess_base_one(message_base_one: "Cover updated successfully")
        notifyStateChange_base_one()
    }

    // MARK: - 打卡功能

    /// 返回今日打卡状态，当前固定为未打卡。
    func hasCheckedInToday_base_one() -> Bool { false }

    /// 显示打卡结果并通知界面刷新。
    func checkIn_base_one() {
        guard !hasCheckedInToday_base_one() else {
            Load_base_one.showWarning_base_one(message_base_one: "You have already checked in today.")
            return
        }
        Load_base_one.showSuccess_base_one(
            message_base_one: "Check-in successful!",
            image_base_one: UIImage(systemName: "checkmark.seal.fill")
        )
        notifyStateChange_base_one()
    }

    // MARK: - 关注功能

    /// 返回当前用户的关注状态。
    func isFollowing_base_one(user_base_one: PrewUserModel_base_one) -> Bool {
        guard let logged_base_one = loggedUser_base_one else { return false }
        return logged_base_one.userFollow_base_one.contains { $0.userId_base_one == logged_base_one.userId_base_one }
    }

    /// 切换目标用户的关注状态，未登录时引导登录。
    func followUser_base_one(user_base_one: PrewUserModel_base_one) {
        guard requireLogin_base_one() else { return }

        if isFollowing_base_one(user_base_one: user_base_one) {
            loggedUser_base_one?.userFollow_base_one.removeAll { $0.userId_base_one == user_base_one.userId_base_one }
        } else {
            loggedUser_base_one?.userFollow_base_one.append(user_base_one)
        }
        notifyStateChange_base_one()
    }

    // MARK: - 举报功能

    /// 屏蔽目标用户并移除其聊天、帖子和本地记录；缺少用户编号时跳过。
    func reportUser_base_one(user_base_one: PrewUserModel_base_one) {
        guard let userId_base_one = user_base_one.userId_base_one else { return }

        MessageViewModel_base_one.shared_base_one.deleteUserMessages_base_one(userId_base_one: userId_base_one)
        TitleViewModel_base_one.shared_base_one.deleteUserPosts_base_one(userId_base_one: userId_base_one)
        LocalData_base_one.shared_base_one.userList_base_one.removeAll { $0.userId_base_one == userId_base_one }

        Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            Load_base_one.showSuccess_base_one(
                message_base_one: "This user will no longer appear.", delay_base_one: 2.0)
        }
        notifyStateChange_base_one()
    }

    // MARK: - 用户查询

    /// 返回指定编号是否属于当前登录用户。
    func isCurrentUser_base_one(userId_base_one: Int) -> Bool {
        loggedUser_base_one?.userId_base_one == userId_base_one
    }

    /// 按编号查找用户，未找到时返回对应编号的游客模型。
    func getUserById_base_one(userId_base_one: Int) -> PrewUserModel_base_one {
        if let found_base_one = LocalData_base_one.shared_base_one.userList_base_one.first(where: {
            $0.userId_base_one == userId_base_one
        }) {
            return found_base_one
        }
        let guest_base_one = PrewUserModel_base_one()
        guest_base_one.userId_base_one = userId_base_one
        guest_base_one.userName_base_one = "Guest"
        guest_base_one.userHead_base_one = "default_avatar"
        return guest_base_one
    }

    /// 按本地顺序返回用户列表。
    func getUserFollowRanking_base_one() -> [PrewUserModel_base_one] {
        LocalData_base_one.shared_base_one.userList_base_one
    }

    // MARK: - 帖子和点赞管理

    /// 将指定帖子加入当前用户的发布记录。
    func addPostToCurrentUser_base_one(post_base_one: TitleModel_base_one) {
        guard loggedUser_base_one != nil else { return }
        loggedUser_base_one?.userPosts_base_one.append(post_base_one)
        notifyStateChange_base_one()
    }

    /// 按帖子编号移除当前用户的发布记录。
    func removePostFromCurrentUser_base_one(post_base_one: TitleModel_base_one) {
        guard loggedUser_base_one != nil else { return }
        loggedUser_base_one?.userPosts_base_one.removeAll { $0.titleId_base_one == post_base_one.titleId_base_one }
        notifyStateChange_base_one()
    }

    /// 将指定帖子加入喜欢列表，已有记录时跳过。
    func addLikeToCurrentUser_base_one(post_base_one: TitleModel_base_one) {
        guard let user_base_one = loggedUser_base_one,
            !user_base_one.userLike_base_one.contains(where: { $0.titleId_base_one == post_base_one.titleId_base_one })
        else { return }
        user_base_one.userLike_base_one.append(post_base_one)
        notifyStateChange_base_one()
    }

    /// 按帖子编号移除当前用户的喜欢记录。
    func removeLikeFromCurrentUser_base_one(post_base_one: TitleModel_base_one) {
        guard loggedUser_base_one != nil else { return }
        loggedUser_base_one?.userLike_base_one.removeAll { $0.titleId_base_one == post_base_one.titleId_base_one }
        notifyStateChange_base_one()
    }

    /// 返回当前用户是否喜欢指定帖子。
    func isLikedByCurrentUser_base_one(post_base_one: TitleModel_base_one) -> Bool {
        loggedUser_base_one?.userLike_base_one.contains { $0.titleId_base_one == post_base_one.titleId_base_one }
            ?? false
    }

    // MARK: - 登录校验

    /// 返回是否已登录，未登录时延迟引导登录。
    func requireLogin_base_one() -> Bool {
        guard isLoggedIn_base_one else {
            showLoginPrompt_base_one()
            return false
        }
        return true
    }

    /// 将指定资料字段更新为新值，显示成功提示并发送通知。
    private func updateProfile_base_one(
        keyPath_base_one: ReferenceWritableKeyPath<LoginUserModel_base_one, String?>,
        value_base_one: String,
        successMessage_base_one: String
    ) {
        guard let user_base_one = loggedUser_base_one else { return }
        user_base_one[keyPath: keyPath_base_one] = value_base_one
        Load_base_one.showSuccess_base_one(message_base_one: successMessage_base_one)
        notifyStateChange_base_one()
    }

    /// 发送状态更新通知。
    private func notifyStateChange_base_one() {
        NotificationCenter.default.post(
            name: UserViewModel_base_one.userStateDidChangeNotification_base_one,
            object: nil
        )
    }

    /// 延迟 0.5 秒跳转登录页。
    private func showLoginPrompt_base_one() {
        Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            Navigation_base_one.toLogin_base_one(style_base_one: .present_base_one)
        }
    }
}

// MARK: - 苹果授权管理

/// 保存苹果授权回调，通过系统代理解析授权结果。
@MainActor
class AppleLoginManager_base_one: NSObject {

    /// 当前视图控制器
    private weak var viewController_base_one: UIViewController?

    /// 成功回调
    private var successCallback_base_one: ((String) -> Void)?

    /// 失败回调
    private var failureCallback_base_one: ((String) -> Void)?

    /// 保存发起授权的页面控制器。
    init(viewController_base_one: UIViewController) {
        self.viewController_base_one = viewController_base_one
        super.init()
    }

    /// 发起苹果授权，成功回传账号，失败回传英文提示。
    func startAppleLogin_base_one(
        success_base_one: @escaping (String) -> Void,
        failure_base_one: @escaping (String) -> Void
    ) {
        self.successCallback_base_one = success_base_one
        self.failureCallback_base_one = failure_base_one

        let request_base_one = ASAuthorizationAppleIDProvider().createRequest()
        request_base_one.requestedScopes = [.fullName, .email]

        let authorizationController_base_one = ASAuthorizationController(authorizationRequests: [request_base_one])
        authorizationController_base_one.delegate = self
        authorizationController_base_one.presentationContextProvider = self
        authorizationController_base_one.performRequests()
    }
}

// MARK: - 苹果授权结果回调

extension AppleLoginManager_base_one: ASAuthorizationControllerDelegate {

    /// 解析系统授权结果并回传用户账号。
    nonisolated func authorizationController(
        controller controller_base_one: ASAuthorizationController,
        didCompleteWithAuthorization authorization_base_one: ASAuthorization
    ) {
        Task { @MainActor in
            switch authorization_base_one.credential {

            case let appleIDCredential_base_one as ASAuthorizationAppleIDCredential:
                let email_base_one = appleIDCredential_base_one.email ?? ""
                let userAcc_base_one = email_base_one.isEmpty ? "appleId" : email_base_one

                print("✅ Apple登录成功，用户账号：\(userAcc_base_one)")

                successCallback_base_one?(userAcc_base_one)

            case let userCredential_base_one as ASPasswordCredential:
                let user_base_one = userCredential_base_one.user

                print("✅ 密码凭证登录成功，用户：\(user_base_one)")

                successCallback_base_one?(user_base_one)

            default:
                print("❌ 未知授权类型")
                failureCallback_base_one?("Unknown authorization type")
            }
        }
    }

    /// 将系统授权错误转换为英文失败提示。
    nonisolated func authorizationController(
        controller controller_base_one: ASAuthorizationController, didCompleteWithError error_base_one: any Error
    ) {
        Task { @MainActor in
            guard let authError_base_one = error_base_one as? ASAuthorizationError else { return }
            let errorDetails_base_one: (message_base_one: String, log_base_one: String) =
                switch authError_base_one.code {
                case .unknown:
                    ("Unknown error", "❌ 授权未知错误")
                case .canceled:
                    ("Authorization canceled", "⚠️ 授权取消")
                case .invalidResponse:
                    ("Invalid response", "❌ 授权无效请求")
                case .notHandled:
                    ("Not handled", "❌ 授权未能处理")
                case .failed:
                    ("Authorization failed", "❌ 授权失败")
                case .notInteractive:
                    ("Not interactive", "❌ 授权非交互式")
                case .matchedExcludedCredential:
                    ("Matched excluded credential", "❌ 该凭证属于被排除的范围")
                case .credentialImport:
                    ("Credential import", "❌ 凭证导入")
                case .credentialExport:
                    ("Credential export", "❌ 凭证导出")
                case .preferSignInWithApple:
                    ("Prefer sign in with Apple", "❌ 偏好使用Apple登录")
                case .deviceNotConfiguredForPasskeyCreation:
                    ("Device not configured for Passkey creation", "❌ 设备未配置用于创建Passkey")
                @unknown default:
                    ("Unknown error", "❌ 授权其他原因")
                }
            print(errorDetails_base_one.log_base_one)
            failureCallback_base_one?(errorDetails_base_one.message_base_one)
        }
    }
}

// MARK: - 苹果授权窗口提供

extension AppleLoginManager_base_one: ASAuthorizationControllerPresentationContextProviding {

    /// 返回授权展示窗口，优先使用主窗口，无可用窗口时返回空窗口。
    func presentationAnchor(for controller_base_one: ASAuthorizationController) -> ASPresentationAnchor {
        if let windowScene_base_one = UIApplication.shared.connectedScenes.first as? UIWindowScene,
            let window_base_one = windowScene_base_one.windows.first(where: { $0.isKeyWindow })
        {
            return window_base_one
        }

        if let window_base_one = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first
        {
            return window_base_one
        }

        return ASPresentationAnchor()
    }
}
