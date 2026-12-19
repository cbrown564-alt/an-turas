import XCTest
import UIKit
@testable import AnTuras

final class AtlasProgressTests: XCTestCase {
    @MainActor
    func testRockfleetMemoryRestoresOnlyEncounteredWordsAndOpenedSources() throws {
        let pack = try XCTUnwrap(CountyStoryPackCatalog.pack(id: RockfleetMemory.packID))
        let model = AtlasPrototypeModel()
        XCTAssertNil(RockfleetMemory(atlas: model, pack: pack))
        model.markPageComplete("mayo.rockfleet.arrival", in: pack)
        XCTAssertEqual(RockfleetMemory(atlas: model, pack: pack)?.words.map(\.title), ["farraige"])
        model.markPageComplete("mayo.rockfleet.listen-caislean", in: pack)
        model.markEvidenceInspected("evidence.rockfleet-c07")
        let saved = try JSONEncoder().encode(model.progressSnapshot)
        let restored = AtlasPrototypeModel()
        restored.restore(try JSONDecoder().decode(AppState.AtlasProgress.self, from: saved))
        let memory = try XCTUnwrap(RockfleetMemory(atlas: restored, pack: pack))
        XCTAssertEqual(memory.words.map(\.title), ["caisleán", "farraige"])
        XCTAssertEqual(memory.sources.map(\.id), ["evidence.rockfleet-c07"])
        XCTAssertFalse(restored.isCountyComplete(pack.id))
        XCTAssertFalse(restored.hasInspectedEvidence(pack.id))
        XCTAssertTrue(restored.progressSnapshot.atlasReviews.isEmpty)
        restored.markPageComplete("mayo.rockfleet.household", in: pack)
        XCTAssertEqual(RockfleetMemory(atlas: restored, pack: pack)?.words.map(\.title),
                       ["caisleán", "teaghlach", "mac", "bean", "farraige"])
        restored.clearRunRecords(for: pack)
        XCTAssertFalse(restored.hasInspectedEvidence("evidence.rockfleet-c07"))
    }

    @MainActor
    func testRockfleetRecallUsesFinishedSentencesOnceAndPreservesPreviewStatus() throws {
        let pack = try XCTUnwrap(CountyStoryPackCatalog.pack(id: RockfleetMemory.packID))
        let atlas = AtlasPrototypeModel()
        let coast = "mayo.rockfleet.listen-build-together"
        atlas.markPageComplete(coast, in: pack)
        atlas.recordMemoryEvent(.init(kind: .success, exerciseID: coast, targetIDs: ["lex.teaghlach"]), in: pack)
        XCTAssertTrue(try XCTUnwrap(RockfleetMemory(atlas: atlas, pack: pack)).sentences.isEmpty)
        atlas.clearRunRecords(for: pack)
        for name in ["listen-build-together", "build-household", "delayed-retrieval", "type-castle"] {
            let id = "mayo.rockfleet." + name
            let exercise = try XCTUnwrap(pack.page(id: id)?.exercise)
            atlas.recordMemoryEvent(.init(kind: .success, exerciseID: id, targetIDs: exercise.lexemeIDs), in: pack)
            if name != "type-castle" { atlas.markPageComplete(id, in: pack) }
        }
        let restored = AtlasPrototypeModel()
        restored.restore(atlas.progressSnapshot)
        let memory = try XCTUnwrap(RockfleetMemory(atlas: restored, pack: pack))
        XCTAssertEqual(memory.sentences.map(\.irish), ["Tá an caisleán ar an gcósta.", "Tá an teaghlach anseo."])
        XCTAssertFalse(restored.isCountyComplete(pack.id))
        XCTAssertTrue(restored.progressSnapshot.atlasReviews.isEmpty)
    }

    @MainActor
    func testRockfleetDialogueOnlyKeepsTheChosenBranch() throws {
        let pack = try XCTUnwrap(CountyStoryPackCatalog.pack(id: RockfleetMemory.packID))
        let id = "mayo.rockfleet.dialogue"
        let graph = try XCTUnwrap(pack.page(id: id)?.exercise?.conversation)
        for sea in [true, false] {
            let atlas = AtlasPrototypeModel()
            let initial = CountyConversationEngine.initialState(for: graph)
            guard case .advanced(let first) = CountyConversationEngine.choose(
                replyID: sea ? "castle-here" : "castle-coast", in: initial, graph: graph
            ) else { return XCTFail("Missing first reply") }
            atlas.saveConversationState(first, for: id)
            let partial = try XCTUnwrap(RockfleetMemory(atlas: atlas, pack: pack))
            XCTAssertEqual(partial.sentences.count, 1)
            XCTAssertEqual(partial.conversation.count, 2)
            XCTAssertEqual(partial.words.contains { $0.title == "farraige" }, sea)
            guard case .completed(let final) = CountyConversationEngine.choose(
                replyID: sea ? "sea-here" : "it-is-here", in: first, graph: graph
            ) else { return XCTFail("Missing second reply") }
            atlas.saveConversationState(final, for: id)
            atlas.markPageComplete(id, in: pack)
            let restored = AtlasPrototypeModel()
            let data = try JSONEncoder().encode(atlas.progressSnapshot)
            restored.restore(try JSONDecoder().decode(AppState.AtlasProgress.self, from: data))
            let memory = try XCTUnwrap(RockfleetMemory(atlas: restored, pack: pack))
            XCTAssertEqual(memory.sentences.map(\.id), sea ? ["castle-here", "sea-here"] : ["castle-coast", "it-is-here"])
            XCTAssertEqual(memory.words.map(\.title), sea ? ["caisleán", "farraige"] : ["caisleán", "cósta"])
            XCTAssertFalse(memory.sentences.contains { $0.irish.contains("teaghlach") })
            XCTAssertEqual(memory.conversation.last?.irish, sea ? "Cá bhfuil an fharraige?" : "Féach ar an gcaisleán.")
            XCTAssertTrue(restored.progress.atlasReviews.isEmpty)
        }
    }

    @MainActor
    func testRockfleetPromptsResumeWithoutAwardingReviews() throws {
        let pack = try XCTUnwrap(CountyStoryPackCatalog.pack(id: RockfleetMemory.packID))
        let atlas = AtlasPrototypeModel()
        atlas.progress.sawRockfleetBay = true
        let opening = try XCTUnwrap(RockfleetMemory(atlas: atlas, pack: pack))
        XCTAssertEqual(opening.words.map(\.title), ["farraige"])
        XCTAssertFalse(opening.foundName)
        atlas.progress.storyFoundName = true
        atlas.markPageComplete("mayo.rockfleet.arrival", in: pack)
        atlas.markPageComplete("mayo.rockfleet.household", in: pack)
        let memory = try XCTUnwrap(RockfleetMemory(atlas: atlas, pack: pack))
        let prompts = memory.prompts(after: nil)
        XCTAssertEqual(prompts.first?.irish, "farraige")
        XCTAssertEqual(prompts.filter { $0.irish == "farraige" }.count, 1)
        atlas.progress.lastRockfleetPrompt = prompts.first?.id
        let restored = AtlasPrototypeModel()
        let data = try JSONEncoder().encode(atlas.progressSnapshot)
        restored.restore(try JSONDecoder().decode(AppState.AtlasProgress.self, from: data))
        let resumed = try XCTUnwrap(RockfleetMemory(atlas: restored, pack: pack))
        let next = resumed.prompts(after: restored.progress.lastRockfleetPrompt)
        XCTAssertTrue(next.first?.question.contains("Grany Nimaly") == true)
        XCTAssertEqual(Set(next.map(\.id)), Set(prompts.map(\.id)))
        restored.recordMemoryEvent(.init(kind: .struggle, exerciseID: "mayo.rockfleet.listen-caislean", targetIDs: ["lex.caislean"]), in: pack)
        XCTAssertEqual(RockfleetMemory(atlas: restored, pack: pack)?.prompts(after: nil).first?.irish, "caisleán")
        XCTAssertTrue(restored.progress.atlasReviews.isEmpty)
        XCTAssertFalse(restored.isCountyComplete(pack.id))
        restored.clearRunRecords(for: pack)
        XCTAssertNil(restored.progress.lastRockfleetPrompt)
        XCTAssertFalse(restored.progress.storyFoundName)
        XCTAssertFalse(restored.progress.sawRockfleetBay)
    }

    @MainActor
    func testRecapOnlyListsWordsFromPractisedPages() throws {
        let pack = try XCTUnwrap(CountyStoryPackCatalog.pack(id: "mayo.grainne-1593"))
        let model = AtlasPrototypeModel()
        let pages = pack.pages(for: .learning)
        model.markPageComplete("mayo.rockfleet.speaking", in: pack)
        XCTAssertTrue(model.practisedWords(in: pack, pages: pages).isEmpty)
        model.markPageComplete("mayo.rockfleet.listen-caislean", in: pack)
        XCTAssertEqual(model.practisedWords(in: pack, pages: pages).map(\.ga), ["caisleán"])
    }

    func testMayoGuideCoversEveryReferencedClaimAndSource() throws {
        let pack = try XCTUnwrap(CountyStoryPackCatalog.pack(id: "mayo.grainne-1593"))
        let references = pack.evidenceResources
        XCTAssertEqual(
            Set(references.map(\.id)),
            Set(["evidence.rockfleet-c07", "evidence.family-c06", "evidence.pressure-c08", "evidence.release-c14", "source.sp63-170"])
        )
        let place = try XCTUnwrap(references.first { $0.id == "evidence.rockfleet-c07" }?.evidenceRecord)
        let pressure = try XCTUnwrap(references.first { $0.id == "evidence.pressure-c08" }?.evidenceRecord)
        let family = try XCTUnwrap(references.first { $0.id == "evidence.family-c06" }?.evidenceRecord)
        XCTAssertTrue(place.attributionCredit.contains("Heritage Ireland"))
        XCTAssertTrue(pressure.attributionCredit.contains("f. 204"))
        XCTAssertTrue(family.attributionCredit.contains("f. 202"))
    }

    @MainActor
    func testInterruptedCountyRestoresItsOwnPageAndMode() throws {
        let pack = try XCTUnwrap(CountyStoryPackCatalog.pack(id: "offaly.cross-of-the-scriptures"))
        let page = try XCTUnwrap(pack.pages(for: .learning).last)
        let model = AtlasPrototypeModel()
        model.progress.storyInProgress = true
        _ = model.begin(pack, mode: .learning)
        model.setActivePage(page.id, in: pack)
        model.markPageComplete(page.id, in: pack)

        let restored = AtlasPrototypeModel()
        restored.restore(model.progressSnapshot)

        XCTAssertEqual(restored.interruptedCountyPackID, pack.id)
        XCTAssertEqual(restored.mode(for: pack.id), .learning)
        XCTAssertEqual(restored.resumePageID(for: pack, mode: .learning), page.id)
        XCTAssertTrue(restored.isPageComplete(page.id, in: pack.id))

        restored.progress.storyInProgress = false
        XCTAssertNil(restored.interruptedCountyPackID, "Returning to the island must suppress automatic story reopening")
    }

    @MainActor
    func testInterruptedLegacyOrUnavailableCountyFallsBackToMayo() {
        let model = AtlasPrototypeModel()
        model.progress.storyInProgress = true
        XCTAssertEqual(model.interruptedCountyPackID, "mayo.grainne-1593")
        model.progress.activeCountyStoryID = "unavailable-county"
        XCTAssertEqual(model.interruptedCountyPackID, "mayo.grainne-1593")
    }

    func testAtlasReadsEarlierSavesWithoutOverwritingRetiredLessons() throws {
        let suite = "AtlasMigration-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        defaults.set(Data(#"{"name":"Aoife","done":[true]}"#.utf8), forKey: "turas_c1")
        XCTAssertEqual(AppState(defaults: defaults).learnerName, "Aoife")

        let previous = Data(#"""
        {"name":"Niamh","doneByChapter":{"1":[true]},"savedPersonalSubjects":["mayo"],
         "atlasProgress":{"storyInProgress":true,"storyStep":3}}
        """#.utf8)
        defaults.set(previous, forKey: "turas_progress")
        let state = AppState(defaults: defaults)
        XCTAssertEqual(state.learnerName, "Niamh")
        XCTAssertEqual(state.savedPersonalSubjects, ["mayo"])
        XCTAssertEqual(state.atlasProgress.storyStep, 3)
        state.atlasProgress.storyStep = 4

        let reopened = AppState(defaults: defaults)
        XCTAssertEqual(reopened.atlasProgress.storyStep, 4)
        XCTAssertEqual(reopened.savedPersonalSubjects, ["mayo"])
        XCTAssertEqual(defaults.data(forKey: "turas_progress"), previous)
    }

    func testAtlasProgressRoundTripsThroughSavedState() throws {
        var saved = AppState.Saved()
        saved.atlasProgress = AppState.AtlasProgress(
            hasOpenedAtlas: false,
            evidenceInspected: true,
            storyCompleted: false,
            fieldNoteVisited: true,
            returnAnswered: false,
            storyInProgress: true,
            storyStep: 2,
            storyFoundName: true
        )

        let data = try JSONEncoder().encode(saved)
        let decoded = try JSONDecoder().decode(AppState.Saved.self, from: data)

        XCTAssertEqual(decoded.atlasProgress, saved.atlasProgress)
    }

    func testOlderSavedStateDefaultsAtlasProgress() throws {
        let decoded = try JSONDecoder().decode(
            AppState.Saved.self,
            from: Data("{}".utf8)
        )

        XCTAssertEqual(decoded.atlasProgress, AppState.AtlasProgress())
    }

    @MainActor
    func testAtlasModelRestoresAndClampsStoryStep() {
        let model = AtlasPrototypeModel()
        model.restore(
            AppState.AtlasProgress(
                storyInProgress: true,
                storyStep: 99,
                storyFoundName: true
            )
        )

        XCTAssertTrue(model.progress.storyInProgress)
        XCTAssertEqual(model.progress.storyStep, 17)
        XCTAssertTrue(model.progress.storyFoundName)
    }

    @MainActor
    func testFourStepEncounterMigratesIntoEpisodeFour() {
        let model = AtlasPrototypeModel()
        model.restore(
            AppState.AtlasProgress(
                storyInProgress: true,
                storyStep: 2,
                storyFoundName: true,
                storyArcVersion: 1
            )
        )

        XCTAssertEqual(model.progress.storyStep, 11)
        XCTAssertTrue(model.progress.storyFoundName)
    }

    @MainActor
    func testSixEpisodeProgressFiltersInvalidAndDuplicateBeats() {
        let model = AtlasPrototypeModel()
        model.restore(
            AppState.AtlasProgress(
                storyInProgress: true,
                storyStep: 14,
                storyArcVersion: 2,
                completedStoryBeats: [0, 2, 2, 14, 18, -1]
            )
        )

        XCTAssertEqual(model.progress.storyStep, 14)
        XCTAssertEqual(model.progress.completedStoryBeats, [0, 2, 14])
    }

    @MainActor
    func testCompletingStoryPreservesVoyageProgressForRevisit() {
        let model = AtlasPrototypeModel()
        model.progress.storyInProgress = true
        model.progress.storyStep = 17
        model.progress.storyFoundName = true
        model.progress.completedStoryBeats = [2, 5, 8, 11, 14, 17]

        model.completeStory()

        XCTAssertTrue(model.progress.storyCompleted)
        XCTAssertFalse(model.progress.storyInProgress)
        XCTAssertEqual(model.progress.storyStep, 17)
        XCTAssertTrue(model.progress.storyFoundName)
        XCTAssertEqual(model.progress.completedStoryBeats, [2, 5, 8, 11, 14, 17])
    }

    @MainActor
    func testMayoCarriesTheApprovedTwentyHeadwords() {
        let model = AtlasPrototypeModel()

        XCTAssertEqual(
            model.carriedWords.map(\.ga),
            [
                "farraige", "bá", "long", "áit", "as",
                "caisleán", "teaghlach", "mac", "bean", "caill",
                "deartháir", "iarr", "téigh", "ainm", "mise", "tar",
                "freagair", "tabhair", "arís", "cósta",
            ]
        )
        XCTAssertEqual(Set(model.carriedWords.map(\.ga)).count, 20)
    }

    func testAtlasPresentationCatalogIsProjectedFromVersionTwoPacks() {
        XCTAssertEqual(LaunchCountyCatalog.stories.map(\.countyEn), ["Offaly", "Dublin", "Meath"])

        for story in LaunchCountyCatalog.stories {
            XCTAssertEqual(story.words.count, 20, "\(story.countyEn) must carry exactly twenty words")
            XCTAssertEqual(Set(story.words.map(\.ga)).count, 20, "\(story.countyEn) headwords must be unique")
            XCTAssertFalse(story.episodes.isEmpty)
            XCTAssertEqual(story.title, story.pack.title)
            XCTAssertEqual(story.sourceTitle, story.pack.presentation.sourceTitle)
            XCTAssertFalse(story.sourceFacts.isEmpty)
            XCTAssertEqual(story.clearance, .reviewDraft)
            XCTAssertTrue(story.pack.isReviewDraft)
            XCTAssertFalse(story.pack.isReleaseCleared)
            XCTAssertEqual(story.episodes.count, 6)
            XCTAssertFalse(story.reviewGate.isEmpty)
            XCTAssertTrue(story.tegLevel.hasPrefix("TEG"))
        }
    }

    func testVersionTwoCatalogLoadsAndValidatesAllFourCountyPacks() throws {
        XCTAssertEqual(
            CountyStoryPackCatalog.packs.map(\.id),
            [
                "mayo.grainne-1593",
                "offaly.cross-of-the-scriptures",
                "dublin.sihtric-penny",
                "meath.trim-de-lacy",
            ]
        )

        for envelope in CountyStoryPackCatalog.envelopes {
            let report = try CountyStoryPackValidator.validate(envelope)
            XCTAssertGreaterThan(report.storyMinutes, 0)
            XCTAssertGreaterThan(report.learningMinutes, 0)
            XCTAssertEqual(envelope.pack.targetWords.count, 20)
            XCTAssertEqual(Set(envelope.pack.pages.map(\.id)).count, envelope.pack.pages.count)
        }
    }

    func testPromotedCountyChapterOpeningVisualsResolve() throws {
        let expectedVisualCounts = [
            "offaly.cross-of-the-scriptures": 2,
            "dublin.sihtric-penny": 6,
            "meath.trim-de-lacy": 4,
        ]
        for (packID, expectedCount) in expectedVisualCounts {
            let pack = try XCTUnwrap(CountyStoryPackCatalog.pack(id: packID))
            let visualPages = pack.pages.filter { $0.visualResourceID != nil }
            XCTAssertEqual(
                visualPages.count,
                expectedCount,
                "\(packID) should expose \(expectedCount) chapter-opening heroes (D28)"
            )

            var videoCount = 0
            for page in visualPages {
                let visual = try XCTUnwrap(pack.visual(for: page))
                XCTAssertFalse((page.visualCaption ?? "").isEmpty)
                switch visual {
                case .image(let name):
                    XCTAssertTrue(
                        bundledStillExists(named: name),
                        "Missing bundled still \(name) for \(page.id)"
                    )
                case .video(let videoName, let fallbackName):
                    videoCount += 1
                    XCTAssertNotNil(
                        Bundle.main.url(forResource: videoName, withExtension: "mp4")
                            ?? Bundle.main.url(
                                forResource: videoName,
                                withExtension: "mp4",
                                subdirectory: "video"
                            ),
                        "Missing bundled video \(videoName)"
                    )
                    XCTAssertTrue(
                        bundledStillExists(named: fallbackName),
                        "Missing bundled fallback image \(fallbackName)"
                    )
                }
            }
            XCTAssertGreaterThan(videoCount, 0, "\(packID) should keep at least one Flow loop")
        }
    }

    private func bundledStillExists(named name: String) -> Bool {
        UIImage(named: name) != nil
    }

    func testRockfleetPackProjectsOneSequenceIntoTwoHonestModes() throws {
        let pack = try XCTUnwrap(CountyStoryPackCatalog.pack(id: "mayo.grainne-1593"))
        let envelope = try XCTUnwrap(CountyStoryPackCatalog.envelopes.first { $0.pack.id == pack.id })
        let report = try CountyStoryPackValidator.validate(envelope)

        XCTAssertEqual(pack.scope, .representativeChapter)
        XCTAssertTrue(pack.pages(for: .story).allSatisfy { $0.kind == .narrative })
        // The nine authored D27 families remain; completion and contextual
        // review containers arrive with their freeze fixtures, not this pack.
        let rockfleetFamilies: Set<CountyExerciseFamily> = [
            .listenChoose, .sentenceConstruction, .fillGap, .matching, .freeTyping,
            .readRespond, .recordCompare, .grammarDiscovery, .conversation,
        ]
        XCTAssertEqual(Set(pack.pages.compactMap(\.exercise).map(\.family)), rockfleetFamilies)
        XCTAssertGreaterThanOrEqual(pack.pages(for: .story).count, 10)
        XCTAssertGreaterThanOrEqual(pack.pages(for: .learning).count, 15)
        XCTAssertGreaterThan(report.storyMinutes, 14)
        XCTAssertGreaterThan(report.learningMinutes, 20)
        XCTAssertEqual(report.lifecycleComplete, 2)
        XCTAssertTrue(report.missingAudioIDs.isEmpty)
    }

    func testRockfleetFamilyAndReleaseKeepTheDocumentAndLaterAccountDistinct() throws {
        let pack = try XCTUnwrap(CountyStoryPackCatalog.pack(id: RockfleetMemory.packID))
        let family = try XCTUnwrap(pack.page(id: "mayo.rockfleet.kin-detail"))
        XCTAssertEqual(family.displayItems?.map(\.id), ["first-husband", "second-husband", "son", "brother"])
        let ending = try XCTUnwrap(pack.page(id: "mayo.rockfleet.story-consequence"))
        XCTAssertEqual(ending.displayItems?.map(\.id), ["draft", "release", "aftermath"])
        for suffix in ["pressure", "story-consequence", "learning-consequence"] {
            let page = try XCTUnwrap(pack.page(id: "mayo.rockfleet." + suffix))
            let account = try XCTUnwrap(pack.evidenceResources(for: page).first { $0.id == "evidence.release-c14" }?.evidenceRecord)
            XCTAssertEqual(account.evidenceKind, .secondarySynthesis)
            XCTAssertEqual(account.citations.count, 2)
            XCTAssertTrue(page.visualCaption?.contains("Generated illustration") == true)
        }
    }

    func testRockfleetStoryCarriesAuthoredVisualPacingInThePack() throws {
        let pack = try XCTUnwrap(CountyStoryPackCatalog.pack(id: "mayo.grainne-1593"))
        let storyPages = pack.pages(for: .story)
        let presentations = storyPages.compactMap(\.presentation)

        XCTAssertEqual(storyPages.count, 10)
        XCTAssertEqual(presentations.count, storyPages.count)
        XCTAssertEqual(Set(presentations).count, storyPages.count, "Every Rockfleet story beat should change composition")
        XCTAssertTrue(storyPages.allSatisfy { !($0.advanceLabel ?? "").isEmpty })
        XCTAssertFalse(storyPages.contains { $0.id == "mayo.rockfleet.learning-consequence" })

        for page in storyPages where page.visualResourceID != nil {
            let resource = pack.resources.first { $0.id == page.visualResourceID }
            XCTAssertTrue(resource?.kind == .image || resource?.kind == .video)
            XCTAssertTrue(page.resourceIDs.contains(page.visualResourceID!))
            XCTAssertFalse((page.visualCaption ?? "").isEmpty)
            if resource?.kind == .video {
                let visual = try XCTUnwrap(pack.visual(for: page))
                guard case .video(let videoName, let fallbackName) = visual else {
                    return XCTFail("\(page.id) should resolve as video with fallback")
                }
                XCTAssertEqual(videoName, "video.mayo-rockfleet-sea-surge")
                XCTAssertEqual(fallbackName, "mayo-rockfleet-sea-surge")
            }
        }
    }

    func testCountyChoicesDoNotRewardGuessingByLength() throws {
        let exercises = CountyStoryPackCatalog.envelopes.flatMap { $0.pack.pages.compactMap(\.exercise) }
        let choices = exercises.filter { $0.options.count == 3 }
        XCTAssertFalse(choices.isEmpty)
        var longest = 0
        var shortest = 0
        for choice in choices {
            let correct = try XCTUnwrap(choice.options.first(where: \.isCorrect))
            let other = choice.options.filter { !$0.isCorrect }.map { $0.text.count }
            if other.allSatisfy({ $0 < correct.text.count }) { longest += 1 }
            if other.allSatisfy({ $0 > correct.text.count }) { shortest += 1 }
        }
        // A length-only shortcut should do no better than a random pick.
        XCTAssertLessThanOrEqual(longest * 3, choices.count)
        XCTAssertLessThanOrEqual(shortest * 3, choices.count)
        for exercise in exercises where exercise.family == .listenChoose {
            let audio = try XCTUnwrap(exercise.audioText)
            XCTAssertNotNil(SpeechService.bundledURL(for: audio), audio)
        }
    }

    func testRockfleetCoastSentenceLeadsToHouseholdRecall() throws {
        let pack = try XCTUnwrap(CountyStoryPackCatalog.pack(id: RockfleetMemory.packID))
        func page(_ id: String) throws -> CountyStoryPage {
            try XCTUnwrap(pack.page(id: "mayo.rockfleet." + id))
        }
        let coast = try page("listen-build-together")
        let build = try XCTUnwrap(coast.exercise)
        let spoken = try XCTUnwrap(page("speaking").exercise)
        XCTAssertEqual(build.answer, "Tá an caisleán ar an gcósta.")
        XCTAssertEqual(build.audioText, build.answer)
        XCTAssertEqual(spoken.audioText, build.answer)
        XCTAssertEqual(spoken.translation, build.translation)
        XCTAssertEqual(build.translation, "The castle is on the coast.")
        XCTAssertEqual(build.lexemeIDs, ["lex.caislean"])
        XCTAssertEqual(spoken.lexemeIDs, build.lexemeIDs)
        let here = try XCTUnwrap(page("type-castle").exercise)
        XCTAssertEqual(coast.displayItems?.first?.title, here.answer)
        let household = try XCTUnwrap(page("build-household").exercise)
        let comparison = try XCTUnwrap(page("grammar-pattern").exercise)
        let discovery = try XCTUnwrap(comparison.discovery)
        XCTAssertEqual(comparison.modelText, here.answer + "\n" + household.answer)
        XCTAssertEqual(discovery.workedCases.map(\.irish), [here.answer, household.answer])
        XCTAssertEqual(discovery.workedCases.map(\.highlight), ["caisleán", "teaghlach"])
        XCTAssertEqual(discovery.produceAnswer, household.answer)
        XCTAssertEqual(try page("fill-gap").exercise?.modelText, here.answer)
        XCTAssertEqual(try page("delayed-retrieval").exercise?.answer, household.answer)
        XCTAssertTrue(try page("learning-consequence").displayItems?.isEmpty ?? true)
    }

    func testRockfleetBundledAudioReferencesExist() throws {
        let pack = try XCTUnwrap(CountyStoryPackCatalog.pack(id: "mayo.grainne-1593"))
        let audio = pack.resources.filter { $0.kind == .audio && $0.status == "bundled" }

        XCTAssertFalse(audio.isEmpty)
        for resource in audio {
            XCTAssertNotNil(
                SpeechService.bundledURL(for: resource.value),
                "Missing bundled audio for \(resource.value)"
            )
        }
    }

    @MainActor
    func testModeSwitchKeepsSharedProgressAndMovesToNextIncompletePage() throws {
        let pack = try XCTUnwrap(CountyStoryPackCatalog.pack(id: "mayo.grainne-1593"))
        let model = AtlasPrototypeModel()
        let firstStory = try XCTUnwrap(model.begin(pack, mode: .story))

        XCTAssertEqual(firstStory, "mayo.rockfleet.arrival")
        model.markPageComplete(firstStory, in: pack)
        let learningPage = try XCTUnwrap(model.switchMode(in: pack, to: .learning))

        XCTAssertEqual(learningPage, "mayo.rockfleet.listen-caislean")
        XCTAssertTrue(model.isPageComplete("mayo.rockfleet.arrival", in: pack.id))
        XCTAssertEqual(model.mode(for: pack.id), .learning)
    }

    @MainActor
    func testStablePageResumeRoundTripsExactly() throws {
        let pack = try XCTUnwrap(CountyStoryPackCatalog.pack(id: "mayo.grainne-1593"))
        let pageID = "mayo.rockfleet.build-household"
        let model = AtlasPrototypeModel()
        _ = model.begin(pack, mode: .learning)
        model.setActivePage(pageID, in: pack)
        model.markPageComplete("mayo.rockfleet.arrival", in: pack)

        let restored = AtlasPrototypeModel()
        restored.restore(model.progressSnapshot)

        XCTAssertEqual(restored.mode(for: pack.id), .learning)
        XCTAssertEqual(restored.resumePageID(for: pack, mode: .learning), pageID)
        XCTAssertTrue(restored.isPageComplete("mayo.rockfleet.arrival", in: pack.id))
    }

    @MainActor
    func testLegacyMayoBeatProgressMigratesToStableRockfleetPages() throws {
        let pack = try XCTUnwrap(CountyStoryPackCatalog.pack(id: "mayo.grainne-1593"))
        let model = AtlasPrototypeModel()
        model.restore(
            AppState.AtlasProgress(
                storyInProgress: true,
                storyStep: 5,
                storyArcVersion: 2,
                completedStoryBeats: [3, 5]
            )
        )

        XCTAssertTrue(model.isPageComplete("mayo.rockfleet.arrival", in: pack.id))
        XCTAssertTrue(model.isPageComplete("mayo.rockfleet.listen-caislean", in: pack.id))
        XCTAssertEqual(model.progress.activeCountyPageIDs[pack.id], "mayo.rockfleet.listen-caislean")
        XCTAssertEqual(model.progress.countyPackVersions[pack.id], pack.revision)
        XCTAssertEqual(model.progress.completedStoryBeats, [3, 5], "Legacy evidence must remain intact")
    }

    @MainActor
    func testRepresentativeChapterCannotAwardMayoGoldOrWords() throws {
        let pack = try XCTUnwrap(CountyStoryPackCatalog.pack(id: "mayo.grainne-1593"))
        let model = AtlasPrototypeModel()
        for id in pack.completion.learningPageIDs { model.markPageComplete(id, in: pack) }

        model.finish(pack, mode: .learning)

        XCTAssertFalse(model.progress.completedCountyStoryIDs.contains(pack.id))
        XCTAssertFalse(model.progress.storyReadCountyIDs.contains(pack.id))
        XCTAssertTrue(model.progress.atlasReviews.keys.filter { $0.hasPrefix(pack.id) }.isEmpty)
    }

    func testCountyPackEnvelopeRoundTripsAndPassesOfflineValidation() throws {
        let envelope = try XCTUnwrap(
            CountyStoryPackCatalog.envelopes.first {
                $0.pack.id == "offaly.cross-of-the-scriptures"
            }
        )
        let data = try JSONEncoder().encode(envelope)
        let decoded = try JSONDecoder().decode(CountyStoryPackEnvelope.self, from: data)

        XCTAssertNoThrow(try CountyStoryPackStore.validate(data: data))
        XCTAssertEqual(decoded.pack.id, envelope.pack.id)
        XCTAssertEqual(decoded.pack.targetWords.count, 20)
        XCTAssertEqual(decoded.pack.pages.count, 68)
        XCTAssertTrue(decoded.pack.isReviewDraft)
    }

    func testPhaseThreeProgressRoundTripsWithoutLosingCountyState() throws {
        let review = AppState.AtlasReviewProgress(
            due: Date(timeIntervalSince1970: 1_800_000_000),
            stability: 3.5,
            difficulty: 4.2,
            reps: 2,
            lapses: 1
        )
        let progress = AppState.AtlasProgress(
            storyCompleted: true,
            activeCountyStoryID: "dublin.sihtric-penny",
            completedCountyStoryIDs: ["mayo.grainne-1593", "offaly.cross-of-the-scriptures"],
            countyStorySteps: ["dublin.sihtric-penny": 5],
            completedCountyStoryBeats: ["dublin.sihtric-penny": [0, 1, 2]],
            countyStoryModes: ["mayo.grainne-1593": "learning"],
            activeCountyPageIDs: ["mayo.grainne-1593": "mayo.rockfleet.household"],
            completedCountyPageIDs: ["mayo.grainne-1593": ["mayo.rockfleet.arrival"]],
            storyReadCountyIDs: ["mayo.grainne-1593"],
            countyPackVersions: ["mayo.grainne-1593": 3],
            inspectedEvidenceIDs: ["offaly.cross-of-the-scriptures"],
            madeArtifactIDs: ["offaly.cross-of-the-scriptures"],
            atlasReviews: ["review": review],
            calendarDaysVisited: ["2026-07-14"]
        )

        let data = try JSONEncoder().encode(progress)
        let decoded = try JSONDecoder().decode(AppState.AtlasProgress.self, from: data)

        XCTAssertEqual(decoded, progress)
    }

    @MainActor
    func testReviewDraftCannotAwardGoldArtifactOrReviews() throws {
        let model = AtlasPrototypeModel()
        let story = try XCTUnwrap(
            LaunchCountyCatalog.story(id: "offaly.cross-of-the-scriptures")
        )

        XCTAssertEqual(story.clearance, .reviewDraft)
        model.completeCountyStory(story)

        XCTAssertFalse(model.isCountyComplete(story.id))
        XCTAssertFalse(model.hasInspectedEvidence(story.id))
        XCTAssertFalse(model.progress.madeArtifactIDs.contains(story.id))
        XCTAssertTrue(model.reviewCandidates().filter { $0.storyID == story.id }.isEmpty)
        XCTAssertTrue(model.progress.atlasReviews.keys.filter { $0.hasPrefix(story.id) }.isEmpty)
    }

    @MainActor
    func testReviewRecoveryReturnsSoonerThanCleanRecall() throws {
        let model = AtlasPrototypeModel()
        let story = try XCTUnwrap(LaunchCountyCatalog.story(id: "dublin.sihtric-penny"))
        let candidate = AtlasReviewCandidate(
            storyID: story.id,
            county: story.countyEn,
            word: try XCTUnwrap(story.words.first)
        )
        let now = Date(timeIntervalSince1970: 1_800_000_000)

        model.completeReview(candidate, struggled: true, now: now)
        let recovery = try XCTUnwrap(model.progress.atlasReviews[candidate.id])
        XCTAssertEqual(recovery.lapses, 1)
        XCTAssertEqual(Calendar.current.dateComponents([.day], from: now, to: recovery.due).day, 1)

        model.completeReview(candidate, struggled: false, now: recovery.due)
        let clean = try XCTUnwrap(model.progress.atlasReviews[candidate.id])
        XCTAssertGreaterThan(clean.stability, recovery.stability)
        XCTAssertGreaterThan(clean.due, recovery.due)
    }

    @MainActor
    func testChapterEndGraduationCarriesLifecycleCompleteWordsWithoutPrematureCountyGold() throws {
        let basePack = try XCTUnwrap(CountyStoryPackCatalog.pack(id: "offaly.cross-of-the-scriptures"))
        var chapters = basePack.chapters
        // Clear only Chapters 1–2 while pack-level review gates remain open (D39).
        for idx in 0..<min(2, chapters.count) {
            chapters[idx].reviewGates = [
                CountyReviewGate(id: "ch.\(idx).cleared", title: "Chapter cleared", status: "complete"),
            ]
        }
        let chapterClearedPack = CountyStoryPack(
            id: basePack.id,
            revision: basePack.revision,
            scope: basePack.scope,
            title: basePack.title,
            presentation: basePack.presentation,
            targetWords: basePack.targetWords,
            resources: basePack.resources,
            reviewGates: basePack.reviewGates,
            chapters: chapters,
            completion: basePack.completion,
            lifecycle: basePack.lifecycle,
            enforceLearningQuality: basePack.enforceLearningQuality
        )

        let model = AtlasPrototypeModel()
        _ = model.begin(chapterClearedPack, mode: .learning)
        let firstTwoPageIDs = chapters.prefix(2).flatMap { $0.pages.map(\.id) }
        for pageID in firstTwoPageIDs {
            model.markPageComplete(pageID, in: chapterClearedPack)
        }

        let graduated = model.graduatedWords(for: chapterClearedPack)
        XCTAssertFalse(graduated.isEmpty, "Completed lifecycles in cleared chapters must graduate at chapter end")
        XCTAssertLessThan(graduated.count, 20, "Only lifecycle-complete words from cleared chapters may graduate")
        XCTAssertFalse(model.isCountyComplete(chapterClearedPack.id), "County gold stays reserved for all 20 words")
        XCTAssertFalse(model.progress.madeArtifactIDs.contains(chapterClearedPack.id))
        for word in graduated {
            XCTAssertNotNil(model.progress.atlasReviews["\(chapterClearedPack.id)|\(word.ga)"])
        }

        // Verify D39 chapter-graduated words survive Codable persistence across app restarts.
        let encoded = try JSONEncoder().encode(model.progress)
        let decoded = try JSONDecoder().decode(AppState.AtlasProgress.self, from: encoded)
        XCTAssertEqual(decoded.graduatedCountyWords, model.progress.graduatedCountyWords)
        let restoredModel = AtlasPrototypeModel()
        restoredModel.restore(decoded)
        XCTAssertEqual(
            restoredModel.graduatedWords(for: chapterClearedPack).map(\.ga),
            graduated.map(\.ga),
            "Chapter-graduated words must persist across encode/decode cycles"
        )
    }

    @MainActor
    func testReviewTierAdaptsAcrossStabilityThresholds() {
        XCTAssertEqual(AtlasReviewTier.tier(for: nil), .recognition)
        XCTAssertEqual(
            AtlasReviewTier.tier(for: .init(stability: 2.5, difficulty: 5, reps: 0, lapses: 0)),
            .recognition,
            "First return (reps == 0) always starts with recognition"
        )
        XCTAssertEqual(
            AtlasReviewTier.tier(for: .init(stability: 1.2, difficulty: 5, reps: 1, lapses: 1)),
            .recognition
        )
        XCTAssertEqual(
            AtlasReviewTier.tier(for: .init(stability: 2.4, difficulty: 4.5, reps: 1, lapses: 0), hasPhraseFrame: true),
            .phraseFrame
        )
        XCTAssertEqual(
            AtlasReviewTier.tier(for: .init(stability: 2.4, difficulty: 4.5, reps: 1, lapses: 0), hasPhraseFrame: false),
            .typedRecall
        )
        XCTAssertEqual(
            AtlasReviewTier.tier(for: .init(stability: 4.5, difficulty: 4.0, reps: 3, lapses: 0)),
            .typedRecall
        )
    }
}

/// D27: the activity layers, the legacy-vocabulary migration, and the commit model.
final class CountyExerciseFamilyLayerTests: XCTestCase {
    func testLegacyFamiliesMigrateDeterministically() {
        XCTAssertEqual(CountyExerciseFamily.migratingLegacyRawValue("listenIdentify"), .listenChoose)
        XCTAssertEqual(CountyExerciseFamily.migratingLegacyRawValue("comprehension"), .readRespond)
        XCTAssertEqual(CountyExerciseFamily.migratingLegacyRawValue("speaking"), .recordCompare)
        // Absorbed as authored uses rather than surviving as families.
        XCTAssertEqual(CountyExerciseFamily.migratingLegacyRawValue("sequencing"), .sentenceConstruction)
        XCTAssertEqual(CountyExerciseFamily.migratingLegacyRawValue("listenBuildSentence"), .sentenceConstruction)
        XCTAssertEqual(CountyExerciseFamily.migratingLegacyRawValue("delayedRetrieval"), .freeTyping)
        // Dialogue and roleplay are one container.
        XCTAssertEqual(CountyExerciseFamily.migratingLegacyRawValue("dialogue"), .conversation)
        XCTAssertNil(CountyExerciseFamily.migratingLegacyRawValue("mascotCheer"))
    }

    func testLegacyRawValueDecodesThroughTheMigration() throws {
        let decoded = try JSONDecoder().decode(
            [CountyExerciseFamily].self,
            from: Data(#"["listenIdentify","sequencing","dialogue"]"#.utf8)
        )
        XCTAssertEqual(decoded, [.listenChoose, .sentenceConstruction, .conversation])
    }

    func testUnknownFamilyIsRejectedRatherThanDefaulted() {
        XCTAssertThrowsError(
            try JSONDecoder().decode(
                [CountyExerciseFamily].self,
                from: Data(#"["hearts"]"#.utf8)
            )
        )
    }

    func testContainersAreDeclaredAndProductionLoadIsHonest() {
        let containers = CountyExerciseFamily.allCases.filter(\.isContainer)
        XCTAssertEqual(containers, [.conversation, .completion, .contextualReview])
        // Conversation and mistake review carry real production load even though
        // they are not families; completion states capabilities only.
        XCTAssertTrue(CountyExerciseFamily.conversation.isActiveProduction)
        XCTAssertTrue(CountyExerciseFamily.contextualReview.isActiveProduction)
        XCTAssertFalse(CountyExerciseFamily.completion.isActiveProduction)
        XCTAssertEqual(CountyExerciseFamily.allCases.filter { !$0.isContainer }.count, 8)
    }

    func testOnlySingleChoiceFamiliesCheckOnSelection() {
        XCTAssertTrue(CountyExerciseFamily.listenChoose.checksOnSelection)
        XCTAssertTrue(CountyExerciseFamily.readRespond.checksOnSelection)
        // Multi-part responses stay editable until an explicit Check.
        XCTAssertFalse(CountyExerciseFamily.sentenceConstruction.checksOnSelection)
        XCTAssertFalse(CountyExerciseFamily.matching.checksOnSelection)
        XCTAssertFalse(CountyExerciseFamily.freeTyping.checksOnSelection)
        XCTAssertFalse(CountyExerciseFamily.conversation.checksOnSelection)
    }
}
