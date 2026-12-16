//
//  DiagnosticsView.swift
//  LiveStreamKit
//
//  Created by Vahid on 2026-12-14.
//



import SwiftUI

struct DiagnosticsView: View {

    @ObservedObject var analytics: PlaybackAnalytics
    @ObservedObject var recovery: PlaybackRecovery

    let liveEdgeMetrics: LiveEdgeMetrics?
    let playbackState: PlaybackState

    private var metrics: QoEMetrics {
        analytics.metrics
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            // MARK: - Header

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

            // MARK: - QoE Metrics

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

            // MARK: - Adaptive Bitrate History

            VStack(alignment: .leading, spacing: 12) {

                HStack {
                    Text("Adaptive Bitrate History")
                        .font(.headline)

                    Spacer()

                    Text("\(analytics.qualityHistory.count) events")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if analytics.qualityHistory.isEmpty {

                    Text("Waiting for bitrate information...")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                } else {

                    ForEach(analytics.qualityHistory) { event in

                        HStack(spacing: 12) {

                            Image(systemName: iconForDirection(event.direction))
                                .foregroundStyle(colorForDirection(event.direction))

                            VStack(alignment: .leading, spacing: 3) {

                                Text(event.direction.rawValue)
                                    .font(.subheadline)
                                    .fontWeight(.medium)

                                Text(event.date, style: .time)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text(event.formattedBitrate)
                                .font(.subheadline.monospacedDigit())
                        }

                        Divider()
                    }
                }
            }
            .padding(12)
            .background(Color(uiColor: .tertiarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // MARK: - Playback Recovery

            VStack(alignment: .leading, spacing: 10) {

                HStack {
                    Text("Playback Recovery")
                        .font(.headline)

                    Spacer()

                    if recovery.isRecovering {
                        ProgressView()
                            .controlSize(.small)
                    }
                }

                HStack {
                    Text("Status")
                        .foregroundStyle(.secondary)

                    Spacer()

                    Text(recovery.lastRecoveryMessage)
                        .font(.subheadline)
                        .multilineTextAlignment(.trailing)
                }

                HStack {
                    Text("Retry Count")
                        .foregroundStyle(.secondary)

                    Spacer()

                    Text("\(recovery.retryCount) / 3")
                        .font(.subheadline.monospacedDigit())
                }

                if recovery.isRecovering {
                    ProgressView("Recovering playback...")
                        .font(.caption)
                }
            }
            .padding(12)
            .background(Color(uiColor: .tertiarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding()
        .background(
            Color(uiColor: .secondarySystemBackground)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Resolution

    private var resolution: String {

        guard metrics.videoWidth > 0,
              metrics.videoHeight > 0 else {
            return "N/A"
        }

        return "\(metrics.videoWidth) × \(metrics.videoHeight)"
    }

    // MARK: - Bitrate Formatting

    private func formatBitrate(_ bitrate: Double) -> String {

        guard bitrate > 0 else {
            return "N/A"
        }

        return String(format: "%.2f Mbps", bitrate / 1_000_000)
    }

    // MARK: - Metric Card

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

    // MARK: - ABR Icons

    private func iconForDirection(
        _ direction: ABRChangeDirection
    ) -> String {

        switch direction {

        case .initial:
            return "play.circle"

        case .upgrade:
            return "arrow.up.circle.fill"

        case .downgrade:
            return "arrow.down.circle.fill"
        }
    }

    // MARK: - ABR Colors

    private func colorForDirection(
        _ direction: ABRChangeDirection
    ) -> Color {

        switch direction {

        case .initial:
            return .blue

        case .upgrade:
            return .green

        case .downgrade:
            return .orange
        }
    }
}
