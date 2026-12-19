import Foundation
import Combine

struct PersonalAtlasFeedback: Codable, Identifiable, Hashable {
    enum Kind: String, Codable, CaseIterable {
        case localForm
        case wrongPlace
        case correction
    }

    let id: UUID
    let subjectId: String
    let assertionId: String?
    let kind: Kind
    let context: String
    let sourceURL: String?
    let createdAt: Date
}

struct PersonalAtlasQueryEvent: Codable, Identifiable, Hashable {
    enum Outcome: String, Codable {
        case openedSubject
        case unresolved
        case ambiguityShown
        case continued
    }

    let id: UUID
    let subjectId: String?
    let outcome: Outcome
    let unresolvedReason: String?
    let selectedAmbiguityBranchId: String?
    let timeToAnswerMilliseconds: Int?
    let createdAt: Date

    init(
        id: UUID = UUID(),
        subjectId: String?,
        outcome: Outcome,
        unresolvedReason: String? = nil,
        selectedAmbiguityBranchId: String? = nil,
        timeToAnswerMilliseconds: Int? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.subjectId = subjectId
        self.outcome = outcome
        self.unresolvedReason = unresolvedReason
        self.selectedAmbiguityBranchId = selectedAmbiguityBranchId
        self.timeToAnswerMilliseconds = timeToAnswerMilliseconds
        self.createdAt = createdAt
    }
}

// MARK: - Progress persistence (prototype-grade: UserDefaults JSON)

final class AppState: ObservableObject {
    /// Durable review state for one word carried out of a county story. The
    /// learner never sees these scheduling values; Ar Ais presents the return
    /// as another encounter with a place, object or phrase.
    struct AtlasReviewProgress: Codable, Equatable {
        var due = Date()
        var stability: Double = 1
        var difficulty: Double = 5
        var reps = 0
        var lapses = 0
    }

    /// Durable state for the living-atlas prototype. This is intentionally
    /// separate from the legacy chapter/session progress so an interrupted
    /// documentary encounter can resume without inventing chapter completion.
    struct AtlasProgress: Codable, Equatable {
        var hasOpenedAtlas = false
        var evidenceInspected = false
        var storyCompleted = false
        var fieldNoteVisited = false
        var returnAnswered = false
        var storyInProgress = false
        var storyStep = 0
        var storyFoundName = false
        var sawRockfleetBay = false
        var lastRockfleetPrompt: String?
        /// Version 1 was the four-step first encounter. Version 2 is the
        /// six-episode / three-beat arc. The model migrates an interrupted v1
        /// encounter into Episode 4, where the approved first encounter lives.
        var storyArcVersion = 2
        var completedStoryBeats: [Int] = []
        /// Phase 3 county stories use durable story ids. Mayo's historical
        /// booleans remain above for a lossless migration from the prototype.
        var activeCountyStoryID: String?
        var completedCountyStoryIDs: [String] = []
        var countyStorySteps: [String: Int] = [:]
        var completedCountyStoryBeats: [String: [Int]] = [:]
        /// Versioned page-pack progress. `completedCountyStoryIDs` remains the
        /// durable gold/language-complete list for backwards compatibility.
        var countyStoryModes: [String: String] = [:]
        var activeCountyPageIDs: [String: String] = [:]
        var completedCountyPageIDs: [String: [String]] = [:]
        var storyReadCountyIDs: [String] = []
        var countyPackVersions: [String: Int] = [:]
        var inspectedEvidenceIDs: [String] = []
        var madeArtifactIDs: [String] = []
        var atlasReviews: [String: AtlasReviewProgress] = [:]
        var calendarDaysVisited: [String] = []
        /// D27/C3: ordered exercise-page struggles per pack, so contextual
        /// mistake review can target what actually slipped.
        var countyExerciseStruggles: [String: [String]] = [:]
        /// C1: turn-graph position per conversation page for exact resume.
        var countyConversationStates: [String: CountyConversationState] = [:]
        /// D29 fixture boundary: words a fixture completion hands over stay in
        /// a fixture collection, never in county gold or the scheduler.
        var fixtureCollections: [String: [String]] = [:]
        /// Exactly-once Learning memory credits (success/struggle/hint/recovery).
        var countyMemoryEvents: [CountyPersistedMemoryEvent] = []
        /// Aggregated per-target flags keyed `packID|lexemeID` for review seeding.
        var countyTargetMemory: [String: CountyTargetMemoryFlags] = [:]
        /// D39: lifecycle-complete headwords graduated at cleared chapter boundaries
        /// before full 20-word county gold and artifact completion.
        var graduatedCountyWords: [String: [String]]? = nil
    }

    struct Saved: Codable {
        var name: String = ""
        /// Device-local personal atlas saves — published subject IDs only.
        var savedPersonalSubjects: [String] = []
        /// Opt-in recent personal-atlas subject IDs (never raw query text).
        var recentPersonalSubjects: [String] = []
        var savePersonalSearchHistory: Bool = false
        /// Private, device-local correction leads. Never public without review.
        var personalAtlasFeedback: [PersonalAtlasFeedback] = []
        /// Privacy-safe product events: published ids and coarse outcomes only.
        var personalAtlasQueryLedger: [PersonalAtlasQueryEvent] = []
        /// Resume state for the current living-atlas encounter.
        var atlasProgress = AtlasProgress()

        init() {}

        init(from decoder: Decoder) throws {
            let keys = try decoder.container(keyedBy: CodingKeys.self)
            try keys.restore(.name, into: &name)
            try keys.restore(.savedPersonalSubjects, into: &savedPersonalSubjects)
            try keys.restore(.recentPersonalSubjects, into: &recentPersonalSubjects)
            try keys.restore(.savePersonalSearchHistory, into: &savePersonalSearchHistory)
            try keys.restore(.personalAtlasFeedback, into: &personalAtlasFeedback)
            try keys.restore(.personalAtlasQueryLedger, into: &personalAtlasQueryLedger)
            try keys.restore(.atlasProgress, into: &atlasProgress)
        }
    }

    @Published var learnerName: String {
        didSet { persist() }
    }
    @Published var savedPersonalSubjects: [String] {
        didSet { persist() }
    }
    @Published var recentPersonalSubjects: [String] {
        didSet { persist() }
    }
    @Published var savePersonalSearchHistory: Bool {
        didSet { persist() }
    }
    @Published var personalAtlasFeedback: [PersonalAtlasFeedback] {
        didSet { persist() }
    }
    @Published var personalAtlasQueryLedger: [PersonalAtlasQueryEvent] {
        didSet { persist() }
    }
    @Published var atlasProgress: AtlasProgress {
        didSet { persist() }
    }

    private let defaults: UserDefaults?
    private static let key = "turas_atlas_progress"

    init(defaults store: UserDefaults = .standard) {
        var defaults: UserDefaults? = store
        #if DEBUG
        // Search history and bookmarks also need isolation during atlas UI tests.
        if ProcessInfo.processInfo.arguments.contains("--transient-test-state") { defaults = nil }
        #endif
        self.defaults = defaults
        // Read earlier saves in place. Leave retired chapter progress untouched.
        let saved = [Self.key, "turas_progress", "turas_c1"].lazy.compactMap { key -> Saved? in
            guard let data = defaults?.data(forKey: key) else { return nil }
            return try? JSONDecoder().decode(Saved.self, from: data)
        }.first ?? Saved()
        var name = saved.name
        #if DEBUG
        let args = ProcessInfo.processInfo.arguments
        if let flagIndex = args.firstIndex(of: "--name"),
           args.indices.contains(flagIndex + 1) {
            name = args[flagIndex + 1]
        }
        #endif
        learnerName = name
        savedPersonalSubjects = saved.savedPersonalSubjects
        recentPersonalSubjects = saved.recentPersonalSubjects
        savePersonalSearchHistory = saved.savePersonalSearchHistory
        personalAtlasFeedback = saved.personalAtlasFeedback
        personalAtlasQueryLedger = saved.personalAtlasQueryLedger
        atlasProgress = saved.atlasProgress
    }

    private func persist() {
        guard let defaults else { return }
        var saved = Saved()
        saved.name = learnerName
        saved.savedPersonalSubjects = savedPersonalSubjects
        saved.recentPersonalSubjects = recentPersonalSubjects
        saved.savePersonalSearchHistory = savePersonalSearchHistory
        saved.personalAtlasFeedback = personalAtlasFeedback
        saved.personalAtlasQueryLedger = personalAtlasQueryLedger
        saved.atlasProgress = atlasProgress
        if let data = try? JSONEncoder().encode(saved) {
            defaults.set(data, forKey: Self.key)
        }
    }

    // MARK: Personal atlas (device-local)

    func isPersonalSubjectSaved(_ id: String) -> Bool {
        savedPersonalSubjects.contains(id)
    }

    func togglePersonalSubject(_ id: String) {
        if let idx = savedPersonalSubjects.firstIndex(of: id) {
            savedPersonalSubjects.remove(at: idx)
        } else {
            savedPersonalSubjects.insert(id, at: 0)
        }
    }

    /// Records a published subject ID only — never the raw query string.
    func recordPersonalQuery(subjectId: String) {
        guard savePersonalSearchHistory else { return }
        recentPersonalSubjects.removeAll { $0 == subjectId }
        recentPersonalSubjects.insert(subjectId, at: 0)
        if recentPersonalSubjects.count > 12 {
            recentPersonalSubjects = Array(recentPersonalSubjects.prefix(12))
        }
    }

    func submitPersonalAtlasFeedback(
        subjectId: String,
        assertionId: String?,
        kind: PersonalAtlasFeedback.Kind,
        context: String,
        sourceURL: String?
    ) {
        personalAtlasFeedback.insert(
            PersonalAtlasFeedback(
                id: UUID(),
                subjectId: subjectId,
                assertionId: assertionId,
                kind: kind,
                context: context.trimmingCharacters(in: .whitespacesAndNewlines),
                sourceURL: sourceURL?.trimmingCharacters(in: .whitespacesAndNewlines),
                createdAt: Date()
            ),
            at: 0
        )
    }

    /// Deliberately accepts no raw query or coordinates. This API makes the privacy
    /// boundary enforceable at the call site rather than relying on convention.
    func recordPersonalAtlasEvent(
        subjectId: String?,
        outcome: PersonalAtlasQueryEvent.Outcome,
        unresolvedReason: String? = nil,
        selectedAmbiguityBranchId: String? = nil,
        timeToAnswerMilliseconds: Int? = nil
    ) {
        personalAtlasQueryLedger.insert(
            PersonalAtlasQueryEvent(
                subjectId: subjectId,
                outcome: outcome,
                unresolvedReason: unresolvedReason,
                selectedAmbiguityBranchId: selectedAmbiguityBranchId,
                timeToAnswerMilliseconds: timeToAnswerMilliseconds
            ),
            at: 0
        )
        personalAtlasQueryLedger = Array(personalAtlasQueryLedger.prefix(200))
    }
}

// Keep the memberwise initializer for new progress, and decode older saves
// using the same defaults except for the original four-step story.
extension AppState.AtlasProgress {
    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        try values.restore(.hasOpenedAtlas, into: &hasOpenedAtlas)
        try values.restore(.evidenceInspected, into: &evidenceInspected)
        try values.restore(.storyCompleted, into: &storyCompleted)
        try values.restore(.fieldNoteVisited, into: &fieldNoteVisited)
        try values.restore(.returnAnswered, into: &returnAnswered)
        try values.restore(.storyInProgress, into: &storyInProgress)
        try values.restore(.storyStep, into: &storyStep)
        try values.restore(.storyFoundName, into: &storyFoundName)
        try values.restore(.sawRockfleetBay, into: &sawRockfleetBay)
        lastRockfleetPrompt = try values.decodeIfPresent(String.self, forKey: .lastRockfleetPrompt)
        storyArcVersion = try values.decodeIfPresent(Int.self, forKey: .storyArcVersion) ?? 1
        try values.restore(.completedStoryBeats, into: &completedStoryBeats)
        activeCountyStoryID = try values.decodeIfPresent(String.self, forKey: .activeCountyStoryID)
        try values.restore(.completedCountyStoryIDs, into: &completedCountyStoryIDs)
        try values.restore(.countyStorySteps, into: &countyStorySteps)
        try values.restore(.completedCountyStoryBeats, into: &completedCountyStoryBeats)
        try values.restore(.countyStoryModes, into: &countyStoryModes)
        try values.restore(.activeCountyPageIDs, into: &activeCountyPageIDs)
        try values.restore(.completedCountyPageIDs, into: &completedCountyPageIDs)
        try values.restore(.storyReadCountyIDs, into: &storyReadCountyIDs)
        try values.restore(.countyPackVersions, into: &countyPackVersions)
        try values.restore(.inspectedEvidenceIDs, into: &inspectedEvidenceIDs)
        try values.restore(.madeArtifactIDs, into: &madeArtifactIDs)
        try values.restore(.atlasReviews, into: &atlasReviews)
        try values.restore(.calendarDaysVisited, into: &calendarDaysVisited)
        try values.restore(.countyExerciseStruggles, into: &countyExerciseStruggles)
        try values.restore(.countyConversationStates, into: &countyConversationStates)
        try values.restore(.fixtureCollections, into: &fixtureCollections)
        try values.restore(.countyMemoryEvents, into: &countyMemoryEvents)
        try values.restore(.countyTargetMemory, into: &countyTargetMemory)
        graduatedCountyWords = try values.decodeIfPresent([String: [String]].self, forKey: .graduatedCountyWords)
    }
}

private extension KeyedDecodingContainer {
    /// Older saves omit newer fields. Keep their declared defaults, but
    /// propagate decoding errors for malformed values.
    func restore<T: Decodable>(_ key: Key, into value: inout T) throws {
        if let decoded = try decodeIfPresent(T.self, forKey: key) {
            value = decoded
        }
    }
}
