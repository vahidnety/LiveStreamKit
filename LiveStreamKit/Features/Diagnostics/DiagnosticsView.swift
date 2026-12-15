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

    private var metrics: QoEMetrics {
        analytics.metrics
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            HStack {
                Text("Playback Diagnostics")
                    .font(.headline)

                Spacer()

                Text(String(describing: playbackState))
                    .font(.caption)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.blue.opacity(0.12))
                    .clipShape(Capsule())
            }

            LazyVGrid(
                columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ],
                spacing: 12
            ) {
                metricCard(
                    title: "Indicated Bitrate",
                    value: formatBitrate(metrics.indicatedBitrate)
                )

                metricCard(
                    title: "Observed Bitrate",
                    value: formatBitrate(metrics.observedBitrate)
                )

                metricCard(
                    title: "Video Resolution",
                    value: resolution
                )

                metricCard(
                    title: "Buffered Duration",
                    value: String(format: "%.2f s", metrics.bufferedDuration)
                )

                metricCard(
                    title: "Playback Rate",
                    value: String(format: "%.2fx", metrics.playbackRate)
                )

                metricCard(
                    title: "Startup Time",
                    value: metrics.startupTime.map {
                        String(format: "%.2f s", $0)
                    } ?? "N/A"
                )

                metricCard(
                    title: "Stall Count",
                    value: "\(metrics.stallCount)"
                )

                metricCard(
                    title: "Total Buffering",
                    value: String(
                        format: "%.2f s",
                        metrics.totalBufferingDuration
                    )
                )
            }
        }
        .padding()
        .background(
            Color(uiColor: .secondarySystemBackground)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var resolution: String {
        guard metrics.videoWidth > 0,
              metrics.videoHeight > 0 else {
            return "N/A"
        }

        return "\(metrics.videoWidth) × \(metrics.videoHeight)"
    }

    private func formatBitrate(_ bitrate: Double) -> String {
        guard bitrate > 0 else {
            return "N/A"
        }

        return String(format: "%.2f Mbps", bitrate / 1_000_000)
    }

    private func metricCard(
        title: String,
        value: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(value)
                .font(.headline)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color(uiColor: .tertiarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
