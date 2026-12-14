//
//  PlaybackRecovery.swift
//  LiveStreamKit
//
//  Created by Vahid on 2026-12-14.
//



import Foundation
import AVFoundation
import Combine

@MainActor
final class PlaybackRecovery: ObservableObject {

    @Published private(set) var retryCount = 0
    @Published private(set) var isRecovering = false

    private let maximumRetries = 3

    func recover(player: AVPlayer) async -> Bool {

        guard retryCount < maximumRetries,
              let item = player.currentItem else {
            return false
        }

        isRecovering = true
        retryCount += 1

        let currentTime = player.currentTime()

        player.pause()

        do {
            try await Task.sleep(for: .seconds(2))
        } catch {
            isRecovering = false
            return false
        }

        guard player.currentItem === item else {
            isRecovering = false
            return false
        }

        item.cancelPendingSeeks()

        await player.seek(
            to: currentTime,
            toleranceBefore: .zero,
            toleranceAfter: .zero
        )

        player.play()

        isRecovering = false

        return true
    }

    func reset() {
        retryCount = 0
        isRecovering = false
    }
}
