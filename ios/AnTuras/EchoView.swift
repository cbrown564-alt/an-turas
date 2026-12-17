import AVFoundation
import SwiftUI

// MARK: - Recorder

@MainActor
final class EchoRecorder: NSObject, ObservableObject {
    enum RecState { case idle, recording, recorded }

    @Published var state: RecState = .idle
    @Published var playing = false
    @Published var denied = false

    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?
    private let url = FileManager.default.temporaryDirectory
        .appendingPathComponent("an-turas-echo.m4a")

    func toggle() {
        switch state {
        case .recording:
            stop()
        case .idle, .recorded:
            AVAudioApplication.requestRecordPermission { [weak self] granted in
                Task { @MainActor in
                    guard let self else { return }
                    if granted { self.startRecording() } else { self.denied = true }
                }
            }
        }
    }

    func stop() {
        guard state == .recording else { return }
        recorder?.stop()
        recorder = nil
        state = .recorded
    }

    func playBack() {
        stopPlayback()
        guard let p = try? AVAudioPlayer(contentsOf: url) else { return }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try? session.setActive(true)
        player = p
        p.delegate = self
        playing = true
        p.play()
    }

    func stopPlayback() {
        player?.stop()
        player = nil
        playing = false
    }

    /// Speaking practice is intentionally ephemeral. Leaving or completing a
    /// task removes the temporary recording rather than building a voice log.
    func discard() {
        stopPlayback()
        recorder?.stop()
        recorder = nil
        state = .idle
        try? FileManager.default.removeItem(at: url)
    }

    private func startRecording() {
        stopPlayback()
        try? FileManager.default.removeItem(at: url)
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try? session.setActive(true)
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44_100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
        ]
        guard let r = try? AVAudioRecorder(url: url, settings: settings), r.record() else {
            state = .idle
            return
        }
        recorder = r
        state = .recording
    }
}

extension EchoRecorder: AVAudioPlayerDelegate {
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer,
                                                 successfully flag: Bool) {
        Task { @MainActor in playing = false }
    }
}
