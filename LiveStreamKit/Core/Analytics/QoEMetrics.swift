//
//  QoEMetrics.swift
//  LiveStreamKit
//
//  Created by Vahid on 2026-12-14.
//


import Foundation

struct QoEMetrics: Equatable {

    var indicatedBitrate: Double = 0
    var videoWidth: Int = 0
    var videoHeight: Int = 0
    var bufferedDuration: Double = 0
    var playbackRate: Float = 1.0

    var startupTime: Double?
    var averageBitrate: Double = 0
    var observedBitrate: Double = 0
    var stallCount: Int = 0
    var totalBufferingDuration: Double = 0
    var playbackDuration: Double = 0

    var formattedStartupTime: String {
        guard let startupTime else {
            return "Not started"
        }

        return String(format: "%.2f sec", startupTime)
    }

    var formattedBitrate: String {
        String(format: "%.2f Mbps", observedBitrate / 1_000_000)
    }

    var formattedBufferingDuration: String {
        String(format: "%.2f sec", totalBufferingDuration)
    }
}

