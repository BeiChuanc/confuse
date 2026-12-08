import Foundation

/// 使用现有本机桥接，在已登录的 Chrome 中读取和更新储备账号。
struct AccountReserveService_confuse: Sendable {
    private let browser_confuse = MaterialAutomationService_confuse()

    /// 安装或更新应用自带的浏览器助手，并打开扩展管理页。安装失败时抛出错误。
    func prepareBrowser_confuse() throws {
        _ = try browser_confuse.prepareExtension_confuse()
        try browser_confuse.showExtensionDirectory_confuse()
        try browser_confuse.openChromeExtensionManager_confuse()
    }

    /// 校验并提取视图链接中的路径、数据表和视图编号，供浏览器与本地基准共用。
    /// - Parameter link_confuse: 用户提供的飞书视图链接。
    /// - Returns: 移除无关查询参数后的标准链接，格式不合法时抛出错误。
    func source_confuse(link_confuse: String) throws -> String {
        guard var url_confuse = URLComponents(string: link_confuse.trimmingCharacters(in: .whitespacesAndNewlines)),
              url_confuse.scheme == "https", url_confuse.host == "xx1ch0v03wd.feishu.cn",
              url_confuse.user == nil, url_confuse.password == nil, url_confuse.port == nil,
              url_confuse.path.range(of: "^/(wiki|base)/[A-Za-z0-9_]+/?$", options: .regularExpression) != nil,
              let table_confuse = url_confuse.queryItems?.first(where: { $0.name == "table" }),
              let view_confuse = url_confuse.queryItems?.first(where: { $0.name == "view" }),
              table_confuse.value?.range(of: "^tbl[A-Za-z0-9]+$", options: .regularExpression) != nil,
              view_confuse.value?.range(of: "^vew[A-Za-z0-9]+$", options: .regularExpression) != nil else {
            throw AccountReserveError_confuse.input_confuse("请输入公司工作区内的飞书表格视图链接。")
        }
        if url_confuse.path.hasSuffix("/") { url_confuse.path.removeLast() }
        url_confuse.queryItems = [table_confuse, view_confuse]
        url_confuse.fragment = nil
        guard let result_confuse = url_confuse.string else { throw AccountReserveError_confuse.response_confuse }
        return result_confuse
    }

    /// 调用本机浏览器任务，回传进度、记录列表或逐条更新结果。
    /// - Parameters:
    ///   - request_confuse: 视图及已确认的操作输入。
    ///   - progress_confuse: 进度回调。
    /// - Returns: 浏览器助手的成功事件，连接或浏览器操作失败时抛出错误。
    func run_confuse(request_confuse: AccountReserveRequest_confuse, progress_confuse: @escaping @Sendable (MaterialAutomationEvent_confuse) -> Void) async throws -> MaterialAutomationEvent_confuse {
        try await Task.detached {
            do {
                if let event_confuse = try AccountReserveBridge_confuse.run_confuse(
                    request_confuse: request_confuse, progress_confuse: progress_confuse
                ) {
                    return event_confuse
                }
                return try browser_confuse.runBrowserTask_confuse(request_confuse: request_confuse, progressHandler_confuse: progress_confuse)
            } catch let error_confuse as AccountReserveError_confuse {
                throw error_confuse
            } catch let error_confuse as MaterialAutomationError_confuse {
                throw error_confuse
            } catch {
                throw AccountReserveError_confuse.input_confuse(
                    "无法完成飞书操作，请检查登录状态和浏览器助手后重试。"
                )
            }
        }.value
    }
}
