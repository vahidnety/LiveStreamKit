//
//  LiveStreamPlayer.swift
//  LiveStreamKit
//
//  Created by Vahid on 2026-12-15.
//

import AVFoundation
import Combine

@MainActor
final class LiveStreamPlayer: ObservableObject {

    @Published private(set) var state: PlaybackState = .idle
    @Published private(set) var currentTime: Double = 0
    @Published private(set) var duration: Double = 0

    private(set) var currentURL: URL?
    private(set) var currentStreamType: StreamConfiguration.StreamType = .vod

    let player = AVPlayer()
    var onPlaybackStalled: (() -> Void)?

    private var stallObserver: NSObjectProtocol?
    private var statusObservation: NSKeyValueObservation?
    private var playbackObservation: NSKeyValueObservation?
    private var timeObserver: Any?
    private var cancellables = Set<AnyCancellable>()

    func load(
        url: URL,
        type: StreamConfiguration.StreamType = .vod
    ) {
        currentURL = url
        currentStreamType = type
        state = .loading

        statusObservation = nil

        let item = AVPlayerItem(url: url)
        
        // Observe playback stalls for automatic recovery.
        if let stallObserver {
            NotificationCenter.default.removeObserver(stallObserver)
        }

        stallObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemPlaybackStalled,
            object: item,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.onPlaybackStalled?()
            }
        }
        player.replaceCurrentItem(with: item)

        statusObservation = item.observe(
            \.status,
            options: [.initial, .new]
        ) { [weak self] item, _ in
            Task { @MainActor in
                guard let self else { return }

                switch item.status {
                case .readyToPlay:
                    self.state = .ready

                    let itemDuration = item.duration.seconds
                    self.duration = itemDuration.isFinite
                        ? itemDuration : 0

                case .failed:
                    self.state = .failed(
                        item.error?.localizedDescription ?? "Unknown error"
                    )

                default:
                    break
                }
            }
        }

        if playbackObservation == nil {
            playbackObservation = player.observe(
                \.timeControlStatus,
                options: [.initial, .new]
            ) { [weak self] player, _ in
                Task { @MainActor in
                    guard let self else { return }

                    // Don't overwrite a playback failure.
                    if case .failed = self.state {
                        return
                    }

                    switch player.timeControlStatus {
                    case .playing:
                        self.state = .playing

                    case .waitingToPlayAtSpecifiedRate:
                        self.state = .buffering

                    case .paused:
                        self.state = .paused

                    @unknown default:
                        break
                    }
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
            forInterval: CMTime(
                seconds: 1,
                preferredTimescale: 600
            ),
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

    /// Reloads the current stream and verifies that playback resumes.
    /// Live streams resume three seconds behind the newly available live edge;
    /// VOD streams resume at their previous playback position.
    func reloadCurrentStreamAndVerify(expectedURL: URL) async -> Bool {
        guard let url = currentURL, url == expectedURL else {
            return false
        }

        let streamType = currentStreamType
        let resumeTime = currentTime

        // Create a fresh item while retaining the selected stream type.
        load(url: url, type: streamType)

        guard let newItem = player.currentItem else {
            return false
        }

        // Wait up to 10 seconds for the new item to become playable.
        var isReady = false

        for _ in 0..<100 {
            guard player.currentItem === newItem,
                  currentURL == url else {
                return false
            }

            switch newItem.status {
            case .readyToPlay:
                isReady = true

            case .failed:
                return false

            default:
                do {
                    try await Task.sleep(for: .milliseconds(100))
                } catch {
                    return false
                }
            }

            if isReady {
                break
            }
        }

        guard isReady, newItem.status == .readyToPlay else {
            return false
        }

        let target: CMTime

        if streamType == .live {
            // Live seekable ranges can change after a reload.
            var liveRange: CMTimeRange?

            // Live seekable ranges may arrive shortly after readyToPlay.
            for _ in 0..<50 {
                guard player.currentItem === newItem,
                      currentURL == url else {
                    return false
                }

                liveRange = newItem.seekableTimeRanges
                    .map(\.timeRangeValue)
                    .last(where: {
                        $0.isValid &&
                        $0.duration.seconds.isFinite &&
                        $0.duration.seconds > 0
                    })

                if liveRange != nil {
                    break
                }

                do {
                    try await Task.sleep(for: .milliseconds(100))
                } catch {
                    return false
                }
            }

            guard let range = liveRange else {
                return false
            }

            let liveEdge = CMTimeRangeGetEnd(range)
            let targetSeconds = max(
                range.start.seconds,
                liveEdge.seconds - 3
            )

            target = CMTime(
                seconds: targetSeconds,
                preferredTimescale: 600
            )
        } else {
            target = CMTime(
                seconds: max(0, resumeTime),
                preferredTimescale: 600
            )
        }

        guard player.currentItem === newItem,
              currentURL == url else {
            return false
        }

        let seekSucceeded = await player.seek(
            to: target,
            toleranceBefore: .zero,
            toleranceAfter: .zero
        )

        guard seekSucceeded,
              player.currentItem === newItem,
              currentURL == url else {
            return false
        }

        player.play()

        // Verify the player enters playing state and its clock advances.
        for _ in 0..<100 {
            guard player.currentItem === newItem,
                  currentURL == url else {
                return false
            }

            if player.timeControlStatus == .playing {
                let firstTime = player.currentTime().seconds

                do {
                    try await Task.sleep(for: .milliseconds(500))
                } catch {
                    return false
                }

                guard player.currentItem === newItem,
                      currentURL == url else {
                    return false
                }

                let secondTime = player.currentTime().seconds

                if firstTime.isFinite,
                   secondTime.isFinite,
                   secondTime > firstTime + 0.1 {
                    return true
                }
            }

            if newItem.status == .failed {
                return false
            }

            do {
                try await Task.sleep(for: .milliseconds(100))
            } catch {
                return false
            }
        }

        return false
    }

    func stop() {
        if let stallObserver {
            NotificationCenter.default.removeObserver(stallObserver)
            self.stallObserver = nil
        }
        
        player.pause()
        player.replaceCurrentItem(with: nil)

        statusObservation = nil
        playbackObservation = nil

        removeTimeObserver()

        currentURL = nil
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
