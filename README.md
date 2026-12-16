# LiveStreamKit

**An iOS HLS playback and streaming-diagnostics portfolio project**  
**Created by Vahid Dianat**

LiveStreamKit is a SwiftUI application exploring HTTP Live Streaming (HLS) playback with Apple's AVFoundation framework. It brings together a simple stream player, playback-quality telemetry, live-edge controls, adaptive-bitrate observations, and recovery experiments in one small portfolio project.

> **Project status:** Demonstration and learning project. It is not a production-ready streaming SDK or a replacement for a commercial video-player or QoE platform.

## Overview

The app lets you select sample VOD and live HLS streams, play and pause content, inspect playback diagnostics, and experiment with recovering playback after a stall.

### Features

- **HLS playback** using `AVPlayer` and `AVPlayerItem`.
- **VOD and live stream selection** using explicit stream configuration metadata.
- **Playback-state observation** for loading, ready, playing, paused, buffering, and failure states.
- **QoE diagnostics**, including startup time, indicated and observed bitrate, video dimensions, buffered duration, playback rate, stall count, and cumulative buffering duration.
- **Playback access-log monitoring** using AVFoundation access-log events.
- **Adaptive-bitrate history** that records observed changes in indicated bitrate.
- **Live-edge monitoring** based on the player's seekable time ranges, with a control to jump toward the live edge.
- **Playback recovery experiments** with stall-triggered and manually initiated recovery, bounded retries, and exponential backoff.
- **Live/VOD-aware recovery behavior**: VOD attempts to restore its prior playback position, while live playback targets a point shortly behind the newly available live edge.

## App walkthrough

1. Launch the app in Xcode or on an iOS device/simulator.
2. Choose a stream from the stream selector.
3. Use the playback controls to play, pause, or reload the selected stream.
4. Review the Playback Diagnostics panel for QoE metrics and bitrate-history observations.
5. For a live stream, review the reported seekable-window latency estimate and use **Jump to Live Edge**.
6. Use **Attempt Recovery** to exercise the recovery flow manually. A playback stall can also invoke the configured automatic recovery callback.

The sample stream endpoints are public demonstration streams. Their availability, content, and behavior are controlled by their respective providers and may change.

## Technical stack

- **Language:** Swift
- **UI:** SwiftUI
- **Playback:** AVFoundation (`AVPlayer`, `AVPlayerItem`, `AVPlayerItemAccessLog`)
- **Streaming format:** HTTP Live Streaming (HLS)
- **Observation and state:** Combine and Key-Value Observing
- **Tests:** XCTest

## Project structure

```text
LiveStreamKit/
├── LiveStreamKit.xcodeproj/
├── LiveStreamKit/
│   ├── App/
│   ├── Core/
│   │   ├── Analytics/
│   │   │   ├── PlaybackAnalytics.swift
│   │   │   └── QoEMetrics.swift
│   │   ├── Networking/
│   │   │   └── StreamConfiguration.swift
│   │   └── Player/
│   │       ├── LiveEdgeMonitor.swift
│   │       ├── LiveStreamPlayer.swift
│   │       ├── PlaybackError.swift
│   │       ├── PlaybackRecovery.swift
│   │       └── PlaybackState.swift
│   ├── Features/
│   │   ├── Diagnostics/
│   │   │   └── DiagnosticsView.swift
│   │   └── Player/
│   │       ├── PlayerView.swift
│   │       └── StreamSelectorView.swift
│   ├── Assets.xcassets/
│   └── Tests/
└── LiveStreamKitTests/
```

Some Xcode groups may be represented differently in the project navigator than their on-disk folder layout.

## Build and run

1. Clone this repository:

   ```bash
   git clone https://github.com/vahidnety/LiveStreamKit.git
   cd LiveStreamKit
   ```

2. Open `LiveStreamKit.xcodeproj` in Xcode.
3. Select the `LiveStreamKit` scheme.
4. Select an available iOS simulator or connected device.
5. Build and run with **Product → Run** (`⌘R`).

An active internet connection is required to load the remote HLS sample streams. The project uses Apple's AVFoundation APIs and must be built with a compatible version of Xcode and the iOS SDK.

## Tests

The project includes XCTest coverage for QoE metric defaults and formatting, and live-edge calculations. To run the test suite, select the `LiveStreamKit` scheme and choose **Product → Test** (`⌘U`).

## Design notes and known limitations

This project is intended to demonstrate implementation approaches and provide a foundation for further engineering work. A few measurements are estimates or observations rather than end-to-end guarantees:

- **Bitrate history is approximate.** It is derived from AVPlayer access-log events and may not capture every rendition switch or the exact moment a switch occurred.
- **Indicated bitrate is not a measured instantaneous network throughput.** Observed bitrate is also an AVPlayer diagnostic value and should be interpreted in that context.
- **Resolution may not track every rendition change.** The reported dimensions are obtained from the asset's video track and may not represent the currently rendered rendition at every instant.
- **Live latency is a seekable-window estimate.** It is based on the difference between the current playback position and the available seekable range's end. It is not glass-to-glass latency.
- **Recovery verification is limited.** A successful recovery indicates that AVPlayer reports playback as active and the playback clock advances. It does not independently confirm that video frames are visibly rendering or that audio is audible.
- **Live-edge behavior depends on the stream.** The selected recovery target is shortly behind the end of the newly available seekable range. Actual results depend on the stream's DVR window, playlist updates, and server behavior.
- **Recovery is best-effort.** Network failures, expired URLs, server-side issues, unsupported media, and provider availability can prevent recovery. The demo does not implement a complete production retry policy, network-path management, DRM, or third-party QoE integration.

## Future work

Potential next steps include frame-render verification, stronger network and player error classification, cancellation of recovery when the selected stream changes, configurable retry policies, richer playback-session analytics, and automated tests for recovery scenarios.

## Author

**Vahid Dianat**  
GitHub: [@vahidnety](https://github.com/vahidnety)

## License

No license has been specified yet. Unless a license is added to this repository, all rights remain with the author; do not assume the project is available for reuse or redistribution.
