//
//  LiveEdgeMonitorTests.swift
//  LiveStreamKit
//
//  Created by Vahid on 2026-12-14.
//


import XCTest
import AVFoundation
@testable import LiveStreamKit

final class LiveEdgeMonitorTests: XCTestCase {

    func testNearLiveEdgeWhenLatencyIsBelowFiveSeconds() {
        let metrics = LiveEdgeMetrics(
            liveEdge: 100,
            playbackPosition: 97,
            latency: 3
        )

        XCTAssertTrue(metrics.isNearLiveEdge)
    }

    func testNotNearLiveEdgeWhenLatencyExceedsFiveSeconds() {
        let metrics = LiveEdgeMetrics(
            liveEdge: 100,
            playbackPosition: 90,
            latency: 10
        )

        XCTAssertFalse(metrics.isNearLiveEdge)
    }

    func testLatencyCalculation() {
        let metrics = LiveEdgeMetrics(
            liveEdge: 120,
            playbackPosition: 112,
            latency: 8
        )

        XCTAssertEqual(metrics.latency, 8, accuracy: 0.001)
    }
}
