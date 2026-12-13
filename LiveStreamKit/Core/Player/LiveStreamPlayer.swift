
import AVFoundation
import Combine

@MainActor
final class LiveStreamPlayer: ObservableObject {

    @Published private(set) var state: PlaybackState = .idle
    @Published private(set) var currentTime: Double = 0
    @Published private(set) var duration: Double = 0

    let player = AVPlayer()

    private var statusObservation: NSKeyValueObservation?
    private var playbackObservation: NSKeyValueObservation?
    private var timeObserver: Any?
    private var cancellables = Set<AnyCancellable>()

    func load(url: URL) {
        state = .loading

        let item = AVPlayerItem(url: url)
        player.replaceCurrentItem(with: item)

        statusObservation = item.observe(
            \.status,
            options: [.initial, .new]
        ) { [weak self] item, _ in
            Task { @MainActor in
                switch item.status {
                case .readyToPlay:
                    self?.state = .ready
                    self?.duration = item.duration.seconds.isFinite
                        ? item.duration.seconds : 0

                case .failed:
                    self?.state = .failed(
                        item.error?.localizedDescription ?? "Unknown error"
                    )

                default:
                    break
                }
            }
        }

        playbackObservation = player.observe(
            \.timeControlStatus,
            options: [.new]
        ) { [weak self] player, _ in
            Task { @MainActor in
                switch player.timeControlStatus {
                case .playing:
                    self?.state = .playing

                case .waitingToPlayAtSpecifiedRate:
                    self?.state = .buffering

                case .paused:
                    if self?.state != .failed("Unknown error") {
                        self?.state = .paused
                    }

                @unknown default:
                    break
                }
            }
        }

        addTimeObserver()
    }

    func play() {
        player.play()
    }

    func pause() {
        player.pause()
    }

    func seek(to seconds: Double) {
        let time = CMTime(
            seconds: seconds,
            preferredTimescale: 600
        )
        player.seek(to: time)
    }

    private func addTimeObserver() {
        removeTimeObserver()

        timeObserver = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 1, preferredTimescale: 600),
            queue: .main
        ) { [weak self] time in
            Task { @MainActor in
                self?.currentTime = time.seconds.isFinite
                    ? time.seconds : 0
            }
        }
    }

    private func removeTimeObserver() {
        if let observer = timeObserver {
            player.removeTimeObserver(observer)
            timeObserver = nil
        }
    }

    func stop() {
        player.pause()
        player.replaceCurrentItem(with: nil)

        statusObservation = nil
        playbackObservation = nil

        removeTimeObserver()

        state = .idle
        currentTime = 0
        duration = 0
    }

    deinit {
        if let timeObserver {
            player.removeTimeObserver(timeObserver)
        }
    }
}

