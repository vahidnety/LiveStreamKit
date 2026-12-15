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
                "https://demo.unified-streaming.com/k8s/live/stable/live.isml/.m3u8"
            )!,
            type: .vod
        )
    ]
}
