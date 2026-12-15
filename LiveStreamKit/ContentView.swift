//
//  ContentView.swift
//  LiveStreamKit
//
//  Created by Vahid on 2026-12-12.
//



import SwiftUI
import AVKit

struct ContentView: View {

    @StateObject private var player = LiveStreamPlayer()
    @StateObject private var analytics = PlaybackAnalytics()
    @StateObject private var recovery = PlaybackRecovery()

    @State private var liveEdgeMetrics: LiveEdgeMetrics?

    private let liveEdgeMonitor = LiveEdgeMonitor()

    private let streamURL = URL(
        string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_ts/master.m3u8"
    )!

    var body: some View {

        ScrollView {
            VStack(spacing: 20) {

                Text("LiveStreamKit")
                    .font(.largeTitle.bold())

                VideoPlayer(player: player.player)
                    .frame(height: 240)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                StreamSelectorView { stream in
                    player.load(url: stream.url)
                    analytics.startMonitoring(player: player.player)
                    recovery.reset()
                }
                
                Text("Playback: \(player.state.description)")
                    .font(.headline)

                HStack {
                    Button("Load") {
                        player.load(url: streamURL)
                        analytics.startMonitoring(player: player.player)
                        recovery.reset()
                    }

                    Button("Play") {
                        player.play()
                    }

                    Button("Pause") {
                        player.pause()
                    }
                }
                .buttonStyle(.borderedProminent)

                Divider()

                Text("Quality of Experience")
                    .font(.title2.bold())

                metricRow(
                    "Startup time",
                    analytics.metrics.formattedStartupTime
                )

                metricRow(
                    "Observed bitrate",
                    analytics.metrics.formattedBitrate
                )

                metricRow(
                    "Stall count",
                    "\(analytics.metrics.stallCount)"
                )

                metricRow(
                    "Buffering duration",
                    analytics.metrics.formattedBufferingDuration
                )

                Divider()

                Text("Live Edge Monitoring")
                    .font(.title2.bold())

                metricRow(
                    "Live edge latency",
                    liveEdgeMetrics.map {
                        String(format: "%.2f sec", $0.latency)
                    } ?? "Unavailable"
                )

                metricRow(
                    "Near live edge",
                    liveEdgeMetrics?.isNearLiveEdge == true ? "Yes" : "No"
                )

                Button("Refresh Diagnostics") {
                    analytics.refreshMetrics()
                    liveEdgeMetrics = liveEdgeMonitor.calculateMetrics(
                        for: player.player
                    )
                }
                .buttonStyle(.bordered)

                Divider()

                Text("Playback Recovery")
                    .font(.title2.bold())

                metricRow("Retry count", "\(recovery.retryCount)")

                Button {
                    Task {
                        _ = await recovery.recover(player: player.player)
                    }
                } label: {
                    if recovery.isRecovering {
                        ProgressView()
                    } else {
                        Text("Attempt Playback Recovery")
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(recovery.isRecovering)

            }
            .padding()
        }
        .onDisappear {
            analytics.stopMonitoring()
        }
    }

    private func metricRow(
        _ title: String,
        _ value: String
    ) -> some View {

        HStack {
            Text(title)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
                .monospacedDigit()
        }
    }
}
