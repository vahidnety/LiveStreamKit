//
//  PlaybackRecovery.swift
//  LiveStreamKit
//
//  Created by Vahid on 2026-12-14.
//

import Foundation
import Combine

@MainActor
final class PlaybackRecovery: ObservableObject {

    @Published private(set) var retryCount = 0
    @Published private(set) var isRecovering = false
    @Published private(set) var lastRecoveryMessage = "Not attempted"

    private let maximumRetries = 3
    private let initialRetryDelay: TimeInterval = 2
    private var resetGeneration = 0

    func recover(streamPlayer: LiveStreamPlayer) async -> Bool {
        guard !isRecovering else {
            return false
        }

        guard let expectedURL = streamPlayer.currentURL else {
            lastRecoveryMessage = "No stream is loaded"
            return false
        }

        guard retryCount < maximumRetries else {
            lastRecoveryMessage = "Maximum recovery attempts reached"
            return false
        }

        isRecovering = true
        let generation = resetGeneration

        defer {
            isRecovering = false
        }

        while retryCount < maximumRetries {
            guard generation == resetGeneration else {
                lastRecoveryMessage = "Recovery cancelled"
                return false
            }
            // Stop if the user has selected a different stream.
            guard streamPlayer.currentURL == expectedURL else {
                lastRecoveryMessage = "Recovery cancelled: stream changed"
                return false
            }

            retryCount += 1
            let attempt = retryCount
            let delay = initialRetryDelay * pow(2, Double(attempt - 1))

            lastRecoveryMessage =
                "Recovery attempt \\(attempt) of \\(maximumRetries)"

            do {
                try await Task.sleep(for: .seconds(delay))
                try Task.checkCancellation()
            } catch {
                lastRecoveryMessage = "Recovery cancelled"
                return false
            }

            guard generation == resetGeneration,
                  streamPlayer.currentURL == expectedURL else {
                lastRecoveryMessage = "Recovery cancelled: stream changed"
                return false
            }

            let succeeded = await streamPlayer.reloadCurrentStreamAndVerify(
                expectedURL: expectedURL
            )

            guard generation == resetGeneration else {
                lastRecoveryMessage = "Recovery cancelled"
                return false
            }

            if succeeded {
                lastRecoveryMessage = "Playback successfully recovered"
                retryCount = 0
                return true
            }

            lastRecoveryMessage =
                "Recovery attempt \\(attempt) failed"
        }

        lastRecoveryMessage = "All recovery attempts failed"
        return false
    }

    func reset() {
        resetGeneration += 1
        retryCount = 0
        lastRecoveryMessage = "Not attempted"
    }
}
