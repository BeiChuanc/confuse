import Darwin
import Foundation

/// 通过独立的本机套接字接收浏览器助手确认的点击事件，与手动读取和填写任务并行。
enum AccountReserveClickListener_confuse {
    /// 打开进程生命周期内的点击事件流。连接失败、地址不可用或已有实例监听时抛出错误。
    /// - Returns: 包含飞书视图链接和协作者显示名的异步事件流。
    static func events_confuse() throws -> AsyncStream<AccountReserveClick_confuse> {
        let directory_confuse = try FileManager.default.url(
            for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true
        ).appendingPathComponent("AppTools/ChromeBridge_confuse", isDirectory: true)
        try FileManager.default.createDirectory(at: directory_confuse, withIntermediateDirectories: true)
        let path_confuse = directory_confuse.appendingPathComponent("reserve-click.sock").path
        let fd_confuse = Darwin.socket(AF_UNIX, SOCK_DGRAM, 0)
        guard fd_confuse >= 0 else { throw failure_confuse() }

        do {
            try bind_confuse(fd_confuse: fd_confuse, path_confuse: path_confuse)
        } catch {
            Darwin.close(fd_confuse)
            throw error
        }

        return AsyncStream { continuation_confuse in
            let source_confuse = DispatchSource.makeReadSource(
                fileDescriptor: fd_confuse, queue: DispatchQueue(label: "账户储备点击监听_confuse")
            )
            source_confuse.setEventHandler {
                let decoder_confuse = JSONDecoder()
                var bytes_confuse = [UInt8](repeating: 0, count: 4096)
                while true {
                    let count_confuse = Darwin.recv(fd_confuse, &bytes_confuse, bytes_confuse.count, MSG_DONTWAIT)
                    if count_confuse < 0, errno == EINTR { continue }
                    guard count_confuse > 0 else { break }
                    guard count_confuse < bytes_confuse.count else { continue }
                    let payload_confuse = Data(bytes_confuse.prefix(count_confuse))
                    if let click_confuse = try? decoder_confuse.decode(AccountReserveClick_confuse.self, from: payload_confuse) {
                        continuation_confuse.yield(click_confuse)
                    } else if let link_confuse = String(data: payload_confuse, encoding: .utf8), link_confuse.hasPrefix("https://") {
                        continuation_confuse.yield(.init(source_confuse: link_confuse, name_confuse: nil, selection_confuse: nil))
                    }
                }
            }
            source_confuse.setCancelHandler {
                Darwin.unlink(path_confuse)
                Darwin.close(fd_confuse)
            }
            continuation_confuse.onTermination = { _ in source_confuse.cancel() }
            source_confuse.resume()
        }
    }

    /// 绑定指定描述符和路径，清理意外退出留下的套接字文件。其他错误原样转换为中文提示。
    private static func bind_confuse(fd_confuse: Int32, path_confuse: String) throws {
        var address_confuse = sockaddr_un()
        let capacity_confuse = MemoryLayout.size(ofValue: address_confuse.sun_path)
        let encoded_confuse = Array(path_confuse.utf8CString)
        guard encoded_confuse.count <= capacity_confuse else { throw failure_confuse() }
        let length_confuse = MemoryLayout<sockaddr_un>.offset(of: \.sun_path)! + encoded_confuse.count
        address_confuse.sun_len = UInt8(length_confuse)
        address_confuse.sun_family = sa_family_t(AF_UNIX)
        withUnsafeMutableBytes(of: &address_confuse.sun_path) { bytes_confuse in
            for (index_confuse, value_confuse) in encoded_confuse.enumerated() {
                bytes_confuse[index_confuse] = UInt8(bitPattern: value_confuse)
            }
        }

        try withUnsafePointer(to: &address_confuse) { pointer_confuse in
            try pointer_confuse.withMemoryRebound(to: sockaddr.self, capacity: 1) { socketAddress_confuse in
                let size_confuse = socklen_t(length_confuse)
                if Darwin.bind(fd_confuse, socketAddress_confuse, size_confuse) != 0 {
                    guard errno == EADDRINUSE else { throw failure_confuse() }
                    var info_confuse = stat()
                    guard lstat(path_confuse, &info_confuse) == 0, info_confuse.st_uid == getuid(),
                          info_confuse.st_mode & S_IFMT == S_IFSOCK else { throw failure_confuse() }
                    let probe_confuse = Darwin.socket(AF_UNIX, SOCK_DGRAM, 0)
                    guard probe_confuse >= 0 else { throw failure_confuse() }
                    let result_confuse = Darwin.connect(probe_confuse, socketAddress_confuse, size_confuse)
                    let stale_confuse = result_confuse != 0 && errno == ECONNREFUSED
                    Darwin.close(probe_confuse)
                    guard stale_confuse, Darwin.unlink(path_confuse) == 0,
                          Darwin.bind(fd_confuse, socketAddress_confuse, size_confuse) == 0 else { throw failure_confuse() }
                }
                guard Darwin.chmod(path_confuse, 0o600) == 0 else {
                    Darwin.unlink(path_confuse)
                    throw failure_confuse()
                }
            }
        }
    }

    /// 生成桌面端无法建立监听时显示的错误。
    private static func failure_confuse() -> AccountReserveError_confuse {
        .input_confuse("无法启动账号储备点击监听。请确认只打开了一个应用窗口所属的 App Tools 进程。")
    }
}
