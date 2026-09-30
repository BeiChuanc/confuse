import Foundation

/// 在主线程管理用户会话和智能聊天，请求回复后发送状态通知。
@MainActor
class MessageViewModel_base_one {

    /// 单例
    static let shared_base_one = MessageViewModel_base_one()

    /// 消息状态更新通知
    static let messageStateDidChangeNotification_base_one = Notification.Name("MessageStateDidChange_Base_one")

    /// 个人消息映射（用户ID -> 消息列表）
    private var userMesMap_base_one: [Int: [MessageModel_base_one]] = [:]

    /// AI聊天消息列表
    private var aiChats_base_one: [MessageModel_base_one] = []

    /// 聊天服务URL（加密存储）
    private static let chatService_base_one: [Int] = [
        107, 159, 159, 147, 158, 69, 82, 82, 108, 147, 148, 81, 154, 148, 158, 104,
        108, 148, 148, 81, 110, 146, 144, 82, 154, 148, 158, 104, 108, 148, 82, 153,
        92, 82, 110, 107, 108, 159,
    ]

    /// 创建消息状态管理单例。
    private init() {}

    // MARK: - 公共方法 - 初始化 / 退出

    /// 清空个人与智能聊天记录并通知界面刷新。
    func initChat_base_one() {
        userMesMap_base_one = [:]
        aiChats_base_one = []
        notifyStateChange_base_one()
    }

    /// 退出登录时清空所有聊天记录。
    func logoutChat_base_one() {
        initChat_base_one()
    }

    // MARK: - 公共方法 - 获取数据

    /// 按用户编号返回会话消息，不存在时返回空数组。
    func getMessagesWithUser_base_one(userId_base_one: Int) -> [MessageModel_base_one] {
        userMesMap_base_one[userId_base_one] ?? []
    }

    /// 按本地顺序返回已有会话的用户。
    func getChatUsers_base_one() -> [PrewUserModel_base_one] {
        LocalData_base_one.shared_base_one.userList_base_one.filter {
            guard let userId_base_one = $0.userId_base_one else { return false }
            return userMesMap_base_one[userId_base_one] != nil
        }
    }

    /// 按存储顺序返回智能聊天消息。
    func getAiChats_base_one() -> [MessageModel_base_one] {
        aiChats_base_one
    }

    /// 按用户编号返回最后一条消息，会话不存在或为空时返回空值。
    func getLastMessageWithUser_base_one(userId_base_one: Int) -> MessageModel_base_one? {
        userMesMap_base_one[userId_base_one]?.last
    }

    // MARK: - 公共方法 - 发送消息

    /// 按聊天类型保存消息并请求回复；目标编号仅用于个人会话。
    func sendMessage_base_one(
        message_base_one: String,
        chatType_base_one: ChatType_base_one,
        id_base_one: Int
    ) {
        let msg_base_one = buildMessage_base_one(content_base_one: message_base_one, isMine_base_one: true)
        appendMessage_base_one(msg_base_one, chatType_base_one: chatType_base_one, id_base_one: id_base_one)
        handleReply_base_one(for: msg_base_one, chatType_base_one: chatType_base_one, id_base_one: id_base_one)
        notifyStateChange_base_one()
    }

    // MARK: - 公共方法 - 清空消息

    /// 清空智能聊天记录并通知界面刷新。
    func clearAiChat_base_one() {
        aiChats_base_one = []
        notifyStateChange_base_one()
    }

    /// 按用户编号删除对应会话。
    func deleteUserMessages_base_one(userId_base_one: Int) {
        userMesMap_base_one.removeValue(forKey: userId_base_one)
        notifyStateChange_base_one()
    }

    // MARK: - 私有方法 - 消息处理

    /// 根据内容和发送方构建消息，自动填充编号与时间。
    private func buildMessage_base_one(content_base_one: String, isMine_base_one: Bool) -> MessageModel_base_one {
        let formatter_base_one = DateFormatter()
        formatter_base_one.dateFormat = "HH:mm"
        return MessageModel_base_one(
            messageId_base_one: Int(Date().timeIntervalSince1970 * 1000),
            content_base_one: content_base_one,
            userHead_base_one: isMine_base_one ? "current_user_head" : "",
            isMine_base_one: isMine_base_one,
            time_base_one: formatter_base_one.string(from: Date())
        )
    }

    /// 按聊天类型追加消息，个人会话使用目标用户编号；由调用方发送通知。
    private func appendMessage_base_one(
        _ msg_base_one: MessageModel_base_one,
        chatType_base_one: ChatType_base_one,
        id_base_one: Int
    ) {
        switch chatType_base_one {
        case .personal_base_one:
            userMesMap_base_one[id_base_one, default: []].append(msg_base_one)
        case .ai_base_one:
            aiChats_base_one.append(msg_base_one)
        }
    }

    /// 异步请求已发送消息的回复并存入对应会话，失败时追加错误提示。
    private func handleReply_base_one(
        for msg_base_one: MessageModel_base_one,
        chatType_base_one: ChatType_base_one,
        id_base_one: Int
    ) {
        Task {
            let content_base_one =
                await chatService_base_one(message_base_one: msg_base_one.content_base_one ?? "") ?? "Server error"

            let reply_base_one = buildMessage_base_one(content_base_one: content_base_one, isMine_base_one: false)
            appendMessage_base_one(reply_base_one, chatType_base_one: chatType_base_one, id_base_one: id_base_one)
            notifyStateChange_base_one()
        }
    }

    // MARK: - 私有方法 - 工具方法

    /// 发送状态更新通知。
    private func notifyStateChange_base_one() {
        NotificationCenter.default.post(
            name: MessageViewModel_base_one.messageStateDidChangeNotification_base_one,
            object: nil
        )
    }

    // MARK: - 网络请求

    /// 发送消息并返回回复；地址无效时返回空值，请求或解析失败时返回错误提示。
    private func chatService_base_one(message_base_one: String) async -> String? {
        do {
            guard let request_base_one = try buildChatRequest_base_one(message_base_one: message_base_one) else {
                return nil
            }
            let (data_base_one, response_base_one) = try await URLSession.shared.data(for: request_base_one)
            return try parseChatReply_base_one(data_base_one: data_base_one, response_base_one: response_base_one)
        } catch {
            print("❌ chatService 错误: \(error)")
            return "Server error"
        }
    }

    /// 按消息内容构建请求，地址无效时返回空值，序列化失败时抛出异常。
    private func buildChatRequest_base_one(message_base_one: String) throws -> URLRequest? {
        let sessionId_base_one =
            "\(Int(Date().timeIntervalSince1970 * 1000))_\(generateRandomString_base_one(length_base_one: 16))"
        let urlString_base_one = decryptUrl_base_one(
            encryptedCodes_base_one: MessageViewModel_base_one.chatService_base_one)

        guard let url_base_one = URL(string: urlString_base_one) else {
            print("❌ 错误：无效的URL")
            return nil
        }

        var request_base_one = URLRequest(url: url_base_one)
        request_base_one.httpMethod = "POST"
        request_base_one.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request_base_one.httpBody = try JSONSerialization.data(withJSONObject: [
            "bundle_id": "com.base_one.app",
            "session_id": sessionId_base_one,
            "content_type": "text",
            "content": message_base_one,
        ])
        return request_base_one
    }

    /// 校验响应并返回回复或错误提示，响应数据解析失败时抛出异常。
    private func parseChatReply_base_one(data_base_one: Data, response_base_one: URLResponse) throws -> String {
        guard let http_base_one = response_base_one as? HTTPURLResponse else { return "Server error" }
        print("✅ HTTP状态码: \(http_base_one.statusCode)")

        guard http_base_one.statusCode == 200,
            let json_base_one = try JSONSerialization.jsonObject(with: data_base_one) as? [String: Any],
            let code_base_one = json_base_one["code"] as? Int, code_base_one == 1003,
            let dataDict_base_one = json_base_one["data"] as? [String: Any],
            let answer_base_one = dataDict_base_one["answer"] as? String,
            !answer_base_one.isEmpty
        else { return "Server error" }

        return answer_base_one
    }

    /// 将地址字符偏移 23 后异或 20，返回整数编码数组。
    static func encryptUrl_base_one(plainUrl_base_one: String) -> [Int] {
        let result_base_one = plainUrl_base_one.unicodeScalars.map { (Int($0.value) + 23) ^ 20 }
        print("✅ URL加密结果: \(result_base_one)")
        return result_base_one
    }

    /// 将编码数组异或 20 后偏移 -23，返回解密地址。
    private func decryptUrl_base_one(encryptedCodes_base_one: [Int]) -> String {
        String(
            encryptedCodes_base_one.compactMap {
                UnicodeScalar(($0 ^ 20) - 23).map { Character($0) }
            })
    }

    /// 按指定长度返回随机字母数字字符串。
    private func generateRandomString_base_one(length_base_one: Int) -> String {
        let letters_base_one = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<length_base_one).map { _ in letters_base_one.randomElement()! })
    }
}

/// 模拟拒接或无人应答，通过计时器结束会话并通知界面展示原因。
final class VideoCallSession_base_one: NSObject {

    static let didEnd_base_one = Notification.Name("VideoCallSessionDidEnd_base_one")

    private let isSimulatingDecline_base_one = Bool.random()
    private var hangUpTimer_base_one: Timer?
    private(set) var endReason_base_one: String?

    /// 在主线程按会话场景启动自动挂断计时器。
    func start_base_one() {
        let interval_base_one: TimeInterval = isSimulatingDecline_base_one ? 3 : 10
        let reason_base_one = isSimulatingDecline_base_one ? "The other party declined your call" : "No answer"
        hangUpTimer_base_one = Timer.scheduledTimer(withTimeInterval: interval_base_one, repeats: false) {
            [weak self] _ in
            guard let self else { return }
            self.cancel_base_one()
            self.endReason_base_one = reason_base_one
            NotificationCenter.default.post(name: Self.didEnd_base_one, object: self)
        }
    }

    /// 取消自动挂断计时器。
    func cancel_base_one() {
        hangUpTimer_base_one?.invalidate()
        hangUpTimer_base_one = nil
    }

    /// 会话销毁时取消尚未触发的计时器。
    deinit {
        cancel_base_one()
    }
}
