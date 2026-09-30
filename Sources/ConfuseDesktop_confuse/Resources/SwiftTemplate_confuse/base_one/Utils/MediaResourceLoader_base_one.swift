import UIKit
import AVFoundation

/// 按展示场景解析图片和视频来源，集中生成异步缩略图。
enum MediaResourceLoader_base_one {

    private static let videoExtensions_base_one = ["mp4", "mov", "m4v"]

    /// 按图片优先、本地视频次之解析路径；失败时返回不可用状态。
    static func displaySource_base_one(path_base_one: String) -> MediaSource_base_one {
        let source_base_one = imageSource_base_one(path_base_one: path_base_one, logDocumentLoad_base_one: true)
        guard case .unavailable_base_one = source_base_one else { return source_base_one }
        if let url_base_one = bundleVideoURL_base_one(named_base_one: path_base_one)
            ?? documentVideoURL_base_one(path_base_one: path_base_one)
        {
            return .video_base_one(url_base_one)
        }
        print("⚠️ 无法加载媒体: \(path_base_one)")
        return .unavailable_base_one
    }

    /// 按视频优先、图片次之解析全屏资源；失败时返回不可用状态。
    static func fullScreenSource_base_one(path_base_one: String) -> MediaSource_base_one {
        if let url_base_one = videoURL_base_one(path_base_one: path_base_one) {
            return .video_base_one(url_base_one)
        }
        return imageSource_base_one(path_base_one: path_base_one)
    }

    /// 依次从资源目录、完整路径和网络解析头像；失败时返回不可用状态。
    static func avatarSource_base_one(path_base_one: String) -> MediaSource_base_one {
        if let image_base_one = UIImage(named: path_base_one)
            ?? UIImage(contentsOfFile: path_base_one)
        {
            return .image_base_one(image_base_one)
        }
        if isNetworkPath_base_one(path_base_one: path_base_one) {
            return .network_base_one(URL(string: path_base_one))
        }
        return .unavailable_base_one
    }

    /// 按无扩展名资源名称查找支持的视频格式，返回首个地址或 nil。
    static func bundleVideoURL_base_one(named_base_one: String) -> URL? {
        videoExtensions_base_one.lazy
            .compactMap { Bundle.main.url(forResource: named_base_one, withExtension: $0) }
            .first
    }

    /// 后台提取视频首帧并在主线程回调图片；失败时记录日志并回调 nil。
    static func thumbnail_base_one(url_base_one: URL, completion_base_one: @escaping (UIImage?) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            let generator_base_one = AVAssetImageGenerator(asset: AVURLAsset(url: url_base_one))
            generator_base_one.appliesPreferredTrackTransform = true
            generator_base_one.maximumSize = CGSize(width: 600, height: 600)
            do {
                let image_base_one = try generator_base_one.copyCGImage(
                    at: CMTime(seconds: 0.1, preferredTimescale: 600),
                    actualTime: nil
                )
                DispatchQueue.main.async { completion_base_one(UIImage(cgImage: image_base_one)) }
            } catch let error_base_one {
                print("⚠️ 视频缩略图提取失败: \(error_base_one.localizedDescription)")
                DispatchQueue.main.async { completion_base_one(nil) }
            }
        }
    }

    /// 依次解析系统图标、资源目录、网络、文档目录和完整路径；失败时返回不可用状态。
    /// 日志开关控制文档目录加载日志。
    private static func imageSource_base_one(
        path_base_one: String,
        logDocumentLoad_base_one: Bool = false
    ) -> MediaSource_base_one {
        if let image_base_one = UIImage(systemName: path_base_one) { return .systemIcon_base_one(image_base_one) }
        if let image_base_one = UIImage(named: path_base_one) { return .image_base_one(image_base_one) }
        if isNetworkPath_base_one(path_base_one: path_base_one) {
            return .network_base_one(URL(string: path_base_one))
        }
        let documentURL_base_one = documentsDirectory_base_one.appendingPathComponent(path_base_one)
        if let image_base_one = UIImage(contentsOfFile: documentURL_base_one.path) {
            if logDocumentLoad_base_one { print("✅ 从文档目录加载媒体: \(path_base_one)") }
            return .image_base_one(image_base_one)
        }
        if let image_base_one = UIImage(contentsOfFile: path_base_one) { return .image_base_one(image_base_one) }
        return .unavailable_base_one
    }

    /// 解析资源名称、文档文件或网络视频路径，返回首个地址或 nil。
    private static func videoURL_base_one(path_base_one: String) -> URL? {
        if let url_base_one = bundleVideoURL_base_one(named_base_one: path_base_one)
            ?? documentVideoURL_base_one(path_base_one: path_base_one)
        {
            return url_base_one
        }
        let directURL_base_one = documentsDirectory_base_one.appendingPathComponent(path_base_one)
        if FileManager.default.fileExists(atPath: directURL_base_one.path) { return directURL_base_one }
        if isNetworkPath_base_one(path_base_one: path_base_one),
            let url_base_one = URL(string: path_base_one),
            (videoExtensions_base_one + ["m3u8"]).contains((path_base_one as NSString).pathExtension.lowercased())
        {
            return url_base_one
        }
        return nil
    }

    /// 在文档目录按支持的视频扩展名查找，返回首个地址或 nil。
    private static func documentVideoURL_base_one(path_base_one: String) -> URL? {
        for extension_base_one in videoExtensions_base_one {
            let url_base_one = documentsDirectory_base_one.appendingPathComponent(
                "\(path_base_one).\(extension_base_one)")
            if FileManager.default.fileExists(atPath: url_base_one.path) { return url_base_one }
        }
        return nil
    }

    /// 返回路径是否以 HTTP 或 HTTPS 协议开头。
    private static func isNetworkPath_base_one(path_base_one: String) -> Bool {
        path_base_one.hasPrefix("http://") || path_base_one.hasPrefix("https://")
    }

    /// 媒体文件所在的沙盒文档目录。
    private static var documentsDirectory_base_one: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}
