import XCTest
@testable import AnTuras

final class IrishTextGraderTests: XCTestCase {

    func testExactAndPunctuationTolerantMatchesPass() {
        XCTAssertEqual(
            IrishTextGrader.grade(
                input: "Tá an teaghlach anseo",
                target: "Tá an teaghlach anseo.",
                fallbackRecovery: "Fallback"
            ),
            .correct
        )
        XCTAssertEqual(
            IrishTextGrader.grade(
                input: "  Caisleán!  ",
                target: "caisleán",
                fallbackRecovery: "Fallback"
            ),
            .correct
        )
    }

    func testSingleWordFadaNearMissPinpointsAccentedVowel() {
        let result = IrishTextGrader.grade(
            input: "caislean",
            target: "caisleán",
            fallbackRecovery: "Fallback"
        )
        XCTAssertEqual(
            result,
            .fadaNearMiss(
                diagnostic: "The letters are right. Put the fada on the last a to make á.",
                affectedWords: ["caisleán"]
            )
        )
    }

    func testMultiWordFadaNearMissNamesAffectedWords() {
        let result = IrishTextGrader.grade(
            input: "Ta an caislean anseo",
            target: "Tá an caisleán anseo.",
            fallbackRecovery: "Fallback"
        )
        XCTAssertEqual(
            result,
            .fadaNearMiss(
                diagnostic: "The words are in order. Put the fada on Tá and caisleán.",
                affectedWords: ["Tá", "caisleán"]
            )
        )
    }

    func testSeimhiuNearMissExplainsSoftenedInitialConsonant() {
        let missingLenition = IrishTextGrader.grade(
            input: "Cá bhfuil an farraige?",
            target: "Cá bhfuil an fharraige?",
            fallbackRecovery: "Fallback"
        )
        XCTAssertEqual(
            missingLenition,
            .mutationMismatch(
                diagnostic: "Close — soften the initial consonant (séimhiú) to write fharraige.",
                expectedWord: "fharraige",
                typedWord: "farraige"
            )
        )
    }

    func testUruNearMissExplainsEclipsedInitialConsonant() {
        let missingEclipsis = IrishTextGrader.grade(
            input: "Tá an caisleán ar an cósta.",
            target: "Tá an caisleán ar an gcósta.",
            fallbackRecovery: "Fallback"
        )
        XCTAssertEqual(
            missingEclipsis,
            .mutationMismatch(
                diagnostic: "Close — here the word takes urú at the front: gcósta.",
                expectedWord: "gcósta",
                typedWord: "cósta"
            )
        )
    }

    func testVSOWordOrderMismatchPointsToOpeningVerb() {
        let reordered = IrishTextGrader.grade(
            input: "an caisleán Tá anseo.",
            target: "Tá an caisleán anseo.",
            fallbackRecovery: "Fallback"
        )
        XCTAssertEqual(
            reordered,
            .wordOrderMismatch(
                diagnostic: "You have all the right words — in Irish, start the sentence with Tá."
            )
        )
    }

    func testAuthoredMisconceptionTriggerWinsOverFallback() {
        let misconceptions = [
            CountyMisconception(
                id: "castle-for-household",
                rationale: "Writes the castle sentence instead of the household sentence.",
                feedback: "That puts the castle here. Change caisleán to the word for household.",
                trigger: "Tá an caisleán anseo."
            ),
        ]
        let result = IrishTextGrader.grade(
            input: "Ta an caislean anseo",
            target: "Tá an teaghlach anseo.",
            misconceptions: misconceptions,
            fallbackRecovery: "Fallback"
        )
        XCTAssertEqual(
            result,
            .misconceptionMatch(
                id: "castle-for-household",
                diagnostic: "That puts the castle here. Change caisleán to the word for household."
            )
        )
    }
}
