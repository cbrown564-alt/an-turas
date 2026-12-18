import AVFoundation
import SwiftUI

// MARK: - Recorder

@MainActor
final class EchoRecorder: NSObject, ObservableObject {
    enum RecState { case idle, recording, recorded }

    @Published var state: RecState = .idle
    @Published var playing = false
    @Published var denied = false

    private var permissionRequest: UUID?
    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?
    private let url = FileManager.default.temporaryDirectory
        .appendingPathComponent("an-turas-echo.m4a")

    func toggle() {
        switch state {
        case .recording:
            stop()
        case .idle, .recorded:
            let request = UUID()
            permissionRequest = request
            AVAudioApplication.requestRecordPermission { [weak self] granted in
                Task { @MainActor in
                    guard let self, self.permissionRequest == request else { return }
                    self.permissionRequest = nil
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
        LessonAudioSession.shared.release(self)
    }

    func playBack() {
        stopPlayback()
        LessonAudioSession.shared.activate(for: self, cancel: { self.stopPlayback() }) { active in
            guard active, let player = try? AVAudioPlayer(contentsOf: self.url) else {
                self.stopPlayback()
                return
            }
            self.player = player
            player.delegate = self
            LessonAudioSession.shared.play(player) { started in
                if started { self.playing = true } else { self.stopPlayback() }
            }
        }
    }

    func stopPlayback() {
        LessonAudioSession.shared.stop(player)
        player = nil
        playing = false
        if state != .recording { LessonAudioSession.shared.release(self) }
    }

    /// Speaking practice is intentionally ephemeral. Leaving or completing a
    /// task removes the temporary recording rather than building a voice log.
    func discard() {
        permissionRequest = nil
        stopPlayback()
        recorder?.stop()
        LessonAudioSession.shared.release(self)
        recorder = nil
        state = .idle
        try? FileManager.default.removeItem(at: url)
    }

    private func startRecording() {
        stopPlayback()
        try? FileManager.default.removeItem(at: url)
        state = .idle
        LessonAudioSession.shared.activate(for: self, recording: true, cancel: { self.discard() }) { active in
            guard active else { self.discard(); return }
            self.beginCapture()
        }
    }

    private func beginCapture() {
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44_100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
        ]
        guard let r = try? AVAudioRecorder(url: url, settings: settings), r.record() else {
            discard()
            return
        }
        recorder = r
        state = .recording
    }
}

extension EchoRecorder: AVAudioPlayerDelegate {
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer,
                                                 successfully flag: Bool) {
        Task { @MainActor in
            if self.player === player { stopPlayback() }
        }
    }
}
