import AVFoundation

/// 通过通知同步播放状态，独立管理播放器、进度和观察者生命周期。
final class MediaPlaybackController_base_one: NSObject {

    static let stateDidChange_base_one = Notification.Name("MediaPlaybackStateDidChange_base_one")
    static let failureDidOccur_base_one = Notification.Name("MediaPlaybackFailureDidOccur_base_one")

    private(set) var player_base_one: AVPlayer?
    private(set) var isPlaying_base_one = false
    private(set) var progress_base_one: Double = 0

    private var timeObserver_base_one: Any?
    private var statusObserver_base_one: NSKeyValueObservation?
    private var completionObserver_base_one: NSObjectProtocol?

    /// 根据本地或网络地址创建并返回播放器，绑定观察者；失败时发送通知。
    func prepare_base_one(url_base_one: URL) -> AVPlayer {
        cleanup_base_one()
        let player_base_one = AVPlayer(url: url_base_one)
        self.player_base_one = player_base_one
        progress_base_one = 0

        statusObserver_base_one = player_base_one.observe(\.status, options: [.new]) { [weak self] player_base_one, _ in
            guard player_base_one.status == .failed else { return }
            DispatchQueue.main.async {
                guard let self else { return }
                NotificationCenter.default.post(name: Self.failureDidOccur_base_one, object: self)
            }
        }
        timeObserver_base_one = player_base_one.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 0.1, preferredTimescale: 600),
            queue: .main
        ) { [weak self] time_base_one in
            self?.updateProgress_base_one(time_base_one: time_base_one)
        }
        completionObserver_base_one = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: player_base_one.currentItem,
            queue: nil
        ) { [weak self] _ in
            self?.finish_base_one()
        }
        return player_base_one
    }

    /// 开始播放并广播状态；播放器尚未创建时忽略。
    func play_base_one() {
        guard let player_base_one else { return }
        player_base_one.play()
        isPlaying_base_one = true
        notifyState_base_one()
    }

    /// 切换播放或暂停；播放器尚未创建时忽略。
    func toggle_base_one() {
        guard let player_base_one else { return }
        if isPlaying_base_one {
            player_base_one.pause()
            isPlaying_base_one = false
            notifyState_base_one()
        } else {
            play_base_one()
        }
    }

    /// 关闭动画开始时暂停播放，保持按钮状态。
    func pauseForDismissal_base_one() {
        player_base_one?.pause()
    }

    /// 释放播放器和观察者，支持重复清理。
    func cleanup_base_one() {
        if let timeObserver_base_one {
            player_base_one?.removeTimeObserver(timeObserver_base_one)
            self.timeObserver_base_one = nil
        }
        statusObserver_base_one?.invalidate()
        statusObserver_base_one = nil
        if let completionObserver_base_one {
            NotificationCenter.default.removeObserver(completionObserver_base_one)
            self.completionObserver_base_one = nil
        }
        player_base_one?.pause()
        player_base_one = nil
    }

    /// 按当前时间更新归一化进度；时长无效时保留上次进度。
    private func updateProgress_base_one(time_base_one: CMTime) {
        guard let duration_base_one = player_base_one?.currentItem?.duration,
            duration_base_one.isNumeric, duration_base_one.seconds > 0
        else { return }
        progress_base_one = min(max(time_base_one.seconds / duration_base_one.seconds, 0), 1)
        notifyState_base_one()
    }

    /// 播放完成后回到视频开头，重置播放状态和进度。
    private func finish_base_one() {
        player_base_one?.seek(to: .zero)
        isPlaying_base_one = false
        progress_base_one = 0
        notifyState_base_one()
    }

    /// 广播当前播放状态，由持有该控制器的界面按需响应。
    private func notifyState_base_one() {
        NotificationCenter.default.post(name: Self.stateDidChange_base_one, object: self)
    }

    /// 对象销毁时释放播放资源和通知观察者。
    deinit {
        cleanup_base_one()
    }
}
