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

    private var playbackStartedAt: Date?
    private var bufferingStartedAt: Date?
    private var hasStartedPlayback = false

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
        metrics.stallCount += 1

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

        guard let event = player?.currentItem?
            .accessLog()?.events.last else {
            return
        }

        metrics.averageBitrate = event.indicatedBitrate
        metrics.observedBitrate = event.observedBitrate
    }

    func stopMonitoring() {

        finishBuffering()

        statusObservation = nil

        if let stallObserver {
            NotificationCenter.default.removeObserver(stallObserver)
            self.stallObserver = nil
        }

        player = nil
        playbackStartedAt = nil
        bufferingStartedAt = nil
        hasStartedPlayback = false
    }

    deinit {
        if let stallObserver {
            NotificationCenter.default.removeObserver(stallObserver)
        }
    }
}
