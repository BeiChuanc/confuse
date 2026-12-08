import Foundation

/// 为各个业务服务定位随应用分发的 Python 脚本，兼容保留或展开资源目录的资源包。
enum BundledScript_confuse {
    /// 返回应用内可读取的脚本路径。
    /// - Parameter named_confuse: 脚本文件名，不含扩展名。
    /// - Returns: 找到时返回脚本 URL，应用资源包或脚本缺失时返回空值。
    static func url_confuse(named_confuse: String) -> URL? {
        let resourceBundle_confuse: Bundle?
        if Bundle.main.bundleURL.pathExtension.lowercased() == "app" {
            resourceBundle_confuse = Bundle.main.resourceURL
                .map { resourceURL_confuse in
                    resourceURL_confuse.appendingPathComponent(
                        "ConfuseDesktop_confuse_ConfuseDesktop_confuse.bundle",
                        isDirectory: true
                    )
                }
                .flatMap(Bundle.init(url:))
        } else {
            resourceBundle_confuse = Bundle.module
        }

        let candidates_confuse = [
            resourceBundle_confuse?.url(forResource: named_confuse, withExtension: "py", subdirectory: "Resources"),
            resourceBundle_confuse?.url(forResource: named_confuse, withExtension: "py")
        ]
        return candidates_confuse.compactMap { $0 }.first { scriptURL_confuse in
            FileManager.default.isReadableFile(atPath: scriptURL_confuse.path)
        }
    }
}
