//
//  QoEMetricsTests.swift
//  LiveStreamKit
//
//  Created by Vahid on 2026-12-14.
//

import XCTest
@testable import LiveStreamKit

final class QoEMetricsTests: XCTestCase {

    func testDefaultMetrics() {
        let metrics = QoEMetrics()

        XCTAssertNil(metrics.startupTime)
        XCTAssertEqual(metrics.stallCount, 0)
        XCTAssertEqual(metrics.observedBitrate, 0)
        XCTAssertEqual(metrics.totalBufferingDuration, 0)
    }

    func testStartupTimeFormatting() {
        var metrics = QoEMetrics()
        metrics.startupTime = 2.5

        XCTAssertEqual(
            metrics.formattedStartupTime,
            "2.50 sec"
        )
    }

    func testBitrateFormatting() {
        var metrics = QoEMetrics()
        metrics.observedBitrate = 2_500_000

        XCTAssertEqual(
            metrics.formattedBitrate,
            "2.50 Mbps"
        )
    }

    func testBufferingDurationFormatting() {
        var metrics = QoEMetrics()
        metrics.totalBufferingDuration = 4.5

        XCTAssertEqual(
            metrics.formattedBufferingDuration,
            "4.50 sec"
        )
    }
}

