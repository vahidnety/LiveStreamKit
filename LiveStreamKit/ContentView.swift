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

        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    // MARK: - Header

                    Text("LiveStreamKit")
                        .font(.largeTitle.bold())

                    Text("HLS Playback & QoE Monitoring")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    // MARK: - Video Player

                    VideoPlayer(player: player.player)
                        .frame(height: 240)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )

                    // MARK: - Playback Status

                    HStack {
                        Text("Playback Status")

                        Spacer()

                        Text(player.state.description)
                            .fontWeight(.semibold)
                    }

                    // MARK: - Stream Selection

                    StreamSelectorView { stream in
                        loadStream(url: stream.url)
                    }

                    // MARK: - Playback Controls

                    HStack(spacing: 16) {

                        Button {
                            player.play()
                        } label: {
                            Label("Play", systemImage: "play.fill")
                        }

                        Button {
                            player.pause()
                        } label: {
                            Label("Pause", systemImage: "pause.fill")
                        }

                        Button {
                            loadStream(url: streamURL)
                        } label: {
                            Label("Reload", systemImage: "arrow.clockwise")
                        }
                    }
                    .buttonStyle(.borderedProminent)

                    Divider()

                    // MARK: - Diagnostics Dashboard

                    DiagnosticsView(
                        analytics: analytics,
                        liveEdgeMetrics: liveEdgeMetrics,
                        playbackState: player.state
                    )

                    Divider()

                    // MARK: - Live Edge Controls

                    VStack(alignment: .leading, spacing: 12) {

                        Text("Live Edge Controls")
                            .font(.title2.bold())

                        HStack {
                            Text("Latency")

                            Spacer()

                            Text(
                                liveEdgeMetrics.map {
                                    String(
                                        format: "%.2f sec",
                                        $0.latency
                                    )
                                } ?? "Unavailable"
                            )
                            .fontWeight(.semibold)
                        }

                        Button {
                            liveEdgeMonitor.seekToLiveEdge(
                                player: player.player
                            )
                        } label: {
                            Label(
                                "Jump to Live Edge",
                                systemImage: "dot.radiowaves.left.and.right"
                            )
                        }
                        .buttonStyle(.bordered)
                    }

                    Divider()

                    // MARK: - Playback Recovery

                    VStack(alignment: .leading, spacing: 12) {

                        Text("Playback Recovery")
                            .font(.title2.bold())

                        HStack {
                            Text("Retry Count")

                            Spacer()

                            Text("\(recovery.retryCount)")
                                .fontWeight(.semibold)
                        }

                        Button {
                            Task {
                                _ = await recovery.recover(
                                    player: player.player
                                )
                            }
                        } label: {
                            if recovery.isRecovering {
                                ProgressView()
                            } else {
                                Label(
                                    "Attempt Recovery",
                                    systemImage: "arrow.trianglehead.2.clockwise"
                                )
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(recovery.isRecovering)
                    }
                }
                .padding()
            }
            .navigationTitle("LiveStreamKit")
            .navigationBarTitleDisplayMode(.inline)
        }

        // MARK: - Automatic Diagnostics Refresh

        .task {
            while !Task.isCancelled {

                analytics.refreshMetrics()

                liveEdgeMetrics =
                    liveEdgeMonitor.calculateMetrics(
                        for: player.player
                    )

                do {
                    try await Task.sleep(
                        for: .seconds(2)
                    )
                } catch {
                    break
                }
            }
        }

        .onDisappear {
            analytics.stopMonitoring()
        }
    }

    // MARK: - Load Stream

    private func loadStream(url: URL) {

        analytics.stopMonitoring()
        recovery.reset()

        player.load(url: url)

        analytics.startMonitoring(
            player: player.player
        )

        liveEdgeMetrics = nil
    }
}
