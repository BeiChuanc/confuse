import Foundation

/// 保存浏览器报告的储备区域点击或协作选区变化，供桌面端按视图和显示名筛选。
struct AccountReserveClick_confuse: Decodable, Sendable {
    let source_confuse: String
    let name_confuse: String?
    let selection_confuse: Bool?
}

/// 保存开发者账号、参与人员及供批量填写使用的飞书记录编号。
struct AccountReserveRecord_confuse: Codable, Equatable, Identifiable, Sendable {
    let id_confuse: String
    let account_confuse: String
    let members_confuse: [String]

    /// 返回表格选择使用的稳定标识。
    var id: String { id_confuse }
}

/// 通过本机浏览器助手发起读取、批量填写或还原任务。
struct AccountReserveRequest_confuse: Encodable, Sendable {
    let command_confuse: String
    let tableLink_confuse: String
    var targets_confuse: [AccountReserveRecord_confuse] = []
    var names_confuse: [String] = []
    var targetCount_confuse: Int? = nil
    var undoRecords_confuse: [AccountReserveUndoRecord_confuse]? = nil
}

/// 收集已确认处理的记录和逐条失败原因，便于重试。
struct AccountReserveAssignment_confuse: Codable, Sendable {
    let records_confuse: [AccountReserveRecord_confuse]
    let failed_confuse: [AccountReserveAssignmentFailure_confuse]
    let updated_confuse: Int
    let unconfirmed_confuse: Bool
    let undoRecords_confuse: [AccountReserveUndoRecord_confuse]?
}

/// 记录同一飞书记录在填写前后的人员和进度，用于核对后还原。
struct AccountReserveUndoRecord_confuse: Codable, Sendable {
    let id_confuse: String
    let account_confuse: String
    let memberFieldID_confuse: String
    let progressFieldID_confuse: String
    let previousMembers_confuse: [String]
    let assignedMembers_confuse: [String]
    let previousProgress_confuse: String
    let assignedProgress_confuse: String
    let pasteOnlyPossible_confuse: Bool?
}

/// 收集已确认还原的记录，以及仍需处理的逐条反馈。
struct AccountReserveUndoResult_confuse: Codable, Sendable {
    let restoredIDs_confuse: [String]
    let failed_confuse: [AccountReserveAssignmentFailure_confuse]
}

/// 保留失败记录标识和对应的浏览器错误。
struct AccountReserveAssignmentFailure_confuse: Codable, Sendable {
    let id_confuse: String
    let message_confuse: String
}

/// 飞书储备账号功能的输入及桥接错误。
enum AccountReserveError_confuse: LocalizedError {
    case input_confuse(String)
    case response_confuse

    /// 返回可供界面展示的错误消息。
    var errorDescription: String? {
        switch self {
        case .input_confuse(let message_confuse): return message_confuse
        case .response_confuse: return "浏览器助手返回了无法识别的结果，请更新并重新加载扩展。"
        }
    }
}
