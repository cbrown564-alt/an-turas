import Foundation

// MARK: - Versioned county content packs

enum CountyStoryMode: String, Codable, CaseIterable, Identifiable {
    case story
    case learning

    var id: String { rawValue }
    var title: String { self == .story ? "Story" : "Learning" }
}

enum CountyPackScope: String, Codable {
    case representativeChapter
    case editorialPreview
    case completeCounty
}

enum CountyPageVisibility: String, Codable {
    case storyOnly
    case learningOnly
    case both

    func includes(_ mode: CountyStoryMode) -> Bool {
        switch (self, mode) {
        case (.both, _), (.storyOnly, .story), (.learningOnly, .learning): return true
        default: return false
        }
    }
}

enum CountyPageRequirement: String, Codable {
    case storyRequired
    case learningRequired
    case bothRequired
    case optional
}

enum CountyPageKind: String, Codable {
    case narrative
    case exercise
}

/// Authored narrative composition, stored with the county content rather than
/// inferred from a page index. The cases form a reusable pacing vocabulary:
/// place, explanation, language, evidence, pressure and consequence.
enum CountyNarrativePresentation: String, Codable, Hashable {
    case editorial
    case coastalOpening
    case tidalMeasure
    case movementLine
    case languageField
    case relationshipField
    case connectedSystem
    case archive
    case evidenceBoundary
    case pressureField
    case closingQuestion
}

struct CountyNarrativeDisplayItem: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let detail: String
    let symbol: String
}

/// The D27 activity layers. Response families satisfy the shared response contract;
/// containers host or end activities and declare their own.
///
/// Families and containers not yet implemented — picture or map selection, listen and
/// type, radio, contextual mistake review, **Words you carry** practice, and completion —
/// arrive with their surfaces in the staged order in `STORY-LEARNING-REBUILD-PLAN.md`.
/// They are deliberately absent here rather than declared without a surface.
enum CountyExerciseFamily: String, Codable, CaseIterable {
    case listenChoose
    case sentenceConstruction
    case fillGap
    case matching
    case freeTyping
    case readRespond
    case recordCompare
    case grammarDiscovery
    case conversation
    case completion
    case contextualReview

    /// D27: containers host or end activities rather than being a way to answer, so they
    /// do not satisfy the response contract and do not count toward family diversity.
    var isContainer: Bool {
        switch self {
        case .conversation, .completion, .contextualReview: return true
        default: return false
        }
    }

    var title: String {
        switch self {
        case .listenChoose: return "Listen and identify"
        case .sentenceConstruction: return "Build a sentence"
        case .fillGap: return "Complete the sentence"
        case .matching: return "Match related language"
        case .freeTyping: return "Type the line"
        case .readRespond: return "Read the evidence"
        case .recordCompare: return "Record and compare"
        case .grammarDiscovery: return "Notice the pattern"
        case .conversation: return "Take your turn"
        case .completion: return "See what you can do"
        case .contextualReview: return "Quick review"
        }
    }

    /// D27: single-choice families check on selection and carry Continue as the primary
    /// action. Multi-part responses stay editable until an explicit Check.
    var checksOnSelection: Bool {
        switch self {
        case .listenChoose, .readRespond, .grammarDiscovery:
            return true
        case .fillGap:
            // Only the choice-backed variant; a typed gap keeps its Check.
            return true
        case .sentenceConstruction, .matching, .freeTyping, .recordCompare, .conversation,
             .completion, .contextualReview:
            return false
        }
    }

    var isActiveProduction: Bool {
        switch self {
        case .sentenceConstruction, .freeTyping, .recordCompare, .grammarDiscovery,
             .conversation, .contextualReview:
            return true
        case .listenChoose, .fillGap, .matching, .readRespond, .completion:
            return false
        }
    }

    /// Deterministic migration from the pre-D27 schema-2 vocabulary. `sequencing` and
    /// `delayedRetrieval` were absorbed as authored uses, `listenBuildSentence` folds into
    /// audio-prompted construction, and `dialogue` merges into `conversation`.
    static func migratingLegacyRawValue(_ raw: String) -> CountyExerciseFamily? {
        switch raw {
        case "listenIdentify": return .listenChoose
        case "listenBuildSentence", "sequencing": return .sentenceConstruction
        case "typing", "delayedRetrieval": return .freeTyping
        case "dialogue": return .conversation
        case "comprehension": return .readRespond
        case "speaking": return .recordCompare
        default: return CountyExerciseFamily(rawValue: raw)
        }
    }

    init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        guard let migrated = Self.migratingLegacyRawValue(raw) else {
            throw DecodingError.dataCorrupted(
                .init(codingPath: decoder.codingPath,
                      debugDescription: "unknown exercise family \(raw)")
            )
        }
        self = migrated
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

enum CountyResourceKind: String, Codable {
    case audio
    case evidence
    case source
    case image
    case video
    case grammarPattern
}

/// Unified historical certainty vocabulary implementing DESIGN.md's Evidence-Mark
/// Rule and D15's 3-level Evidence Ladder across county packs and atlas views.
enum HistoricalCertainty: String, Codable, CaseIterable, Hashable {
    case recorded
    case supportedInterpretation
    case possible
    case tradition
    case afterlife
    case disputed
    case unknown
    case reconstruction

    var symbolName: String {
        switch self {
        case .recorded: return "doc.text"
        case .supportedInterpretation: return "info.circle"
        case .possible, .unknown: return "questionmark.circle"
        case .tradition, .afterlife: return "quote.bubble"
        case .disputed: return "arrow.triangle.branch"
        case .reconstruction: return "hand.draw"
        }
    }

    var shortLabel: String {
        switch self {
        case .recorded: return "Recorded source"
        case .supportedInterpretation: return "Supported interpretation"
        case .possible: return "Possible reading"
        case .tradition: return "Tradition"
        case .afterlife: return "Later tradition"
        case .disputed: return "Competing accounts"
        case .unknown: return "Open in the record"
        case .reconstruction: return "Reconstruction"
        }
    }

    /// DESIGN.md Evidence-Mark Rule: persistent visible text labels are reserved
    /// for disputed, traditional/afterlife, reconstructed, or unknown boundaries.
    var requiresPersistentLabel: Bool {
        switch self {
        case .recorded, .supportedInterpretation, .possible:
            return false
        case .tradition, .afterlife, .disputed, .unknown, .reconstruction:
            return true
        }
    }

    var explanation: String {
        switch self {
        case .recorded:
            return "Directly attested in the cited surviving source."
        case .supportedInterpretation:
            return "A bounded historical reading supported by the cited evidence."
        case .possible:
            return "Consistent with surviving evidence, though not settled by it."
        case .tradition:
            return "Preserved in named cultural or hagiographical tradition rather than contemporary record."
        case .afterlife:
            return "Part of later cultural memory and reception, kept distinct from period evidence."
        case .disputed:
            return "Surviving witnesses or modern scholars disagree in consequential ways."
        case .unknown:
            return "Surviving evidence leaves this question genuinely open."
        case .reconstruction:
            return "An explicitly bounded imaginative or physical bridge; never treated as historical proof."
        }
    }
}

enum CountyEvidenceKind: String, Codable, CaseIterable, Hashable {
    case manuscript
    case inscription
    case coin
    case charter
    case architecture
    case annal
    case memoir
    case place
    case tradition
    case archaeology
    case secondarySynthesis

    var label: String {
        switch self {
        case .manuscript: return "Archival manuscript"
        case .inscription: return "Carved inscription"
        case .coin: return "Struck coin"
        case .charter: return "Royal or legal charter"
        case .architecture: return "Standing fabric"
        case .annal: return "Annalistic chronicle"
        case .memoir: return "Official memoir or letter"
        case .place: return "Place & landscape"
        case .tradition: return "Reception & tradition"
        case .archaeology: return "Excavated archaeology"
        case .secondarySynthesis: return "Scholarly synthesis"
        }
    }
}

enum CountyRightsPosture: String, Codable, CaseIterable, Hashable {
    case clearedFreeEducational
    case clearedCommercial
    case publicDomain
    case citationOnlyNoImage
    case permissionPending

    var label: String {
        switch self {
        case .clearedFreeEducational:
            return "Cleared for free educational use only (D19 commercial gate applies)"
        case .clearedCommercial:
            return "Cleared for commercial distribution"
        case .publicDomain:
            return "Public domain / open licence with attribution"
        case .citationOnlyNoImage:
            return "Bibliographic citation & paraphrase only (no facsimile bundled)"
        case .permissionPending:
            return "Reproduction rights pending clearance"
        }
    }
}

enum CountyReleaseTarget: String, Codable, CaseIterable {
    case educational
    case commercial
}

struct CountyStructuredCitation: Codable, Equatable, Hashable {
    let repository: String
    let reference: String
    var editionOrCalendar: String? = nil
    var url: String? = nil
}

struct CountyCompetingReading: Codable, Equatable, Hashable {
    let attribution: String
    let reading: String
}

/// D15 3-level Evidence Ladder payload attached to `.evidence` and `.source`
/// resources: L2 Closer Look + L3 Editorial Record.
struct CountyEvidenceRecord: Codable, Equatable {
    let claimIDs: [String]
    let evidenceKind: CountyEvidenceKind
    let certainty: HistoricalCertainty
    var dateBounds: String? = nil
    var reconstructionState: String? = nil
    // L2 — Closer look
    let title: String
    let summary: String
    let supports: [String]
    let leavesUncertain: [String]
    var transcription: String? = nil
    var calendarOrNormalizedText: String? = nil
    var translation: String? = nil
    var sourceBiasNote: String? = nil
    // L3 — Editorial record
    let citations: [CountyStructuredCitation]
    var competingReadings: [CountyCompetingReading]? = nil
    let rightsPosture: CountyRightsPosture
    let attributionCredit: String
}

struct CountyPackResource: Identifiable, Codable, Equatable {
    let id: String
    let kind: CountyResourceKind
    let value: String
    let status: String
    let fallbackResourceID: String?
    var evidenceRecord: CountyEvidenceRecord? = nil
    var d36BriefPath: String? = nil
}

enum CountyVisual: Equatable {
    case image(name: String)
    case video(name: String, fallbackImageName: String)
}

struct CountyExerciseOption: Identifiable, Codable, Equatable {
    let id: String
    let text: String
    let isCorrect: Bool
    let rationale: String
    /// The named misconception this distractor tests, when the exercise's
    /// learning contract declares one. Absent on correct options and on flat
    /// pre-contract packs.
    let misconceptionID: String?
}

struct CountyExercisePair: Identifiable, Codable, Equatable {
    let id: String
    let left: String
    let right: String
}

// MARK: - D27 container payloads

/// One learner reply inside a conversation node. A fitting reply advances the
/// graph (`next`) or ends the conversation (`next == nil`); a mismatched reply
/// carries its diagnostic on that turn and never advances.
struct CountyConversationReply: Identifiable, Codable, Equatable {
    let id: String
    let text: String
    let gloss: String?
    let isFitting: Bool
    let diagnostic: String?
    let next: String?
    let audioText: String?
}

struct CountyConversationNode: Identifiable, Codable, Equatable {
    let id: String
    let partner: String
    let partnerGloss: String?
    let audioText: String?
    let replies: [CountyConversationReply]
}

/// C1: a finite, authored conversation — no runtime-generated Irish. `setting`
/// is authored metadata (`present-day` or `historical-bounded`), not a
/// structural difference (D27).
struct CountyConversationGraph: Codable, Equatable {
    let setting: String
    let start: String
    let nodes: [CountyConversationNode]

    func node(id: String) -> CountyConversationNode? {
        nodes.first { $0.id == id }
    }
}

/// One durable record of a completed learner turn, so an interrupted
/// conversation restores its transcript and current node exactly (C1 resume).
struct CountyConversationTurnRecord: Codable, Equatable {
    let nodeID: String
    let replyID: String
}

struct CountyConversationState: Codable, Equatable {
    var turns: [CountyConversationTurnRecord]
    var currentNodeID: String
}

enum CountyConversationStep: Equatable {
    case advanced(CountyConversationState)
    case misfit(String)
    case completed(CountyConversationState)
}

/// Pure turn-graph walk — kept free of SwiftUI so branch, resume and
/// completion are unit-testable without a simulator.
enum CountyConversationEngine {
    static func initialState(for graph: CountyConversationGraph) -> CountyConversationState {
        CountyConversationState(turns: [], currentNodeID: graph.start)
    }

    static func choose(
        replyID: String,
        in state: CountyConversationState,
        graph: CountyConversationGraph
    ) -> CountyConversationStep {
        guard let node = graph.node(id: state.currentNodeID),
              let reply = node.replies.first(where: { $0.id == replyID }) else {
            return .misfit("That reply is not on this turn.")
        }
        guard reply.isFitting else {
            return .misfit(reply.diagnostic ?? "That does not fit this turn.")
        }
        var next = state
        next.turns.append(CountyConversationTurnRecord(nodeID: node.id, replyID: reply.id))
        guard let nextNodeID = reply.next else {
            return .completed(next)
        }
        next.currentNodeID = nextNodeID
        return .advanced(next)
    }

    /// The partner line the learner faces at the resumed or advanced node.
    static func currentNode(
        in state: CountyConversationState,
        graph: CountyConversationGraph
    ) -> CountyConversationNode? {
        graph.node(id: state.currentNodeID)
    }
}

/// C5: one capability the completion container can honestly state.
struct CountyCompletionCapability: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let detail: String
    let symbol: String
}

/// C3: one authored re-entry into an earlier task. The embedded exercise keeps
/// the original sound, sentence and response method; `pageID` ties the target
/// to the struggle that selects it.
struct CountyReviewCandidate: Identifiable, Codable, Equatable {
    let id: String
    let pageID: String
    let label: String
    let exercise: CountyExercise
}

/// Deterministic struggle targeting for contextual mistake review: the
/// earliest struggled page with an authored candidate wins; with no recorded
/// struggle the first candidate is the authored default.
enum CountyContextualReviewTargeting {
    static func candidate(
        from candidates: [CountyReviewCandidate],
        struggledPageIDs: [String]
    ) -> CountyReviewCandidate? {
        for pageID in struggledPageIDs {
            if let match = candidates.first(where: { $0.pageID == pageID }) {
                return match
            }
        }
        return candidates.first
    }
}

/// F8: one worked example inside an inductive grammar discovery exercise.
struct CountyDiscoveryCase: Identifiable, Codable, Equatable {
    let id: String
    let irish: String
    let gloss: String
    let highlight: String?
}

/// F8: progressive reveal of worked examples, a required learner produce step,
/// and a rule summary withheld until production succeeds (D27 / DRILL.md).
struct CountyGrammarDiscoveryPayload: Codable, Equatable {
    let workedCases: [CountyDiscoveryCase]
    let producePrompt: String
    let produceTranslation: String?
    let produceTokens: [String]
    let produceAnswer: String
    let ruleSummary: String
    let scopeGuard: String?
}

struct CountyExercise: Codable, Equatable {
    let family: CountyExerciseFamily
    /// D27: a pedagogical purpose achieved by configuring an existing family rather than
    /// by introducing a new one — `ordering`, `audioPrompted`, `delayedRecall`. It counts
    /// separately from its parent family in the monotony cap, because it is not the same
    /// experience for the learner.
    let authoredUse: String?
    let objective: String
    let prompt: String
    let answer: String
    let options: [CountyExerciseOption]
    let tokens: [String]
    let pairs: [CountyExercisePair]
    let sentenceTemplate: String?
    let translation: String?
    let audioText: String?
    let modelText: String?
    let feedback: String
    let hint: String
    let recovery: String
    let lexemeIDs: [String]
    /// D30: optional phrase-family member ids this exercise consumes. When present,
    /// validators require each id to resolve in the county's phrase-family catalog
    /// and to match a spoken/produced Irish string on the exercise (bind rule):
    /// `answer`, `audioText`, `modelText`, or the left side of any `pairs` entry.
    let phraseFamilyMemberIDs: [String]?
    let operatesOnSentence: Bool
    let recognitionMultipleChoice: Bool
    /// C1 turn graph. Absent on legacy thin multiple-choice conversations.
    let conversation: CountyConversationGraph?
    /// C5 capabilities the completion container states.
    let capabilities: [CountyCompletionCapability]?
    /// C3 authored re-entry targets, selected by the run's struggle record.
    let reviewCandidates: [CountyReviewCandidate]?
    /// The authored learning contract. Absent on flat pre-contract packs;
    /// `resolvedContract` adapts one from the flat fields instead.
    let learningContract: CountyLearningContract?
    /// F8 progressive grammar-discovery payload (worked cases → produce → withheld rule).
    var discovery: CountyGrammarDiscoveryPayload? = nil
    /// Declarative headline shown once the exercise completes.
    var completionTitle: String? = nil
    /// Declarative contextual illustration asset shown in the exercise shell.
    var visualAnchorImage: String? = nil
    /// Optional place/context caption over `visualAnchorImage`.
    var visualAnchorContext: String? = nil
    /// When true, `visualAnchorImage` appears as a recall reward upon completion rather than before answering.
    var showsVisualAnchorOnlyOnComplete: Bool? = nil
    /// When true on an `audioPrompted` construction, the shell gates tile display on initial audio playback.
    var requiresPlaybackBeforeBuild: Bool? = nil
}

// MARK: - Authored learning contract (D27, rebuild plan step 5)

/// The declared completion-evidence kinds from the rebuild plan's authored
/// learning contract. Raw values are the schema vocabulary: payload, engine,
/// and validators share this one list.
enum CountyCompletionEvidence: String, CaseIterable, Codable, Equatable {
    case correctSelection
    case correctConstruction
    case correctedConstruction
    case reconstructedResponse
    case validDialogueTurn
    case orderedSequence
    case completedRecordCompare
}

/// Whether a target is being recognised, recalled, produced, interpreted, or
/// spoken for comparison (rebuild plan, "Target language").
enum CountyTargetCapability: String, Codable, CaseIterable, Equatable {
    case recognised
    case recalled
    case produced
    case interpreted
    case spokenForComparison
}

struct CountyContractTarget: Identifiable, Codable, Equatable {
    let id: String
    let capability: CountyTargetCapability
}

/// One plausible confusion the exercise tests, with its plain-language
/// diagnostic. Choice distractors point here through `misconceptionID`;
/// constructed responses name their diagnostic cases and keep a fallback for
/// an unclassified response.
struct CountyMisconception: Identifiable, Codable, Equatable {
    let id: String
    let rationale: String
    let feedback: String
    /// Optional normalized answer or pair key (`leftID->rightID`) that triggers
    /// this diagnostic deterministically in typed or matched tasks.
    var trigger: String? = nil
}

/// A supported version of the same objective, including the response the
/// learner must still make after support.
struct CountyRecoveryContract: Codable, Equatable {
    let guidance: String
    let requiredResponse: String
    /// Declared only when recovery narrows the target set; absent means the
    /// recovery works the contract's targets unchanged. A present but
    /// different set fails `targetChangingRecovery`.
    let targetIDs: [String]?

    init(guidance: String, requiredResponse: String, targetIDs: [String]? = nil) {
        self.guidance = guidance
        self.requiredResponse = requiredResponse
        self.targetIDs = targetIDs
    }
}

/// Why an exercise's response data exists and what completion means (rebuild
/// plan, "Authored learning contract"). The runtime reads the declared
/// contract only — it never infers pedagogy from family or display copy (D27).
/// Packs authored before the contract carry the flat fields instead; the
/// deterministic adapter below derives the same shape, so authored and adapted
/// contracts share one runtime path.
struct CountyLearningContract: Codable, Equatable {
    let objective: String
    let targets: [CountyContractTarget]
    let misconceptions: [CountyMisconception]
    let successFeedback: String
    let hint: String
    let recovery: CountyRecoveryContract
    /// `nil` for containers whose completion states capabilities rather than
    /// target-language evidence.
    let completionEvidence: CountyCompletionEvidence?
}

extension CountyExerciseFamily {
    /// The capability the adapter assigns a target when no authored contract
    /// declares one.
    var adaptedTargetCapability: CountyTargetCapability {
        switch self {
        case .listenChoose, .fillGap, .matching, .completion:
            return .recognised
        case .readRespond, .grammarDiscovery:
            return .interpreted
        case .sentenceConstruction, .conversation:
            return .produced
        case .freeTyping, .contextualReview:
            return .recalled
        case .recordCompare:
            return .spokenForComparison
        }
    }

    /// The completion evidence the adapter declares from the family and its
    /// authored use — the mapping the shell inferred at render time before the
    /// contract landed. The completion container states capabilities, so it
    /// declares no target evidence.
    func adaptedCompletionEvidence(
        authoredUse: String?,
        reviewCandidate: CountyReviewCandidate?
    ) -> CountyCompletionEvidence? {
        switch self {
        case .listenChoose, .fillGap, .readRespond, .grammarDiscovery:
            return .correctSelection
        case .sentenceConstruction:
            return authoredUse == "ordering" ? .orderedSequence : .correctConstruction
        case .freeTyping:
            return .correctConstruction
        case .matching:
            return .reconstructedResponse
        case .conversation:
            return .validDialogueTurn
        case .recordCompare:
            return .completedRecordCompare
        case .contextualReview:
            return reviewCandidate?.exercise.family == .freeTyping ? .correctedConstruction : .correctSelection
        case .completion:
            return nil
        }
    }

    /// The completion-evidence kinds an authored contract may declare for this
    /// family — the adapter's mapping widened to the response methods the
    /// family actually offers (a typed gap constructs where a choice-backed
    /// gap selects; an ordering use sequences). The completion container
    /// states capabilities, so it supports no target evidence. Mirrors
    /// `FAMILY_COMPLETION_EVIDENCE` in tools/validate_county_pack.py.
    var compatibleCompletionEvidence: Set<CountyCompletionEvidence> {
        switch self {
        case .listenChoose, .readRespond:
            return [.correctSelection]
        case .grammarDiscovery:
            return [.correctSelection, .correctConstruction]
        case .fillGap:
            return [.correctSelection, .correctConstruction]
        case .sentenceConstruction:
            return [.correctConstruction, .orderedSequence]
        case .freeTyping:
            return [.correctConstruction]
        case .matching:
            return [.reconstructedResponse]
        case .conversation:
            return [.validDialogueTurn]
        case .recordCompare:
            return [.completedRecordCompare]
        case .contextualReview:
            return [.correctSelection, .correctedConstruction]
        case .completion:
            return []
        }
    }
}

extension CountyLearningContract {
    /// Deterministic adaptation of the pre-contract flat fields (rebuild plan
    /// step 5): the single feedback string becomes the fallback misconception
    /// diagnostic, lexeme ids become targets with a family-derived capability,
    /// and the family's declared evidence carries over. The same exercise
    /// always adapts to the same contract.
    static func adapting(
        exercise: CountyExercise,
        reviewCandidate: CountyReviewCandidate? = nil
    ) -> CountyLearningContract {
        CountyLearningContract(
            objective: exercise.objective,
            targets: exercise.lexemeIDs.map {
                CountyContractTarget(id: $0, capability: exercise.family.adaptedTargetCapability)
            },
            misconceptions: [
                CountyMisconception(
                    id: "fallback",
                    rationale: "A response the authored diagnostics do not name.",
                    feedback: exercise.feedback
                ),
            ],
            successFeedback: exercise.feedback,
            hint: exercise.hint,
            recovery: CountyRecoveryContract(
                guidance: exercise.recovery,
                requiredResponse: "Make the response again after the support."
            ),
            completionEvidence: exercise.family.adaptedCompletionEvidence(
                authoredUse: exercise.authoredUse,
                reviewCandidate: reviewCandidate
            )
        )
    }
}

extension CountyExercise {
    /// The authored contract when the payload declares one, otherwise the
    /// deterministic adaptation of the flat fields — one runtime path either
    /// way. A contextual review passes its resolved candidate so the adapted
    /// evidence follows the re-entered task.
    func resolvedContract(reviewCandidate: CountyReviewCandidate? = nil) -> CountyLearningContract {
        learningContract ?? CountyLearningContract.adapting(
            exercise: self,
            reviewCandidate: reviewCandidate
        )
    }
}

struct CountyStoryPage: Identifiable, Codable, Equatable {
    let id: String
    let legacyBeatIndex: Int?
    let title: String
    let context: String
    let body: String
    let detail: String?
    let visibility: CountyPageVisibility
    let requirement: CountyPageRequirement
    let kind: CountyPageKind
    let estimatedSeconds: Int
    let introducedLexemeIDs: [String]
    let resourceIDs: [String]
    let exercise: CountyExercise?
    let presentation: CountyNarrativePresentation?
    let advanceLabel: String?
    let visualResourceID: String?
    let visualCaption: String?
    let displayItems: [CountyNarrativeDisplayItem]?
}

struct CountyStoryChapter: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let place: String
    let pages: [CountyStoryPage]
    /// Optional chapter-scoped review gates (D39). When present and all `"complete"`,
    /// completing this chapter in Learning mode can graduate its lifecycle-complete
    /// words into **Words you carry** and `Ar Ais` before later chapters clear.
    var reviewGates: [CountyReviewGate]? = nil
}

struct CountyPackCompletion: Codable, Equatable {
    let storyPageIDs: [String]
    let learningPageIDs: [String]
}

struct CountyLexemeLifecycle: Identifiable, Codable, Equatable {
    let id: String
    let introducedPageID: String
    let heardPageID: String
    let producedPageID: String
    let reusedPageID: String
}

/// D24 public review provenance and revision-linked gate disposition. Private
/// identity (when naming consent is withheld), payment, contact, working notes,
/// qualification dossier, and conflict disclosures stay in internal records.
struct CountyReviewDisposition: Codable, Equatable {
    let reviewedRevision: Int
    let scopeSummary: String
    let completedAt: String
    let namingConsent: Bool
    var publicReviewerName: String? = nil
    var qualifiedRoleLabel: String? = nil
    var secondReviewerRoleOrName: String? = nil

    var publicAttributionLine: String {
        let who: String
        if namingConsent, let name = publicReviewerName?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty {
            who = name
        } else if let role = qualifiedRoleLabel?.trimmingCharacters(in: .whitespacesAndNewlines), !role.isEmpty {
            who = role
        } else {
            who = "Qualified specialist"
        }
        return "\(who) · \(scopeSummary) · \(completedAt) (rev \(reviewedRevision))"
    }
}

struct CountyReviewGate: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let status: String
    var disposition: CountyReviewDisposition? = nil
}

enum CountyNarrativeRegister: String, Codable, Hashable {
    case standard
    case solemn
}

struct CountyPackPresentation: Codable, Equatable {
    let countyGa: String
    let countyEn: String
    let province: String
    let era: String
    let anchor: String
    let question: String
    let opening: String
    let evidenceLimit: String
    let sourceTitle: String
    let sourceDetail: String
    let artifactTitle: String
    let artifactPrompt: String
    let tegLevel: String
    let tegCanDo: String
}

struct CountyStoryPack: Identifiable, Codable, Equatable {
    let id: String
    let revision: Int
    let scope: CountyPackScope
    let title: String
    let presentation: CountyPackPresentation
    let targetWords: [AtlasWord]
    let resources: [CountyPackResource]
    let reviewGates: [CountyReviewGate]
    let chapters: [CountyStoryChapter]
    let completion: CountyPackCompletion
    let lifecycle: [CountyLexemeLifecycle]
    let enforceLearningQuality: Bool
    var enforceHistoricalEvidence: Bool? = nil
    var narrativeRegister: CountyNarrativeRegister? = nil

    var pages: [CountyStoryPage] { chapters.flatMap(\.pages) }

    var evidenceResources: [CountyPackResource] {
        resources.filter { $0.kind == .evidence || $0.kind == .source }
    }

    func evidenceResources(for page: CountyStoryPage?) -> [CountyPackResource] {
        guard let page else { return evidenceResources }
        let wanted = Set(page.resourceIDs)
        return evidenceResources.filter { wanted.contains($0.id) }
    }

    func primaryCertainty(for page: CountyStoryPage) -> HistoricalCertainty? {
        let records = evidenceResources(for: page).compactMap { $0.evidenceRecord?.certainty }
        // Surface consequential boundaries first when a page mixes record and dispute/tradition.
        for priority: HistoricalCertainty in [.reconstruction, .disputed, .afterlife, .tradition, .unknown, .possible, .supportedInterpretation, .recorded] {
            if records.contains(priority) { return priority }
        }
        return nil
    }

    func pages(for mode: CountyStoryMode) -> [CountyStoryPage] {
        pages.filter { $0.visibility.includes(mode) }
    }

    func page(id: String) -> CountyStoryPage? {
        pages.first { $0.id == id }
    }

    func chapter(containing pageID: String) -> CountyStoryChapter? {
        chapters.first { chapter in chapter.pages.contains { $0.id == pageID } }
    }

    func requiredPageIDs(for mode: CountyStoryMode) -> [String] {
        mode == .story ? completion.storyPageIDs : completion.learningPageIDs
    }

    func visual(for page: CountyStoryPage) -> CountyVisual? {
        guard let visualResourceID = page.visualResourceID,
              page.resourceIDs.contains(visualResourceID),
              let resource = resources.first(where: { $0.id == visualResourceID }) else {
            return nil
        }
        switch resource.kind {
        case .image:
            return .image(name: resource.value)
        case .video:
            guard let fallbackID = resource.fallbackResourceID,
                  let fallback = resources.first(where: {
                      $0.id == fallbackID && $0.kind == .image
                  }) else {
                return nil
            }
            return .video(name: resource.value, fallbackImageName: fallback.value)
        default:
            return nil
        }
    }

    var openReviewGateTitles: [String] {
        reviewGates.filter { $0.status != "complete" }.map(\.title)
    }

    /// Complete authoring can be reviewed in-app before it is allowed to award
    /// county completion. Release effects stay locked until mandatory gates exist
    /// and every gate is closed at the current pack revision.
    var isReleaseCleared: Bool {
        guard scope == .completeCounty, !reviewGates.isEmpty else { return false }
        let ids = reviewGates.map { $0.id.lowercased() }
        let coversRequiredDomains = ["history", "irish", "audio", "rights"].allSatisfy { domain in
            ids.contains { $0.contains(domain) }
        }
        guard coversRequiredDomains, openReviewGateTitles.isEmpty else { return false }
        return reviewGates.allSatisfy { gate in
            guard let disposition = gate.disposition else { return true }
            return disposition.reviewedRevision == revision
        }
    }

    var isReviewDraft: Bool {
        scope == .completeCounty && !isReleaseCleared
    }

    /// D39: true when either the entire county pack is release-cleared or this
    /// chapter carries explicit chapter-level review gates that are all closed.
    func isChapterLanguageCleared(_ chapter: CountyStoryChapter) -> Bool {
        if isReleaseCleared { return true }
        guard scope == .completeCounty,
              let gates = chapter.reviewGates,
              !gates.isEmpty else { return false }
        return gates.allSatisfy { $0.status == "complete" }
    }

    /// D39: target words whose complete four-stage lifecycle (`introduced`,
    /// `heard`, `produced`, `reused`) has been completed by the learner.
    func completedLifecycleWords(completedPageIDs: Set<String>) -> [AtlasWord] {
        let closedLexemeIDs = Set(
            lifecycle.filter { entry in
                completedPageIDs.contains(entry.introducedPageID)
                    && completedPageIDs.contains(entry.heardPageID)
                    && completedPageIDs.contains(entry.producedPageID)
                    && completedPageIDs.contains(entry.reusedPageID)
            }.map(\.id)
        )
        return targetWords.filter { word in
            closedLexemeIDs.contains("lex." + CountyStoryPackValidator.foldingFadas(word.ga))
        }
    }
}

struct CountyStoryPackEnvelope: Codable, Equatable {
    let schemaVersion: Int
    let pack: CountyStoryPack
}

