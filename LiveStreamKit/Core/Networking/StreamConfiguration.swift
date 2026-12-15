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

    enum StreamType {
        case vod
        case live
    }

    static let testStreams: [StreamConfiguration] = [

        StreamConfiguration(
            name: "Apple HLS Sample",
            url: URL(string:
                "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_ts/master.m3u8"
            )!,
            type: .vod
        )
    ]
}
