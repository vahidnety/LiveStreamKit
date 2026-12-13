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

    private let streamURL = URL(
        string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_ts/master.m3u8"
    )!

    var body: some View {
        VStack(spacing: 20) {

            Text("LiveStreamKit")
                .font(.largeTitle.bold())

            VideoPlayer(player: player.player)
                .frame(height: 250)
                .background(.black)

            Text("Playback: \(player.state.description)")
                .font(.headline)

            HStack {
                Button("Load") {
                    player.load(url: streamURL)
                }

                Button("Play") {
                    player.play()
                }

                Button("Pause") {
                    player.pause()
                }
            }
            .buttonStyle(.borderedProminent)

            Text(
                "Playback time: \(player.currentTime, specifier: "%.1f") seconds"
            )
            .font(.caption)
        }
        .padding()
    }
}
