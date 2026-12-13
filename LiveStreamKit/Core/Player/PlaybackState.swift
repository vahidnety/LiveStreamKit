import Foundation

enum PlaybackState: Equatable {
    case idle
    case loading
    case ready
    case playing
    case paused
    case buffering
    case failed(String)

    var description: String {
        switch self {
        case .idle: "Idle"
        case .loading: "Loading"
        case .ready: "Ready"
        case .playing: "Playing"
        case .paused: "Paused"
        case .buffering: "Buffering"
        case .failed(let message): "Failed: \(message)"
        }
    }
}
