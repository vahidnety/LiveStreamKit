//
//  StreamSelectorView.swift
//  LiveStreamKit
//
//  Created by Vahid on 2026-12-14.
//


import SwiftUI

struct StreamSelectorView: View {

    let streams = StreamConfiguration.testStreams

    let onSelect: (StreamConfiguration) -> Void

    var body: some View {

        VStack(alignment: .leading, spacing: 12) {

            Text("Available Streams")
                .font(.headline)

            ForEach(streams) { stream in

                Button {
                    onSelect(stream)
                } label: {

                    HStack {
                        VStack(alignment: .leading) {
                            Text(stream.name)
                                .fontWeight(.semibold)

                            Text(stream.type == .live ? "LIVE" : "VOD")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Image(systemName: "play.circle.fill")
                    }
                    .padding()
                    .background(.gray.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
            }
        }
    }
}
