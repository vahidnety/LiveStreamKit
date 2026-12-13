//
//  LiveEdgeMonitor.swift
//  LiveStreamKit
//
//  Created by Vahid on 2026-12-13.
//


import AVFoundation
import Foundation

struct LiveEdgeMetrics: Equatable {
    let liveEdge: Double
    let playbackPosition: Double
    let latency: Double

    var isNearLiveEdge: Bool {
        latency <= 5.0
    }
}

@MainActor
final class LiveEdgeMonitor {

    func calculateMetrics(
        for player: AVPlayer
    ) -> LiveEdgeMetrics? {

        guard let item = player.currentItem,
              let range = item.seekableTimeRanges.last?.timeRangeValue
        else {
            return nil
        }

        let liveEdge = CMTimeGetSeconds(
            CMTimeRangeGetEnd(range)
        )

        let playbackPosition = CMTimeGetSeconds(
            player.currentTime()
        )

        guard liveEdge.isFinite,
              playbackPosition.isFinite,
              liveEdge >= playbackPosition
        else {
            return nil
        }

        return LiveEdgeMetrics(
            liveEdge: liveEdge,
            playbackPosition: playbackPosition,
            latency: liveEdge - playbackPosition
        )
    }

    func seekToLiveEdge(
        player: AVPlayer,
        targetLatency: Double = 3.0
    ) {
        guard let item = player.currentItem,
              let range = item.seekableTimeRanges.last?.timeRangeValue
        else {
            return
        }

        let liveEdge = CMTimeRangeGetEnd(range)

        let target = CMTimeSubtract(
            liveEdge,
            CMTime(
                seconds: targetLatency,
                preferredTimescale: 600
            )
        )

        player.seek(
            to: target,
            toleranceBefore: .zero,
            toleranceAfter: .zero
        )
    }
}


