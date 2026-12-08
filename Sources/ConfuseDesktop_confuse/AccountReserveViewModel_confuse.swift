import SwiftUI

/// 管理储备账号的浏览器任务、目标数量及写入进度，并同步监控通知状态。
@MainActor
final class AccountReserveViewModel_confuse: ObservableObject {
    private static let defaultLink_confuse = "https://xx1ch0v03wd.feishu.cn/wiki/U197wBclBiHpzVkTISEc9jb0nHb?table=tblxo7NzaOIzo7yz&view=vewMnpNgGD"
    private static let sourceKey_confuse = "accountReserveViewLink_confuse"
    private static let membersKey_confuse = "accountReserveMembersByView_confuse"
    private static let collaboratorsKey_confuse = "accountReserveCollaborators_confuse"
    private static let defaultMemberNames_confuse = "周灿,瞿万珊"
    private static let assignmentTargetKey_confuse = "accountReserveAssignmentTarget_confuse"
    private static let undoKey_confuse = "accountReserveLatestUndoByView_confuse"
    private static let undoBatchSize_confuse = 100
    private static let batchSize_confuse = 500
    private static let assignmentRetryDelay_confuse: Duration = .milliseconds(500)

    @Published var tableLink_confuse: String {
        didSet {
            let nextSource_confuse = try? service_confuse.source_confuse(link_confuse: tableLink_confuse)
            if nextSource_confuse != monitoredSource_confuse {
                monitoredSource_confuse = nextSource_confuse
                clearTable_confuse()
            }
        }
    }
    @Published var selection_confuse: Set<String> = []
    @Published var selectedMembers_confuse: Set<String> = []
    @Published var memberNames_confuse = AccountReserveViewModel_confuse.defaultMemberNames_confuse
    @Published var collaboratorNames_confuse: String {
        didSet {
            defaults_confuse.set(collaboratorNames_confuse, forKey: Self.collaboratorsKey_confuse)
            collaboratorFilter_confuse = Set(Self.splitNames_confuse(collaboratorNames_confuse))
        }
    }
    @Published var assignmentTargetText_confuse: String {
        didSet {
            if let target_confuse = assignmentTarget_confuse {
                defaults_confuse.set(target_confuse, forKey: Self.assignmentTargetKey_confuse)
            }
        }
    }
    @Published private(set) var records_confuse: [AccountReserveRecord_confuse] = []
    @Published private(set) var failures_confuse: [AccountReserveAssignmentFailure_confuse] = []
    @Published private(set) var members_confuse: [String] = []
    @Published private(set) var membersError_confuse: String?
    @Published private(set) var notificationStatus_confuse = ""
    @Published private(set) var isRunning_confuse = false
    @Published private(set) var isAssigning_confuse = false
    @Published private(set) var isRestoring_confuse = false
    @Published private(set) var assignmentStopRequested_confuse = false
    @Published private(set) var progress_confuse = 0.0
    @Published private(set) var stage_confuse = ""
    @Published private(set) var hasLoaded_confuse = false
    @Published private(set) var status_confuse = ""
    @Published private(set) var isError_confuse = false
    @Published private var assignmentStarted_confuse: ContinuousClock.Instant?
    @Published private var assignmentDuration_confuse: Duration?
    @Published private var undoByView_confuse: [String: [AccountReserveUndoRecord_confuse]] = [:]

    private let defaults_confuse: UserDefaults
    private var source_confuse: String?
    private let service_confuse = AccountReserveService_confuse()
    private var monitoredSource_confuse: String?
    private var clickTask_confuse: Task<Void, Never>?
    private var webhookProvider_confuse: (() -> String)?
    private var clickNoticeSequence_confuse = 0
    private var collaboratorFilter_confuse: Set<String> = []
    private var assignmentWait_confuse: Task<Void, Never>?

    /// 恢复飞书视图、目标账号数、缓存名单和通知筛选，目标账号数默认两个。
    /// - Parameter defaults_confuse: 存放账号储备配置的本地偏好设置。
    init(defaults_confuse: UserDefaults = .standard) {
        let link_confuse = defaults_confuse.string(forKey: Self.sourceKey_confuse) ?? Self.defaultLink_confuse
        let collaborators_confuse = defaults_confuse.string(forKey: Self.collaboratorsKey_confuse) ?? ""
        self.defaults_confuse = defaults_confuse
        let savedTarget_confuse = defaults_confuse.integer(forKey: Self.assignmentTargetKey_confuse)
        assignmentTargetText_confuse = String(savedTarget_confuse > 0 ? savedTarget_confuse : 2)
        tableLink_confuse = link_confuse
        collaboratorNames_confuse = collaborators_confuse
        monitoredSource_confuse = try? service_confuse.source_confuse(link_confuse: link_confuse)
        collaboratorFilter_confuse = Set(Self.splitNames_confuse(collaborators_confuse))
        if let saved_confuse = defaults_confuse.data(forKey: Self.undoKey_confuse),
           let history_confuse = try? JSONDecoder().decode([String: [AccountReserveUndoRecord_confuse]].self, from: saved_confuse) {
            undoByView_confuse = history_confuse
        }
        restoreMembers_confuse()
    }

    /// 启动一次本机点击监听，跟随应用运行。
    /// - Parameter webhookProvider_confuse: 返回监控审核中当前配置的飞书机器人地址。
    func startMonitoring_confuse(webhookProvider_confuse: @escaping () -> String) {
        self.webhookProvider_confuse = webhookProvider_confuse
        guard clickTask_confuse == nil else { return }
        do {
            let clicks_confuse = try AccountReserveClickListener_confuse.events_confuse()
            clickTask_confuse = Task { [weak self] in
                for await click_confuse in clicks_confuse {
                    guard let self else { return }
                    sendClickNotice_confuse(click_confuse: click_confuse)
                }
            }
            notificationStatus_confuse = "正在监听「账号储备」区域。"
        } catch {
            notificationStatus_confuse = "无法启动后台监听，请确认只运行了一个应用工具客户端。"
        }
    }

    /// 核对点击来自当前选定视图，并通过审核监控的飞书渠道发送简短通知。
    /// - Parameter click_confuse: 浏览器助手报告的视图、显示名和事件来源。
    private func sendClickNotice_confuse(click_confuse: AccountReserveClick_confuse) {
        guard click_confuse.source_confuse == monitoredSource_confuse else { return }
        let name_confuse = click_confuse.name_confuse?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard collaboratorFilter_confuse.isEmpty || name_confuse.map(collaboratorFilter_confuse.contains) == true else { return }
        let actor_confuse = name_confuse.flatMap { $0.isEmpty ? nil : $0 } ?? "有人"
        clickNoticeSequence_confuse &+= 1
        let noticeSequence_confuse = clickNoticeSequence_confuse
        let webhook_confuse = webhookProvider_confuse?().trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !webhook_confuse.isEmpty else {
            notificationStatus_confuse = "已检测到点击，请在「监控审核」中配置飞书群机器人。"
            return
        }
        notificationStatus_confuse = "正在发送飞书通知…"
        Task { [weak self] in
            let sent_confuse = await MonitoringNotificationService_confuse.sendFeishu_confuse(
                webhook_confuse: webhook_confuse,
                message_confuse: "\(actor_confuse)点击了「账号储备」区域."
            )
            guard let self, noticeSequence_confuse == clickNoticeSequence_confuse else { return }
            notificationStatus_confuse = sent_confuse ? "飞书通知已发送。" : "飞书未确认送达，请检查群机器人配置。"
        }
    }

    /// 返回本次将添加的不同姓名数量。
    var assignmentCount_confuse: Int { assignmentNames_confuse.count }

    /// 返回用户输入的正整数目标，输入不合法时返回空值。
    private var assignmentTarget_confuse: Int? {
        guard let count_confuse = Int(assignmentTargetText_confuse.trimmingCharacters(in: .whitespacesAndNewlines)),
              count_confuse > 0 else { return nil }
        return count_confuse
    }

    /// 视图和目标数量合法且已有参与人员时，允许从当前表直接开始。
    var canAssign_confuse: Bool {
        !isRunning_confuse && monitoredSource_confuse != nil && assignmentTarget_confuse != nil && assignmentCount_confuse > 0
    }

    /// 返回当前视图是否存在可以尝试还原的批量记录。
    var canRestore_confuse: Bool {
        !isRunning_confuse && monitoredSource_confuse.flatMap { undoByView_confuse[$0]?.isEmpty } == false
    }

    /// 返回从开始填写到当前时刻或操作结束的耗时，精确显示到毫秒。
    var assignmentElapsedText_confuse: String? {
        guard let duration_confuse = assignmentStarted_confuse?.duration(to: .now) ?? assignmentDuration_confuse else {
            return nil
        }
        let components_confuse = duration_confuse.components
        let seconds_confuse = Double(components_confuse.seconds) + Double(components_confuse.attoseconds) / 1e18
        return seconds_confuse.formatted(.number.precision(.fractionLength(3)))
    }

    /// 合并已选姓名与手动输入，保留姓名中的空格。
    private var assignmentNames_confuse: [String] {
        selectedMembers_confuse.union(Self.splitNames_confuse(memberNames_confuse)).sorted()
    }

    /// 将原始输入按逗号、顿号和换行拆成姓名数组，并去掉每个姓名两侧的空白。
    private static func splitNames_confuse(_ input_confuse: String) -> [String] {
        input_confuse.components(separatedBy: CharacterSet(charactersIn: ",，、").union(.newlines))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    /// 用无空格的英文逗号连接手动输入的姓名，保留原顺序及姓名内部的空格。
    func formatMemberNames_confuse() {
        let formatted_confuse = Self.splitNames_confuse(memberNames_confuse).joined(separator: ",")
        if formatted_confuse != memberNames_confuse {
            memberNames_confuse = formatted_confuse
        }
    }

    /// 返回指定人员是否已经加入通知筛选。
    func monitorsCollaborator_confuse(name_confuse: String) -> Bool {
        collaboratorFilter_confuse.contains(name_confuse)
    }

    /// 将指定显示名加入或移出通知筛选，同步可编辑的输入框。
    func toggleCollaborator_confuse(name_confuse: String) {
        var names_confuse = collaboratorFilter_confuse
        if !names_confuse.insert(name_confuse).inserted {
            names_confuse.remove(name_confuse)
        }
        collaboratorNames_confuse = names_confuse.sorted().joined(separator: ", ")
    }

    /// 安装或更新浏览器助手，打开扩展管理页供用户重新加载。
    func prepareBrowser_confuse() {
        do {
            try service_confuse.prepareBrowser_confuse()
            isError_confuse = false
            status_confuse = "请在 Chrome 扩展管理页重新加载「App Tools 浏览器助手」，然后刷新已打开的飞书表格页面。首次安装时，请点击「加载已解压的扩展程序」并选择访达中显示的文件夹。"
        } catch {
            reportError_confuse("无法准备浏览器助手，请检查 Chrome 是否已安装。")
        }
    }

    /// 手动读取储备账号，并在主面板展示本次操作的进度和结果。
    func refresh_confuse() {
        perform_confuse {
            let link_confuse = try self.service_confuse.source_confuse(link_confuse: self.tableLink_confuse)
            try await self.readAccounts_confuse(link_confuse: link_confuse)
        }
    }

    /// 独立刷新共享的参与人员名单。浏览器连接或列表加载失败时显示错误并保留上次结果。
    func refreshMembers_confuse() {
        guard !isRunning_confuse else { return }
        guard let link_confuse = monitoredSource_confuse else {
            membersError_confuse = "请输入公司工作区内的飞书表格视图链接。"
            return
        }
        membersError_confuse = nil
        perform_confuse {
            do {
                let request_confuse = AccountReserveRequest_confuse(
                    command_confuse: "read_reserve_members_confuse", tableLink_confuse: link_confuse
                )
                let event_confuse = try await self.service_confuse.run_confuse(
                    request_confuse: request_confuse, progress_confuse: self.progressHandler_confuse()
                )
                guard self.matchesInput_confuse(link_confuse: link_confuse) else { return }
                guard let names_confuse = event_confuse.reserveMembers_confuse else {
                    throw AccountReserveError_confuse.response_confuse
                }
                self.saveMembers_confuse(names_confuse: names_confuse, source_confuse: link_confuse)
                self.status_confuse = "已保存 \(self.members_confuse.count) 位参与人员。"
            } catch {
                guard self.matchesInput_confuse(link_confuse: link_confuse) else { return }
                self.membersError_confuse = error.localizedDescription
            }
        }
    }

    /// 从指定视图读取能够填写人员并推进进度的储备账号。浏览器操作失败时抛出错误。
    /// - Parameter link_confuse: 已标准化的视图链接。
    private func readAccounts_confuse(link_confuse: String) async throws {
        let request_confuse = AccountReserveRequest_confuse(
            command_confuse: "read_reserve_accounts_confuse", tableLink_confuse: link_confuse,
            names_confuse: assignmentNames_confuse
        )
        let event_confuse = try await service_confuse.run_confuse(request_confuse: request_confuse, progress_confuse: progressHandler_confuse())
        guard matchesInput_confuse(link_confuse: link_confuse) else { return }
        guard let rows_confuse = event_confuse.reserveRecords_confuse else {
            throw AccountReserveError_confuse.response_confuse
        }
        applyReload_confuse(rows_confuse: rows_confuse, source_confuse: link_confuse)
        status_confuse = "已读取 \(rows_confuse.count) 个可推进的储备账号。"
    }

    /// 判断异步结果是否仍属于输入框中的飞书视图。
    /// - Parameter link_confuse: 发起请求时的标准链接。
    /// - Returns: 当前输入标准化后仍对应同一视图时返回 true。
    private func matchesInput_confuse(link_confuse: String) -> Bool {
        monitoredSource_confuse == link_confuse
    }

    /// 选中当前列表显示的全部账号。
    func selectAll_confuse() {
        selection_confuse = Set(records_confuse.map(\.id_confuse))
    }

    /// 切换显示名的选中状态。
    /// - Parameter name_confuse: 在飞书人员选择器中匹配的完整姓名。
    func toggleMember_confuse(name_confuse: String) {
        if !selectedMembers_confuse.insert(name_confuse).inserted {
            selectedMembers_confuse.remove(name_confuse)
        }
    }

    /// 校验参与人员并直接发起批量填写，以当前配置为目标，持续处理新出现的储备账号。
    func assign_confuse() {
        guard canAssign_confuse, let source_confuse = monitoredSource_confuse,
              let target_confuse = assignmentTarget_confuse else { return }
        formatMemberNames_confuse()
        let names_confuse = assignmentNames_confuse
        guard names_confuse.count <= 20, names_confuse.allSatisfy({ $0.count <= 80 }) else {
            reportError_confuse("最多可填写 20 位参与人员，每个姓名不超过 80 个字。")
            return
        }

        let selected_confuse = records_confuse.filter { selection_confuse.contains($0.id_confuse) }
        isAssigning_confuse = true
        assignmentStarted_confuse = .now
        assignmentDuration_confuse = nil
        assignmentStopRequested_confuse = false
        perform_confuse {
            defer {
                self.assignmentDuration_confuse = self.assignmentStarted_confuse?.duration(to: .now)
                self.assignmentStarted_confuse = nil
                self.isAssigning_confuse = false
                self.assignmentStopRequested_confuse = false
            }
            try await self.fillAssignmentTarget_confuse(
                source_confuse: source_confuse, names_confuse: names_confuse,
                selected_confuse: selected_confuse, target_confuse: target_confuse
            )
        }
    }

    /// 还原当前视图最近一次填写的人员和进度，并保留待重试的记录。
    func restoreAssignment_confuse() {
        guard canRestore_confuse, let source_confuse = monitoredSource_confuse,
              let records_confuse = undoByView_confuse[source_confuse] else { return }
        isRestoring_confuse = true
        perform_confuse {
            defer { self.isRestoring_confuse = false }
            var restoredIDs_confuse: Set<String> = []
            var firstFailure_confuse: String?
            for start_confuse in stride(from: 0, to: records_confuse.count, by: Self.undoBatchSize_confuse) {
                let chunk_confuse = Array(records_confuse.dropFirst(start_confuse).prefix(Self.undoBatchSize_confuse))
                let request_confuse = AccountReserveRequest_confuse(
                    command_confuse: "restore_reserve_accounts_confuse", tableLink_confuse: source_confuse,
                    undoRecords_confuse: chunk_confuse
                )
                do {
                    let event_confuse = try await self.service_confuse.run_confuse(
                        request_confuse: request_confuse, progress_confuse: self.progressHandler_confuse()
                    )
                    guard let result_confuse = event_confuse.reserveUndo_confuse else {
                        throw AccountReserveError_confuse.response_confuse
                    }
                    restoredIDs_confuse.formUnion(result_confuse.restoredIDs_confuse)
                    firstFailure_confuse = firstFailure_confuse ?? result_confuse.failed_confuse.first?.message_confuse
                    self.saveUndo_confuse(records_confuse.filter { !restoredIDs_confuse.contains($0.id_confuse) }, source_confuse: source_confuse)
                } catch {
                    firstFailure_confuse = error.localizedDescription
                    break
                }
            }

            let summary_confuse = "已还原 \(restoredIDs_confuse.count)/\(records_confuse.count) 个账号。"
            if !restoredIDs_confuse.isEmpty {
                do {
                    try await self.readAccounts_confuse(link_confuse: source_confuse)
                } catch {
                    firstFailure_confuse = firstFailure_confuse ?? "请重新读取账号列表，查看已还原的记录。"
                }
            }
            if let firstFailure_confuse {
                self.reportError_confuse("\(summary_confuse) \(firstFailure_confuse)")
            } else {
                self.status_confuse = summary_confuse
            }
        }
    }

    /// 按标准视图链接保存最新一批仍可尝试还原的记录，空批次会清理旧数据。
    private func saveUndo_confuse(_ rows_confuse: [AccountReserveUndoRecord_confuse], source_confuse: String) {
        undoByView_confuse[source_confuse] = rows_confuse.isEmpty ? nil : rows_confuse
        if let encoded_confuse = try? JSONEncoder().encode(undoByView_confuse) {
            defaults_confuse.set(encoded_confuse, forKey: Self.undoKey_confuse)
        }
    }

    /// 停止后续查询，当前提交完成后仍回收已确认的数量。
    func stopAssignment_confuse() {
        guard isAssigning_confuse else { return }
        assignmentStopRequested_confuse = true
        assignmentWait_confuse?.cancel()
        stage_confuse = "正在停止，等待当前批次返回…"
    }

    /// 循环查询并写入剩余数量。参数为固定视图、参与人员、优先账号和本次总目标。
    /// 完成或停止后更新状态，提交结果不明确时抛出带已确认数量的错误。
    private func fillAssignmentTarget_confuse(
        source_confuse: String, names_confuse: [String], selected_confuse: [AccountReserveRecord_confuse], target_confuse: Int
    ) async throws {
        var filled_confuse = 0
        var preferred_confuse = selected_confuse
        var undoRecords_confuse: [AccountReserveUndoRecord_confuse] = []
        var undoIDs_confuse: Set<String> = []
        defaults_confuse.set(source_confuse, forKey: Self.sourceKey_confuse)
        while filled_confuse < target_confuse && !assignmentStopRequested_confuse {
            let summary_confuse = "已推进 \(filled_confuse)/\(target_confuse) 个账号"
            stage_confuse = "\(summary_confuse)，正在查询并填写…"
            let batchLimit_confuse = min(Self.batchSize_confuse, target_confuse - filled_confuse)
            let request_confuse = AccountReserveRequest_confuse(
                command_confuse: "assign_reserve_accounts_confuse", tableLink_confuse: source_confuse,
                targets_confuse: Array(preferred_confuse.prefix(Self.batchSize_confuse)),
                names_confuse: names_confuse, targetCount_confuse: batchLimit_confuse
            )
            let result_confuse: AccountReserveAssignment_confuse
            do {
                let event_confuse = try await service_confuse.run_confuse(
                    request_confuse: request_confuse,
                    progress_confuse: progressHandler_confuse(assignmentSummary_confuse: summary_confuse)
                )
                guard let assignment_confuse = event_confuse.reserveAssignment_confuse,
                      (0...batchLimit_confuse).contains(assignment_confuse.updated_confuse) else {
                    throw AccountReserveError_confuse.response_confuse
                }
                result_confuse = assignment_confuse
            } catch {
                throw AccountReserveError_confuse.input_confuse("已推进 \(filled_confuse)/\(target_confuse) 个账号。\(error.localizedDescription)")
            }
            let newUndoRecords_confuse = (result_confuse.undoRecords_confuse ?? []).filter {
                undoIDs_confuse.insert($0.id_confuse).inserted
            }
            if !newUndoRecords_confuse.isEmpty {
                undoRecords_confuse.append(contentsOf: newUndoRecords_confuse)
                saveUndo_confuse(undoRecords_confuse, source_confuse: source_confuse)
            }
            guard matchesInput_confuse(link_confuse: source_confuse) else { return }
            filled_confuse += result_confuse.updated_confuse
            let confirmed_confuse = Set(result_confuse.records_confuse.map(\.id_confuse))
            records_confuse.removeAll { confirmed_confuse.contains($0.id_confuse) }
            selection_confuse.subtract(confirmed_confuse)
            failures_confuse.append(contentsOf: result_confuse.failed_confuse)
            preferred_confuse.removeFirst(request_confuse.targets_confuse.count)
            progress_confuse = Double(filled_confuse) / Double(target_confuse)
            if result_confuse.unconfirmed_confuse {
                let reason_confuse = result_confuse.failed_confuse.last?.message_confuse
                    ?? "当前批次部分记录的保存结果待确认，请刷新飞书核对。"
                throw AccountReserveError_confuse.input_confuse(
                    "已推进 \(filled_confuse)/\(target_confuse) 个账号。\(reason_confuse)"
                )
            }
            if filled_confuse < target_confuse && !assignmentStopRequested_confuse && result_confuse.updated_confuse < batchLimit_confuse {
                stage_confuse = "已推进 \(filled_confuse)/\(target_confuse) 个账号，正在等待可用的储备账号…"
                let wait_confuse = Task { () -> Void in
                    try? await Task.sleep(for: Self.assignmentRetryDelay_confuse)
                }
                assignmentWait_confuse = wait_confuse
                await wait_confuse.value
                assignmentWait_confuse = nil
            }
        }
        status_confuse = "已将 \(filled_confuse)/\(target_confuse) 个账号推进到「白包研发+审核」。"
        if assignmentStopRequested_confuse && filled_confuse < target_confuse {
            status_confuse += "已停止继续查询。"
        }
    }

    /// 应用完整账号列表，同步当前视图和选择。
    /// - Parameters:
    ///   - rows_confuse: 本轮确认可分配的储备账号。
    ///   - source_confuse: 已验证成功的视图链接。
    private func applyReload_confuse(rows_confuse: [AccountReserveRecord_confuse], source_confuse: String) {
        defaults_confuse.set(source_confuse, forKey: Self.sourceKey_confuse)
        self.source_confuse = source_confuse
        if records_confuse != rows_confuse {
            records_confuse = rows_confuse
            selection_confuse.formIntersection(Set(rows_confuse.map(\.id_confuse)))
        }
        if !hasLoaded_confuse { hasLoaded_confuse = true }
    }

    /// 保存当前飞书视图的名单，并更新通知和填写选项。
    /// - Parameters:
    ///   - names_confuse: 飞书参与人员选择器返回的显示名。
    ///   - source_confuse: 本次刷新成功的标准视图链接。
    private func saveMembers_confuse(names_confuse: [String], source_confuse: String) {
        let available_confuse = Set(names_confuse)
        members_confuse = available_confuse.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
        selectedMembers_confuse.formIntersection(available_confuse)
        membersError_confuse = nil
        var saved_confuse = defaults_confuse.dictionary(forKey: Self.membersKey_confuse) as? [String: [String]] ?? [:]
        saved_confuse[source_confuse] = members_confuse
        defaults_confuse.set(saved_confuse, forKey: Self.membersKey_confuse)
        defaults_confuse.set(source_confuse, forKey: Self.sourceKey_confuse)
    }

    /// 根据当前标准视图链接恢复已保存的名单，供两个选择器共用。
    private func restoreMembers_confuse() {
        let saved_confuse = defaults_confuse.dictionary(forKey: Self.membersKey_confuse) as? [String: [String]]
        members_confuse = monitoredSource_confuse.flatMap { saved_confuse?[$0] } ?? []
    }

    /// 返回主线程进度回调。传入批量摘要时显示浏览器当前步骤，进度按已确认数量计算。
    private func progressHandler_confuse(assignmentSummary_confuse: String? = nil) -> @Sendable (MaterialAutomationEvent_confuse) -> Void {
        { [weak self] event_confuse in
            Task { @MainActor in
                guard let self, self.isRunning_confuse, event_confuse.event_confuse == "progress" else { return }
                if let assignmentSummary_confuse {
                    guard self.isAssigning_confuse, !self.assignmentStopRequested_confuse,
                          self.assignmentWait_confuse == nil,
                          let message_confuse = event_confuse.message_confuse, !message_confuse.isEmpty else { return }
                    self.stage_confuse = "\(assignmentSummary_confuse)，\(message_confuse)"
                    return
                }
                guard let value_confuse = event_confuse.progress_confuse,
                      value_confuse >= self.progress_confuse else { return }
                self.progress_confuse = max(self.progress_confuse, min(value_confuse, 1))
                if let message_confuse = event_confuse.message_confuse, !message_confuse.isEmpty {
                    self.stage_confuse = message_confuse
                }
            }
        }
    }

    /// 串行执行当前页面任务，结束后显示可读的错误。
    private func perform_confuse(_ work_confuse: @escaping @MainActor () async throws -> Void) {
        guard !isRunning_confuse else { return }
        isRunning_confuse = true
        isError_confuse = false
        progress_confuse = 0
        stage_confuse = "正在准备飞书操作…"
        failures_confuse = []
        status_confuse = ""
        Task {
            defer { isRunning_confuse = false }
            do {
                try await work_confuse()
            } catch {
                reportError_confuse(error.localizedDescription)
            }
        }
    }

    /// 显示最近一次操作的失败原因。
    private func reportError_confuse(_ message_confuse: String) {
        status_confuse = message_confuse
        isError_confuse = true
    }

    /// 更换视图后清空上一个视图的记录和选择，并恢复当前视图的名单。
    private func clearTable_confuse() {
        source_confuse = nil
        hasLoaded_confuse = false
        records_confuse = []
        failures_confuse = []
        selection_confuse.removeAll()
        selectedMembers_confuse.removeAll()
        memberNames_confuse = Self.defaultMemberNames_confuse
        assignmentDuration_confuse = nil
        restoreMembers_confuse()
        membersError_confuse = nil
        clickNoticeSequence_confuse &+= 1
        if clickTask_confuse != nil {
            notificationStatus_confuse = monitoredSource_confuse == nil
                ? "请输入有效的飞书视图链接以继续监听。"
                : "正在监听「账号储备」区域。"
        }
        status_confuse = ""
        isError_confuse = false
    }
}
