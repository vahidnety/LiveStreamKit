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

    private let streamURL = URL(
        string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_ts/master.m3u8"
    )!

    var body: some View {

        VStack(spacing: 20) {

            Text("LiveStreamKit")
                .font(.largeTitle.bold())

            VideoPlayer(player: player.player)
                .frame(height: 250)

            Text("Playback: \(player.state.description)")
                .font(.headline)

            HStack {
                Button("Load") {
                    player.load(url: streamURL)
                    analytics.startMonitoring(player: player.player)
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
                "Startup Time",
                analytics.metrics.formattedStartupTime
            )

            metricRow(
                "Observed Bitrate",
                analytics.metrics.formattedBitrate
            )

            metricRow(
                "Stall Count",
                "\(analytics.metrics.stallCount)"
            )

            metricRow(
                "Buffering Duration",
                analytics.metrics.formattedBufferingDuration
            )

            Button("Refresh Metrics") {
                analytics.refreshMetrics()
            }
            .buttonStyle(.bordered)

            Spacer()
        }
        .padding()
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
