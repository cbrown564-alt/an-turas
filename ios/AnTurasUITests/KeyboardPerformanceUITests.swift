import XCTest

final class KeyboardPerformanceUITests: XCTestCase {
    func testRockfleetTypingAcceptsFirstCharacterWithoutRebuildingPage() throws {
        continueAfterFailure = false

        let app = XCUIApplication()
        app.launchArguments = [
            "--county-pack", "mayo.grainne-1593",
            "--mode", "learning",
            "--page", "mayo.rockfleet.type-castle",
        ]
        app.launch()

        let field = app.textFields["Your Irish answer"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        if !field.isHittable { app.swipeUp() }

        let keyboardStarted = ProcessInfo.processInfo.systemUptime
        field.tap()
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 2.5))
        let keyboardElapsed = ProcessInfo.processInfo.systemUptime - keyboardStarted

        let firstCharacterStarted = ProcessInfo.processInfo.systemUptime
        field.typeText("T")
        let firstCharacterElapsed = ProcessInfo.processInfo.systemUptime - firstCharacterStarted

        let timings = String(
            format: "rockfleet keyboard=%.3fs first=%.3fs",
            keyboardElapsed,
            firstCharacterElapsed
        )
        print("KEYBOARD_PERFORMANCE \(timings)")

        XCTAssertEqual(field.value as? String, "T")
        // A cold Simulator keyboard service is measurably slower than a warm
        // hardware keyboard. The release-blocking app regression is first-key
        // acceptance; still cap cold focus-to-keyboard latency well below the
        // reported 10–15 second freeze.
        XCTAssertLessThan(keyboardElapsed, 2.5, "Preparing the Rockfleet keyboard regressed: \(timings)")
        XCTAssertLessThan(firstCharacterElapsed, 1.25, "Rockfleet rebuilt too much work on input: \(timings)")
    }
}
