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
                        loadStream(stream)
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
                            if let defaultStream = StreamConfiguration.testStreams.first {
                                loadStream(defaultStream)
                            }
                        } label: {
                            Label("Reload", systemImage: "arrow.clockwise")
                        }
                    }
                    .buttonStyle(.borderedProminent)

                    Divider()

                    // MARK: - Diagnostics Dashboard

                    DiagnosticsView(
                        analytics: analytics,
                        recovery: recovery,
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
                                _ = await recovery.recover(streamPlayer: player)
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
                        .disabled(recovery.isRecovering || player.currentURL == nil)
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

        .onAppear {
            configurePlaybackRecovery()
        }
        .onDisappear {
            analytics.stopMonitoring()
            player.onPlaybackStalled = nil
        }
    }

    // MARK: - Load Stream

    private func loadStream(_ stream: StreamConfiguration) {
        analytics.stopMonitoring()
        recovery.reset()

        player.load(
            url: stream.url,
            type: stream.type
        )

        analytics.startMonitoring(
            player: player.player
        )

        liveEdgeMetrics = nil
    }
    
    private func configurePlaybackRecovery() {
        player.onPlaybackStalled = {
            Task { @MainActor in
                let recovered = await recovery.recover(
                    streamPlayer: player
                )

                if !recovered {
                    print("Playback recovery failed.")
                }
            }
        }
    }
}
