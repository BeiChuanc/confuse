import Foundation
import UIKit

/// 原生图片加载器，管理内存缓存、请求取消及主线程回调。
@MainActor
final class ImageLoader_base_one {

    private static let cache_base_one: NSCache<NSURL, UIImage> = {
        let cache_base_one = NSCache<NSURL, UIImage>()
        cache_base_one.totalCostLimit = 64 * 1024 * 1024
        cache_base_one.countLimit = 128
        return cache_base_one
    }()
    private var task_base_one: URLSessionDataTask?
    private var requestId_base_one = UUID()

    /// 加载图片并替换上次请求；失败时回调 nil，取消后不再回调。
    func load_base_one(url_base_one: URL, completion_base_one: @escaping (UIImage?) -> Void) {
        cancel_base_one()
        let requestId_base_one = requestId_base_one
        if let image_base_one = Self.cache_base_one.object(forKey: url_base_one as NSURL) {
            DispatchQueue.main.async { [weak self] in
                guard self?.requestId_base_one == requestId_base_one else { return }
                completion_base_one(image_base_one)
            }
            return
        }

        let task_base_one = URLSession.shared.dataTask(with: url_base_one) {
            [weak self] data_base_one, response_base_one, error_base_one in
            let isValidResponse_base_one =
                (response_base_one as? HTTPURLResponse)
                .map { 200..<300 ~= $0.statusCode } ?? true
            let image_base_one: UIImage?
            if error_base_one == nil, isValidResponse_base_one, let data_base_one {
                image_base_one = UIImage(data: data_base_one)
            } else {
                image_base_one = nil
            }
            DispatchQueue.main.async { [weak self] in
                guard let self, self.requestId_base_one == requestId_base_one else { return }
                self.task_base_one = nil
                if let image_base_one {
                    let cost_base_one = image_base_one.cgImage.map { $0.bytesPerRow * $0.height } ?? 0
                    Self.cache_base_one.setObject(image_base_one, forKey: url_base_one as NSURL, cost: cost_base_one)
                }
                completion_base_one(image_base_one)
            }
        }
        self.task_base_one = task_base_one
        task_base_one.resume()
    }

    /// 取消当前请求，并使已排队的旧回调失效。
    func cancel_base_one() {
        requestId_base_one = UUID()
        task_base_one?.cancel()
        task_base_one = nil
    }

    /// 释放时取消未完成请求。
    deinit {
        task_base_one?.cancel()
    }
}
