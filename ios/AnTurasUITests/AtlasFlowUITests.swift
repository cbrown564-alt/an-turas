import XCTest
import UIKit

final class AtlasFlowUITests: XCTestCase {
    func testOpeningLaunchPerformance() {
        let app = XCUIApplication()
        app.launchArguments = ["--first-run", "--transient-test-state"]
        let options = XCTMeasureOptions()
        options.iterationCount = 3
        measure(metrics: [XCTApplicationLaunchMetric(waitUntilResponsive: true)], options: options) {
            app.launch()
        }
        XCTAssertTrue(app.buttons["Follow Gráinne"].waitForExistence(timeout: 6))
    }

    func testAudioBackgroundAndReplay() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--first-run", "--transient-test-state"]
        app.launch()
        let listen = app.buttons["opening-sound"]
        XCTAssertTrue(listen.waitForExistence(timeout: 6))
        listen.tap()
        XCTAssertTrue(app.buttons["opening-slow"].waitForExistence(timeout: 5))
        XCUIDevice.shared.press(.home)
        XCTAssertTrue(app.wait(for: .runningBackground, timeout: 6))
        app.activate()
        let slow = app.buttons["opening-slow"]
        XCTAssertTrue(slow.waitForExistence(timeout: 5))
        slow.tap()
        assertPlayed(slow)
        keepScreenshot(named: "Replay after background", from: app)
    }

    func testCountyListeningRequiresPlayback() {
        continueAfterFailure = false
        let app = XCUIApplication()
        let lines = [
            ("dublin.sihtric-penny", "dublin.port-before-mint.hear-port", "A city and settlement are at the dark pool; a ship is on the river."),
            ("dublin.sihtric-penny", "dublin.first-penny.hear-coin-movement", "The design came. The penny went from the mint."),
            ("meath.trim-de-lacy", "meath.before-the-grant.hear-existing-place", "The old land has a name and a settlement is there."),
            ("meath.trim-de-lacy", "meath.first-fortification.hear-fortification", "People live in the house. Stand in the castle."),
            ("offaly.cross-of-the-scriptures", "offaly.river-road.hear-river", "A river, boat and road are here."),
            ("offaly.cross-of-the-scriptures", "offaly.carved-cross.hear-looking", "Stand here and look at the stone cross.")
        ]
        for (index, line) in lines.enumerated() {
            let (pack, page, answer) = line
            app.launchArguments = ["--county-pack", pack, "--mode", "learning", "--page", page,
                                   "--fresh-county-pack", "--transient-test-state", "--appearance",
                                   index.isMultiple(of: 2) ? "light" : "dark"]
            app.launch()
            let choice = app.buttons[answer]
            XCTAssertTrue(choice.waitForExistence(timeout: 6), page)
            XCTAssertFalse(choice.isEnabled, page)
            XCTAssertFalse(app.buttons["Show a hint"].exists)
            XCTAssertFalse(app.buttons["Continue"].isEnabled)
            if index == 0 {
                XCTAssertFalse(app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'linn dubh'")).firstMatch.exists)
            }
            keepScreenshot(named: "Listen before \(index)", from: app)
            tapButton(index.isMultiple(of: 2) ? "Listen" : "Play slowly", in: app)
            XCTAssertTrue(choice.isEnabled, page)
            tapButton(answer, in: app)
            XCTAssertTrue(app.buttons["Continue"].isEnabled, page)
            XCTAssertTrue(app.staticTexts[answer].exists, page)
            keepScreenshot(named: "Listen after \(index)", from: app)
        }
    }

    func testRockfleetMenuAndDossier() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--mayo-dossier", "--transient-test-state", "--appearance", "light"]
        app.launch()
        XCTAssertTrue(app.staticTexts["Irish at Rockfleet"].waitForExistence(timeout: 6))
        XCTAssertFalse(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Listen: Maigh Eo'")).firstMatch.exists)
        keepScreenshot(named: "Dossier", from: app)
        app.swipeUp()
        tapButton("Hear teaghlach, family / household", in: app)
        assertPlayed(app.buttons["Hear teaghlach, family / household"])
        keepScreenshot(named: "Dossier Irish", from: app)
        let petition = app.buttons.matching(NSPredicate(format: "label CONTAINS 'f. 204'")).firstMatch
        XCTAssertTrue(petition.waitForExistence(timeout: 5))
        if !petition.isHittable { app.swipeDown() }
        petition.tap()
        XCTAssertTrue(app.staticTexts["What Gráinne asked for"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["See the July 1593 questions"].exists)
        keepScreenshot(named: "Petition", from: app)
        app.navigationBars.buttons.firstMatch.tap()
        tapButton("Open the Rockfleet chapter", in: app)
        let mode = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Learning mode'")).firstMatch
        XCTAssertTrue(mode.waitForExistence(timeout: 5))
        if !mode.isHittable { app.swipeUp() }
        keepScreenshot(named: "Rockfleet modes", from: app)
        mode.tap()
        tapButton("Follow the tide", in: app)
        tapButton("Chapter menu", in: app)
        let learning = app.buttons.matching(NSPredicate(format: "label CONTAINS '1 of 20 pages complete'")).firstMatch
        XCTAssertTrue(learning.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["What’s the Irish for castle?"].value as? String == "Optional, Practice")
        keepScreenshot(named: "Learning pages", from: app)
    }

    func testFirstListeningTaskAccessibilityInBothAppearances() throws {
        for appearance in ["light", "dark"] {
            let app = XCUIApplication()
            app.launchArguments = [
                "--county-pack", "mayo.grainne-1593", "--fresh-county-pack",
                "--mode", "learning", "--page", "mayo.rockfleet.listen-caislean",
                "--transient-test-state", "--appearance", appearance,
            ]
            app.launch()
            XCTAssertTrue(app.buttons["Listen"].waitForExistence(timeout: 5))
            // XCTest includes the text inside a SwiftUI button in app.staticTexts.
            // A separate caption beside that button would add a second reading stop.
            let listen = app.buttons["Listen"]
            XCTAssertEqual(app.buttons.matching(identifier: "Listen").count, 1)
            XCTAssertEqual(listen.buttons.count, 0)
            XCTAssertEqual(app.staticTexts.matching(identifier: "Listen").count,
                           listen.staticTexts.matching(identifier: "Listen").count)
            try app.performAccessibilityAudit(for: [.contrast, .hitRegion, .textClipped])
            keepScreenshot(named: "First listening task — \(appearance)", from: app)
            let slow = app.buttons["Play slowly"]
            XCTAssertGreaterThanOrEqual(listen.frame.height, 44)
            XCTAssertGreaterThanOrEqual(slow.frame.height, 44)
            XCTAssertFalse(listen.frame.intersects(slow.frame))
            XCTAssertFalse(app.buttons["castle"].isEnabled)
            slow.tap()
            XCTAssertTrue(app.buttons["Listen again"].waitForExistence(timeout: 3))
            XCTAssertTrue(app.buttons["castle"].isEnabled)
            let replay = app.buttons["Listen again"]
            // The caption and disc must both activate the same button.
            replay.coordinate(withNormalizedOffset: CGVector(dx: 0.8, dy: 0.5)).tap()
            XCTAssertTrue(app.buttons["Play slowly"].isEnabled)
        }
    }

    func testFirstRunOffersVisibleStartInBothAppearances() throws {
        for appearance in ["light", "dark"] {
            let app = XCUIApplication()
            app.launchArguments = ["--first-run", "--transient-test-state", "--appearance", appearance]
            app.launch()
            XCTAssertTrue(app.buttons["Follow Gráinne"].waitForExistence(timeout: 6))
            XCTAssertTrue(app.buttons["Follow Gráinne"].isHittable)
            XCTAssertTrue(app.buttons["opening-sound"].isEnabled)
            XCTAssertFalse(app.buttons["opening-slow"].exists)
            keepScreenshot(named: "Portrait " + appearance, from: app)
            tapButton("opening-sound", in: app)
            assertPlayed(app.buttons["opening-sound"])
            XCTAssertEqual(app.buttons["opening-slow"].label, "Play Gráinne Ní Mháille slowly")
            tapButton("opening-slow", in: app)
            assertPlayed(app.buttons["opening-slow"])
            try app.performAccessibilityAudit(for: [.hitRegion, .textClipped])
            keepScreenshot(named: "Portrait replay " + appearance, from: app)
            tapButton("Follow Gráinne", in: app)
            XCTAssertTrue(app.buttons["Explore Mayo"].waitForExistence(timeout: 3))
            XCTAssertTrue(app.buttons["Explore Mayo"].isHittable)
            keepScreenshot(named: "Ireland " + appearance, from: app)
            tapButton("Explore Mayo on the island map", in: app)
            XCTAssertTrue(app.buttons["Learn Irish at Rockfleet"].waitForExistence(timeout: 3))
            XCTAssertTrue(app.buttons["Read the story without exercises"].isHittable)
            XCTAssertFalse(app.buttons["opening-slow"].exists)
            keepScreenshot(named: "Bay " + appearance, from: app)
            tapButton("opening-sound", in: app)
            assertPlayed(app.buttons["opening-sound"])
            XCTAssertEqual(app.buttons["opening-slow"].label, "Play farraige slowly")
            tapButton("opening-slow", in: app)
            assertPlayed(app.buttons["opening-slow"])
            keepScreenshot(named: "Bay replay " + appearance, from: app)
            tapButton("Back to Ireland", in: app)
            tapButton("Back to Gráinne", in: app)
            XCTAssertTrue(app.buttons["Follow Gráinne"].waitForExistence(timeout: 3))
        }
    }

    func testOpeningConnectsGrainneToFirstIrishAndRecoversInBothAppearances() throws {
        for appearance in ["light", "dark"] {
            let app = XCUIApplication()
            app.launchArguments = ["--first-run", "--transient-test-state", "--appearance", appearance]
            app.launch()
            tapButton("Follow Gráinne", in: app)
            tapButton("Explore Mayo", in: app)
            let learn = app.buttons["Learn Irish at Rockfleet"]
            XCTAssertTrue(learn.waitForExistence(timeout: 3))
            XCTAssertTrue(learn.isHittable)
            learn.tap()
            XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "At Rockfleet, a boat could come close")).firstMatch.waitForExistence(timeout: 3))
            keepScreenshot(named: "Gráinne’s shore — \(appearance)", from: app)
            let evidence = app.buttons["Where is Rockfleet?"]
            XCTAssertTrue(evidence.waitForExistence(timeout: 3))
            // A scroll child can report hittable beneath the fixed bottom action.
            for _ in 0..<5 where evidence.frame.maxY > app.frame.maxY - 130 { app.swipeUp() }
            XCTAssertTrue(evidence.isHittable)
            evidence.tap()
            XCTAssertTrue(app.navigationBars["Source guide"].waitForExistence(timeout: 3))
            XCTAssertTrue(app.staticTexts["Rockfleet at the water’s edge"].exists)
            XCTAssertTrue(app.staticTexts["Heritage Ireland · Rockfleet Castle, County Mayo"].exists)
            keepScreenshot(named: "Place evidence — \(appearance)", from: app)
            tapButton("See the July 1593 questions", in: app)
            XCTAssertTrue(app.staticTexts["The July 1593 questions and answers"].waitForExistence(timeout: 3))
            app.navigationBars.buttons.element(boundBy: 0).tap()
            XCTAssertTrue(app.staticTexts["Rockfleet at the water’s edge"].waitForExistence(timeout: 3))
            app.navigationBars.buttons.element(boundBy: 0).tap()
            XCTAssertTrue(app.buttons["Follow the tide"].waitForExistence(timeout: 3))
            tapButton("Follow the tide", in: app)
            XCTAssertTrue(app.staticTexts["Rockfleet · the stronghold"].waitForExistence(timeout: 3))
            XCTAssertFalse(app.staticTexts["Caisleán · castle"].exists, "The first sound should be a discovery rather than an exposed answer")
            tapButton("Listen", in: app)
            XCTAssertTrue(app.buttons["Listen again"].waitForExistence(timeout: 3))
            tapButton("Listen again", in: app)
            tapChoice("ship", in: app)
            XCTAssertFalse(app.buttons["Continue"].isEnabled)
            tapChoice("castle", in: app)
            XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "Caisleán means castle. Boats could")).firstMatch.waitForExistence(timeout: 3))
            XCTAssertTrue(waitForPrimaryBar("Continue", in: app).isHittable)
            keepScreenshot(named: "First Irish discovery — \(appearance)", from: app)
            finishExercise(in: app)
            XCTAssertTrue(app.staticTexts["Gráinne’s household"].waitForExistence(timeout: 3))
        }
    }

    func testFirstRunStartRemainsReachableAtLargestTextSize() {
        let app = XCUIApplication()
        app.launchArguments = [
            "--first-run", "--transient-test-state",
            "-UIPreferredContentSizeCategoryName", UIContentSizeCategory.accessibilityExtraExtraExtraLarge.rawValue,
        ]
        app.launch()
        XCTAssertTrue(app.buttons["Follow Gráinne"].waitForExistence(timeout: 6))
        keepScreenshot(named: "Opening largest text", from: app)
        tapButton("Follow Gráinne", in: app)
        tapButton("Explore Mayo", in: app)
        tapButton("Learn Irish at Rockfleet", in: app)
        XCTAssertTrue(app.buttons["Follow the tide"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["Follow the tide"].isHittable)
        app.buttons["Follow the tide"].tap()
        // At AX5 a button behind the disabled footer may report a partial hit region.
        let listen = app.buttons["Listen"]
        let bar = app.buttons["Continue"]
        XCTAssertTrue(listen.waitForExistence(timeout: 5))
        XCTAssertTrue(bar.waitForExistence(timeout: 5))
        for _ in 0..<5 where listen.frame.maxY > bar.frame.minY || !listen.isHittable {
            app.swipeUp(velocity: .slow)
        }
        XCTAssertTrue(listen.isHittable)
        keepScreenshot(named: "Listening largest text", from: app)
        listen.tap()
        XCTAssertTrue(app.buttons["Listen again"].waitForExistence(timeout: 3))
        let correct = app.buttons["castle"]
        XCTAssertTrue(correct.waitForExistence(timeout: 3))
        XCTAssertTrue(correct.isEnabled, "Playback must unlock the answers")
        for _ in 0..<8 where !correct.isHittable || correct.frame.maxY > bar.frame.minY { app.swipeUp() }
        XCTAssertTrue(correct.isHittable)
        correct.tap()
        XCTAssertTrue(waitForPrimaryBar("Continue", in: app).isHittable)
        let feedback = app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "Caisleán means castle. Boats could")).firstMatch
        XCTAssertTrue(feedback.waitForExistence(timeout: 3))
        let visibleFeedback = NSPredicate { _, _ in
            feedback.frame.maxY <= app.buttons["Continue"].frame.minY && feedback.isHittable
        }
        XCTAssertEqual(XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: visibleFeedback, object: feedback)], timeout: 3), .completed)
        keepScreenshot(named: "First answer — largest text", from: app)
    }

    func testManuscriptAtLargestText() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593", "--mode", "learning",
            "--page", "mayo.rockfleet.record-detail", "--fresh-county-pack", "--transient-test-state",
            "-UIPreferredContentSizeCategoryName", UIContentSizeCategory.accessibilityExtraExtraExtraLarge.rawValue,
        ]
        app.launch()
        tapButton("Reveal her name", in: app)
        let image = app.buttons["county-visual-mayo.rockfleet.record-detail"]
        XCTAssertTrue(app.buttons["Show the page"].waitForExistence(timeout: 5))
        XCTAssertTrue(image.isHittable)
        XCTAssertTrue(image.label.contains("highlighted"))
        keepScreenshot(named: "Manuscript largest text", from: app)
        tapButton("opening-sound", in: app)
        assertPlayed(app.buttons["opening-sound"])
        let source = app.buttons["About the July questions"]
        for _ in 0..<4 where source.frame.maxY > app.frame.maxY - 136 { app.swipeUp() }
        keepScreenshot(named: "Source link largest text", from: app)
        tapButton("About the July questions", in: app)
        XCTAssertTrue(app.navigationBars["Source guide"].waitForExistence(timeout: 5))
    }

    func testManuscriptInspectionAndReturnAtLargestText() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593", "--mode", "learning",
            "--page", "mayo.rockfleet.record-detail", "--fresh-county-pack",
            "--transient-test-state", "--appearance", "dark",
            "-UIPreferredContentSizeCategoryName", UIContentSizeCategory.accessibilityExtraExtraExtraLarge.rawValue
        ]
        app.launch()
        tapButton("Reveal her name", in: app)
        tapButton("About the July questions", in: app)
        tapButton("See the July 1593 questions", in: app)
        tapButton("Enlarge the manuscript", in: app)
        let scale = app.staticTexts["Manuscript zoom"]
        XCTAssertTrue(scale.waitForExistence(timeout: 4))
        let previous = scale.value as? String
        tapButton("Zoom in", in: app)
        XCTAssertNotEqual(scale.value as? String, previous)
        tapButton("Zoom out", in: app)
        XCTAssertEqual(scale.value as? String, previous)
        tapButton("Done", in: app)
        let highlight = app.switches["Highlight Gráinne’s name"].firstMatch
        XCTAssertTrue(highlight.waitForExistence(timeout: 4))
        for _ in 0..<5 where !highlight.isHittable { app.swipeUp() }
        let initial = highlight.value as? String
        highlight.tap()
        XCTAssertNotEqual(highlight.value as? String, initial)
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.staticTexts["The questions and answers"].waitForExistence(timeout: 4))
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.buttons["Show the page"].waitForExistence(timeout: 4))
    }

    func testPartialRockfleetMemoryAtLargestTextSize() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593", "--fresh-county-pack",
            "--mode", "learning", "--page", "mayo.rockfleet.listen-caislean",
            "--transient-test-state", "-UIPreferredContentSizeCategoryName",
            UIContentSizeCategory.accessibilityExtraExtraExtraLarge.rawValue,
        ]
        app.launch()
        let listen = app.buttons["Listen"]
        XCTAssertTrue(listen.waitForExistence(timeout: 5))
        let bar = app.buttons["Continue"]
        for _ in 0..<5 where listen.frame.maxY > bar.frame.minY || !listen.isHittable {
            app.swipeUp(velocity: .slow)
        }
        listen.tap()
        let castle = app.buttons["castle"]
        XCTAssertTrue(app.buttons["Listen again"].waitForExistence(timeout: 5))
        XCTAssertTrue(castle.isEnabled)
        for _ in 0..<5 where !castle.isHittable || castle.frame.maxY > bar.frame.minY {
            app.swipeUp(velocity: .slow)
        }
        castle.tap()
        XCTAssertTrue(waitForPrimaryBar("Continue", in: app).isEnabled)
        tapButton("Chapter menu", in: app)
        tapButton("Return to the island", in: app)
        tapButton("An Cnuasach", in: app)
        tapButton("Revisit Rockfleet", in: app)
        XCTAssertTrue(app.staticTexts["Your Rockfleet memory"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Partial memory largest text", from: app)
        let replay = app.buttons["Hear caisleán, castle"]
        XCTAssertTrue(replay.waitForExistence(timeout: 5))
        for _ in 0..<10 where !replay.isHittable {
            if replay.frame.midY < app.frame.midY {
                app.swipeDown(velocity: .slow)
            } else {
                app.swipeUp(velocity: .slow)
            }
        }
        XCTAssertTrue(replay.isHittable)
        replay.tap()
        assertPlayed(app.buttons["Hear caisleán, castle"])
        XCTAssertFalse(app.buttons["Hear mac, son"].exists)
        XCTAssertFalse(app.staticTexts["Sources you opened"].exists)
        keepScreenshot(named: "Partial replay largest text", from: app)
        tapButton("Done", in: app)
        XCTAssertTrue(app.buttons["Revisit Rockfleet"].exists)
        tapButton("Ar Ais", in: app)
        XCTAssertFalse(app.buttons["Hear caisleán, castle"].exists)
        tapButton("Show the word", in: app)
        tapButton("Hear caisleán, castle", in: app)
        assertPlayed(app.buttons["Hear caisleán, castle"])
        keepScreenshot(named: "Return largest text", from: app)
        tapButton("Try again", in: app)
        XCTAssertFalse(app.buttons["Hear caisleán, castle"].exists)
    }

    func testPauseOnIslandThenContinueAtSavedLearningPage() {
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593", "--fresh-county-pack",
            "--mode", "learning", "--page", "mayo.rockfleet.listen-caislean",
            "--transient-test-state",
        ]
        app.launch()
        let menu = app.buttons["Chapter menu"]
        XCTAssertTrue(menu.waitForExistence(timeout: 5))
        menu.tap()
        let leave = app.buttons["Return to the island"]
        XCTAssertTrue(leave.waitForExistence(timeout: 3))
        leave.tap()

        let storyTab = app.tabBars.buttons["An Scéal"]
        XCTAssertTrue(storyTab.waitForExistence(timeout: 5))
        storyTab.tap()
        keepScreenshot(named: "Story resume", from: app)
        let resume = app.buttons["Continue learning"]
        XCTAssertTrue(resume.waitForExistence(timeout: 3))
        resume.tap()
        XCTAssertTrue(app.staticTexts["Listen, then choose"].waitForExistence(timeout: 3))
    }

    func testGrainnePersonPageUsesEditorialHeroAtLargestAccessibilityText() {
        let app = XCUIApplication()
        app.launchArguments = [
            "--grainne-person",
            "-UIPreferredContentSizeCategoryName",
            UIContentSizeCategory.accessibilityExtraExtraExtraLarge.rawValue,
        ]
        app.launch()

        XCTAssertTrue(app.staticTexts["Gráinne Ní Mháille"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["What survives"].exists)
        XCTAssertTrue(app.staticTexts["Places and consequences"].exists)

        let sourceGuide = app.buttons["Open the 1593 source guide"]
        XCTAssertTrue(sourceGuide.waitForExistence(timeout: 3))
        keepScreenshot(named: "Gráinne person opening — largest text", from: app)
        for _ in 0..<16 where !sourceGuide.isHittable { app.swipeUp() }
        XCTAssertTrue(sourceGuide.isHittable)
        keepScreenshot(named: "Gráinne source guide link — largest text", from: app)
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testFirstTakeawayOpensIslandMap() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--first-takeaway", "--transient-test-state"]
        app.launch()

        let continueButton = app.buttons["Explore the island"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5))
        continueButton.tap()

        XCTAssertTrue(app.buttons["story-Offaly"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["story-Offaly"].isHittable)
    }

    func testAtlasTabSelection() {
        continueAfterFailure = false
        let app = XCUIApplication()
        for appearance in ["light", "dark"] {
            app.launchArguments = ["--atlas-open", "--transient-test-state", "--appearance", appearance]
            if appearance == "dark" {
                app.launchArguments += ["-UIPreferredContentSizeCategoryName",
                                        UIContentSizeCategory.accessibilityExtraExtraExtraLarge.rawValue]
            }
            app.launch()
            let tabs = app.tabBars.buttons
            XCTAssertTrue(tabs["An tOileán"].waitForExistence(timeout: 6))
            XCTAssertTrue(tabs["An tOileán"].isSelected)
            for title in ["An Scéal", "An Cnuasach", "Ar Ais", "An tOileán"] {
                let button = tabs[title]
                XCTAssertTrue(button.isHittable)
                XCTAssertGreaterThanOrEqual(button.frame.height, 44)
                XCTAssertGreaterThanOrEqual(button.frame.width, 44)
                button.tap()
                XCTAssertTrue(button.isSelected)
                keepScreenshot(named: "\(title) — \(appearance)", from: app)
            }
        }
    }

    func testIslandToRockfleetAndBack() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--atlas-open", "--transient-test-state", "--appearance", "light"]
        app.launch()
        tapButton("story-Mayo", in: app)
        let dossier = app.navigationBars["Mayo dossier"]
        XCTAssertTrue(dossier.waitForExistence(timeout: 5))
        let person = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Gráinne Ní Mháille'")).firstMatch
        XCTAssertTrue(person.waitForExistence(timeout: 5))
        for _ in 0..<4 where !person.isHittable { app.swipeUp() }
        person.tap()
        XCTAssertTrue(app.navigationBars["Gráinne Ní Mháille"].waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(dossier.waitForExistence(timeout: 5))
        tapButton("Open the Rockfleet chapter", in: app)
        XCTAssertTrue(app.navigationBars["Your journey"].waitForExistence(timeout: 5))
        let read = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Read the story'")).firstMatch
        for _ in 0..<5 where !read.isHittable { app.swipeUp() }
        read.tap()
        XCTAssertTrue(app.staticTexts["A castle where the road is water"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Follow the tide"].isEnabled)
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(dossier.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Open the Rockfleet chapter"].isHittable)
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.buttons["story-Mayo"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.tabBars.buttons["An tOileán"].isSelected)
    }

    func testAtlasMapAndFilters() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--atlas-open", "--transient-test-state", "--appearance", "light"]
        app.launch()
        XCTAssertTrue(app.buttons["story-Mayo"].waitForExistence(timeout: 5))
        for county in ["Mayo", "Dublin", "Offaly", "Meath"] {
            let marker = app.buttons["story-" + county]
            XCTAssertTrue(marker.isHittable)
            XCTAssertGreaterThanOrEqual(marker.frame.height, 44)
            XCTAssertTrue(marker.label.contains(county))
        }
        keepScreenshot(named: "Island light", from: app)
        tapButton("story-Mayo", in: app)
        XCTAssertTrue(app.staticTexts["What did Gráinne actually ask for?"].waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()
        tapButton("atlas-filter", in: app)
        keepScreenshot(named: "Map options", from: app)
        tapButton("900s", in: app)
        XCTAssertFalse(app.buttons["story-Mayo"].exists)
        XCTAssertTrue(app.buttons["story-Dublin"].exists)
        XCTAssertFalse(app.buttons["county-Mayo"].exists)
        XCTAssertTrue(app.buttons["story-Offaly"].exists)
        XCTAssertFalse(app.buttons["story-Meath"].exists)
        keepScreenshot(named: "Tenth century", from: app)
        tapButton("Show all stories", in: app)
        XCTAssertTrue(app.buttons["story-Mayo"].waitForExistence(timeout: 4))
        tapButton("atlas-filter", in: app)
        tapButton("Sea routes", in: app)
        XCTAssertTrue(app.buttons["story-Mayo"].exists)
        XCTAssertFalse(app.buttons["story-Offaly"].exists)
        tapButton("32 counties", in: app)
        XCTAssertTrue(app.navigationBars["32 counties"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Counties", from: app)
        app.navigationBars.buttons["Done"].tap()
        tapButton("story-Dublin", in: app)
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'penny'")).firstMatch.waitForExistence(timeout: 5))
    }

    func testAtlasAccessibility() throws {
        let app = XCUIApplication()
        for appearance in ["dark", "light"] {
            app.launchArguments = ["--atlas-open", "--transient-test-state", "--appearance", appearance]
            app.launch()
            XCTAssertTrue(app.buttons["story-Meath"].waitForExistence(timeout: 5))
            XCTAssertTrue(app.buttons["county-Antrim"].exists)
            keepScreenshot(named: "Atlas " + appearance, from: app)
            var count = 0
            try app.performAccessibilityAudit(for: [.contrast, .hitRegion, .textClipped]) { issue in
                count += 1
                let el = issue.element
                let info = "type=\(el?.elementType.rawValue ?? 999) label=\(el?.label ?? "nil") id=\(el?.identifier ?? "nil") frame=\(el?.frame ?? .zero)"
                XCTContext.runActivity(named: "AUDIT_ALL[\(appearance)#\(count)]: \(issue.compactDescription) | \(info)") { _ in }
                return true
            }
            if count > 0 { XCTFail("Found \(count) issues in \(appearance)") }
        }
    }

    func testSwitchStoryPreservesBothReadingPositions() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--county-pack", "offaly.cross-of-the-scriptures",
                               "--mode", "learning", "--page", "offaly.inscription.read-limit",
                               "--fresh-county-pack", "--transient-test-state", "--appearance", "dark"]
        app.launch()
        let offaly = app.staticTexts["Choose the honest inscription claim"]
        XCTAssertTrue(offaly.waitForExistence(timeout: 6))
        tapButton("Chapter menu", in: app)
        tapButton("Switch story", in: app)
        keepScreenshot(named: "Other stories", from: app)
        tapButton("switch-dublin.sihtric-penny", in: app)
        XCTAssertTrue(app.staticTexts["How did a Dublin penny reach Glendalough?"].waitForExistence(timeout: 6))
        tapButton("Choose a mode", in: app)
        let story = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Story mode'")).firstMatch
        XCTAssertTrue(story.waitForExistence(timeout: 5))
        story.tap()
        tapButton("Chapter menu", in: app)
        tapButton("Switch story", in: app)
        keepScreenshot(named: "Resume Offaly", from: app)
        tapButton("switch-offaly.cross-of-the-scriptures", in: app)
        XCTAssertTrue(offaly.waitForExistence(timeout: 6))
        tapButton("Chapter menu", in: app)
        tapButton("Return to the island", in: app)
        tapButton("An Scéal", in: app)
        XCTAssertTrue(offaly.waitForExistence(timeout: 5))
        keepScreenshot(named: "Story choices", from: app)
        tapButton("switch-dublin.sihtric-penny", in: app)
        XCTAssertTrue(app.buttons["Chapter menu"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Enter the port"].exists)
    }

    func testResumeOffalyFromStoryTab() {
        let app = XCUIApplication()
        app.launchArguments = ["--county-pack", "offaly.cross-of-the-scriptures",
                               "--mode", "learning", "--page", "offaly.inscription.read-limit",
                               "--fresh-county-pack", "--transient-test-state"]
        app.launch()
        tapButton("Chapter menu", in: app)
        tapButton("Return to the island", in: app)
        tapButton("An Scéal", in: app)
        XCTAssertTrue(app.staticTexts["Choose the honest inscription claim"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Offaly resume", from: app)
        tapButton("Continue learning", in: app)
        XCTAssertTrue(app.buttons["Chapter menu"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Choose the honest inscription claim"].exists)
    }

    func testOpeningFindsNamesAndPlaces() {
        let app = XCUIApplication()
        app.launchArguments = ["--first-run", "--transient-test-state", "--appearance", "dark"]
        app.launch()
        XCTAssertTrue(app.buttons["Find a name or place"].waitForExistence(timeout: 6))
        keepScreenshot(named: "Search invitation", from: app)
        tapButton("Find a name or place", in: app)
        tapButton("A name you carry", in: app)
        XCTAssertTrue(app.navigationBars["A name"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.buttons["Ó Briain"].exists)
        app.navigationBars.buttons.firstMatch.tap()
        tapButton("Find a name or place", in: app)
        tapButton("A place you know", in: app)
        XCTAssertTrue(app.navigationBars["A place"].waitForExistence(timeout: 4))
        tapButton("Trim", in: app)
        let trim = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Baile Átha Troim'")).firstMatch
        XCTAssertTrue(trim.waitForExistence(timeout: 6))
        trim.tap()
        XCTAssertTrue(app.buttons["Save to Collection"].waitForExistence(timeout: 4))
        keepScreenshot(named: "Trim place", from: app)
    }

    func testAtlasSearchAndRecovery() {
        let app = XCUIApplication()
        app.launchArguments = ["--atlas-open", "--transient-test-state", "--appearance", "dark"]
        app.launch()
        XCTAssertTrue(app.buttons["story-Mayo"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Island dark", from: app)
        tapButton("Search a name or place", in: app)
        let field = app.textFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        keepScreenshot(named: "Search", from: app)
        field.typeText("zzqvvv")
        XCTAssertTrue(app.staticTexts["No match yet."].waitForExistence(timeout: 5))
        tapButton("Clear search", in: app)
        field.typeText("Grainne")
        let match = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Gráinne'")).firstMatch
        XCTAssertTrue(match.waitForExistence(timeout: 5))
        XCTAssertFalse(match.label.contains("Given name. Given name"))
        keepScreenshot(named: "Matches", from: app)
        match.tap()
        XCTAssertTrue(app.staticTexts["Gráinne"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Name result", from: app)
        tapButton("History and records", in: app)
        keepScreenshot(named: "Name history", from: app)
    }

    func testSurnameBookmarkInCollection() {
        let app = XCUIApplication()
        app.launchArguments = ["--atlas-open", "--transient-test-state", "--appearance", "light"]
        app.launch()
        tapButton("Search a name or place", in: app)
        tapButton("Ó Briain", in: app)
        let surname = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Ó Briain'")).firstMatch
        XCTAssertTrue(surname.waitForExistence(timeout: 5))
        surname.tap()
        let boundary = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'This page explains the surname'")).firstMatch
        XCTAssertTrue(boundary.waitForExistence(timeout: 5))
        XCTAssertTrue(boundary.isHittable)
        tapButton("Save to Collection", in: app)
        keepScreenshot(named: "Surname", from: app)
        app.navigationBars.buttons.firstMatch.tap()
        app.navigationBars.buttons.firstMatch.tap()
        tapButton("An Cnuasach", in: app)
        XCTAssertTrue(app.staticTexts["Names and places you saved"].waitForExistence(timeout: 4))
        XCTAssertTrue(surname.waitForExistence(timeout: 5))
        keepScreenshot(named: "Saved surname", from: app)
        surname.tap()
        XCTAssertTrue(boundary.waitForExistence(timeout: 5))
        tapButton("Remove from Saved", in: app)
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Bookmark a name or place to find it here."].waitForExistence(timeout: 5))
    }

    func testIslandAtLargestText() {
        let app = XCUIApplication()
        app.launchArguments = ["--atlas-open", "--transient-test-state", "-UIPreferredContentSizeCategoryName",
                               UIContentSizeCategory.accessibilityExtraExtraExtraLarge.rawValue]
        app.launch()
        XCTAssertTrue(app.buttons["32 counties"].waitForExistence(timeout: 5))
        for county in ["Mayo", "Offaly", "Dublin", "Meath"] {
            let matches = app.buttons.matching(identifier: "story-" + county)
            XCTAssertEqual(matches.count, 1)
            XCTAssertGreaterThanOrEqual(matches.firstMatch.frame.height, 44)
        }
        keepScreenshot(named: "Island largest text", from: app)
        tapButton("32 counties", in: app)
        XCTAssertTrue(app.navigationBars["32 counties"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Counties largest text", from: app)
        tapButton("county-list-Antrim", in: app)
        XCTAssertTrue(app.staticTexts["There’s no chapter for this county yet."].waitForExistence(timeout: 5))
        keepScreenshot(named: "Antrim large", from: app)
        tapButton("Search for a place", in: app)
        XCTAssertTrue(app.textFields.firstMatch.waitForExistence(timeout: 5))
    }

    func testDublinPennyIntroduction() {
        checkIntroduction("dublin.sihtric-penny", word: "pingin · penny",
                          question: "How did a Dublin penny reach Glendalough?", appearance: "light")
    }

    func testOffalyCrossIntroduction() {
        checkIntroduction("offaly.cross-of-the-scriptures", word: "cros · cross",
                          question: "Why was a prayer carved into this cross?", appearance: "dark")
    }

    func testMeathCastleIntroduction() {
        checkIntroduction("meath.trim-de-lacy", word: "caisleán · castle",
                          question: "What was here before Trim Castle?", appearance: "light")
    }

    private func checkIntroduction(_ id: String, word: String, question: String, appearance: String) {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--county-dossier", id, "--transient-test-state", "--appearance", appearance]
        app.launch()
        let heading = app.staticTexts[question]
        XCTAssertTrue(heading.waitForExistence(timeout: 6))
        XCTAssertTrue(app.staticTexts[word].isHittable)
        XCTAssertTrue(app.images.matching(NSPredicate(format: "label BEGINSWITH 'Illustration.'")).firstMatch.exists)
        XCTAssertTrue(heading.isHittable)
        keepScreenshot(named: "\(id) introduction", from: app)
        let evidence = app.buttons["Open the evidence record"]
        if !evidence.isHittable { app.swipeUp() }
        evidence.tap()
        let record = app.navigationBars["Evidence"]
        XCTAssertTrue(record.waitForExistence(timeout: 5))
        keepScreenshot(named: "\(id) evidence", from: app)
        record.buttons.firstMatch.tap()
        let begin = app.buttons["Choose a mode"]
        XCTAssertTrue(begin.waitForExistence(timeout: 5))
        if !begin.isHittable { app.swipeDown() }
        begin.tap()
        let story = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Story mode'")).firstMatch
        XCTAssertTrue(story.waitForExistence(timeout: 5))
        XCTAssertTrue(heading.isHittable)
        keepScreenshot(named: "\(id) modes", from: app)
        if !story.isHittable { app.swipeUp() }
        story.tap()
        XCTAssertTrue(app.buttons["Chapter menu"].waitForExistence(timeout: 5))
        keepScreenshot(named: "\(id) story", from: app)
    }

    func testOffalyReviewDraftSurvivesLargestAccessibilityText() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-dossier", "offaly.cross-of-the-scriptures",
            "-UIPreferredContentSizeCategoryName",
            UIContentSizeCategory.accessibilityExtraExtraExtraLarge.rawValue,
        ]
        app.launch()

        XCTAssertTrue(app.staticTexts["The Cross of the Scriptures: river, king and carved prayer"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Review draft"].exists)
        let evidence = app.buttons["Open the evidence record"]
        XCTAssertTrue(evidence.waitForExistence(timeout: 3))
        for _ in 0..<5 where !evidence.isHittable { app.swipeUp() }
        XCTAssertTrue(evidence.isHittable)
    }

    func testOffalyReviewOpeningExposesItsAuthoredVisual() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "offaly.cross-of-the-scriptures",
            "--fresh-county-pack",
            "--mode", "story",
            "--page", "offaly.river-road.opening",
        ]
        app.launch()

        XCTAssertTrue(app.staticTexts["A river running through the middle"].waitForExistence(timeout: 5))
        XCTAssertTrue(
            app.descendants(matching: .any)["county-visual-offaly.river-road.opening"]
                .waitForExistence(timeout: 3)
        )
        XCTAssertTrue(
            app.staticTexts[
                "Generated editorial interpretation of the Shannon callows · not documentary evidence"
            ].exists
        )
        let link = app.buttons["Why this place can support the claim"]
        for _ in 0..<5 where link.frame.maxY > app.frame.maxY - 130 { app.swipeUp() }
        link.tap()
        XCTAssertTrue(app.navigationBars["Evidence"].waitForExistence(timeout: 3))
        XCTAssertTrue(
            app.staticTexts.matching(
                NSPredicate(format: "label CONTAINS %@", "Shannon crossing and east–west route junction")
            ).firstMatch.exists
        )
        XCTAssertFalse(
            app.staticTexts.matching(
                NSPredicate(format: "label CONTAINS %@", "Sixth-century foundation tradition")
            ).firstMatch.exists
        )
        XCTAssertFalse(app.staticTexts["The July 1593 questions and answers"].exists)
        keepScreenshot(named: "Offaly page evidence", from: app)
    }

    func testRockfleetSkippedRecordingGivesNoRecordingFeedback() {
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593", "--mode", "learning",
            "--page", "mayo.rockfleet.speaking", "--fresh-county-pack", "--transient-test-state"
        ]
        app.launch()
        tapButton("speaking-continue-without-recording", in: app)
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "You continued without recording your voice.")).firstMatch.waitForExistence(timeout: 3))
        finishExercise(in: app)
        XCTAssertTrue(app.staticTexts["What could Gráinne do now?"].waitForExistence(timeout: 5))
    }

    func testReviewDraftOpensThePackBackedRecoveryModel() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "--transient-test-state",
            "--county-pack", "offaly.cross-of-the-scriptures",
            "--fresh-county-pack",
            "--mode", "learning",
            "--page", "offaly.inscription.read-limit",
        ]
        app.launch()

        XCTAssertTrue(app.staticTexts["Choose the honest inscription claim"].waitForExistence(timeout: 5))
        let next = app.buttons["Continue"]
        XCTAssertTrue(next.exists)
        XCTAssertFalse(next.isEnabled)

        // First wrong selection: the diagnostic attaches to the row and the
        // attempt stays open — no struggle chrome yet (D27 repair window).
        app.buttons["Enough letters survive to settle how the prayer names Flann and Colmán and who commissioned the cross."].tap()
        XCTAssertTrue(app.staticTexts["The inscription is damaged and debated."].waitForExistence(timeout: 2))
        XCTAssertFalse(app.staticTexts["Not quite"].exists)
        XCTAssertFalse(next.isEnabled)

        // A second wrong without self-correcting fires the struggle signal.
        app.buttons["The prayer preserves the words Flann used when he asked the carvers to make the cross for the monastery."].tap()
        XCTAssertTrue(app.staticTexts["Not quite"].waitForExistence(timeout: 2))
        XCTAssertFalse(next.isEnabled)

        let correct = "It links prayer, Flann, Colmán and the making of the cross, but damaged letters affect the exact reading."
        let correctButton = app.buttons.matching(NSPredicate(format: "label == %@", correct)).firstMatch
        XCTAssertTrue(correctButton.waitForExistence(timeout: 2))
        let enabled = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "enabled == true"),
            object: correctButton
        )
        XCTAssertEqual(XCTWaiter.wait(for: [enabled], timeout: 2), .completed)
        for _ in 0..<3 where !correctButton.isHittable { app.swipeDown() }
        XCTAssertTrue(correctButton.isHittable)
        correctButton.tap()
        XCTAssertTrue(next.isEnabled)
    }

    func testLaunchRoadCollectionCarriesEightyWordsAndTEGContext() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--atlas-open", "--launch-road-complete", "--transient-test-state"]
        app.launch()

        app.tabBars.buttons["An Cnuasach"].tap()
        XCTAssertTrue(app.segmentedControls.buttons["Words"].waitForExistence(timeout: 5))
        app.segmentedControls.buttons["Words"].tap()

        XCTAssertTrue(app.staticTexts["80 words · 4 counties"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["A1 foundations carried into an A2 bridge"].exists)
        let disclaimer = app.staticTexts.matching(NSPredicate(format: "label == %@", "You have added possession, location and old/new description. This is product guidance, not an awarded TEG qualification.")).firstMatch
        for _ in 0..<3 where !disclaimer.exists { app.swipeUp() }
        XCTAssertTrue(disclaimer.exists)
        keepScreenshot(named: "County word rings", from: app)
        app.segmentedControls.buttons["Projects"].tap()
        XCTAssertTrue(app.staticTexts["Your charts, tracings and objects"].waitForExistence(timeout: 4))
        keepScreenshot(named: "Projects", from: app)
    }

    func testCalendarHasARealRitualWithoutMissedDayDebt() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--atlas-open", "--transient-test-state"]
        app.launch()

        app.tabBars.buttons["Ar Ais"].tap()
        XCTAssertTrue(app.buttons["Open your story"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Return before Rockfleet", from: app)
        tapButton("An Féilire", in: app)

        let invitation = app.buttons.matching(NSPredicate(format: "label IN %@", ["Carry this today", "Carried today"])).firstMatch
        XCTAssertTrue(invitation.waitForExistence(timeout: 5))
        keepScreenshot(named: "Calendar", from: app)
        for _ in 0..<6 where !app.staticTexts["No missed days"].exists { app.swipeUp() }
        XCTAssertTrue(app.staticTexts["No missed days"].exists)
        XCTAssertTrue(app.staticTexts["The calendar opens again whenever you do."].exists)
    }

    func testRockfleetModeOpeningSurvivesLargestAccessibilityText() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593",
            "--mode-opening",
            "-UIPreferredContentSizeCategoryName",
            UIContentSizeCategory.accessibilityExtraExtraExtraLarge.rawValue,
        ]
        app.launch()

        XCTAssertTrue(app.staticTexts["Gráinne Ní Mháille"].waitForExistence(timeout: 5))
        let story = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Story mode'")).firstMatch
        XCTAssertTrue(story.waitForExistence(timeout: 3))
        for _ in 0..<4 where !story.isHittable { app.swipeUp() }
        XCTAssertTrue(story.isHittable)
    }

    func testPageTurnIntoListeningAndBack() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--county-pack", "mayo.grainne-1593", "--mode", "learning",
                               "--page", "mayo.rockfleet.arrival", "--fresh-county-pack",
                               "--transient-test-state", "--appearance", "light"]
        app.launch()
        tapButton("Follow the tide", in: app)
        XCTAssertTrue(app.staticTexts["Listen, then choose"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["A castle where the road is water"].exists)
        XCTAssertFalse(app.buttons["castle"].isEnabled)
        tapButton("Listen", in: app)
        tapChoice("ship", in: app)
        XCTAssertFalse(app.buttons["Continue"].isEnabled)
        tapChoice("castle", in: app)
        finishExercise(in: app)
        XCTAssertTrue(app.staticTexts["Gráinne’s household"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["castle"].exists)
        tapButton("Previous page", in: app)
        XCTAssertTrue(app.staticTexts["Caisleán"].waitForExistence(timeout: 5))
        finishExercise(in: app)
        tapButton("Enter the household", in: app)
        XCTAssertTrue(app.staticTexts["Tap the matching pairs"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Continue"].isEnabled)
    }

    func testReadingPageTurnsInBothDirections() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--county-pack", "mayo.grainne-1593", "--mode", "story",
                               "--page", "mayo.rockfleet.arrival", "--fresh-county-pack",
                               "--transient-test-state", "--appearance", "dark"]
        app.launch()
        tapButton("Follow the tide", in: app)
        tapButton("Follow a boat out", in: app)
        XCTAssertTrue(app.staticTexts["Beyond the inlet"].waitForExistence(timeout: 5))
        tapButton("Previous page", in: app)
        XCTAssertTrue(app.staticTexts["Could a boat land here?"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Beyond the inlet"].exists)
        tapButton("Previous page", in: app)
        XCTAssertTrue(app.buttons["Follow the tide"].waitForExistence(timeout: 5))
    }

    func testRockfleetStoryModeHasNoLanguageGate() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593",
            "--mode", "story",
            "--page", "mayo.rockfleet.arrival",
        ]
        app.launch()

        XCTAssertTrue(app.staticTexts["A castle where the road is water"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Follow the tide"].isEnabled)
        XCTAssertFalse(app.buttons["Listen"].exists)
        XCTAssertTrue(app.staticTexts["Story"].exists)
    }

    func testRockfleetFamilyAtLargestText() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593", "--mode", "story",
            "--page", "mayo.rockfleet.kin-detail", "--fresh-county-pack",
            "--transient-test-state", "--appearance", "light",
            "-UIPreferredContentSizeCategoryName", UIContentSizeCategory.accessibilityExtraExtraExtraLarge.rawValue
        ]
        app.launch()
        let brother = "Donal na Píopa, Brother"
        tapReadingButton(brother, above: "Look back at the bay", in: app)
        let note = app.staticTexts["This was the Donal Bingham held. Gráinne sought his freedom too."]
        XCTAssertTrue(note.waitForExistence(timeout: 3))
        for _ in 0..<3 where !note.isHittable { app.swipeUp() }
        keepScreenshot(named: "Family relationship at largest size", from: app)
        XCTAssertLessThanOrEqual(note.frame.maxX, app.frame.maxX - 12)
    }

    func testRockfleetClosingAtLargestText() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593", "--mode", "story",
            "--page", "mayo.rockfleet.story-consequence", "--fresh-county-pack",
            "--transient-test-state", "--appearance", "light",
            "-UIPreferredContentSizeCategoryName", UIContentSizeCategory.accessibilityExtraExtraExtraLarge.rawValue
        ]
        app.launch()
        XCTAssertTrue(app.staticTexts["Why leave Mayo?"].waitForExistence(timeout: 5))
        let scene = app.descendants(matching: .any)["county-visual-mayo.rockfleet.story-consequence"]
        XCTAssertTrue(scene.label.contains("Generated illustration"))
        keepScreenshot(named: "Crossing large", from: app)
        let link = app.buttons["The petition and the release"]
        for _ in 0..<8 where !link.isHittable || link.frame.maxY > app.frame.maxY - 130 { app.swipeUp() }
        XCTAssertTrue(link.isHittable)
        keepScreenshot(named: "Question large", from: app)
        link.tap()
        XCTAssertTrue(app.staticTexts["What Gráinne asked for"].waitForExistence(timeout: 5))
    }

    func testRockfleetStoryModeCompletesEveryPageInDarkAppearance() throws {
        let app = startRockfleet(learning: false)

        let pages = [
            ("A castle where the road is water", "Follow the tide"),
            ("Could a boat land here?", "Follow a boat out"),
            ("Beyond the inlet", "Meet the household"),
            ("Gráinne’s household", "Enter the household"),
            ("Two marriages, two families", "Look back at the bay"),
            ("A castle needs boats", "Follow Gráinne’s case"),
            ("Her name above eighteen questions", "What do we know?"),
            ("Who lived at Rockfleet?", "Return to Gráinne’s family"),
            ("What could Gráinne do now?", "Continue"),
            ("Why leave Mayo?", "Finish at Rockfleet"),
        ]

        for (index, pair) in pages.enumerated() {
            let (title, action) = pair
            XCTAssertTrue(app.staticTexts[title].waitForExistence(timeout: 5), "Missing Story page: \(title)")
            keepScreenshot(named: "Story page \(index + 1)", from: app)
            if title == "Two marriages, two families" {
                tapReadingButton("Tibbott Bourke, Son with Risdeárd", above: action, in: app)
                XCTAssertTrue(app.staticTexts["Gráinne and Risdeárd’s son faced a charge of treason in 1593."].waitForExistence(timeout: 3))
                keepScreenshot(named: "Tibbott and his parents", from: app)
                tapReadingButton("Donal na Píopa, Brother", above: action, in: app)
                XCTAssertTrue(app.staticTexts["This was the Donal Bingham held. Gráinne sought his freedom too."].waitForExistence(timeout: 3))
                tapReadingButton("Gráinne’s family in the record", above: action, in: app)
                XCTAssertTrue(app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'NLI MS_UR_010761'")).firstMatch.waitForExistence(timeout: 5))
                keepScreenshot(named: "Family guide", from: app)
                app.navigationBars.buttons.firstMatch.tap()
            }
            if title == "What could Gráinne do now?" {
                app.swipeUp()
                keepScreenshot(named: "The two accounts", from: app)
            }
            if title == "Why leave Mayo?" {
                tapReadingButton("Would Elizabeth intervene?", above: action, in: app)
                let release = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Late November or early December'")).firstMatch
                XCTAssertTrue(release.waitForExistence(timeout: 3))
                app.swipeUp()
                keepScreenshot(named: "After the crossing", from: app)
                tapReadingButton("The petition and the release", above: action, in: app)
                XCTAssertTrue(app.staticTexts["When did they go free?"].waitForExistence(timeout: 5))
                app.navigationBars.buttons.firstMatch.tap()
            }
            if action == "What do we know?" {
                inspectManuscript(in: app, appearance: "dark")
            }
            tapButton(action, in: app)
        }

        XCTAssertTrue(app.staticTexts["Saved in An Cnuasach"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Hear mac, son"].exists)
        keepScreenshot(named: "Rockfleet Story completion — dark", from: app)
        tapButton("Try the Irish", in: app)
        XCTAssertTrue(app.buttons["Chapter menu"].waitForExistence(timeout: 5))
    }

    func testFadaToolbarInsertsBeforeExistingText() {
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593", "--mode", "learning",
            "--page", "mayo.rockfleet.type-castle", "--fresh-county-pack", "--transient-test-state"
        ]
        app.launch()
        let field = irishAnswerField(in: app)
        app.typeText("n anseo.")
        field.coordinate(withNormalizedOffset: CGVector(dx: 0.01, dy: 0.5)).tap()
        tapButton("Insert á from keyboard toolbar", in: app)
        XCTAssertEqual(field.value as? String, "án anseo.")
    }

    func testRockfleetTypingUsesTheKeyboardFadaToolbar() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593",
            "--mode", "learning",
            "--page", "mayo.rockfleet.type-castle",
            "--appearance", "light",
            "--fresh-county-pack",
            "--transient-test-state",
        ]
        app.launch()

        XCTAssertTrue(app.staticTexts["Write the place with its fada"].waitForExistence(timeout: 5))
        typeCastleSentence(in: app)
        let field = irishAnswerField(in: app)
        XCTAssertEqual(field.value as? String, "Tá an caisleán anseo.")
        XCTAssertEqual(app.buttons.matching(NSPredicate(format: "label == %@", "Check the sentence")).count, 1)
        keepScreenshot(named: "Fada keyboard", from: app)
        tapButton("Check answer from keyboard", in: app)
        let continueButton = app.buttons["Continue"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["Retry"].exists, "The exact visible answer was graded as incorrect")
        XCTAssertTrue(continueButton.isEnabled)
    }

    func testRockfleetCoastSentenceAtLargestText() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593", "--mode", "learning",
            "--page", "mayo.rockfleet.listen-build-together", "--fresh-county-pack",
            "--transient-test-state", "--appearance", "dark",
            "-UIPreferredContentSizeCategoryName", UIContentSizeCategory.accessibilityExtraExtraExtraLarge.rawValue
        ]
        app.launch()
        XCTAssertTrue(app.buttons["Listen"].waitForExistence(timeout: 6))
        XCTAssertFalse(app.buttons["an caisleán"].exists)
        XCTAssertFalse(app.buttons["Check the order"].isEnabled)
        keepScreenshot(named: "Coast large", from: app)
        tapButton("Play slowly", in: app)
        for text in ["Tá", "an caisleán", "ar an", "gcósta."] {
            let tile = app.buttons[text]
            XCTAssertTrue(tile.waitForExistence(timeout: 5))
            XCTAssertLessThanOrEqual(tile.frame.maxX, app.frame.maxX - 12)
            let bank = app.buttons["builder-bank-" + text]
            for _ in 0..<5 where !bank.isHittable || bank.frame.midY >= app.buttons["Check the order"].frame.minY {
                app.swipeUp()
            }
            bank.tap()
            XCTAssertTrue(bank.waitForNonExistence(timeout: 3), "Unplaced tile: " + text)
        }
        keepScreenshot(named: "Built large", from: app)
        waitForPrimaryBar("Check the order", in: app).tap()
        XCTAssertTrue(app.staticTexts["From the coast to here"].waitForExistence(timeout: 5))
        app.swipeUp()
        keepScreenshot(named: "Meaning large", from: app)
        finishExercise(in: app)
        XCTAssertTrue(app.staticTexts["Who is here?"].waitForExistence(timeout: 5))
    }

    func testRockfleetHouseholdRecallRepair() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593", "--mode", "learning",
            "--page", "mayo.rockfleet.delayed-retrieval", "--fresh-county-pack",
            "--transient-test-state", "--appearance", "dark"
        ]
        app.launch()
        typeCastleSentence(in: app)
        tapButton("Check answer from keyboard", in: app)
        let correction = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'That puts the castle here'")).firstMatch
        XCTAssertTrue(correction.waitForExistence(timeout: 5))
        keepScreenshot(named: "Household repair", from: app)
        let field = irishAnswerField(in: app)
        field.typeKey("a", modifierFlags: .command)
        field.typeText(XCUIKeyboardKey.delete.rawValue)
        app.typeText("T")
        tapButton("Insert á from keyboard toolbar", in: app)
        app.typeText(" an teaghlach anseo")
        XCTAssertEqual(field.value as? String, "Tá an teaghlach anseo")
        tapButton("Check answer from keyboard", in: app)
        XCTAssertTrue(app.buttons["Finish at Rockfleet"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Household recalled", from: app)
    }

    func testRockfleetOpeningReturnContinuesAfterLastReveal() {
        let app = startRockfleet(learning: false)
        tapButton("Chapter menu", in: app)
        tapButton("Return to the island", in: app)
        tapButton("An Cnuasach", in: app)
        tapButton("Words", in: app)
        XCTAssertTrue(app.buttons["Hear farraige, sea"].waitForExistence(timeout: 4))
        XCTAssertFalse(app.buttons["Hear mac, son"].exists)
        keepScreenshot(named: "First words in Collection", from: app)
        tapButton("Ar Ais", in: app)
        tapButton("Show the word", in: app)
        XCTAssertTrue(app.buttons["Hear farraige, sea"].waitForExistence(timeout: 3))
        app.tabBars.buttons["An Cnuasach"].tap()
        app.tabBars.buttons["Ar Ais"].tap()
        XCTAssertTrue(app.buttons["Show her name"].waitForExistence(timeout: 4))
        XCTAssertFalse(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Grany Nimaly'")).firstMatch.exists)
        keepScreenshot(named: "A different invitation on return", from: app)
    }

    func testRockfleetSentenceReturn() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593", "--mode", "learning",
            "--page", "mayo.rockfleet.listen-build-together", "--fresh-county-pack",
            "--transient-test-state", "--appearance", "light"
        ]
        app.launch()
        buildRockfleetSentences(in: app)
        tapButton("Chapter menu", in: app)
        tapButton("Return to the island", in: app)
        tapButton("An Cnuasach", in: app)
        tapButton("Words", in: app)
        XCTAssertTrue(app.staticTexts["From the Rockfleet preview"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Hear mac, son"].exists)
        tapButton("Hear caisleán, castle", in: app)
        keepScreenshot(named: "Preview words", from: app)
        let coast = "Hear Tá an caisleán ar an gcósta., The castle is on the coast."
        tapButton("Revisit Rockfleet", in: app)
        tapButton(coast, in: app)
        assertPlayed(app.buttons[coast])
        keepScreenshot(named: "Saved lines", from: app)
        tapButton("Done", in: app)
        tapButton("Ar Ais", in: app)
        tapButton("Show the word", in: app)
        tapButton("Next word", in: app)
        tapButton("Show the word", in: app)
        tapButton("Next word", in: app)
        tapButton("Show the word", in: app)
        tapButton("Try a sentence", in: app)
        XCTAssertFalse(app.buttons[coast].exists)
        keepScreenshot(named: "Recall prompt", from: app)
        tapButton("Show the sentence", in: app)
        tapButton(coast, in: app)
        assertPlayed(app.buttons[coast])
        keepScreenshot(named: "Recall answer", from: app)
        tapButton("Next sentence", in: app)
        tapButton("Show the sentence", in: app)
        tapButton("Finish", in: app)
        XCTAssertTrue(app.staticTexts["Back at Rockfleet"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Round ending", from: app)
        tapButton("Try again", in: app)
        XCTAssertTrue(app.buttons["Show the word"].waitForExistence(timeout: 5))
    }

    func testRockfleetCoastToHousehold() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593", "--mode", "learning",
            "--page", "mayo.rockfleet.listen-build-together", "--fresh-county-pack",
            "--transient-test-state", "--appearance", "light"
        ]
        app.launch()
        buildRockfleetSentences(in: app)
    }

    private func buildRockfleetSentences(in app: XCUIApplication) {
        XCTAssertTrue(app.staticTexts["Listen, then build the sentence"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["an caisleán"].exists)
        XCTAssertFalse(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'ar an gcósta'")).firstMatch.exists)
        keepScreenshot(named: "Coast introduction", from: app)
        tapButton("Listen", in: app)
        XCTAssertTrue(app.buttons["an caisleán"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Coast tiles", from: app)
        for token in ["Tá", "an caisleán", "ar an", "gcósta."] { tapButton(token, in: app) }
        tapButton("Check the order", in: app)
        XCTAssertTrue(app.staticTexts["From the coast to here"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Coast meaning", from: app)
        finishExercise(in: app)

        XCTAssertTrue(app.staticTexts["Who is here?"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Household tiles", from: app)
        for token in ["Tá", "an", "teaghlach", "anseo."] { tapButton(token, in: app) }
        tapButton("Check the order", in: app)
        XCTAssertTrue(app.staticTexts["From castle to household"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Household comparison", from: app)
        finishExercise(in: app)

        XCTAssertTrue(app.staticTexts["Write the place with its fada"].waitForExistence(timeout: 5))
    }

    func testRockfleetLearningModeCompletesEveryPageInLightAppearance() throws {
        let app = startRockfleet(learning: true)

        XCTAssertTrue(app.staticTexts["A castle where the road is water"].waitForExistence(timeout: 5))
        tapButton("Follow the tide", in: app)

        XCTAssertTrue(app.staticTexts["Listen, then choose"].waitForExistence(timeout: 5))
        tapButton("Listen", in: app)
        tapChoice("castle", in: app)
        finishExercise(in: app)

        XCTAssertTrue(app.staticTexts["Gráinne’s household"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Household", from: app)
        tapReadingButton("Hear teaghlach, family / household", above: "Enter the household", in: app)
        assertPlayed(app.buttons["Hear teaghlach, family / household"])
        tapButton("Enter the household", in: app)

        XCTAssertTrue(app.staticTexts["Tap the matching pairs"].waitForExistence(timeout: 5))
        for pair in [
            ("caisleán", "castle"),
            ("teaghlach", "family / household"),
            ("mac", "son"),
            ("bean", "woman"),
        ] {
            tapButton(pair.0, in: app)
            tapButton(pair.1, in: app)
        }
        tapButton("Hear caisleán, castle", in: app)
        assertPlayed(app.buttons["Hear caisleán, castle"])
        keepScreenshot(named: "Matched words", from: app)
        finishExercise(in: app)

        XCTAssertTrue(app.staticTexts["What’s the Irish for castle?"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Hear caisleán, castle"].exists)
        keepScreenshot(named: "Recall", from: app)
        _ = irishAnswerField(in: app)
        app.typeText("caisle")
        tapButton("Insert á from keyboard toolbar", in: app)
        app.typeText("n")
        tapButton("Check answer from keyboard", in: app)
        XCTAssertTrue(app.buttons["Hear caisleán, castle"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Recalled", from: app)
        finishExercise(in: app)

        buildRockfleetSentences(in: app)
        typeCastleSentence(in: app)
        tapButton("Check answer from keyboard", in: app)
        finishExercise(in: app)

        XCTAssertTrue(app.staticTexts["A castle needs boats"].waitForExistence(timeout: 5))
        tapButton("Follow Gráinne’s case", in: app)

        XCTAssertTrue(app.staticTexts["Where is the castle?"].waitForExistence(timeout: 5))
        let firstTurnReply = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Tá an caisleán anseo.")).firstMatch
        XCTAssertTrue(firstTurnReply.waitForExistence(timeout: 5))
        firstTurnReply.tap()
        XCTAssertTrue(app.staticTexts["Cá bhfuil an fharraige?"].waitForExistence(timeout: 5))
        let secondTurnReply = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Tá an fharraige anseo.")).firstMatch
        XCTAssertTrue(secondTurnReply.waitForExistence(timeout: 5))
        for _ in 0..<5 where !secondTurnReply.isHittable { app.swipeUp() }
        secondTurnReply.tap()
        finishExercise(in: app)

        XCTAssertTrue(app.staticTexts["How did the supplies reach Rockfleet?"].waitForExistence(timeout: 5))
        for event in [
            "A boat comes in from the farraige into the inlet.",
            "It lands below the walls of the caisleán.",
            "Gráinne’s teaghlach brings the supplies ashore.",
        ] {
            tapButton(event, in: app)
            keepScreenshot(named: event, from: app)
        }
        tapButton("Check the order", in: app)
        finishExercise(in: app)

        inspectManuscript(in: app, appearance: "light")
        tapButton("What do we know?", in: app)
        XCTAssertTrue(app.staticTexts["What can we tell from the papers?"].waitForExistence(timeout: 5))
        tapButton("The castle gave boats shelter, and the papers name members of Gráinne’s family.", in: app)
        finishExercise(in: app)

        XCTAssertTrue(app.staticTexts["Who else is here?"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Compare locations", from: app)
        XCTAssertFalse(app.otherElements["discovery-rule-card"].exists)
        XCTAssertFalse(app.staticTexts["discovery-rule-card"].exists)
        XCTAssertFalse(app.buttons["Compare the next example"].exists)
        for token in ["Tá", "an teaghlach", "anseo."] {
            let bankBtn = app.buttons["builder-bank-\(token)"]
            XCTAssertTrue(bankBtn.waitForExistence(timeout: 5))
            for _ in 0..<5 where !bankBtn.isHittable { app.swipeUp() }
            bankBtn.tap()
        }
        tapButton("Check my sentence", in: app)
        keepScreenshot(named: "Castle and household", from: app)
        tapButton("How the sentence works", in: app)
        let ruleCard = app.descendants(matching: .any)["discovery-rule-card"]
        XCTAssertTrue(ruleCard.waitForExistence(timeout: 5))
        finishExercise(in: app)

        XCTAssertTrue(app.staticTexts["Who lived at Rockfleet?"].waitForExistence(timeout: 5))
        tapButton("Return to Gráinne’s family", in: app)

        XCTAssertTrue(app.staticTexts["Say it aloud"].waitForExistence(timeout: 5))
        waitForPrimaryBar("Continue", in: app).tap()
        finishExercise(in: app)

        XCTAssertTrue(app.staticTexts["What could Gráinne do now?"].waitForExistence(timeout: 5))
        tapButton("Continue", in: app)

        XCTAssertTrue(app.staticTexts["The castle is here."].waitForExistence(timeout: 5))
        tapChoice("caisleán", in: app)
        XCTAssertTrue(app.staticTexts["Tá an ___ anseo."].waitForNonExistence(timeout: 3))
        let sentence = app.descendants(matching: .any).matching(
            NSPredicate(format: "label CONTAINS %@", "Tá an caisleán anseo.")
        ).firstMatch
        XCTAssertTrue(sentence.waitForExistence(timeout: 3))
        keepScreenshot(named: "Completed castle sentence", from: app)
        finishExercise(in: app)

        XCTAssertTrue(app.buttons["Remember the household"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Household question", from: app)
        tapReadingButton("How did they go free?", above: "Remember the household", in: app)
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS '6 September 1593'")).firstMatch.waitForExistence(timeout: 3))
        app.swipeUp()
        keepScreenshot(named: "The release in Learning", from: app)
        tapButton("Remember the household", in: app)

        XCTAssertTrue(app.staticTexts["Can you write it again?"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Write from memory", from: app)
        typeHouseholdSentence(in: app)
        tapButton("Check answer from keyboard", in: app)
        finishExercise(in: app, continueLabel: "Finish at Rockfleet")

        XCTAssertTrue(app.staticTexts["Saved in An Cnuasach"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Hear caisleán, castle"].exists)
        keepScreenshot(named: "Rockfleet Learning completion — light", from: app)
        tapButton("Return to the island", in: app)
        let storyTab = app.tabBars.buttons["An Scéal"]
        XCTAssertTrue(storyTab.waitForExistence(timeout: 5))
        storyTab.tap()
        XCTAssertTrue(app.buttons["Revisit the chapter"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Completed chapter in Story tab", from: app)
        app.tabBars.buttons["An Cnuasach"].tap()
        XCTAssertTrue(app.buttons["Revisit Rockfleet"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Memory in Collection", from: app)
        tapButton("Revisit Rockfleet", in: app)
        XCTAssertTrue(app.buttons["Hear Tá an fharraige anseo., The sea is here."].waitForExistence(timeout: 3))
        tapButton("What you heard at Rockfleet", in: app)
        tapButton("Hear Cá bhfuil an fharraige?, Where is the sea?", in: app)
        keepScreenshot(named: "My conversation", from: app)
        tapButton("Hear caisleán, castle", in: app)
        assertPlayed(app.buttons["Hear caisleán, castle"])
        tapButton("Hear farraige, sea", in: app)
        keepScreenshot(named: "Memory replay", from: app)
        XCTAssertFalse(app.buttons["What Gráinne asked for"].exists)
        tapButton("The questions and answers", in: app)
        keepScreenshot(named: "Memory sources", from: app)
        tapButton("See the July 1593 questions", in: app)
        XCTAssertTrue(app.staticTexts["The July 1593 questions and answers"].waitForExistence(timeout: 5))
        app.navigationBars["Source guide"].buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.staticTexts["Your Rockfleet memory"].waitForExistence(timeout: 5))
        tapButton("Done", in: app)
        app.segmentedControls.buttons["Words"].tap()
        keepScreenshot(named: "Collection after Rockfleet", from: app)
        tapButton("Ar Ais", in: app)
        XCTAssertTrue(app.buttons["Show the word"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Return", from: app)
        tapButton("Show the word", in: app)
        tapButton("Hear farraige, sea", in: app)
        assertPlayed(app.buttons["Hear farraige, sea"])
        keepScreenshot(named: "Return replay", from: app)
        tapButton("Remember Gráinne", in: app)
        keepScreenshot(named: "Remember the name", from: app)
        tapButton("Show her name", in: app)
        XCTAssertTrue(app.buttons["Hear Gráinne Ní Mháille, Grany Nimaly · July 1593"].waitForExistence(timeout: 3))
        tapButton("Try a sentence", in: app)
        keepScreenshot(named: "Rebuild the sea reply", from: app)
        for token in ["an", "Tá", "fharraige", "anseo."] { tapButton(token, in: app) }
        tapButton("Start again", in: app)
        for token in ["Tá", "an", "fharraige", "anseo."] { tapButton(token, in: app) }
        tapButton("Hear Tá an fharraige anseo., The sea is here.", in: app)
        keepScreenshot(named: "Restored reply", from: app)
    }

    func testCastleRecallFadaRepair() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--county-pack", "mayo.grainne-1593", "--mode", "learning",
                               "--page", "mayo.rockfleet.recall-caislean", "--fresh-county-pack",
                               "--transient-test-state", "--appearance", "dark"]
        app.launch()
        XCTAssertTrue(app.buttons["Check the word"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Check the word"].isEnabled)
        XCTAssertFalse(app.staticTexts["caisleán"].exists)
        _ = irishAnswerField(in: app)
        app.typeText("caislean")
        tapButton("Check answer from keyboard", in: app)
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "Put the fada")).firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Continue"].exists)
        keepScreenshot(named: "Fada repair", from: app)
        let field = irishAnswerField(in: app)
        field.coordinate(withNormalizedOffset: CGVector(dx: 0.15, dy: 0.5)).doubleTap()
        app.typeText("caisle")
        tapButton("Insert á from keyboard toolbar", in: app)
        app.typeText("n")
        XCTAssertEqual((field.value as? String)?.lowercased(), "caisleán")
        tapButton("Check answer from keyboard", in: app)
        tapButton("Hear caisleán, castle", in: app)
        XCTAssertTrue(app.buttons["Continue"].isEnabled)
        keepScreenshot(named: "Recall corrected", from: app)
    }

    func testRockfleetWordsCanCoverAndRevealOneMeaning() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593", "--mode", "learning",
            "--page", "mayo.rockfleet.listen-caislean", "--fresh-county-pack",
            "--transient-test-state", "--appearance", "dark"
        ]
        app.launch()
        tapButton("Listen", in: app)
        tapButton("castle", in: app)
        tapButton("Chapter menu", in: app)
        tapButton("Return to the island", in: app)
        tapButton("An Cnuasach", in: app)
        keepScreenshot(named: "Collection sources", from: app)
        tapButton("Words", in: app)
        tapButton("Hide meanings", in: app)
        XCTAssertFalse(app.buttons["Hear caisleán, castle"].exists)
        tapButton("Hear caisleán", in: app)
        assertPlayed(app.buttons["Hear caisleán"])
        keepScreenshot(named: "Covered translation", from: app)
        tapButton("Show meaning of caisleán", in: app)
        XCTAssertTrue(app.buttons["Hear caisleán, castle"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["Hear mac, son"].exists)
        keepScreenshot(named: "Revealed translation", from: app)
    }

    func testRockfleetWrongAnswerStaysRepairableInPlace() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "--transient-test-state",
            "--county-pack", "mayo.grainne-1593",
            "--mode", "learning",
            "--page", "mayo.rockfleet.listen-caislean",
            "--fresh-county-pack",
        ]
        app.launch()

        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "Which part of Rockfleet do you hear?")).firstMatch.waitForExistence(timeout: 5))

        let options = ["castle", "ship", "shoreline"].map { app.buttons[$0] }
        let initial = options.sorted { $0.frame.minY < $1.frame.minY }.map(\.label)
        keepScreenshot(named: "Choice order", from: app)
        XCTAssertFalse(app.staticTexts["Caisleán"].exists)
        XCTAssertTrue(options.allSatisfy { !$0.isEnabled })
        XCTAssertFalse(app.buttons["Continue"].isEnabled)
        tapButton("Play slowly", in: app)
        XCTAssertTrue(options.allSatisfy { $0.isEnabled })
        tapChoice("ship", in: app)

        // First wrong: rationale on the affected row, attempt open, no struggle chrome.
        XCTAssertEqual(options.sorted { $0.frame.minY < $1.frame.minY }.map(\.label), initial)
        XCTAssertTrue(app.staticTexts["Long means ship. Listen again for the building beside the water."].waitForExistence(timeout: 2))
        XCTAssertFalse(app.staticTexts["Not quite"].exists)
        XCTAssertFalse(app.buttons["Continue"].isEnabled)
        XCTAssertFalse(app.buttons["Retry"].exists)
        keepScreenshot(named: "First repair", from: app)

        // A second wrong without self-correcting fires the struggle signal (D27).
        tapChoice("shoreline", in: app)
        XCTAssertTrue(app.staticTexts["Not quite"].waitForExistence(timeout: 2))
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "Listen again and look at the tower. What kind of building is it?")).firstMatch.exists)
        XCTAssertFalse(app.buttons["Continue"].isEnabled)

        // Repair is still the next touch.
        tapChoice("castle", in: app)
        XCTAssertTrue(app.staticTexts["Caisleán"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["Continue"].isEnabled)
        tapButton("Play slowly", in: app)
        XCTAssertTrue(app.buttons["Listen again"].isEnabled)
        keepScreenshot(named: "Word revealed", from: app)
    }

    func testRockfleetLongOrderingTileFitsBeforeAndAfterSelection() {
        for large in [false, true] {
            let app = XCUIApplication()
            app.launchArguments = [
                "--county-pack", "mayo.grainne-1593", "--mode", "learning",
                "--page", "mayo.rockfleet.sequence-system", "--fresh-county-pack",
                "--transient-test-state", "--appearance", large ? "dark" : "light"
            ]
            if large {
                app.launchArguments += ["-UIPreferredContentSizeCategoryName",
                                        UIContentSizeCategory.accessibilityExtraExtraExtraLarge.rawValue]
            }
            app.launch()
            let sentence = "A boat comes in from the farraige into the inlet."
            let tile = app.buttons[sentence]
            XCTAssertTrue(tile.waitForExistence(timeout: 5))
            // At AX5 the fixed action bar can cover the centre of a
            // partially visible event even when XCTest reports it hittable.
            let bar = app.buttons["Check the order"]
            for _ in 0..<6 where !tile.isHittable || tile.frame.midY >= bar.frame.minY {
                app.swipeUp()
            }
            XCTAssertLessThan(tile.frame.midY, bar.frame.minY)
            XCTAssertLessThanOrEqual(tile.frame.maxX, app.frame.maxX - 12)
            keepScreenshot(named: "Ordering bank large=\(large)", from: app)
            tile.tap()
            XCTAssertTrue(app.buttons["builder-bank-\(sentence)"].waitForNonExistence(timeout: 3))
            XCTAssertTrue(tile.exists)
            XCTAssertLessThanOrEqual(tile.frame.maxX, app.frame.maxX - 24)
            app.swipeDown()
            keepScreenshot(named: "Ordering answer large=\(large)", from: app)
            XCTAssertEqual(tile.value as? String, "Event 1 of 3")
            for _ in 0..<6 where tile.frame.midY < 120 { app.swipeDown() }
            for _ in 0..<6 where tile.frame.midY >= bar.frame.minY { app.swipeUp() }
            tile.tap()
            XCTAssertTrue(app.buttons["builder-bank-\(sentence)"].waitForExistence(timeout: 3))
            XCTAssertFalse(bar.isEnabled)
        }
    }

    func testRockfleetMatchingSlotsStayFixedWithOnePairLeft() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593",
            "--mode", "learning",
            "--page", "mayo.rockfleet.match-household",
            "--fresh-county-pack",
        ]
        app.launch()

        XCTAssertTrue(app.staticTexts["Tap the matching pairs"].waitForExistence(timeout: 5))

        for word in ["caisleán", "teaghlach", "mac", "bean"] {
            let button = app.buttons[word]
            XCTAssertTrue(button.waitForExistence(timeout: 2))
            XCTAssertLessThanOrEqual(button.frame.height, 88, "\(word) cold height \(button.frame.height)")
        }

        for pair in [("caisleán", "castle"), ("mac", "son"), ("bean", "woman")] {
            tapButton(pair.0, in: app)
            tapButton(pair.1, in: app)
            Thread.sleep(forTimeInterval: 0.55)
        }

        Thread.sleep(forTimeInterval: 0.3)

        let teaghlach = app.buttons["teaghlach"]
        let household = app.buttons["family / household"]
        XCTAssertTrue(teaghlach.waitForExistence(timeout: 2))
        XCTAssertTrue(household.waitForExistence(timeout: 2))
        XCTAssertLessThanOrEqual(teaghlach.frame.height, 88, "Irish tile stretched to \(teaghlach.frame.height)")
        XCTAssertLessThanOrEqual(household.frame.height, 88, "Meaning tile stretched to \(household.frame.height)")

        keepScreenshot(named: "Rockfleet matching — one pair left, fixed slots", from: app)
    }

    func testRockfleetMatchingWrongPairStaysBriefAndRepairable() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593",
            "--mode", "learning",
            "--page", "mayo.rockfleet.match-household",
            "--fresh-county-pack",
        ]
        app.launch()

        XCTAssertTrue(app.staticTexts["Tap the matching pairs"].waitForExistence(timeout: 5))
        tapButton("caisleán", in: app)
        keepScreenshot(named: "Selected word", from: app)
        tapButton("son", in: app)
        keepScreenshot(named: "Mismatched meaning", from: app)

        // A wrong pair keeps a plain-language note on the attempted meaning —
        // never mastery-failure chrome or a locked board (D3/D5/F5).
        XCTAssertTrue(app.staticTexts["Not a match."].waitForExistence(timeout: 2))
        XCTAssertFalse(app.staticTexts["Not quite"].exists)

        // The word stays selected; the next tap repairs the pair in place.
        tapButton("castle", in: app)
        XCTAssertFalse(app.staticTexts["Not a match."].exists)
        XCTAssertTrue(app.buttons["teaghlach"].isEnabled)
        keepScreenshot(named: "Joined pair", from: app)

        for pair in [("teaghlach", "family / household"), ("mac", "son"), ("bean", "woman")] {
            tapButton(pair.0, in: app)
            tapButton(pair.1, in: app)
        }

        _ = waitForPrimaryBar("Continue", in: app)
        XCTAssertFalse(app.staticTexts["Not quite"].exists)
    }

    func testRockfleetRecordKeepsInkPrimaryUntilCompare() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593",
            "--mode", "learning",
            "--page", "mayo.rockfleet.speaking",
            "--fresh-county-pack",
        ]
        app.launch()

        XCTAssertTrue(app.staticTexts["Say it aloud"].waitForExistence(timeout: 5))

        // Cold open: the mic owns recording; Continue stays disabled until a take exists.
        tapButton("Record", in: app)
        // iOS 27 exposes the microphone Allow action as nested buttons.
        // Match that permission specifically, even if another alert is present.
        let allow = XCUIApplication(bundleIdentifier: "com.apple.springboard")
            .buttons.matching(identifier: "kTCCServiceMicrophone-allow-button").firstMatch
        if allow.waitForExistence(timeout: 3) { allow.tap() }
        waitForPrimaryBar("Stop", in: app).tap()
        waitForPrimaryBar("Continue", in: app).tap()
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "You recorded your voice on this device.")).firstMatch.waitForExistence(timeout: 3))
        keepScreenshot(named: "Recording complete", from: app)

        finishExercise(in: app)
        XCTAssertTrue(app.staticTexts["What could Gráinne do now?"].waitForExistence(timeout: 5))
    }

    func testRockfleetDeniedMicrophoneNeverTrapsProgress() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593",
            "--mode", "learning",
            "--page", "mayo.rockfleet.speaking",
            "--microphone-denied",
            "--fresh-county-pack",
        ]
        app.launch()

        XCTAssertTrue(app.staticTexts["Say it aloud"].waitForExistence(timeout: 5))
        for _ in 0..<4 where !app.staticTexts["Microphone access is off."].exists { app.swipeUp() }
        XCTAssertTrue(app.staticTexts["Microphone access is off."].exists)
        let continueWithout = waitForPrimaryBar("Continue", in: app)
        continueWithout.tap()
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "You continued without recording your voice.")).firstMatch.waitForExistence(timeout: 3))
        XCTAssertFalse(app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "compared it")).firstMatch.exists)
        keepScreenshot(named: "Microphone denied", from: app)
        XCTAssertTrue(app.buttons["Continue"].isEnabled)
    }

    func testExerciseGalleryCoversContainersFamiliesAndFailureStates() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "--exercise-gallery",
            "-UIPreferredContentSizeCategoryName",
            UIContentSizeCategory.accessibilityExtraExtraExtraLarge.rawValue,
        ]
        app.launch()

        XCTAssertTrue(app.staticTexts["Foundation gate matrix"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Open C1 Conversation"].exists)
        XCTAssertTrue(app.buttons["Open C3 Contextual review"].exists)
        XCTAssertTrue(app.buttons["Open C5 Completion"].exists)
        for _ in 0..<12 where !app.staticTexts["Failure and edge states"].exists { app.swipeUp() }
        XCTAssertTrue(app.staticTexts["Failure and edge states"].exists)
        XCTAssertTrue(app.staticTexts["Long copy accessibility size state"].exists)
        XCTAssertTrue(app.staticTexts["Missing audio failure state"].exists)

        app.buttons["Open C1 Conversation"].tap()
        XCTAssertTrue(
            app.staticTexts["Meeting on the shore"].waitForExistence(timeout: 8),
            "Gallery C1 row should open the freeze conversation on the shared shell"
        )
    }

    private func startRockfleet(learning: Bool) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--first-run", "--transient-test-state", "--appearance", learning ? "light" : "dark", "--microphone-denied"]
        app.launch()
        tapButton("Follow Gráinne", in: app)
        tapButton("Explore Mayo", in: app)
        tapButton(learning ? "Learn Irish at Rockfleet" : "Read the story without exercises", in: app)
        return app
    }

    private func inspectManuscript(in app: XCUIApplication, appearance: String) {
        XCTAssertTrue(app.buttons["Reveal her name"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Manuscript " + appearance, from: app)
        tapButton("Reveal her name", in: app)
        XCTAssertTrue(app.buttons["opening-sound"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Name " + appearance, from: app)
        tapButton("opening-sound", in: app)
        assertPlayed(app.buttons["opening-sound"])
        let source = app.buttons["About the July questions"]
        for _ in 0..<4 where source.frame.maxY > app.frame.maxY - 120 { app.swipeUp() }
        tapButton("About the July questions", in: app)
        XCTAssertTrue(app.staticTexts["The questions and answers"].waitForExistence(timeout: 5))
        tapButton("See the July 1593 questions", in: app)
        XCTAssertTrue(app.staticTexts["The July 1593 questions and answers"].waitForExistence(timeout: 5))
        keepScreenshot(named: "Source " + appearance, from: app)
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Source guide"].waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.buttons["Show the page"].waitForExistence(timeout: 5))
    }

    private func tapChoice(
        _ label: String,
        in app: XCUIApplication,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let choice = app.buttons[label]
        XCTAssertTrue(choice.waitForExistence(timeout: 5), "Missing choice: \(label)", file: file, line: line)
        let hittable = NSPredicate(format: "hittable == true")
        XCTAssertEqual(
            XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: hittable, object: choice)], timeout: 5),
            .completed,
            "Choice never hittable: \(label)",
            file: file,
            line: line
        )
        choice.tap()
    }

    private func waitForPrimaryBar(
        _ label: String,
        in app: XCUIApplication,
        file: StaticString = #filePath,
        line: UInt = #line
    ) -> XCUIElement {
        let button = app.buttons[label]
        XCTAssertTrue(button.waitForExistence(timeout: 5), "Missing bar action: \(label)", file: file, line: line)
        let enabled = NSPredicate(format: "enabled == true")
        XCTAssertEqual(
            XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: enabled, object: button)], timeout: 5),
            .completed,
            "Bar action never enabled: \(label)",
            file: file,
            line: line
        )
        return button
    }

    // A partially visible row can report hittable when its centre is under the chapter bar.
    private func tapReadingButton(_ label: String, above action: String, in app: XCUIApplication) {
        let button = app.buttons[label]
        let bar = app.buttons[action]
        XCTAssertTrue(button.waitForExistence(timeout: 5))
        XCTAssertTrue(bar.waitForExistence(timeout: 3))
        for _ in 0..<6 where !button.isHittable || button.frame.midY >= bar.frame.minY - 8 {
            app.swipeUp()
        }
        XCTAssertGreaterThanOrEqual(button.frame.height, 44)
        XCTAssertLessThan(button.frame.midY, bar.frame.minY)
        button.tap()
    }

    private func assertPlayed(_ button: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        let started = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == 'Played'"), object: button)
        XCTAssertEqual(XCTWaiter.wait(for: [started], timeout: 5), .completed, file: file, line: line)
    }

    private func tapButton(
        _ label: String,
        in app: XCUIApplication,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let button = app.buttons[label]
        XCTAssertTrue(button.waitForExistence(timeout: 5), "Missing button: \(label)", file: file, line: line)
        for _ in 0..<7 where !button.isHittable { app.swipeUp() }
        XCTAssertTrue(button.isHittable, "Button is not hittable: \(label)", file: file, line: line)
        button.tap()
    }

    private func finishExercise(
        in app: XCUIApplication,
        continueLabel: String = "Continue",
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let button = app.buttons[continueLabel]
        XCTAssertTrue(
            button.waitForExistence(timeout: 5),
            "Missing exercise action: \(continueLabel)",
            file: file,
            line: line
        )
        let enabled = NSPredicate(format: "enabled == true")
        XCTAssertEqual(
            XCTWaiter.wait(
                for: [XCTNSPredicateExpectation(predicate: enabled, object: button)],
                timeout: 5
            ),
            .completed,
            "Exercise action never enabled: \(continueLabel)",
            file: file,
            line: line
        )
        button.tap()
    }

    private func irishAnswerField(
        in app: XCUIApplication,
        file: StaticString = #filePath,
        line: UInt = #line
    ) -> XCUIElement {
        let field = app.textFields["irish-answer-field"]
        let area = app.textViews["irish-answer-field"]
        let match = field.waitForExistence(timeout: 2) ? field : area
        XCTAssertTrue(match.waitForExistence(timeout: 5), "Missing Irish answer field", file: file, line: line)
        match.tap()
        return match
    }

    private func typeCastleSentence(in app: XCUIApplication) {
        _ = irishAnswerField(in: app)
        app.typeText("T")
        tapButton("Insert á from keyboard toolbar", in: app)
        app.typeText(" an caisle")
        tapButton("Insert á from keyboard toolbar", in: app)
        app.typeText("n anseo.")
    }

    private func typeHouseholdSentence(in app: XCUIApplication) {
        _ = irishAnswerField(in: app)
        app.typeText("T")
        tapButton("Insert á from keyboard toolbar", in: app)
        app.typeText(" an teaghlach anseo.")
    }

    private func keepScreenshot(named name: String, from app: XCUIApplication) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testRockfleetDiscoveryDialogueAndSoundLensVerifyInDarkAndLargestDynamicType() {
        continueAfterFailure = false

        // 1. Sound lens disclosure on household narrative in dark appearance (44pt touch target).
        let narrativeApp = XCUIApplication()
        narrativeApp.launchArguments = [
            "--county-pack", "mayo.grainne-1593",
            "--mode", "learning",
            "--page", "mayo.rockfleet.household",
            "--fresh-county-pack",
            "--transient-test-state",
            "--appearance", "dark",
        ]
        narrativeApp.launch()
        tapReadingButton("How the spelling works for caisleán", above: "Enter the household", in: narrativeApp)
        XCTAssertTrue(narrativeApp.staticTexts["kash-lawn"].waitForExistence(timeout: 3))
        keepScreenshot(named: "Sound lens expanded — dark", from: narrativeApp)
        narrativeApp.terminate()

        // 2. F8 progressive discovery at largest Dynamic Type (AX5) in dark appearance:
        // rule withheld before & on wrong VSO order, unlocked only after valid construction.
        let discoveryApp = XCUIApplication()
        discoveryApp.launchArguments = [
            "--county-pack", "mayo.grainne-1593",
            "--mode", "learning",
            "--page", "mayo.rockfleet.grammar-pattern",
            "--fresh-county-pack",
            "--transient-test-state",
            "--appearance", "dark",
            "-UIPreferredContentSizeCategoryName",
            UIContentSizeCategory.accessibilityExtraExtraExtraLarge.rawValue,
        ]
        discoveryApp.launch()
        func tapClearOfBottomBar(_ element: XCUIElement, in host: XCUIApplication) {
            let barTop = host.frame.maxY - 140
            for _ in 0..<8 where !element.isHittable || element.frame.maxY > barTop {
                host.swipeUp()
            }
            if element.frame.minY < 90 {
                host.swipeDown()
            }
            element.tap()
        }

        XCTAssertTrue(discoveryApp.staticTexts["Who else is here?"].waitForExistence(timeout: 5))
        XCTAssertFalse(discoveryApp.descendants(matching: .any)["discovery-rule-card"].exists)
        for wrongToken in ["anseo.", "Tá", "an teaghlach"] {
            let btn = discoveryApp.buttons["builder-bank-\(wrongToken)"]
            XCTAssertTrue(btn.waitForExistence(timeout: 5))
            tapClearOfBottomBar(btn, in: discoveryApp)
        }
        tapButton("Check my sentence", in: discoveryApp)
        XCTAssertTrue(
            discoveryApp.staticTexts.matching(
                NSPredicate(format: "label CONTAINS %@", "start the sentence with Tá")
            ).firstMatch.waitForExistence(timeout: 5)
        )
        XCTAssertFalse(discoveryApp.descendants(matching: .any)["discovery-rule-card"].exists)

        // Return tiles and rebuild in valid order.
        for token in ["anseo.", "Tá", "an teaghlach"] {
            let placed = discoveryApp.buttons[token]
            XCTAssertTrue(placed.waitForExistence(timeout: 5))
            tapClearOfBottomBar(placed, in: discoveryApp)
        }
        for token in ["Tá", "an teaghlach", "anseo."] {
            let btn = discoveryApp.buttons["builder-bank-\(token)"]
            XCTAssertTrue(btn.waitForExistence(timeout: 5))
            tapClearOfBottomBar(btn, in: discoveryApp)
        }
        tapButton("Check my sentence", in: discoveryApp)
        tapButton("How the sentence works", in: discoveryApp)
        XCTAssertTrue(discoveryApp.descendants(matching: .any)["discovery-rule-card"].waitForExistence(timeout: 5))
        keepScreenshot(named: "F8 progressive discovery — AX5 dark", from: discoveryApp)
        discoveryApp.terminate()

        // 3. C1 branching dialogue graph on Rockfleet (coast branch).
        let dialogueApp = XCUIApplication()
        dialogueApp.launchArguments = [
            "--county-pack", "mayo.grainne-1593",
            "--mode", "learning",
            "--page", "mayo.rockfleet.dialogue",
            "--fresh-county-pack",
            "--transient-test-state",
            "--appearance", "dark",
        ]
        dialogueApp.launch()
        XCTAssertTrue(dialogueApp.staticTexts["Cá bhfuil an caisleán?"].waitForExistence(timeout: 5))
        let misfit = dialogueApp.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Tá an teaghlach anseo.")).firstMatch
        XCTAssertTrue(misfit.waitForExistence(timeout: 5))
        misfit.tap()
        XCTAssertTrue(dialogueApp.staticTexts["That places the household here. Answer where the castle is."].waitForExistence(timeout: 3))
        let coastBranch = dialogueApp.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Tá an caisleán ar an gcósta.")).firstMatch
        coastBranch.tap()
        XCTAssertTrue(dialogueApp.staticTexts["Féach ar an gcaisleán."].waitForExistence(timeout: 5))
        let finalReply = dialogueApp.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Tá sé anseo.")).firstMatch
        XCTAssertTrue(finalReply.waitForExistence(timeout: 5))
        for _ in 0..<5 where !finalReply.isHittable { dialogueApp.swipeUp() }
        finalReply.tap()
        _ = waitForPrimaryBar("Continue", in: dialogueApp)
        keepScreenshot(named: "C1 Rockfleet dialogue coast branch — dark", from: dialogueApp)
        dialogueApp.terminate()

        // 4. Stability-adaptive Ar Ais Tier 3 typed recall (stability >= 4.0).
        let returnApp = XCUIApplication()
        returnApp.launchArguments = [
            "--atlas-open",
            "--atlas-due",
            "--atlas-due-stability", "5.0",
            "--transient-test-state",
            "--appearance", "light",
        ]
        returnApp.launch()
        returnApp.tabBars.buttons["Ar Ais"].tap()
        let recallField = returnApp.textFields["ar-ais-recall-field"]
        XCTAssertTrue(recallField.waitForExistence(timeout: 5))
        recallField.tap()
        returnApp.typeText("farraige")
        tapButton("Check the word", in: returnApp)
        XCTAssertTrue(returnApp.staticTexts["That’s right."].waitForExistence(timeout: 3))
        keepScreenshot(named: "Ar Ais Tier 3 typed recall — light", from: returnApp)
    }
}

// Audit each visible state separately so findings identify the screen and appearance.
extension AtlasFlowUITests {
    private func auditScreens(_ appearance: String, visit: (XCUIApplication, (String) -> Void, ([String]) -> Void) throws -> Void) throws {
        let app = XCUIApplication()
        var findings: [String] = []
        let audit: (String) -> Void = { screen in
            let name = "\(screen) \(appearance)"
            XCTContext.runActivity(named: name) { _ in
                // A swipe can return while the scroll view is still bouncing.
                // Sample the same text twice before taking a screenshot and auditing.
                if ["Mayo Irish", "Projects", "Voyage", "Year"].contains(screen) {
                    let anchor = app.scrollViews.firstMatch.staticTexts.firstMatch
                    var previous = CGRect.null
                    let settled = NSPredicate { _, _ in
                        let current = anchor.frame
                        defer { previous = current }
                        return !current.isEmpty && previous == current
                    }
                    self.expectation(for: settled, evaluatedWith: anchor)
                    self.waitForExpectations(timeout: 5)
                }
                self.keepScreenshot(named: name, from: app)
                do {
                    let windowFrame = app.windows.firstMatch.frame
                    let navBar = app.navigationBars.firstMatch
                    let tabBar = app.tabBars.firstMatch
                    let topBound = max(navBar.exists && !navBar.frame.isEmpty ? navBar.frame.maxY : 0, 62)
                    let bottomBound = tabBar.exists && !tabBar.frame.isEmpty ? tabBar.frame.minY : windowFrame.maxY
                    try app.performAccessibilityAudit(for: [.contrast, .textClipped, .hitRegion]) { issue in
                        if issue.auditType == .contrast,
                           let frame = issue.element?.frame,
                           !frame.isEmpty,
                           (frame.minY < topBound || frame.maxY > bottomBound) {
                            return true
                        }
                        let detail = "\(name) — \(issue.compactDescription) \(issue.element?.label ?? "")"
                        findings.append(detail)
                        XCTContext.runActivity(named: "Finding \(detail)") { _ in }
                        return true
                    }
                } catch { XCTFail("\(name) \(error)") }
            }
        }
        try visit(app, audit) { args in
            app.launchArguments = args + ["--transient-test-state", "--appearance", appearance]
            app.launch()
        }
        XCTAssertTrue(findings.isEmpty, findings.joined(separator: "\n"))
    }

    func testOpeningAuditLight() throws { try auditOpening("light") }
    func testOpeningAuditDark() throws { try auditOpening("dark") }

    private func auditOpening(_ appearance: String) throws {
        try auditScreens(appearance) { app, audit, launch in
            launch(["--first-run"])
            audit("Portrait")
            tapButton("Follow Gráinne", in: app)
            audit("Arrival")
            tapButton("Explore Mayo on the island map", in: app)
            XCTAssertTrue(app.buttons["Learn Irish at Rockfleet"].waitForExistence(timeout: 5))
            audit("Clew Bay")
            tapButton("Learn Irish at Rockfleet", in: app)
            XCTAssertTrue(app.buttons["Follow the tide"].waitForExistence(timeout: 5))
            audit("Shore")
            tapButton("Follow the tide", in: app)
            tapButton("Listen", in: app)
            XCTAssertTrue(app.buttons["Listen again"].waitForExistence(timeout: 5))
            audit("Listening")
            tapChoice("ship", in: app)
            audit("Retry")
            tapChoice("castle", in: app)
            audit("Answer")
        }
    }

    func testTabsAuditLight() throws { try auditTabs("light") }
    func testTabsAuditDark() throws { try auditTabs("dark") }

    private func auditTabs(_ appearance: String) throws {
        try auditScreens(appearance) { app, audit, launch in
            launch(["--atlas-open"])
            tapButton("32 counties", in: app)
            XCTAssertTrue(app.navigationBars["32 counties"].waitForExistence(timeout: 5))
            audit("Counties")
            app.navigationBars.buttons["Done"].tap()
            for tab in ["An Scéal", "An Cnuasach", "Ar Ais"] {
                app.tabBars.buttons[tab].tap()
                audit(tab)
            }
            tapButton("An Féilire", in: app)
            audit("Calendar")
            app.swipeUp()
            audit("Year")
            launch(["--atlas-open", "--launch-road-complete"])
            app.tabBars.buttons["An Cnuasach"].tap()
            for section in ["Sources", "Projects", "Words"] {
                app.segmentedControls.buttons[section].tap()
                audit(section)
            }
        }
    }

    func testSearchAuditLight() throws { try auditSearch("light") }
    func testSearchAuditDark() throws { try auditSearch("dark") }

    private func auditSearch(_ appearance: String) throws {
        try auditScreens(appearance) { app, audit, launch in
            launch(["--personal-search"])
            let field = app.textFields.firstMatch
            field.tap()
            audit("Search")
            field.typeText("zzqvvv")
            XCTAssertTrue(app.staticTexts["No match yet."].waitForExistence(timeout: 5))
            audit("No results")
            tapButton("Clear search", in: app)
            field.typeText("Grainne")
            let match = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Gráinne'")).firstMatch
            XCTAssertTrue(match.waitForExistence(timeout: 5))
            audit("Matches")
            match.tap()
            audit("Name")
            tapButton("History and records", in: app)
            audit("History")
            launch(["--personal", "place.dublin"])
            audit("Dublin")
            launch(["--grainne-person"])
            audit("Gráinne")
        }
    }

    func testDossierAuditLight() throws { try auditDossier("light") }
    func testDossierAuditDark() throws { try auditDossier("dark") }

    private func auditDossier(_ appearance: String) throws {
        try auditScreens(appearance) { app, audit, launch in
            launch(["--mayo-dossier"])
            XCTAssertTrue(app.staticTexts["Irish at Rockfleet"].waitForExistence(timeout: 5))
            audit("Mayo")
            app.swipeUp()
            audit("Mayo Irish")
            let petition = app.buttons.matching(NSPredicate(format: "label CONTAINS 'f. 204'")).firstMatch
            if !petition.isHittable { app.swipeDown() }
            petition.tap()
            audit("Petition")
            tapButton("See the July 1593 questions", in: app)
            audit("July questions")
            launch(["--county-pack", "mayo.grainne-1593", "--mode-opening"])
            audit("Modes")
            launch(["--first-takeaway"])
            audit("Takeaway")
        }
    }

    func testCountyAuditLight() throws { try auditCounty("light") }
    func testCountyAuditDark() throws { try auditCounty("dark") }

    private func auditCounty(_ appearance: String) throws {
        try auditScreens(appearance) { app, audit, launch in
            launch(["--county-dossier", "offaly.cross-of-the-scriptures"])
            audit("Offaly")
            launch(["--county-evidence", "meath.trim-de-lacy"])
            XCTAssertTrue(app.segmentedControls.buttons["Ford"].waitForExistence(timeout: 5))
            audit("Trim evidence")
            app.segmentedControls.buttons["Stone"].tap()
            XCTAssertTrue(app.staticTexts["c. 1180–1220"].waitForExistence(timeout: 5))
            audit("Stone keep")
            launch(["--county-pack", "dublin.sihtric-penny", "--fresh-county-pack",
                    "--mode", "story", "--page", "dublin.port-before-mint.opening"])
            audit("Dublin story")
            tapButton("Chapter menu", in: app)
            XCTAssertTrue(app.navigationBars["Chapter menu"].waitForExistence(timeout: 5))
            audit("Chapter menu")
        }
    }

    func testPracticeAuditLight() throws { try auditPractice("light") }
    func testPracticeAuditDark() throws { try auditPractice("dark") }

    private func auditPractice(_ appearance: String) throws {
        try auditScreens(appearance) { app, audit, launch in
            for page in ["record-detail", "match-household", "sequence-system", "type-castle",
                         "speaking", "dialogue", "fill-gap", "delayed-retrieval"] {
                launch(["--county-pack", "mayo.grainne-1593", "--fresh-county-pack",
                        "--mode", "learning", "--page", "mayo.rockfleet." + page])
                audit(page)
                if page == "record-detail" {
                    tapButton("Reveal her name", in: app)
                    audit("Revealed name")
                }
            }
        }
    }

    func testScrollAuditLight() throws { try auditScrolling("light") }
    func testScrollAuditDark() throws { try auditScrolling("dark") }

    private func auditScrolling(_ appearance: String) throws {
        try auditScreens(appearance) { app, audit, launch in
            launch(["--atlas-open", "--launch-road-complete"])
            app.tabBars.buttons["An Cnuasach"].tap()
            app.segmentedControls.buttons["Projects"].tap()
            audit("Projects")
            app.swipeUp()
            audit("Voyage")
            launch(["--mayo-dossier"])
            XCTAssertTrue(app.staticTexts["Irish at Rockfleet"].waitForExistence(timeout: 5))
            audit("Mayo")
            app.swipeUp(velocity: .fast)
            audit("Mayo Irish")
        }
    }
}
