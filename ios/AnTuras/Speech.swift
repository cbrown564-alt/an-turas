import UIKit
import AVFoundation

private struct SpeechRuntimeManifest: Decodable {
    let lines: [SpeechRuntimeLine]
    let dynamicExclusions: [SpeechRuntimeExclusion]

    enum CodingKeys: String, CodingKey {
        case lines
        case dynamicExclusions = "dynamic_exclusions"
    }
}

fileprivate struct SpeechRuntimeLine: Decodable {
    let slug: String
    let text: String
    let file: String
    let qaState: String

    enum CodingKeys: String, CodingKey {
        case slug
        case text
        case file
        case qaState = "qa_state"
    }
}

private struct SpeechRuntimeExclusion: Decodable {
    let slug: String
}

struct SpeechRuntimeIndex {
    let isLoaded: Bool
    fileprivate let linesBySlug: [String: SpeechRuntimeLine]
    fileprivate let linesByFile: [String: SpeechRuntimeLine]
    fileprivate let exclusions: Set<String>

    static let unavailable = SpeechRuntimeIndex(
        isLoaded: false,
        linesBySlug: [:],
        linesByFile: [:],
        exclusions: []
    )

    fileprivate func isLearnerUsable(_ line: SpeechRuntimeLine, requiresApprovedQA: Bool = false) -> Bool {
        let allowedStates: Set<String> = requiresApprovedQA
            ? ["qa_passed"]
            : ["generated_unreviewed", "spot_flagged", "qa_passed"]
        return allowedStates.contains(line.qaState)
            && !exclusions.contains(line.slug)
    }
}

enum SpeechRuntimeCatalog {
    static let index: SpeechRuntimeIndex = load()

    static func index(from data: Data?) -> SpeechRuntimeIndex {
        guard let data,
              let manifest = try? JSONDecoder().decode(SpeechRuntimeManifest.self, from: data)
        else { return .unavailable }

        var linesBySlug: [String: SpeechRuntimeLine] = [:]
        var linesByFile: [String: SpeechRuntimeLine] = [:]
        for line in manifest.lines {
            guard line.file == "\(line.slug).mp3",
                  URL(fileURLWithPath: line.file).lastPathComponent == line.file,
                  linesBySlug[line.slug] == nil,
                  linesByFile[line.file] == nil
            else { return .unavailable }
            linesBySlug[line.slug] = line
            linesByFile[line.file] = line
        }

        return SpeechRuntimeIndex(
            isLoaded: true,
            linesBySlug: linesBySlug,
            linesByFile: linesByFile,
            exclusions: Set(manifest.dynamicExclusions.map(\.slug))
        )
    }

    private static func load() -> SpeechRuntimeIndex {
        guard let url = Bundle.main.url(forResource: "manifest", withExtension: "json", subdirectory: "BundledAudio")
                ?? Bundle.main.url(forResource: "manifest", withExtension: "json", subdirectory: "Audio")
                ?? Bundle.main.url(forResource: "manifest", withExtension: "json"),
              let data = try? Data(contentsOf: url)
        else { return .unavailable }
        return index(from: data)
    }
}

// MARK: - An Guth — the voice.
// All release-path speech uses reviewed, bundled clips generated with the
// ElevenLabs Irish Cultural Guide house voice. We deliberately do not fall
// through to a device voice: that would change accent and quality by device.
// Missing or personalized lines remain visibly usable without pretending a
// different voice belongs to the same recording set.

// Session activation may wait on the audio server. Serialize those calls off
// the UI thread, then start only the request that still owns the session.
@MainActor
final class LessonAudioSession: NSObject {
    static let shared = LessonAudioSession()
    private let queue = DispatchQueue(label: "ie.anturas.audio-session", qos: .userInitiated)
    private weak var owner: AnyObject?
    private var cancel: (() -> Void)?
    private var generation = 0

    private override init() {
        super.init()
        let session = AVAudioSession.sharedInstance()
        for name in [AVAudioSession.interruptionNotification, AVAudioSession.mediaServicesWereResetNotification,
                     AVAudioSession.routeChangeNotification, UIApplication.didEnterBackgroundNotification] {
            NotificationCenter.default.addObserver(self, selector: #selector(event(_:)), name: name,
                object: name == UIApplication.didEnterBackgroundNotification ? nil : session)
        }
    }

    func activate(for owner: AnyObject, recording: Bool = false, cancel: @escaping () -> Void,
                  ready: @escaping (Bool) -> Void) {
        self.cancel?()
        generation += 1
        let request = generation
        self.owner = owner
        self.cancel = cancel
        queue.async {
            let session = AVAudioSession.sharedInstance()
            let success: Bool
            do {
                if recording {
                    try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
                } else {
                    try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
                }
                try session.setActive(true)
                success = true
            } catch {
                success = false
            }
            DispatchQueue.main.async {
                guard request == self.generation else { return }
                ready(success)
            }
        }
    }

    // AVAudioPlayer.play can itself synchronously activate the session.
    // Keep playback and teardown ordered even if a second tap arrives during startup.
    func play(_ player: AVAudioPlayer, completion: @escaping (Bool) -> Void) {
        let request = generation
        queue.async {
            let started = player.play()
            DispatchQueue.main.async {
                if self.generation == request { completion(started) }
            }
        }
    }

    func stop(_ player: AVAudioPlayer?) {
        guard let player else { return }
        queue.async { player.stop() }
    }

    func release(_ owner: AnyObject) {
        guard self.owner === owner else { return }
        generation += 1
        self.owner = nil
        cancel = nil
        queue.async {
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
    }

    @objc nonisolated private func event(_ notification: Notification) {
        switch notification.name {
        case AVAudioSession.interruptionNotification:
            guard notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
                    == AVAudioSession.InterruptionType.began.rawValue else { return }
        case AVAudioSession.routeChangeNotification:
            guard notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
                    == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue else { return }
        default: break
        }
        Task { @MainActor in self.cancel?() }
    }
}

@MainActor
final class SpeechService: NSObject, ObservableObject {
    static let shared = SpeechService()

    @Published private(set) var speaking = false
    /// The text currently being spoken, so the view that owns the line can
    /// light its own ear and no one else's.
    @Published private(set) var currentText: String?

    private var player: AVAudioPlayer?

    private override init() { super.init() }

    /// Whether this exact line can be heard on this device.
    /// Pass `requiresApprovedQA: true` for release-cleared packs so unreviewed
    /// harvest clips never play as approved learner audio.
    func canSpeak(_ text: String, requiresApprovedQA: Bool = false) -> Bool {
        Self.bundledURL(for: text, requiresApprovedQA: requiresApprovedQA) != nil
    }

    /// Plays the bundled clip for `text`. Pass `rate` below 1 for a slower
    /// teaching listen (AVAudioPlayer rate; 1 is normal, ~0.7 is the Slow control).
    func speak(_ text: String, rate: Float = 1, requiresApprovedQA: Bool = false,
               onStart: ((Bool) -> Void)? = nil) {
        stop()
        if let url = Self.bundledURL(for: text, requiresApprovedQA: requiresApprovedQA) {
            playClip(url: url, text: text, rate: rate, onStart: onStart)
        } else {
            onStart?(false)
        }
    }

    func stop() {
        LessonAudioSession.shared.stop(player)
        player = nil
        speaking = false
        currentText = nil
        LessonAudioSession.shared.release(self)
    }

    func isSpeaking(_ text: String) -> Bool {
        speaking && currentText == text
    }

    /// Personal names and local voices use this explicit bundled-asset path only.
    /// It never falls through to system or synthetic speech.
    func playVerifiedAsset(named assetName: String, displayText: String) {
        stop()
        guard let url = Self.bundledURL(named: assetName) else { return }
        playClip(url: url, text: displayText)
    }

    func canPlayVerifiedAsset(named assetName: String) -> Bool {
        Self.bundledURL(named: assetName) != nil
    }

    // MARK: Sources

    private func playClip(url: URL, text: String, rate: Float = 1, onStart: ((Bool) -> Void)? = nil) {
        currentText = text
        LessonAudioSession.shared.activate(for: self, cancel: { self.stop() }) { active in
            guard active, let player = try? AVAudioPlayer(contentsOf: url) else {
                self.stop()
                onStart?(false)
                return
            }
            self.player = player
            player.delegate = self
            player.enableRate = true
            player.rate = min(max(rate, 0.5), 2)
            LessonAudioSession.shared.play(player) { started in
                if started { self.speaking = true } else { self.stop() }
                onStart?(started)
            }
        }
    }

    // MARK: Clip naming
    // A line of Irish maps to a filename by a fixed, boring rule so that any
    // provider's bake-off script can emit files the app finds unaided.
    // Rule: lowercase; fada vowels double (á→aa é→ee í→ii ó→oo ú→uu);
    // every other non-ASCII-letter becomes a word break; breaks join with "-".
    //   "Seo Bríd, m'iníon."  →  seo-briid-miniion
    //   "Cén t-ainm atá ort?" →  ceen-t-ainm-ataa-ort
    nonisolated static func slug(for text: String) -> String {
        let fadas: [Character: String] = [
            "á": "aa", "é": "ee", "í": "ii", "ó": "oo", "ú": "uu",
        ]
        var flat = ""
        for ch in text.lowercased() {
            if let doubled = fadas[ch] {
                flat += doubled
            } else if ch.isASCII && ch.isLetter {
                flat.append(ch)
            } else {
                flat.append(" ")
            }
        }
        return flat.split(separator: " ").joined(separator: "-")
    }

    nonisolated static func bundledURL(for text: String, requiresApprovedQA: Bool = false) -> URL? {
        bundledURL(for: text, requiresApprovedQA: requiresApprovedQA, using: SpeechRuntimeCatalog.index)
    }

    nonisolated static func bundledURL(
        for text: String,
        requiresApprovedQA: Bool = false,
        using index: SpeechRuntimeIndex
    ) -> URL? {
        let name = slug(for: text)
        guard let line = index.linesBySlug[name],
              line.text == text,
              index.isLearnerUsable(line, requiresApprovedQA: requiresApprovedQA)
        else { return nil }

        return Bundle.main.url(forResource: name, withExtension: "mp3", subdirectory: "BundledAudio")
            ?? Bundle.main.url(forResource: name, withExtension: "mp3", subdirectory: "Audio")
            ?? Bundle.main.url(forResource: name, withExtension: "mp3")
    }

    nonisolated static func bundledURL(named assetName: String) -> URL? {
        bundledURL(named: assetName, using: SpeechRuntimeCatalog.index)
    }

    nonisolated static func bundledURL(
        named assetName: String,
        using index: SpeechRuntimeIndex
    ) -> URL? {
        let safeName = URL(fileURLWithPath: assetName).lastPathComponent
        let file = (safeName as NSString).deletingPathExtension
        let ext = (safeName as NSString).pathExtension
        guard !file.isEmpty, !ext.isEmpty else { return nil }

        guard index.isLoaded else { return nil }
        if let line = index.linesByFile[safeName] {
            guard index.isLearnerUsable(line) else { return nil }
        }

        return Bundle.main.url(forResource: file, withExtension: ext, subdirectory: "BundledAudio")
            ?? Bundle.main.url(forResource: file, withExtension: ext, subdirectory: "Audio")
            ?? Bundle.main.url(forResource: file, withExtension: ext)
    }
}

extension SpeechService: AVAudioPlayerDelegate {
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer,
                                                 successfully flag: Bool) {
        finish(player)
    }

    nonisolated func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        finish(player)
    }

    private nonisolated func finish(_ player: AVAudioPlayer) {
        Task { @MainActor in
            if self.player === player { stop() }
        }
    }
}
