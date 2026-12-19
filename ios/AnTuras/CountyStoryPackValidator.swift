import Foundation

struct CountyPackReport: Equatable {
    let storyMinutes: Double
    let learningMinutes: Double
    let exerciseDistribution: [CountyExerciseFamily: Int]
    let lifecycleComplete: Int
    let lifecycleTotal: Int
    let requiredAudioCount: Int
    let missingAudioIDs: [String]
    let evidenceReferenceCount: Int
    let openReviewGates: [String]
    /// Exercises carrying an authored learning contract versus contracts the
    /// deterministic adapter derives from the flat fields.
    let contractAuthoredCount: Int
    let contractAdaptedCount: Int
    /// Distractors mapped to a named misconception, over all distractors.
    let distractorsMapped: Int
    let distractorCount: Int
    /// The completion-evidence kinds the pack declares (authored) or derives
    /// (adapted), sorted by raw value.
    let completionEvidenceKinds: [CountyCompletionEvidence]
}

enum CountyStoryPackError: LocalizedError, Equatable {
    case unsupportedSchema
    case invalidPackID
    case invalidWordContract
    case duplicateID(String)
    case emptyModeChapter(String)
    case invalidCompletionPage(String)
    case exerciseOnStoryPath(String)
    case missingExercise(String)
    case prematureLexeme(String)
    case missingResource(String)
    case missingRequiredAudio(String)
    case duplicateAnswer(String)
    case invalidLifecycle(String)
    case invalidMatchingBoard(String)
    case invalidConversationGraph(String)
    case invalidGrammarDiscovery(String)
    case invalidCompletionPayload(String)
    case invalidReviewPayload(String)
    case legacyBeatStructure
    case exerciseDistribution(String)
    case missingMisconceptionMapping(String)
    case missingDiagnosticCases(String)
    case answerRevealingHint(String)
    case targetChangingRecovery(String)
    case unsupportedCompletionEvidence(String)
    case offTargetMemoryCredit(String)
    case untraceableReviewTarget(String)
    case unsupportedCapabilityClaim(String)
    case unknownPhraseFamilyMember(String)
    case phraseFamilyMemberMismatch(String)
    case incompleteLearningContract(String)
    case recoveryOmitsFreshResponse(String)
    case missingMandatoryReviewGates
    case invalidReviewDisposition(String)
    case incompleteEvidenceRecord(String)
    case certaintyPlacementMismatch(String)
    case commercialRightsBlocked(String)

    var errorDescription: String? {
        switch self {
        case .unsupportedSchema: return "This county pack uses an unsupported schema."
        case .invalidPackID: return "The county pack needs a stable dotted id and a positive revision."
        case .invalidWordContract: return "A county pack must declare exactly twenty unique Irish headwords."
        case .duplicateID(let id): return "The county pack repeats the id \(id)."
        case .emptyModeChapter(let id): return "Chapter \(id) is empty in one of its declared modes."
        case .invalidCompletionPage(let id): return "Completion refers to an invisible or missing page: \(id)."
        case .exerciseOnStoryPath(let id): return "Story mode contains a language exercise: \(id)."
        case .missingExercise(let id): return "Exercise page \(id) has no exercise payload."
        case .prematureLexeme(let id): return "Exercise \(id) uses language before the story introduces it."
        case .missingResource(let id): return "A page refers to an unknown resource: \(id)."
        case .missingRequiredAudio(let id): return "Exercise \(id) has no bundled-audio reference."
        case .duplicateAnswer(let id): return "Exercise \(id) repeats its correct answer among the distractors."
        case .invalidLifecycle(let id): return "Lexeme lifecycle \(id) is missing or out of order."
        case .invalidMatchingBoard(let id): return "Matching exercise \(id) must board two to four pairs (F5)."
        case .invalidConversationGraph(let id): return "Conversation exercise \(id) fails the C1 turn-graph contract."
        case .invalidGrammarDiscovery(let id): return "Grammar discovery exercise \(id) fails the F8 progressive-discovery contract."
        case .invalidCompletionPayload(let id): return "Completion page \(id) states no capabilities (C5)."
        case .invalidReviewPayload(let id): return "Contextual review \(id) has no authored re-entry candidates (C3)."
        case .legacyBeatStructure: return "The pack still depends on a fixed three-page chapter structure."
        case .exerciseDistribution(let issue): return issue
        case .missingMisconceptionMapping(let id): return "Exercise \(id) has a distractor with no declared misconception mapping."
        case .missingDiagnosticCases(let id): return "Constructed-response exercise \(id) declares no diagnostic cases."
        case .answerRevealingHint(let id): return "Exercise \(id) has a hint that reveals the complete accepted answer."
        case .targetChangingRecovery(let id): return "Exercise \(id) has a recovery that changes the declared target set."
        case .unsupportedCompletionEvidence(let id): return "Exercise \(id) declares completion evidence its response method cannot produce."
        case .offTargetMemoryCredit(let id): return "Exercise \(id) credits memory to a target the exercise does not target."
        case .untraceableReviewTarget(let id): return "Contextual review \(id) cannot trace a candidate back to its origin exercise (C3)."
        case .unsupportedCapabilityClaim(let id): return "Completion page \(id) claims a capability no completed-target evidence supports (C5)."
        case .unknownPhraseFamilyMember(let id): return "Exercise \(id) names a phrase-family member that is not in the county catalog (D30)."
        case .phraseFamilyMemberMismatch(let id): return "Exercise \(id) phrase-family member text does not match answer/audio/model under the bind rule (D30)."
        case .incompleteLearningContract(let id): return "Exercise \(id) lacks a complete learning contract (objective, feedback, hint, recovery)."
        case .recoveryOmitsFreshResponse(let id): return "Exercise \(id) recovery completes without requiring a fresh learner response."
        case .missingMandatoryReviewGates: return "A complete county pack must declare review gates covering history, Irish, audio, and rights."
        case .invalidReviewDisposition(let id): return "Review gate \(id) carries an incomplete or stale D24 disposition."
        case .incompleteEvidenceRecord(let id): return "Evidence or source resource \(id) lacks a complete L2/L3 evidenceRecord."
        case .certaintyPlacementMismatch(let id): return "Page \(id) places an afterlife or reconstruction claim on the required Learning spine without an explicit boundary."
        case .commercialRightsBlocked(let id): return "Resource \(id) is cleared only for free educational use (D19) and cannot enter a commercial release."
        }
    }
}

enum CountyStoryPackValidator {
    static let schemaVersion = 2
    static let validConversationSettings: Set<String> = ["present-day", "historical-bounded"]

    @discardableResult
    static func validate(
        _ envelope: CountyStoryPackEnvelope,
        releaseTarget: CountyReleaseTarget = .educational
    ) throws -> CountyPackReport {
        guard envelope.schemaVersion == schemaVersion else {
            throw CountyStoryPackError.unsupportedSchema
        }
        let pack = envelope.pack
        guard pack.revision > 0, pack.id.contains(".") else {
            throw CountyStoryPackError.invalidPackID
        }
        guard pack.targetWords.count == 20,
              Set(pack.targetWords.map(\.ga)).count == 20 else {
            throw CountyStoryPackError.invalidWordContract
        }

        var ids = Set<String>()
        for item in pack.chapters.map(\.id) + pack.pages.map(\.id) + pack.resources.map(\.id) {
            guard ids.insert(item).inserted else { throw CountyStoryPackError.duplicateID(item) }
        }

        for chapter in pack.chapters {
            for mode in CountyStoryMode.allCases where chapter.pages.contains(where: { $0.visibility.includes(mode) }) == false {
                throw CountyStoryPackError.emptyModeChapter(chapter.id)
            }
        }

        let pageIDs = Set(pack.pages.map(\.id))
        for mode in CountyStoryMode.allCases {
            let visible = Set(pack.pages(for: mode).map(\.id))
            for id in pack.requiredPageIDs(for: mode) where !pageIDs.contains(id) || !visible.contains(id) {
                throw CountyStoryPackError.invalidCompletionPage(id)
            }
        }

        if pack.pages(for: .story).contains(where: { $0.kind == .exercise }) {
            let id = pack.pages(for: .story).first(where: { $0.kind == .exercise })!.id
            throw CountyStoryPackError.exerciseOnStoryPath(id)
        }

        let resources = Dictionary(uniqueKeysWithValues: pack.resources.map { ($0.id, $0) })
        try validateReviewGatesAndEvidence(pack: pack, resources: resources, releaseTarget: releaseTarget)
        for page in pack.pages {
            for resourceID in page.resourceIDs where resources[resourceID] == nil {
                throw CountyStoryPackError.missingResource(resourceID)
            }
            if let visualResourceID = page.visualResourceID {
                guard page.resourceIDs.contains(visualResourceID),
                      let visualResource = resources[visualResourceID],
                      visualResource.kind == .image || visualResource.kind == .video else {
                    throw CountyStoryPackError.missingResource(visualResourceID)
                }
                if visualResource.kind == .video {
                    guard let fallbackID = visualResource.fallbackResourceID,
                          let fallback = resources[fallbackID],
                          fallback.kind == .image else {
                        throw CountyStoryPackError.missingResource(
                            visualResource.fallbackResourceID ?? visualResourceID
                        )
                    }
                }
            }
        }
        var introduced = Set<String>()
        for page in pack.pages(for: .learning) {
            if page.kind == .exercise {
                guard let exercise = page.exercise else { throw CountyStoryPackError.missingExercise(page.id) }
                guard Set(exercise.lexemeIDs).isSubset(of: introduced) else {
                    throw CountyStoryPackError.prematureLexeme(page.id)
                }
                let correctOptions = exercise.options.filter(\.isCorrect)
                if !exercise.options.isEmpty,
                   (correctOptions.count != 1 || Set(exercise.options.map { $0.text.lowercased() }).count != exercise.options.count) {
                    throw CountyStoryPackError.duplicateAnswer(page.id)
                }
                let audioFamilies: Set<CountyExerciseFamily> = [.listenChoose, .recordCompare]
                if audioFamilies.contains(exercise.family) {
                    let audioResources = page.resourceIDs.compactMap { resources[$0] }.filter { $0.kind == .audio }
                    guard exercise.audioText != nil, !audioResources.isEmpty else {
                        throw CountyStoryPackError.missingRequiredAudio(page.id)
                    }
                }
                if exercise.family == .matching, !(2...4).contains(exercise.pairs.count) {
                    throw CountyStoryPackError.invalidMatchingBoard(page.id)
                }
                if exercise.family == .conversation, let graph = exercise.conversation {
                    try validateConversationGraph(graph, pageID: page.id)
                }
                if exercise.family == .grammarDiscovery, let discovery = exercise.discovery {
                    try validateGrammarDiscovery(discovery, pageID: page.id)
                }
                if (exercise.authoredUse == "ordering" || exercise.family == .readRespond),
                   exercise.sentenceTemplate == nil,
                   exercise.audioText == nil,
                   (exercise.phraseFamilyMemberIDs ?? []).isEmpty,
                   !exercise.lexemeIDs.isEmpty {
                    throw CountyStoryPackError.offTargetMemoryCredit(page.id)
                }
                if exercise.family == .completion,
                   exercise.capabilities?.isEmpty != false {
                    throw CountyStoryPackError.invalidCompletionPayload(page.id)
                }
                if exercise.family == .contextualReview,
                   exercise.reviewCandidates?.isEmpty != false {
                    throw CountyStoryPackError.invalidReviewPayload(page.id)
                }
                // Learning-contract rules (rebuild plan step 12). Authored
                // contracts take the full distractor/diagnostic suite. Under
                // enforceLearningQuality every exercise must still resolve to a
                // complete contract (authored or adapted) without bulk-migrating
                // production packs yet — that remains the production-slice step.
                if let contract = exercise.learningContract {
                    try validateLearningContract(contract, exercise: exercise, pageID: page.id)
                } else if pack.enforceLearningQuality {
                    try validateResolvedContractCompleteness(
                        exercise.resolvedContract(),
                        exercise: exercise,
                        pageID: page.id
                    )
                }
                try validatePhraseFamilyMembers(exercise, pageID: page.id, packID: pack.id)
                // C3: a review candidate must trace its target back to the
                // origin page's exercise.
                for candidate in exercise.reviewCandidates ?? [] {
                    guard let originLexemes = pack.page(id: candidate.pageID)?.exercise?.lexemeIDs,
                          Set(candidate.exercise.lexemeIDs) == Set(originLexemes) else {
                        throw CountyStoryPackError.untraceableReviewTarget(page.id)
                    }
                }
                // C5: a stated capability needs completed-target evidence behind
                // it. Conservative heuristic: a claim passes when any other
                // exercise shares a declared target and declares any completion
                // evidence — capability-to-evidence mapping is fuzzy, so when in
                // doubt the claim stands.
                if exercise.family == .completion, exercise.capabilities?.isEmpty == false {
                    let claimedTargets = Set(exercise.resolvedContract().targets.map(\.id))
                    if !claimedTargets.isEmpty {
                        let supported = pack.pages.contains { otherPage in
                            guard otherPage.id != page.id, let other = otherPage.exercise else { return false }
                            let contract = other.resolvedContract()
                            return contract.completionEvidence != nil
                                && !Set(contract.targets.map(\.id)).isDisjoint(with: claimedTargets)
                        }
                        guard supported else {
                            throw CountyStoryPackError.unsupportedCapabilityClaim(page.id)
                        }
                    }
                }
            }
            introduced.formUnion(page.introducedLexemeIDs)
        }

        let orderedIDs = pack.pages.map(\.id)
        for lifecycle in pack.lifecycle {
            let positions = [
                lifecycle.introducedPageID,
                lifecycle.heardPageID,
                lifecycle.producedPageID,
                lifecycle.reusedPageID,
            ].compactMap { orderedIDs.firstIndex(of: $0) }
            guard positions.count == 4,
                  positions[0] <= positions[1],
                  positions[1] < positions[2],
                  positions[2] < positions[3] else {
                throw CountyStoryPackError.invalidLifecycle(lifecycle.id)
            }
        }

        if pack.scope != .editorialPreview,
           pack.chapters.count > 1,
           pack.chapters.allSatisfy({ $0.pages.count == 3 }) {
            throw CountyStoryPackError.legacyBeatStructure
        }

        let exercises = pack.pages.compactMap(\.exercise)
        if pack.enforceLearningQuality, !exercises.isEmpty {
            let distribution = Dictionary(grouping: exercises, by: \.family).mapValues(\.count)
            // D27: percentages run over every activity page, containers included, because
            // a conversation genuinely carries production load. Diversity counts response
            // families only, so a pack cannot satisfy it by stacking containers.
            let familyDiversity = distribution.keys.filter { !$0.isContainer }.count
            guard familyDiversity >= 7 else {
                throw CountyStoryPackError.exerciseDistribution("A learning path needs at least seven response families.")
            }
            let total = Double(exercises.count)
            // The monotony cap measures what the learner actually does, so it counts a
            // declared authored use separately from its parent family (D27).
            let byUse = Dictionary(grouping: exercises, by: { $0.authoredUse ?? $0.family.rawValue })
                .mapValues(\.count)
            guard Double(byUse.values.max() ?? 0) / total <= 0.25 else {
                throw CountyStoryPackError.exerciseDistribution("One exercise family exceeds 25 percent of the path.")
            }
            guard Double(exercises.filter(\.operatesOnSentence).count) / total >= 0.5 else {
                throw CountyStoryPackError.exerciseDistribution("At least half of exercises must use phrases or sentences.")
            }
            guard Double(exercises.filter { $0.family.isActiveProduction }.count) / total >= 0.4 else {
                throw CountyStoryPackError.exerciseDistribution("At least 40 percent of exercises must require active production.")
            }
            guard Double(exercises.filter(\.recognitionMultipleChoice).count) / total <= 0.25 else {
                throw CountyStoryPackError.exerciseDistribution("Recognition multiple choice exceeds 25 percent of the path.")
            }
            let singleWordListening = exercises.filter { $0.family == .listenChoose && !$0.operatesOnSentence }.count
            guard Double(singleWordListening) / total <= 0.1 else {
                throw CountyStoryPackError.exerciseDistribution("Single-word listen-and-pick exceeds 10 percent of the path.")
            }
            let orderedUses = exercises.map { $0.authoredUse ?? $0.family.rawValue }
            for idx in 1..<orderedUses.count where orderedUses[idx - 1] == orderedUses[idx] {
                throw CountyStoryPackError.exerciseDistribution("Consecutive exercises repeat the same mechanic family or authored use (\(orderedUses[idx])).")
            }
        }

        let distribution = Dictionary(grouping: exercises, by: \.family).mapValues(\.count)
        let referencedResources = pack.pages.flatMap(\.resourceIDs).compactMap { resources[$0] }
        let audio = referencedResources.filter { $0.kind == .audio }
        let distractors = exercises.flatMap { $0.options.filter { !$0.isCorrect } }
        let evidenceKinds = Set(exercises.compactMap { $0.resolvedContract().completionEvidence })
            .sorted { $0.rawValue < $1.rawValue }
        return CountyPackReport(
            storyMinutes: Double(pack.pages(for: .story).reduce(0) { $0 + $1.estimatedSeconds }) / 60,
            learningMinutes: Double(pack.pages(for: .learning).reduce(0) { $0 + $1.estimatedSeconds }) / 60,
            exerciseDistribution: distribution,
            lifecycleComplete: pack.lifecycle.count,
            lifecycleTotal: pack.lifecycle.count,
            requiredAudioCount: audio.count,
            missingAudioIDs: audio.filter { $0.status != "bundled" }.map(\.id),
            evidenceReferenceCount: referencedResources.filter { $0.kind == .evidence || $0.kind == .source }.count,
            openReviewGates: pack.reviewGates.filter { $0.status != "complete" }.map(\.title),
            contractAuthoredCount: exercises.filter { $0.learningContract != nil }.count,
            contractAdaptedCount: exercises.filter { $0.learningContract == nil }.count,
            distractorsMapped: distractors.filter { $0.misconceptionID != nil }.count,
            distractorCount: distractors.count,
            completionEvidenceKinds: evidenceKinds
        )
    }

    /// Authored learning-contract rules (rebuild plan, "Automated
    /// enforcement"): every distractor maps to a declared misconception, a
    /// constructed response names diagnostic cases, the hint never reveals the
    /// whole accepted answer, recovery keeps the declared targets, the declared
    /// evidence is one the family's response method can produce, and memory
    /// credit names a target the exercise targets. Mirrors
    /// `_validate_learning_contract` in tools/validate_county_pack.py.
    static func validateLearningContract(
        _ contract: CountyLearningContract,
        exercise: CountyExercise,
        pageID: String
    ) throws {
        try validateResolvedContractCompleteness(contract, exercise: exercise, pageID: pageID)
        let declared = Set(contract.misconceptions.map(\.id))
        for option in exercise.options where !option.isCorrect {
            guard let misconceptionID = option.misconceptionID,
                  declared.contains(misconceptionID) else {
                throw CountyStoryPackError.missingMisconceptionMapping(pageID)
            }
        }
        let isConstructedResponse = exercise.family == .sentenceConstruction
            || exercise.family == .freeTyping
            || (exercise.family == .fillGap && exercise.options.isEmpty)
        if isConstructedResponse, contract.misconceptions.isEmpty {
            throw CountyStoryPackError.missingDiagnosticCases(pageID)
        }
        let answer = foldingFadas(exercise.answer)
        let hint = foldingFadas(contract.hint)
        if !answer.isEmpty, !hint.isEmpty, hint == answer || hint.contains(answer) {
            throw CountyStoryPackError.answerRevealingHint(pageID)
        }
        if let recoveryTargets = contract.recovery.targetIDs,
           Set(recoveryTargets) != Set(contract.targets.map(\.id)) {
            throw CountyStoryPackError.targetChangingRecovery(pageID)
        }
        if let evidence = contract.completionEvidence,
           !exercise.family.compatibleCompletionEvidence.contains(evidence) {
            throw CountyStoryPackError.unsupportedCompletionEvidence(pageID)
        }
        let lexemes = Set(exercise.lexemeIDs)
        if contract.targets.contains(where: { !lexemes.contains($0.id) }) {
            throw CountyStoryPackError.offTargetMemoryCredit(pageID)
        }
    }

    /// Structural completeness for authored *and* adapted contracts under
    /// `enforceLearningQuality`: objective/feedback/hint/recovery present, and
    /// recovery still requires a fresh learner response.
    static func validateResolvedContractCompleteness(
        _ contract: CountyLearningContract,
        exercise: CountyExercise,
        pageID: String
    ) throws {
        let objective = contract.objective.trimmingCharacters(in: .whitespacesAndNewlines)
        let success = contract.successFeedback.trimmingCharacters(in: .whitespacesAndNewlines)
        let hint = contract.hint.trimmingCharacters(in: .whitespacesAndNewlines)
        let guidance = contract.recovery.guidance.trimmingCharacters(in: .whitespacesAndNewlines)
        let required = contract.recovery.requiredResponse.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !objective.isEmpty, !success.isEmpty, !hint.isEmpty, !guidance.isEmpty else {
            throw CountyStoryPackError.incompleteLearningContract(pageID)
        }
        guard !required.isEmpty else {
            throw CountyStoryPackError.recoveryOmitsFreshResponse(pageID)
        }
        if let evidence = contract.completionEvidence,
           !exercise.family.compatibleCompletionEvidence.contains(evidence) {
            throw CountyStoryPackError.unsupportedCompletionEvidence(pageID)
        }
        let lexemes = Set(exercise.lexemeIDs)
        if contract.targets.contains(where: { !lexemes.contains($0.id) }) {
            throw CountyStoryPackError.offTargetMemoryCredit(pageID)
        }
    }

    /// D30: each named phrase-family member must resolve in the county catalog
    /// and match answer, audioText, or modelText (bind rule for family exposure).
    static func validatePhraseFamilyMembers(
        _ exercise: CountyExercise,
        pageID: String,
        packID: String
    ) throws {
        guard let memberIDs = exercise.phraseFamilyMemberIDs, !memberIDs.isEmpty else { return }
        let county = packID.split(separator: ".").first.map(String.init) ?? packID
        let catalog = PhraseFamilyCatalog.members(forCounty: county)
        var bound = Set<String>()
        // A matching exercise carries no Irish in answer/audioText/modelText — its
        // answer is "all pairs" and the taught Irish is the left side of each pair.
        // Without these, matching exercises cannot name a phrase-family member at
        // all (docs/CHAPTER-BINDING.md §6.2).
        let discoveryStrings = (exercise.discovery?.workedCases.map(\.irish) ?? [])
            + [exercise.discovery?.produceAnswer].compactMap { $0 }
        let conversationStrings = (exercise.conversation?.nodes ?? []).flatMap { node in
            [node.partner, node.audioText].compactMap { $0 }
                + node.replies.flatMap { [$0.text, $0.audioText].compactMap { $0 } }
        }
        let modelLines = (exercise.modelText ?? "")
            .components(separatedBy: .newlines)
            .filter { !$0.isEmpty }
        let boundValues = [exercise.answer, exercise.audioText, exercise.modelText]
            .compactMap { $0 }
            + modelLines
            + exercise.pairs.map(\.left)
            + discoveryStrings
            + conversationStrings
        for value in boundValues {
            let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { bound.insert(foldingFadas(trimmed)) }
        }
        for memberID in memberIDs {
            guard let member = catalog[memberID] else {
                throw CountyStoryPackError.unknownPhraseFamilyMember(pageID)
            }
            let memberKey = foldingFadas(member.text.trimmingCharacters(in: .whitespacesAndNewlines))
            guard bound.contains(memberKey) else {
                throw CountyStoryPackError.phraseFamilyMemberMismatch(pageID)
            }
        }
    }

    /// Case-insensitive, fada-folded comparison form — the same convention as
    /// `_FADA` in tools/validate_county_pack.py.
    static func foldingFadas(_ text: String) -> String {
        String(text.lowercased().map { character in
            switch character {
            case "á": return "a"
            case "é": return "e"
            case "í": return "i"
            case "ó": return "o"
            case "ú": return "u"
            default: return character
            }
        })
    }

    /// C1 contract: an authored conversation is a finite turn graph with a
    /// declared setting, a resolvable start and next references, at least two
    /// nodes, one genuine branch (a node with two fitting replies), and at
    /// least one terminal fitting reply — never a bare multiple-choice list.
    static func validateConversationGraph(
        _ graph: CountyConversationGraph,
        pageID: String
    ) throws {
        let nodeIDs = Set(graph.nodes.map(\.id))
        let replies = graph.nodes.flatMap(\.replies)
        let valid = validConversationSettings.contains(graph.setting)
            && graph.nodes.count >= 2
            && nodeIDs.contains(graph.start)
            && graph.nodes.allSatisfy { !$0.replies.isEmpty }
            && replies.allSatisfy { $0.next == nil || nodeIDs.contains($0.next!) }
            && replies.contains { $0.isFitting && $0.next == nil }
            && graph.nodes.contains { $0.replies.filter(\.isFitting).count >= 2 }
        guard valid else {
            throw CountyStoryPackError.invalidConversationGraph(pageID)
        }
    }

    static func validateReviewGatesAndEvidence(
        pack: CountyStoryPack,
        resources: [String: CountyPackResource],
        releaseTarget: CountyReleaseTarget
    ) throws {
        let strictEvidence = pack.enforceHistoricalEvidence == true
        if pack.scope == .completeCounty || strictEvidence {
            let gateIDs = pack.reviewGates.map { $0.id.lowercased() }
            let coversDomains = ["history", "irish", "audio", "rights"].allSatisfy { domain in
                gateIDs.contains { $0.contains(domain) }
            }
            guard !pack.reviewGates.isEmpty, coversDomains else {
                throw CountyStoryPackError.missingMandatoryReviewGates
            }
        }

        for gate in pack.reviewGates {
            if let disp = gate.disposition {
                let scopeOK = !disp.scopeSummary.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                let dateOK = disp.completedAt.range(of: #"^\d{4}-\d{2}-\d{2}$"#, options: .regularExpression) != nil
                let whoOK: Bool = disp.namingConsent
                    ? !(disp.publicReviewerName ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    : !(disp.qualifiedRoleLabel ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                let revOK = disp.reviewedRevision > 0 && (gate.status != "complete" || disp.reviewedRevision <= pack.revision)
                guard scopeOK, dateOK, whoOK, revOK else {
                    throw CountyStoryPackError.invalidReviewDisposition(gate.id)
                }
            }
        }

        for resource in pack.resources {
            if releaseTarget == .commercial {
                if resource.status == "cleared-free-educational"
                    || resource.evidenceRecord?.rightsPosture == .clearedFreeEducational {
                    throw CountyStoryPackError.commercialRightsBlocked(resource.id)
                }
            }
            let isHistorical = resource.kind == .evidence || resource.kind == .source
            if strictEvidence, isHistorical, resource.evidenceRecord == nil {
                throw CountyStoryPackError.incompleteEvidenceRecord(resource.id)
            }
            if let record = resource.evidenceRecord {
                let title = record.title.trimmingCharacters(in: .whitespacesAndNewlines)
                let summary = record.summary.trimmingCharacters(in: .whitespacesAndNewlines)
                let credit = record.attributionCredit.trimmingCharacters(in: .whitespacesAndNewlines)
                let claimsOK = !record.claimIDs.isEmpty && record.claimIDs.allSatisfy {
                    !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                }
                let supportsOK = !record.supports.isEmpty && record.supports.allSatisfy {
                    !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                }
                let uncertainOK = !record.leavesUncertain.isEmpty && record.leavesUncertain.allSatisfy {
                    !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                }
                let citationsOK = !record.citations.isEmpty && record.citations.allSatisfy {
                    !$0.repository.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        && !$0.reference.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                }
                let leaksRepoPath = title.contains(".md") || resource.value.hasPrefix("content/")
                guard !title.isEmpty, !summary.isEmpty, !credit.isEmpty,
                      claimsOK, supportsOK, uncertainOK, citationsOK, !leaksRepoPath else {
                    throw CountyStoryPackError.incompleteEvidenceRecord(resource.id)
                }
            }
        }

        for page in pack.pages where page.kind == .narrative && page.requirement == .bothRequired {
            let pageRecords = page.resourceIDs
                .compactMap { resources[$0]?.evidenceRecord }
            if !pageRecords.isEmpty,
               page.presentation != .evidenceBoundary,
               pageRecords.allSatisfy({ $0.certainty == .afterlife || $0.certainty == .reconstruction }) {
                throw CountyStoryPackError.certaintyPlacementMismatch(page.id)
            }
        }
    }

    /// F8 contract: an inductive grammar-discovery payload presents at least
    /// two worked examples, requires an active learner produce step built from
    /// authored tokens, and supplies a plain-language rule summary.
    static func validateGrammarDiscovery(
        _ discovery: CountyGrammarDiscoveryPayload,
        pageID: String
    ) throws {
        let prompt = discovery.producePrompt.trimmingCharacters(in: .whitespacesAndNewlines)
        let answer = discovery.produceAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        let rule = discovery.ruleSummary.trimmingCharacters(in: .whitespacesAndNewlines)
        let validCases = discovery.workedCases.count >= 2
            && discovery.workedCases.allSatisfy {
                !$0.irish.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    && !$0.gloss.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            }
        let joinedTokens = Set(
            discovery.produceTokens.map {
                foldingFadas($0.trimmingCharacters(in: .whitespacesAndNewlines))
            }
        )
        let answerWords = foldingFadas(answer)
        let tokensCoverAnswer = discovery.produceTokens.count >= 2
            && joinedTokens.allSatisfy { token in !token.isEmpty && answerWords.contains(token) }
        guard validCases, !prompt.isEmpty, !answer.isEmpty, !rule.isEmpty, tokensCoverAnswer else {
            throw CountyStoryPackError.invalidGrammarDiscovery(pageID)
        }
    }
}

