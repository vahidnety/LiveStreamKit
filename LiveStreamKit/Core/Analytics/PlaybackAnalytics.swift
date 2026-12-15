//
//  PlaybackAnalytics.swift
//  LiveStreamKit
//
//  Created by Vahid on 2026-12-14.
//


import Foundation
import AVFoundation
import Combine

@MainActor
final class PlaybackAnalytics: ObservableObject {

    @Published private(set) var metrics = QoEMetrics()

    private var player: AVPlayer?
    private var statusObservation: NSKeyValueObservation?
    private var stallObserver: NSObjectProtocol?
    private var accessLogObserver: NSObjectProtocol?

    private var playbackStartedAt: Date?
    private var bufferingStartedAt: Date?
    private var hasStartedPlayback = false
    private var hasCountedCurrentStall = false

    func startMonitoring(player: AVPlayer) {
        stopMonitoring()

        self.player = player
        playbackStartedAt = Date()

        guard let item = player.currentItem else {
            return
        }

        statusObservation = player.observe(
            \.timeControlStatus,
            options: [.initial, .new]
        ) { [weak self] player, _ in
            Task { @MainActor in
                self?.handlePlaybackStatus(player.timeControlStatus)
            }
        }

        stallObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemPlaybackStalled,
            object: item,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.recordStall()
            }
        }

        accessLogObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemNewAccessLogEntry,
            object: item,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.refreshMetrics()
            }
        }
    }

    private func handlePlaybackStatus(
        _ status: AVPlayer.TimeControlStatus
    ) {
        switch status {
        case .playing:
            if !hasStartedPlayback {
                hasStartedPlayback = true

                if let start = playbackStartedAt {
                    metrics.startupTime = Date().timeIntervalSince(start)
                }
            }

            hasCountedCurrentStall = false
            finishBuffering()

        case .waitingToPlayAtSpecifiedRate:
            if bufferingStartedAt == nil {
                bufferingStartedAt = Date()
            }

        case .paused:
            finishBuffering()

        @unknown default:
            break
        }
    }

    private func recordStall() {
        guard !hasCountedCurrentStall else {
            return
        }

        metrics.stallCount += 1
        hasCountedCurrentStall = true

        if bufferingStartedAt == nil {
            bufferingStartedAt = Date()
        }
    }

    private func finishBuffering() {
        guard let start = bufferingStartedAt else {
            return
        }

        metrics.totalBufferingDuration +=
            Date().timeIntervalSince(start)

        bufferingStartedAt = nil
    }

    func refreshMetrics() {
        guard let player,
              let item = player.currentItem else {
            return
        }

        metrics.playbackRate = player.rate

        // Current buffered duration.
        let currentTime = player.currentTime().seconds

        if currentTime.isFinite,
           let range = item.loadedTimeRanges
            .map(\.timeRangeValue)
            .first(where: {
                CMTimeRangeContainsTime($0, time: player.currentTime())
            }) {

            let bufferEnd = CMTimeGetSeconds(
                CMTimeRangeGetEnd(range)
            )

            metrics.bufferedDuration = max(
                0,
                bufferEnd - currentTime
            )
        } else {
            metrics.bufferedDuration = 0
        }

        // Access-log bitrate and resolution information.
        guard let event = item.accessLog()?.events.last else {
            return
        }

        metrics.indicatedBitrate = max(0, event.indicatedBitrate)
        metrics.averageBitrate = metrics.indicatedBitrate
        metrics.observedBitrate = max(0, event.observedBitrate)

        // Read video dimensions from the current asset's video track.
        let asset = item.asset

        Task {
            do {
                let tracks = try await asset.loadTracks(withMediaType: .video)

                guard let videoTrack = tracks.first else {
                    return
                }

                let size = try await videoTrack.load(.naturalSize)
                let transform = try await videoTrack.load(.preferredTransform)

                let displaySize = size.applying(transform)

                self.metrics.videoWidth = Int(abs(displaySize.width))
                self.metrics.videoHeight = Int(abs(displaySize.height))
            } catch {
                print("Unable to load video resolution: \(error)")
            }
        }
    }

    func stopMonitoring() {
        finishBuffering()

        statusObservation = nil

        if let stallObserver {
            NotificationCenter.default.removeObserver(stallObserver)
            self.stallObserver = nil
        }

        if let accessLogObserver {
            NotificationCenter.default.removeObserver(accessLogObserver)
            self.accessLogObserver = nil
        }

        player = nil
        playbackStartedAt = nil
        bufferingStartedAt = nil
        hasStartedPlayback = false
        hasCountedCurrentStall = false
    }

    deinit {
        if let stallObserver {
            NotificationCenter.default.removeObserver(stallObserver)
        }

        if let accessLogObserver {
            NotificationCenter.default.removeObserver(accessLogObserver)
        }
    }
}
