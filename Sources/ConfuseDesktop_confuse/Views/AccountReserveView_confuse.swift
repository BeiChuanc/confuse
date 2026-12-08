import SwiftUI

/// 在提交自动化中展示飞书储备账号表、参与人员批量操作及群通知。
/// 使用现有主题，数据加载与更新由视图模型负责。
struct AccountReserveView_confuse: View {
    @ObservedObject var viewModel_confuse: AccountReserveViewModel_confuse
    let monitoringWebhook_confuse: String
    @FocusState private var memberNamesFocused_confuse: Bool

    /// 返回可滚动的储备账号页面和批量填写入口。
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header_confuse
                connection_confuse
                feedback_confuse
                if viewModel_confuse.hasLoaded_confuse {
                    records_confuse
                }
                assignment_confuse
                notification_confuse
            }
            .padding(.horizontal, 34)
            .padding(.vertical, 30)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// 返回页面标题与用途。
    private var header_confuse: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("获取账号")
                .font(.system(size: 27, weight: .bold, design: .rounded))
            Text("读取飞书储备账号，批量填写参与人员并推进到「白包研发+审核」。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    /// 返回飞书表格链接和浏览器助手入口。
    private var connection_confuse: some View {
        panel_confuse("飞书表格", icon_confuse: "tablecells") {
            VStack(alignment: .leading, spacing: 12) {
                TextField("飞书储备账号视图链接", text: $viewModel_confuse.tableLink_confuse)
                HStack {
                    Text("使用 Chrome 中已登录的飞书账号。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("更新浏览器助手") { viewModel_confuse.prepareBrowser_confuse() }
                    Button {
                        viewModel_confuse.refresh_confuse()
                    } label: {
                        Label(viewModel_confuse.hasLoaded_confuse ? "刷新账号" : "读取账号", systemImage: "arrow.clockwise")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.confuseAccent_confuse)
                    .disabled(viewModel_confuse.tableLink_confuse.isEmpty)
                }
            }
            .disabled(viewModel_confuse.isRunning_confuse)
        }
    }

    /// 返回请求进度、成功反馈或操作错误。
    @ViewBuilder
    private var feedback_confuse: some View {
        if viewModel_confuse.isRunning_confuse {
            VStack(alignment: .leading, spacing: 8) {
                Text(viewModel_confuse.stage_confuse).font(.subheadline)
                if viewModel_confuse.progress_confuse > 0 {
                    ProgressView(value: viewModel_confuse.progress_confuse)
                } else {
                    ProgressView().controlSize(.small)
                }
            }
        } else if !viewModel_confuse.status_confuse.isEmpty {
            Label(viewModel_confuse.status_confuse, systemImage: viewModel_confuse.isError_confuse ? "exclamationmark.circle" : "checkmark.circle")
                .font(.subheadline)
                .foregroundStyle(viewModel_confuse.isError_confuse ? Color.orange : Color.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
        }
    }

    /// 返回可多选的储备账号列表和批量选择操作。
    private var records_confuse: some View {
        panel_confuse("储备账号", icon_confuse: "person.text.rectangle") {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("共 \(viewModel_confuse.records_confuse.count) 个账号 · 已选 \(viewModel_confuse.selection_confuse.count) 个")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("全选") { viewModel_confuse.selectAll_confuse() }
                    Button("取消选择") { viewModel_confuse.selection_confuse.removeAll() }
                        .disabled(viewModel_confuse.selection_confuse.isEmpty)
                }
                if viewModel_confuse.records_confuse.isEmpty {
                    Text("当前视图没有符合所选人员的储备账号。")
                        .foregroundStyle(.secondary)
                } else {
                    Table(viewModel_confuse.records_confuse, selection: $viewModel_confuse.selection_confuse) {
                        TableColumn("开发者账号", value: \.account_confuse).width(min: 170, ideal: 280)
                        TableColumn("参与人员") { row_confuse in
                            let names_confuse = row_confuse.members_confuse.joined(separator: ", ")
                            Text(names_confuse.isEmpty ? "—" : names_confuse)
                                .lineLimit(1)
                                .help(names_confuse)
                        }
                        .width(min: 90, ideal: 155)
                    }
                    .frame(height: 260)
                }
            }
            .disabled(viewModel_confuse.isRunning_confuse)
        }
    }

    /// 返回参与人员选择器、批量填写计时和还原入口。
    private var assignment_confuse: some View {
        panel_confuse("填写参与人员", icon_confuse: "person.badge.plus") {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Menu("选择参与人员") {
                        ForEach(viewModel_confuse.members_confuse, id: \.self) { member_confuse in
                            Button {
                                viewModel_confuse.toggleMember_confuse(name_confuse: member_confuse)
                            } label: {
                                if viewModel_confuse.selectedMembers_confuse.contains(member_confuse) {
                                    Label(member_confuse, systemImage: "checkmark")
                                } else {
                                    Text(member_confuse)
                                }
                            }
                        }
                    }
                    .fixedSize()
                    .disabled(viewModel_confuse.members_confuse.isEmpty)
                    TextField("输入飞书姓名，用英文逗号分隔", text: $viewModel_confuse.memberNames_confuse)
                        .focused($memberNamesFocused_confuse)
                        .onChange(of: memberNamesFocused_confuse) { focused_confuse in
                            if !focused_confuse { viewModel_confuse.formatMemberNames_confuse() }
                        }
                        .onSubmit { viewModel_confuse.formatMemberNames_confuse() }
                }
                .disabled(viewModel_confuse.isRunning_confuse)
                ForEach(Array(viewModel_confuse.failures_confuse.enumerated()), id: \.offset) { failure_confuse in
                    if let row_confuse = viewModel_confuse.records_confuse.first(where: { $0.id_confuse == failure_confuse.element.id_confuse }) {
                        Text("\(row_confuse.account_confuse) · \(failure_confuse.element.message_confuse)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                HStack(spacing: 10) {
                    Text("目标账号数")
                    TextField("目标账号数", text: $viewModel_confuse.assignmentTargetText_confuse)
                        .frame(width: 72)
                        .disabled(viewModel_confuse.isRunning_confuse)
                    Spacer()
                    if viewModel_confuse.isAssigning_confuse {
                        Button("停止查询") { viewModel_confuse.stopAssignment_confuse() }
                            .disabled(viewModel_confuse.assignmentStopRequested_confuse)
                    } else {
                        Button("批量填写并推进") { viewModel_confuse.assign_confuse() }
                            .disabled(!viewModel_confuse.canAssign_confuse)
                    }
                }
                HStack(spacing: 10) {
                    TimelineView(.animation(minimumInterval: 0.1, paused: !viewModel_confuse.isAssigning_confuse)) { _ in
                        Label(
                            viewModel_confuse.assignmentElapsedText_confuse.map { "填写耗时 \($0) 秒" } ?? "填写耗时 —",
                            systemImage: "stopwatch"
                        )
                        .monospacedDigit()
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button {
                        viewModel_confuse.restoreAssignment_confuse()
                    } label: {
                        Label(viewModel_confuse.isRestoring_confuse ? "正在还原…" : "一键还原",
                              systemImage: "arrow.uturn.backward")
                    }
                    .disabled(!viewModel_confuse.canRestore_confuse)
                }
                Text("优先处理已选账号，未达到目标时自动查询补齐。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    /// 返回参与人员刷新、协作者筛选及最近一次通知结果。
    private var notification_confuse: some View {
        panel_confuse("飞书通知", icon_confuse: "paperplane") {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Menu("选择监听协作者") {
                        ForEach(viewModel_confuse.members_confuse, id: \.self) { member_confuse in
                            Button {
                                viewModel_confuse.toggleCollaborator_confuse(name_confuse: member_confuse)
                            } label: {
                                if viewModel_confuse.monitorsCollaborator_confuse(name_confuse: member_confuse) {
                                    Label(member_confuse, systemImage: "checkmark")
                                } else {
                                    Text(member_confuse)
                                }
                            }
                        }
                    }
                    .fixedSize()
                    .disabled(viewModel_confuse.members_confuse.isEmpty)
                    TextField("输入飞书姓名，用逗号分隔", text: $viewModel_confuse.collaboratorNames_confuse)
                        .textFieldStyle(.roundedBorder)
                    Button("刷新参与人员") { viewModel_confuse.refreshMembers_confuse() }
                        .fixedSize()
                        .disabled(viewModel_confuse.isRunning_confuse || viewModel_confuse.tableLink_confuse.isEmpty)
                }
                Text("留空时监听「账号储备」区域内所有人的点击。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(viewModel_confuse.members_confuse.isEmpty
                     ? "首次使用请点击「刷新参与人员」载入名单。"
                     : "本地已保存 \(viewModel_confuse.members_confuse.count) 位参与人员。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if let error_confuse = viewModel_confuse.membersError_confuse {
                    Label(error_confuse, systemImage: "exclamationmark.circle")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
                Text(monitoringWebhook_confuse.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                     ? "请在「监控审核」中配置飞书群机器人。"
                     : "通知发送到「监控审核」配置的飞书群。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if !viewModel_confuse.notificationStatus_confuse.isEmpty {
                    Text(viewModel_confuse.notificationStatus_confuse)
                        .font(.caption)
                }
            }
        }
    }

    /// 创建使用应用主题的内容面板。
    /// - Parameters:
    ///   - title_confuse: 面板标题。
    ///   - icon_confuse: 面板系统图标名称。
    ///   - content_confuse: 面板内部视图。
    /// - Returns: 包含标题、图标及内容的面板。
    private func panel_confuse<Content_confuse: View>(
        _ title_confuse: String, icon_confuse: String, @ViewBuilder content_confuse: () -> Content_confuse
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title_confuse, systemImage: icon_confuse)
                .font(.system(size: 14, weight: .semibold))
            content_confuse()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.confusePanel_confuse)
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.confuseBorder_confuse))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
