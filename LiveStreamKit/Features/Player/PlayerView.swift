//
//  PlayerView.swift
//  
//
//  Created by Vahid on 2026-12-12.
//

import SwiftUI
import AVKit

struct PlayerView: View {

    @StateObject private var player = LiveStreamPlayer()

    private let streamURL = URL(
        string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_ts/master.m3u8"
    )!

    var body: some View {
        VStack(spacing: 20) {

            VideoPlayer(player: player.player)
                .frame(height: 250)
                .background(.black)

            Text("Status: \(player.state.description)")
                .font(.headline)

            HStack(spacing: 30) {
                Button("Load Stream") {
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

            Text("Playback time: \(player.currentTime, specifier: "%.1f") sec")
                .font(.caption)
        }
        .padding()
    }
}
