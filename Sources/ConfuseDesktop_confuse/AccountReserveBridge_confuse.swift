import Darwin
import Foundation

/// 通过常驻的 Chrome 原生消息宿主执行账号储备操作，沿用浏览器自动化的互斥锁与回执格式。
enum AccountReserveBridge_confuse {
    private static let maximumMessageSize_confuse = 1024 * 1024

    /// 将请求直接发送给浏览器助手。连接不可用时返回空值，发送后发生错误时抛出异常。
    /// - Parameters:
    ///   - request_confuse: 目标视图及当前操作的输入。
    ///   - progress_confuse: 用于回传浏览器处理阶段的回调。
    /// - Returns: 浏览器助手返回的成功结果。
    static func run_confuse(
        request_confuse: AccountReserveRequest_confuse,
        progress_confuse: (MaterialAutomationEvent_confuse) -> Void
    ) throws -> MaterialAutomationEvent_confuse? {
        guard BrowserTaskGate_confuse.lock_confuse.try() else {
            throw MaterialAutomationError_confuse.executionFailed_confuse(BrowserTaskGate_confuse.busyMessage_confuse)
        }
        defer { BrowserTaskGate_confuse.lock_confuse.unlock() }

        guard let socket_confuse = try connect_confuse() else { return nil }
        let connection_confuse = FileHandle(fileDescriptor: socket_confuse, closeOnDealloc: true)
        defer { try? connection_confuse.close() }

        let taskID_confuse = UUID().uuidString
        let requestData_confuse = try JSONEncoder().encode(request_confuse)
        guard var message_confuse = try JSONSerialization.jsonObject(with: requestData_confuse) as? [String: Any] else {
            throw AccountReserveError_confuse.response_confuse
        }
        message_confuse["command_confuse"] = "reserve_accounts_v15_confuse"
        message_confuse["operation_confuse"] = request_confuse.command_confuse
        message_confuse["task_id_confuse"] = taskID_confuse
        var payload_confuse = try JSONSerialization.data(withJSONObject: message_confuse)
        payload_confuse.append(10)
        guard payload_confuse.count <= maximumMessageSize_confuse else {
            throw AccountReserveError_confuse.input_confuse("账号储备请求超过浏览器助手允许的大小。")
        }
        try connection_confuse.write(contentsOf: payload_confuse)

        let decoder_confuse = JSONDecoder()
        var buffer_confuse = Data()
        var accepted_confuse = false
        var lastStage_confuse = "检查飞书视图"
        while true {
            var bytes_confuse = [UInt8](repeating: 0, count: 8192)
            let count_confuse = Darwin.recv(socket_confuse, &bytes_confuse, bytes_confuse.count, 0)
            if count_confuse < 0 && errno == EINTR { continue }
            guard count_confuse > 0 else {
                if !accepted_confuse {
                    throw AccountReserveError_confuse.input_confuse("请重新加载 App Tools 浏览器助手，再试一次。")
                }
                throw AccountReserveError_confuse.input_confuse("浏览器助手连接中断。最后一步为「\(lastStage_confuse)」。")
            }
            buffer_confuse.append(contentsOf: bytes_confuse.prefix(count_confuse))
            while let end_confuse = buffer_confuse.firstIndex(of: 10) {
                guard end_confuse - buffer_confuse.startIndex <= maximumMessageSize_confuse else {
                    throw AccountReserveError_confuse.response_confuse
                }
                let event_confuse = try decoder_confuse.decode(MaterialAutomationEvent_confuse.self, from: buffer_confuse[..<end_confuse])
                buffer_confuse.removeSubrange(...end_confuse)
                switch event_confuse.event_confuse {
                case "accepted":
                    accepted_confuse = true
                    try setTimeout_confuse(socket_confuse, seconds_confuse: 100)
                    fallthrough
                case "progress":
                    lastStage_confuse = event_confuse.message_confuse ?? lastStage_confuse
                    progress_confuse(event_confuse)
                case "result":
                    guard event_confuse.ok_confuse == true else {
                        throw AccountReserveError_confuse.input_confuse(
                            event_confuse.error_confuse ?? event_confuse.message_confuse ?? "飞书账号储备操作失败。"
                        )
                    }
                    return event_confuse
                default:
                    continue
                }
            }
            guard buffer_confuse.count <= maximumMessageSize_confuse else { throw AccountReserveError_confuse.response_confuse }
        }
    }

    /// 连接安装目录中的同用户套接字。宿主未启动时返回空值，系统调用失败时抛出异常。
    private static func connect_confuse() throws -> Int32? {
        let directory_confuse = try FileManager.default.url(
            for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: false
        ).appendingPathComponent("AppTools/ChromeBridge_confuse", isDirectory: true)
        let path_confuse = directory_confuse.appendingPathComponent("reserve-task.sock").path
        var address_confuse = sockaddr_un()
        let pathBytes_confuse = path_confuse.utf8CString
        guard pathBytes_confuse.count <= MemoryLayout.size(ofValue: address_confuse.sun_path) else { return nil }
        let size_confuse = socklen_t(MemoryLayout<sockaddr_un>.offset(of: \.sun_path)! + pathBytes_confuse.count)
        address_confuse.sun_len = UInt8(size_confuse)
        address_confuse.sun_family = sa_family_t(AF_UNIX)
        withUnsafeMutableBytes(of: &address_confuse.sun_path) { target_confuse in
            pathBytes_confuse.withUnsafeBytes { target_confuse.copyBytes(from: $0) }
        }
        let fd_confuse = Darwin.socket(AF_UNIX, SOCK_STREAM, 0)
        guard fd_confuse >= 0 else { return nil }
        var connected_confuse = false
        defer { if !connected_confuse { Darwin.close(fd_confuse) } }
        var noSignal_confuse: Int32 = 1
        guard setsockopt(fd_confuse, SOL_SOCKET, SO_NOSIGPIPE, &noSignal_confuse, socklen_t(MemoryLayout<Int32>.size)) == 0 else {
            return nil
        }
        let result_confuse = withUnsafePointer(to: &address_confuse) { pointer_confuse in
            pointer_confuse.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                Darwin.connect(fd_confuse, $0, size_confuse)
            }
        }
        var peerUID_confuse = uid_t()
        var peerGID_confuse = gid_t()
        guard result_confuse == 0, getpeereid(fd_confuse, &peerUID_confuse, &peerGID_confuse) == 0,
              peerUID_confuse == getuid() else { return nil }
        try setTimeout_confuse(fd_confuse, seconds_confuse: 5)
        connected_confuse = true
        return fd_confuse
    }

    /// 设置套接字在等待接收或无法发送时的超时，设置失败时抛出连接错误。
    private static func setTimeout_confuse(_ socket_confuse: Int32, seconds_confuse: Int) throws {
        var timeout_confuse = timeval(tv_sec: seconds_confuse, tv_usec: 0)
        let size_confuse = socklen_t(MemoryLayout<timeval>.size)
        guard setsockopt(socket_confuse, SOL_SOCKET, SO_RCVTIMEO, &timeout_confuse, size_confuse) == 0,
              setsockopt(socket_confuse, SOL_SOCKET, SO_SNDTIMEO, &timeout_confuse, size_confuse) == 0 else {
            throw AccountReserveError_confuse.input_confuse("无法设置浏览器助手连接超时。")
        }
    }
}
