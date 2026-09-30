import UIKit
import PhotosUI
import UniformTypeIdentifiers

// MARK: 媒体选择工具类

/// 单例媒体选择器，通过代理交付图片或视频，并将视频复制到临时目录。
class MediaPickerHelper_base_one: NSObject {

    // MARK: - 属性

    static let shared_base_one = MediaPickerHelper_base_one()

    /// 临时视频文件前缀
    private static let tempVideoPrefix_base_one = "picked_video_"

    private var completion_base_one: ((PickerResult_base_one) -> Void)?

    // MARK: - 公开方法

    /// 从指定页面展示媒体选择器，按媒体类型和数量限制选择并回调结果。
    func showPicker_base_one(
        from viewController_base_one: UIViewController,
        mediaType_base_one: MediaType_base_one = .photo_base_one,
        selectionLimit_base_one: Int = 1,
        completion_base_one: @escaping (PickerResult_base_one) -> Void
    ) {
        self.completion_base_one = completion_base_one

        var config_base_one = PHPickerConfiguration()
        config_base_one.selectionLimit = selectionLimit_base_one
        config_base_one.filter = mediaType_base_one.pickerFilter_base_one

        let picker_base_one = PHPickerViewController(configuration: config_base_one)
        picker_base_one.delegate = self
        viewController_base_one.present(picker_base_one, animated: true)
    }

    /// 选择单张图片并回调；取消或失败时返回 nil。
    static func pickImage_base_one(
        from viewController_base_one: UIViewController, completion_base_one: @escaping (UIImage?) -> Void
    ) {
        shared_base_one.showPicker_base_one(from: viewController_base_one, mediaType_base_one: .photo_base_one) {
            result_base_one in
            if case .photo_base_one(let image_base_one) = result_base_one {
                completion_base_one(image_base_one)
            } else {
                completion_base_one(nil)
            }
        }
    }

    /// 选择单个视频并回调；取消或失败时返回 nil。
    static func pickVideo_base_one(
        from viewController_base_one: UIViewController, completion_base_one: @escaping (URL?) -> Void
    ) {
        shared_base_one.showPicker_base_one(from: viewController_base_one, mediaType_base_one: .video_base_one) {
            result_base_one in
            if case .video_base_one(let url_base_one) = result_base_one {
                completion_base_one(url_base_one)
            } else {
                completion_base_one(nil)
            }
        }
    }

    /// 选择图片或视频并回调，取消或失败时返回取消结果。
    static func pickMedia_base_one(
        from viewController_base_one: UIViewController,
        completion_base_one: @escaping (PickerResult_base_one) -> Void
    ) {
        shared_base_one.showPicker_base_one(
            from: viewController_base_one,
            mediaType_base_one: .photoAndVideo_base_one,
            completion_base_one: completion_base_one
        )
    }

    // MARK: - 私有方法

    /// 在主线程交付选择结果。
    private func callCompletion_base_one(_ result_base_one: PickerResult_base_one) {
        DispatchQueue.main.async { [weak self] in
            self?.completion_base_one?(result_base_one)
        }
    }

    /// 处理选中的图片，资源加载失败时记录日志并回调取消结果。
    private func handleImageSelection_base_one(itemProvider_base_one: NSItemProvider) {
        itemProvider_base_one.loadObject(ofClass: UIImage.self) { [weak self] object_base_one, error_base_one in
            guard let self else { return }
            if let error_base_one {
                print("❌ 加载图片失败: \(error_base_one)")
                return callCompletion_base_one(.cancelled_base_one)
            }
            guard let image_base_one = object_base_one as? UIImage else {
                return callCompletion_base_one(.cancelled_base_one)
            }
            callCompletion_base_one(.photo_base_one(image_base_one: image_base_one))
        }
    }

    /// 处理选中的视频，资源加载失败或地址为空时回调取消结果。
    private func handleVideoSelection_base_one(itemProvider_base_one: NSItemProvider) {
        itemProvider_base_one.loadFileRepresentation(forTypeIdentifier: UTType.movie.identifier) {
            [weak self] url_base_one, error_base_one in
            guard let self else { return }
            if let error_base_one {
                print("❌ 加载视频失败: \(error_base_one)")
                return callCompletion_base_one(.cancelled_base_one)
            }
            guard let url_base_one else {
                print("❌ 视频URL为空")
                return callCompletion_base_one(.cancelled_base_one)
            }
            copyVideoToTemp_base_one(sourceURL_base_one: url_base_one)
        }
    }

    /// 复制视频到临时目录，避免系统清理原始文件；文件操作失败时回调取消结果。
    private func copyVideoToTemp_base_one(sourceURL_base_one: URL) {
        let tempURL_base_one = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(Self.tempVideoPrefix_base_one)\(Date().timeIntervalSince1970)")
            .appendingPathExtension(sourceURL_base_one.pathExtension)

        do {
            if FileManager.default.fileExists(atPath: tempURL_base_one.path) {
                try FileManager.default.removeItem(at: tempURL_base_one)
            }
            try FileManager.default.copyItem(at: sourceURL_base_one, to: tempURL_base_one)
            print("✅ 视频已复制到临时目录: \(tempURL_base_one.path)")
            callCompletion_base_one(.video_base_one(url_base_one: tempURL_base_one))
        } catch let error_base_one {
            print("❌ 复制视频失败: \(error_base_one)")
            callCompletion_base_one(.cancelled_base_one)
        }
    }
}

// MARK: - 相册选择器代理

extension MediaPickerHelper_base_one: PHPickerViewControllerDelegate {

    /// 关闭选择器并处理首个结果；取消或不支持的类型回调取消状态。
    func picker(_ picker_base_one: PHPickerViewController, didFinishPicking results_base_one: [PHPickerResult]) {
        picker_base_one.dismiss(animated: true)

        guard let itemProvider_base_one = results_base_one.first?.itemProvider else {
            print("⚠️ 用户取消选择")
            callCompletion_base_one(.cancelled_base_one)
            return
        }

        if itemProvider_base_one.canLoadObject(ofClass: UIImage.self) {
            handleImageSelection_base_one(itemProvider_base_one: itemProvider_base_one)
        } else if itemProvider_base_one.hasItemConformingToTypeIdentifier(UTType.movie.identifier) {
            handleVideoSelection_base_one(itemProvider_base_one: itemProvider_base_one)
        } else {
            print("⚠️ 不支持的媒体类型")
            callCompletion_base_one(.cancelled_base_one)
        }
    }
}

/// 将项目媒体类型适配为系统选择器配置。
extension MediaPickerHelper_base_one.MediaType_base_one {
    /// 将媒体类型映射为系统相册过滤器。
    var pickerFilter_base_one: PHPickerFilter {
        switch self {
        case .photo_base_one: return .images
        case .video_base_one: return .videos
        case .photoAndVideo_base_one: return .any(of: [.images, .videos])
        }
    }
}
