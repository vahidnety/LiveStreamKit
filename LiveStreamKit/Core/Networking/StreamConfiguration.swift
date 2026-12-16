//
//  StreamConfiguration.swift
//  LiveStreamKit
//
//  Created by Vahid on 2026-12-14.
//


import Foundation

struct StreamConfiguration: Identifiable {
    let id = UUID()
    let name: String
    let url: URL
    let type: StreamType

    enum StreamType: Equatable {
        case vod
        case live
    }

    static let testStreams: [StreamConfiguration] = [
        StreamConfiguration(
            name: "Apple HLS Sample (VOD)",
            url: URL(
                string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_ts/master.m3u8"
            )!,
            type: .vod
        ),

        StreamConfiguration(
            name: "Unified Streaming (Live)",
            url: URL(
                string: "https://demo.unified-streaming.com/k8s/live/stable/live.isml/.m3u8"
            )!,
            type: .live
        )
    ]
}
