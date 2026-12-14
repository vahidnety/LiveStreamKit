//
//  PlaybackError.swift
//  LiveStreamKit
//
//  Created by Vahid on 2026-12-14.
//


import Foundation

enum PlaybackError: Error, Identifiable {

    case network(String)
    case playback(String)
    case unavailable
    case unknown(String)

    var id: String { description }

    var description: String {
        switch self {
        case .network(let message):
            return "Network error: \(message)"

        case .playback(let message):
            return "Playback error: \(message)"

        case .unavailable:
            return "Stream unavailable"

        case .unknown(let message):
            return "Unknown error: \(message)"
        }
    }

    var isRetryable: Bool {
        switch self {
        case .network, .unavailable:
            return true
        case .playback, .unknown:
            return false
        }
    }
}
