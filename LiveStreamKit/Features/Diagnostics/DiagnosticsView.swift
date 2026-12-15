//
//  DiagnosticsView.swift
//  LiveStreamKit
//
//  Created by Vahid on 2026-12-14.
//


import SwiftUI

struct DiagnosticsView: View {

    @ObservedObject var analytics: PlaybackAnalytics

    let liveEdgeMetrics: LiveEdgeMetrics?
    let playbackState: PlaybackState

    var body: some View {

        VStack(alignment: .leading, spacing: 16) {

            HStack {
                Text("Playback Diagnostics")
                    .font(.title2.bold())

                Spacer()

                Circle()
                    .fill(playbackState == .playing ? .green : .orange)
                    .frame(width: 9, height: 9)

                Text(playbackState.description)
                    .font(.caption)
            }

            LazyVGrid(
                columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ],
                spacing: 12
            ) {

                metricCard(
                    title: "Startup Time",
                    value: analytics.metrics.formattedStartupTime,
                    icon: "timer"
                )

                metricCard(
                    title: "Bitrate",
                    value: analytics.metrics.formattedBitrate,
                    icon: "speedometer"
                )

                metricCard(
                    title: "Stalls",
                    value: "\(analytics.metrics.stallCount)",
                    icon: "exclamationmark.triangle"
                )

                metricCard(
                    title: "Buffering",
                    value: analytics.metrics.formattedBufferingDuration,
                    icon: "hourglass"
                )

                metricCard(
                    title: "Live Latency",
                    value: liveEdgeMetrics.map {
                        String(format: "%.2f sec", $0.latency)
                    } ?? "N/A",
                    icon: "dot.radiowaves.left.and.right"
                )

                metricCard(
                    title: "Near Live Edge",
                    value: liveEdgeMetrics?.isNearLiveEdge == true ? "Yes" : "No",
                    icon: "antenna.radiowaves.left.and.right"
                )
            }
        }
    }

    private func metricCard(
        title: String,
        value: String,
        icon: String
    ) -> some View {

        VStack(alignment: .leading, spacing: 10) {

            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.blue)

            Text(value)
                .font(.title3.bold())
                .monospacedDigit()

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.gray.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
