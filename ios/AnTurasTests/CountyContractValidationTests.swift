import XCTest
@testable import AnTuras

/// Rebuild plan step 5 (schema hardening, phase B): failing fixtures for the
/// authored learning-contract rules, mirrored 1:1 with the Python validator
/// tests in tools/tests/test_validate_county_pack.py. The freeze fixture is
/// deliberately not production-gate shaped (D29: four target words, a
/// learning-only chapter, no introductions), so these tests pad it into a
/// valid envelope and then break one rule at a time.
final class CountyContractValidationTests: XCTestCase {

    // MARK: Envelope helpers

    /// The freeze fixture padded into a validator-clean envelope: twenty
    /// target words, one story-visible narrative page that introduces the four
    /// fixture lexemes ahead of the nine frozen steps.
    private func validFreezeEnvelope() throws -> [String: Any] {
        let url = Bundle.main.url(
            forResource: "mayo.clew-bay-freeze",
            withExtension: "json",
            subdirectory: "Fixtures"
        ) ?? Bundle.main.url(forResource: "mayo.clew-bay-freeze", withExtension: "json")
        let data = try Data(contentsOf: try XCTUnwrap(url))
        var envelope = try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        var pack = try XCTUnwrap(envelope["pack"] as? [String: Any])
        var words = try XCTUnwrap(pack["targetWords"] as? [[String: Any]])
        for index in words.count..<20 {
            words.append([
                "ga": "padword\(index)",
                "en": "pad \(index)",
                "sound": "pad",
                "anchor": "padding",
            ])
        }
        pack["targetWords"] = words
        var chapters = try XCTUnwrap(pack["chapters"] as? [[String: Any]])
        var pages = try XCTUnwrap(chapters[0]["pages"] as? [[String: Any]])
        let intro: [String: Any] = [
            "id": "mayo.clew-bay.shoreline",
            "title": "The shoreline",
            "context": "Clew Bay",
            "body": "The sea names this coast.",
            "visibility": "both",
            "requirement": "optional",
            "kind": "narrative",
            "estimatedSeconds": 30,
            "introducedLexemeIDs": ["lex.farraige", "lex.ba", "lex.ait", "lex.as"],
            "resourceIDs": [String](),
        ]
        pages.insert(intro, at: 0)
        chapters[0]["pages"] = pages
        pack["chapters"] = chapters
        envelope["pack"] = pack
        return envelope
    }

    private func validate(_ envelope: [String: Any]) throws -> CountyPackReport {
        let data = try JSONSerialization.data(withJSONObject: envelope)
        let decoded = try JSONDecoder().decode(CountyStoryPackEnvelope.self, from: data)
        return try CountyStoryPackValidator.validate(decoded)
    }

    private func expectError(
        _ expected: CountyStoryPackError,
        file: StaticString = #filePath,
        line: UInt = #line,
        mutate: (inout [String: Any]) -> Void
    ) throws {
        var envelope = try validFreezeEnvelope()
        mutate(&envelope)
        let data = try JSONSerialization.data(withJSONObject: envelope)
        let decoded = try JSONDecoder().decode(CountyStoryPackEnvelope.self, from: data)
        XCTAssertThrowsError(try CountyStoryPackValidator.validate(decoded), file: file, line: line) { error in
            XCTAssertEqual(error as? CountyStoryPackError, expected, file: file, line: line)
        }
    }

    private func mutatePage(
        _ pageID: String,
        in envelope: inout [String: Any],
        _ body: (inout [String: Any]) -> Void
    ) {
        var pack = envelope["pack"] as! [String: Any]
        var chapters = pack["chapters"] as! [[String: Any]]
        for chapterIndex in chapters.indices {
            var pages = chapters[chapterIndex]["pages"] as! [[String: Any]]
            for pageIndex in pages.indices where pages[pageIndex]["id"] as? String == pageID {
                body(&pages[pageIndex])
            }
            chapters[chapterIndex]["pages"] = pages
        }
        pack["chapters"] = chapters
        envelope["pack"] = pack
    }

    private func mutateExercise(
        _ pageID: String,
        in envelope: inout [String: Any],
        _ body: (inout [String: Any]) -> Void
    ) {
        mutatePage(pageID, in: &envelope) { page in
            var exercise = page["exercise"] as! [String: Any]
            body(&exercise)
            page["exercise"] = exercise
        }
    }

    private func mutateContract(
        of pageID: String,
        in envelope: inout [String: Any],
        _ body: (inout [String: Any]) -> Void
    ) {
        mutateExercise(pageID, in: &envelope) { exercise in
            var contract = exercise["learningContract"] as! [String: Any]
            body(&contract)
            exercise["learningContract"] = contract
        }
    }

    // MARK: Positive control

    func testPaddedFreezeFixturePassesWithFullContractCoverage() throws {
        let report = try validate(try validFreezeEnvelope())

        XCTAssertEqual(report.contractAuthoredCount, 9)
        XCTAssertEqual(report.contractAdaptedCount, 0)
        XCTAssertGreaterThan(report.distractorCount, 0)
        XCTAssertEqual(report.distractorsMapped, report.distractorCount)
        XCTAssertEqual(
            Set(report.completionEvidenceKinds),
            [
                .correctSelection, .correctConstruction, .correctedConstruction,
                .reconstructedResponse, .validDialogueTurn, .completedRecordCompare,
            ]
        )
    }

    // MARK: Authored-contract rules

    func testMissingMisconceptionMappingWithoutID() throws {
        try expectError(.missingMisconceptionMapping("mayo.clew-bay.listen-farraige")) { envelope in
            mutateExercise("mayo.clew-bay.listen-farraige", in: &envelope) { exercise in
                var options = exercise["options"] as! [[String: Any]]
                options[1]["misconceptionID"] = NSNull()
                exercise["options"] = options
            }
        }
    }

    func testMissingMisconceptionMappingUndeclaredID() throws {
        try expectError(.missingMisconceptionMapping("mayo.clew-bay.listen-farraige")) { envelope in
            mutateExercise("mayo.clew-bay.listen-farraige", in: &envelope) { exercise in
                var options = exercise["options"] as! [[String: Any]]
                options[1]["misconceptionID"] = "ghost"
                exercise["options"] = options
            }
        }
    }

    func testMissingDiagnosticCases() throws {
        try expectError(.missingDiagnosticCases("mayo.clew-bay.build-origin")) { envelope in
            mutateContract(of: "mayo.clew-bay.build-origin", in: &envelope) { contract in
                contract["misconceptions"] = [[String: Any]]()
            }
        }
    }

    func testAnswerRevealingHintEqual() throws {
        try expectError(.answerRevealingHint("mayo.clew-bay.type-origin")) { envelope in
            mutateExercise("mayo.clew-bay.type-origin", in: &envelope) { exercise in
                var contract = exercise["learningContract"] as! [String: Any]
                contract["hint"] = exercise["answer"]
                exercise["learningContract"] = contract
            }
        }
    }

    func testAnswerRevealingHintContainsFadaFolded() throws {
        // The accepted answer folded and lowercased still counts as revealing.
        try expectError(.answerRevealingHint("mayo.clew-bay.type-origin")) { envelope in
            mutateContract(of: "mayo.clew-bay.type-origin", in: &envelope) { contract in
                contract["hint"] = "Write it once: is as maigh eo me. — then check."
            }
        }
    }

    func testTargetChangingRecovery() throws {
        try expectError(.targetChangingRecovery("mayo.clew-bay.build-origin")) { envelope in
            mutateContract(of: "mayo.clew-bay.build-origin", in: &envelope) { contract in
                var recovery = contract["recovery"] as! [String: Any]
                recovery["targetIDs"] = ["lex.farraige"]
                contract["recovery"] = recovery
            }
        }
    }

    func testRecoveryRestatingTheSameTargetsPasses() throws {
        var envelope = try validFreezeEnvelope()
        mutateContract(of: "mayo.clew-bay.build-origin", in: &envelope) { contract in
            var recovery = contract["recovery"] as! [String: Any]
            recovery["targetIDs"] = ["lex.as"]
            contract["recovery"] = recovery
        }

        XCTAssertEqual(try validate(envelope).contractAuthoredCount, 9)
    }

    func testUnsupportedCompletionEvidence() throws {
        try expectError(.unsupportedCompletionEvidence("mayo.clew-bay.speak-origin")) { envelope in
            mutateContract(of: "mayo.clew-bay.speak-origin", in: &envelope) { contract in
                contract["completionEvidence"] = "correctSelection"
            }
        }
    }

    func testOffTargetMemoryCredit() throws {
        try expectError(.offTargetMemoryCredit("mayo.clew-bay.build-origin")) { envelope in
            mutateContract(of: "mayo.clew-bay.build-origin", in: &envelope) { contract in
                contract["targets"] = [["id": "lex.ba", "capability": "produced"]]
            }
        }
    }

    // MARK: C3 / C5 container rules

    func testUntraceableReviewTarget() throws {
        try expectError(.untraceableReviewTarget("mayo.clew-bay.review-struggle")) { envelope in
            mutateExercise("mayo.clew-bay.review-struggle", in: &envelope) { exercise in
                var candidates = exercise["reviewCandidates"] as! [[String: Any]]
                var embedded = candidates[0]["exercise"] as! [String: Any]
                embedded["lexemeIDs"] = ["lex.ba"]
                candidates[0]["exercise"] = embedded
                exercise["reviewCandidates"] = candidates
            }
        }
    }

    func testUnsupportedCapabilityClaim() throws {
        try expectError(.unsupportedCapabilityClaim("mayo.clew-bay.completion")) { envelope in
            mutatePage("mayo.clew-bay.shoreline", in: &envelope) { page in
                page["introducedLexemeIDs"] = ["lex.farraige", "lex.ba", "lex.ait", "lex.as", "lex.solas"]
            }
            mutateExercise("mayo.clew-bay.completion", in: &envelope) { exercise in
                exercise["lexemeIDs"] = ["lex.solas"]
                var contract = exercise["learningContract"] as! [String: Any]
                contract["targets"] = [["id": "lex.solas", "capability": "recognised"]]
                exercise["learningContract"] = contract
            }
        }
    }

    // MARK: Pre-existing codes without Swift-side fixtures

    func testInvalidMatchingBoard() throws {
        try expectError(.invalidMatchingBoard("mayo.clew-bay.match-coast")) { envelope in
            mutateExercise("mayo.clew-bay.match-coast", in: &envelope) { exercise in
                exercise["pairs"] = [[String: Any]]()
            }
        }
    }

    func testInvalidConversationGraph() throws {
        try expectError(.invalidConversationGraph("mayo.clew-bay.conversation-origin")) { envelope in
            mutateExercise("mayo.clew-bay.conversation-origin", in: &envelope) { exercise in
                var graph = exercise["conversation"] as! [String: Any]
                var nodes = graph["nodes"] as! [[String: Any]]
                var replies = nodes[0]["replies"] as! [[String: Any]]
                replies[0]["next"] = "nowhere"
                nodes[0]["replies"] = replies
                graph["nodes"] = nodes
                exercise["conversation"] = graph
            }
        }
    }

    func testPrematureLexeme() throws {
        try expectError(.prematureLexeme("mayo.clew-bay.build-origin")) { envelope in
            mutatePage("mayo.clew-bay.shoreline", in: &envelope) { page in
                page["introducedLexemeIDs"] = ["lex.farraige", "lex.ba", "lex.ait"]
            }
        }
    }

    func testIncompleteLearningContract() throws {
        try expectError(.incompleteLearningContract("mayo.clew-bay.build-origin")) { envelope in
            mutateContract(of: "mayo.clew-bay.build-origin", in: &envelope) { contract in
                contract["objective"] = "   "
            }
        }
    }

    func testRecoveryOmitsFreshResponse() throws {
        try expectError(.recoveryOmitsFreshResponse("mayo.clew-bay.build-origin")) { envelope in
            mutateContract(of: "mayo.clew-bay.build-origin", in: &envelope) { contract in
                var recovery = contract["recovery"] as! [String: Any]
                recovery["requiredResponse"] = ""
                contract["recovery"] = recovery
            }
        }
    }

    func testEnforceLearningQualityRequiresResolvedContractCompleteness() throws {
        // Rockfleet now ships 13 authored contracts; Offaly remains flat +
        // enforceLearningQuality, proving the deterministic adapter still
        // produces a complete contract without authored JSON.
        let mayoURL = Bundle.main.url(
            forResource: "mayo.grainne-1593",
            withExtension: "json",
            subdirectory: "CountyStories"
        ) ?? Bundle.main.url(forResource: "mayo.grainne-1593", withExtension: "json")
        let mayoEnvelope = try JSONDecoder().decode(
            CountyStoryPackEnvelope.self,
            from: try Data(contentsOf: try XCTUnwrap(mayoURL))
        )
        XCTAssertTrue(mayoEnvelope.pack.enforceLearningQuality)
        let mayoReport = try CountyStoryPackValidator.validate(mayoEnvelope)
        XCTAssertEqual(mayoReport.contractAuthoredCount, 13)
        XCTAssertEqual(mayoReport.contractAdaptedCount, 0)
        XCTAssertEqual(mayoReport.distractorsMapped, mayoReport.distractorCount)

        let offalyURL = Bundle.main.url(
            forResource: "offaly.cross-of-the-scriptures",
            withExtension: "json",
            subdirectory: "CountyStories"
        ) ?? Bundle.main.url(forResource: "offaly.cross-of-the-scriptures", withExtension: "json")
        let offalyEnvelope = try JSONDecoder().decode(
            CountyStoryPackEnvelope.self,
            from: try Data(contentsOf: try XCTUnwrap(offalyURL))
        )
        XCTAssertTrue(offalyEnvelope.pack.enforceLearningQuality)
        XCTAssertEqual(offalyEnvelope.pack.enforceHistoricalEvidence, true)
        let offalyReport = try CountyStoryPackValidator.validate(offalyEnvelope)
        XCTAssertEqual(offalyReport.contractAuthoredCount, 30)
        XCTAssertEqual(offalyReport.contractAdaptedCount, 0)
        XCTAssertEqual(offalyReport.distractorsMapped, offalyReport.distractorCount)

        // Verify the flat-exercise adapter path still produces 30 complete
        // contracts when authored learningContract objects are stripped.
        var stripped = try XCTUnwrap(
            try JSONSerialization.jsonObject(with: try Data(contentsOf: try XCTUnwrap(offalyURL))) as? [String: Any]
        )
        var packDict = stripped["pack"] as! [String: Any]
        var chapters = packDict["chapters"] as! [[String: Any]]
        for cIdx in chapters.indices {
            var pages = chapters[cIdx]["pages"] as! [[String: Any]]
            for pIdx in pages.indices {
                if var ex = pages[pIdx]["exercise"] as? [String: Any] {
                    ex.removeValue(forKey: "learningContract")
                    pages[pIdx]["exercise"] = ex
                }
            }
            chapters[cIdx]["pages"] = pages
        }
        packDict["chapters"] = chapters
        stripped["pack"] = packDict
        let strippedEnvelope = try JSONDecoder().decode(
            CountyStoryPackEnvelope.self,
            from: try JSONSerialization.data(withJSONObject: stripped)
        )
        let adaptedReport = try CountyStoryPackValidator.validate(strippedEnvelope)
        XCTAssertEqual(adaptedReport.contractAuthoredCount, 0)
        XCTAssertEqual(adaptedReport.contractAdaptedCount, 30)
    }

    func testInvalidGrammarDiscoveryRejected() throws {
        let url = Bundle.main.url(
            forResource: "mayo.grainne-1593",
            withExtension: "json",
            subdirectory: "CountyStories"
        ) ?? Bundle.main.url(forResource: "mayo.grainne-1593", withExtension: "json")
        var envelope = try XCTUnwrap(
            try JSONSerialization.jsonObject(with: try Data(contentsOf: try XCTUnwrap(url))) as? [String: Any]
        )
        mutateExercise("mayo.rockfleet.grammar-pattern", in: &envelope) { exercise in
            var discovery = exercise["discovery"] as! [String: Any]
            discovery["produceTokens"] = ["Tá"]
            exercise["discovery"] = discovery
        }
        let decoded = try JSONDecoder().decode(
            CountyStoryPackEnvelope.self,
            from: try JSONSerialization.data(withJSONObject: envelope)
        )
        XCTAssertThrowsError(try CountyStoryPackValidator.validate(decoded)) { error in
            XCTAssertEqual(
                error as? CountyStoryPackError,
                .invalidGrammarDiscovery("mayo.rockfleet.grammar-pattern")
            )
        }
    }

    func testEnglishOnlyOrderingRejectsLexemeTargetsD40() throws {
        let url = Bundle.main.url(
            forResource: "mayo.grainne-1593",
            withExtension: "json",
            subdirectory: "CountyStories"
        ) ?? Bundle.main.url(forResource: "mayo.grainne-1593", withExtension: "json")
        var envelope = try XCTUnwrap(
            try JSONSerialization.jsonObject(with: try Data(contentsOf: try XCTUnwrap(url))) as? [String: Any]
        )
        mutateExercise("mayo.rockfleet.sequence-system", in: &envelope) { exercise in
            exercise["lexemeIDs"] = ["lex.caislean"]
        }
        let decoded = try JSONDecoder().decode(
            CountyStoryPackEnvelope.self,
            from: try JSONSerialization.data(withJSONObject: envelope)
        )
        XCTAssertThrowsError(try CountyStoryPackValidator.validate(decoded)) { error in
            XCTAssertEqual(
                error as? CountyStoryPackError,
                .offTargetMemoryCredit("mayo.rockfleet.sequence-system")
            )
        }
    }

    func testEmptyReviewGatesCannotBypassReleaseClearance() throws {
        let base = try XCTUnwrap(CountyStoryPackCatalog.pack(id: "mayo.grainne-1593"))
        let emptyGatesPack = CountyStoryPack(
            id: base.id,
            revision: base.revision,
            scope: .completeCounty,
            title: base.title,
            presentation: base.presentation,
            targetWords: base.targetWords,
            resources: base.resources,
            reviewGates: [],
            chapters: base.chapters,
            completion: base.completion,
            lifecycle: base.lifecycle,
            enforceLearningQuality: base.enforceLearningQuality
        )
        XCTAssertFalse(emptyGatesPack.isReleaseCleared)
        XCTAssertTrue(emptyGatesPack.isReviewDraft)
    }

    func testCommercialTargetBlocksD19EducationalOnlyResource() throws {
        let envelope = try XCTUnwrap(
            CountyStoryPackCatalog.envelopes.first { $0.pack.id == "mayo.grainne-1593" }
        )
        XCTAssertThrowsError(
            try CountyStoryPackValidator.validate(envelope, releaseTarget: .commercial)
        ) { error in
            XCTAssertEqual(
                error as? CountyStoryPackError,
                .commercialRightsBlocked("source.sp63-170")
            )
        }
    }
}

/// The runtime enums and the shared documented list in
/// `Fixtures/contract-enums.json` must match exactly, so a pack cannot pass
/// the offline gate and fail after decoding (rebuild plan, "Automated
/// enforcement"). Python parity: SharedEnumList in
/// tools/tests/test_validate_county_pack.py.
final class CountyContractEnumsParityTests: XCTestCase {
    private func sharedList() throws -> [String: Any] {
        let url = Bundle.main.url(
            forResource: "contract-enums",
            withExtension: "json",
            subdirectory: "Fixtures"
        ) ?? Bundle.main.url(forResource: "contract-enums", withExtension: "json")
        let data = try Data(contentsOf: try XCTUnwrap(url))
        return try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])
    }

    func testRuntimeEnumsMatchTheSharedList() throws {
        let list = try sharedList()
        func strings(_ key: String) -> Set<String> {
            Set((list[key] as? [String]) ?? [])
        }

        // Conversation is a D27 distribution container but carries a response
        // method, so the shared list counts it with the response families; the
        // two lists together enumerate every family exactly once.
        XCTAssertTrue(strings("responseFamilies").isDisjoint(with: strings("pureContainers")))
        XCTAssertEqual(
            strings("responseFamilies").union(strings("pureContainers")),
            Set(CountyExerciseFamily.allCases.map(\.rawValue))
        )
        XCTAssertEqual(
            strings("targetCapabilities"),
            Set(CountyTargetCapability.allCases.map(\.rawValue))
        )
        XCTAssertEqual(
            strings("completionEvidenceKinds"),
            Set(CountyCompletionEvidence.allCases.map(\.rawValue))
        )
        XCTAssertEqual(
            strings("memoryEventKinds"),
            Set(CountyMemoryEventKind.allCases.map(\.rawValue))
        )
        // authoredUse has no runtime enum; assert the documented D27 list from
        // CountyExercise.authoredUse.
        XCTAssertEqual(strings("authoredUses"), ["ordering", "audioPrompted", "delayedRecall"])
        XCTAssertEqual(
            strings("historicalCertainties"),
            Set(HistoricalCertainty.allCases.map(\.rawValue))
        )
        XCTAssertEqual(
            strings("evidenceKinds"),
            Set(CountyEvidenceKind.allCases.map(\.rawValue))
        )
        XCTAssertEqual(
            strings("rightsPostures"),
            Set(CountyRightsPosture.allCases.map(\.rawValue))
        )
        XCTAssertEqual(
            strings("conversationSettings"),
            CountyStoryPackValidator.validConversationSettings
        )
    }

    func testCompatibilityTableCoversTheAdapterDefaults() throws {
        // Every evidence kind the deterministic adapter can declare must be a
        // kind the validator accepts for that family, in both uses.
        for family in CountyExerciseFamily.allCases {
            for authoredUse in [nil, "ordering", "audioPrompted", "delayedRecall"] {
                let adapted = family.adaptedCompletionEvidence(
                    authoredUse: authoredUse,
                    reviewCandidate: nil
                )
                if let adapted {
                    XCTAssertTrue(
                        family.compatibleCompletionEvidence.contains(adapted),
                        "\(family.rawValue) \(authoredUse ?? "plain")"
                    )
                } else {
                    XCTAssertTrue(family.compatibleCompletionEvidence.isEmpty, family.rawValue)
                }
            }
        }
    }
}
