import Foundation

/// Diagnostic classification for typed Irish answers (`freeTyping`, typed `fillGap`,
/// and recall tiers in `Ar Ais`). Replaces per-page hardcoded string checks with
/// general Irish orthography, fada, initial-mutation, and VSO word-order analysis.
enum IrishTextGradeResult: Equatable {
    case correct
    case fadaNearMiss(diagnostic: String, affectedWords: [String])
    case mutationMismatch(diagnostic: String, expectedWord: String, typedWord: String)
    case wordOrderMismatch(diagnostic: String)
    case misconceptionMatch(id: String, diagnostic: String)
    case incorrect(diagnostic: String)

    var isCorrect: Bool {
        if case .correct = self { return true }
        return false
    }

    var diagnostic: String? {
        switch self {
        case .correct:
            return nil
        case .fadaNearMiss(let message, _),
             .mutationMismatch(let message, _, _),
             .wordOrderMismatch(let message),
             .misconceptionMatch(_, let message),
             .incorrect(let message):
            return message
        }
    }
}

enum IrishTextGrader {
    private static let irishLocale = Locale(identifier: "ga_IE")

    private static let fadaToBase: [Character: Character] = [
        "á": "a", "é": "e", "í": "i", "ó": "o", "ú": "u",
        "Á": "a", "É": "e", "Í": "i", "Ó": "o", "Ú": "u",
    ]

    /// Standard initial eclipsis (urú) prefixes in Irish mapped to their radical initial.
    private static let eclipsisPairs: [(eclipsed: String, radical: String)] = [
        ("bhf", "f"),
        ("mb", "b"),
        ("gc", "c"),
        ("nd", "d"),
        ("ng", "g"),
        ("bp", "p"),
        ("dt", "t"),
        ("n-", ""),
        ("t-", ""),
        ("ts", "s"),
    ]

    private static let lenitableConsonants: Set<Character> = [
        "b", "c", "d", "f", "g", "m", "p", "s", "t",
    ]

    /// Normalize learner text for grading: trim, collapse spaces, unify curly
    /// apostrophes, lowercase in Irish locale, and strip trailing sentence punctuation.
    static func normalize(_ raw: String) -> String {
        var cleaned = raw
            .replacingOccurrences(of: "’", with: "'")
            .replacingOccurrences(of: "‘", with: "'")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)

        while let last = cleaned.last, [".", "!", "?"].contains(last) {
            cleaned.removeLast()
            cleaned = cleaned.trimmingCharacters(in: .whitespaces)
        }
        return cleaned.lowercased(with: irishLocale)
    }

    static func foldFadas(_ text: String) -> String {
        String(text.map { fadaToBase[$0] ?? $0 })
    }

    static func grade(
        input: String,
        target: String,
        misconceptions: [CountyMisconception] = [],
        fallbackRecovery: String
    ) -> IrishTextGradeResult {
        let normalizedInput = normalize(input)
        let normalizedTarget = normalize(target)

        guard !normalizedInput.isEmpty else {
            return .incorrect(diagnostic: fallbackRecovery)
        }

        if normalizedInput == normalizedTarget {
            return .correct
        }

        // 1. Check authored misconception triggers first (e.g. castle/household swap)
        // before structural fallbacks, matching either exact or fada-folded triggers.
        let foldedInput = foldFadas(normalizedInput)
        for item in misconceptions {
            if let trigger = item.trigger, !trigger.isEmpty {
                let normalizedTrigger = normalize(trigger)
                if normalizedInput == normalizedTrigger || foldedInput == foldFadas(normalizedTrigger) {
                    return .misconceptionMatch(id: item.id, diagnostic: item.feedback)
                }
            }
        }

        // Ordered clause sequences ("a | b | c") use fallback/misconception guidance
        // rather than Irish orthography or VSO diagnostics.
        if target.contains(" | ") {
            return .incorrect(diagnostic: fallbackRecovery)
        }

        let targetDisplayTokens = displayTokens(of: target)
        let inputTokens = tokenize(normalizedInput)
        let targetTokens = tokenize(normalizedTarget)
        let foldedTarget = foldFadas(normalizedTarget)

        // 2. Fada near-miss: base letters match completely, only síneadh fada differs.
        if foldedInput == foldedTarget, inputTokens.count == targetTokens.count {
            return diagnoseFadaNearMiss(
                inputTokens: inputTokens,
                targetTokens: targetTokens,
                displayTokens: targetDisplayTokens
            )
        }

        // 3. Initial mutation (séimhiú / urú) near-miss when word count matches.
        if inputTokens.count == targetTokens.count, !targetTokens.isEmpty {
            if let mutationResult = diagnoseMutation(
                inputTokens: inputTokens,
                targetTokens: targetTokens,
                displayTokens: targetDisplayTokens
            ) {
                return mutationResult
            }
        }

        // 4. Word-order / VSO near-miss: same fada-folded words in a different order.
        if inputTokens.count > 1,
           inputTokens.count == targetTokens.count,
           inputTokens.map(foldFadas).sorted() == targetTokens.map(foldFadas).sorted() {
            let leadWord = targetDisplayTokens.first ?? targetTokens[0]
            return .wordOrderMismatch(
                diagnostic: "You have all the right words — in Irish, start the sentence with \(leadWord)."
            )
        }

        return .incorrect(diagnostic: fallbackRecovery)
    }

    // MARK: - Helpers

    private static func tokenize(_ normalizedText: String) -> [String] {
        normalizedText
            .split(whereSeparator: \.isWhitespace)
            .map { token in
                token.trimmingCharacters(in: CharacterSet(charactersIn: ",;:!?.\"“”()"))
            }
            .filter { !$0.isEmpty }
    }

    private static func displayTokens(of rawTarget: String) -> [String] {
        rawTarget
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .split(whereSeparator: \.isWhitespace)
            .map { token in
                token.trimmingCharacters(in: CharacterSet(charactersIn: ".,;:!?\"“”()"))
            }
            .filter { !$0.isEmpty }
    }

    private static func diagnoseFadaNearMiss(
        inputTokens: [String],
        targetTokens: [String],
        displayTokens: [String]
    ) -> IrishTextGradeResult {
        var affectedDisplay: [String] = []
        for idx in targetTokens.indices where inputTokens[idx] != targetTokens[idx] {
            let display = idx < displayTokens.count ? displayTokens[idx] : targetTokens[idx]
            affectedDisplay.append(display)
        }

        if targetTokens.count == 1, let expected = targetTokens.first, let typed = inputTokens.first {
            let expectedChars = Array(expected)
            let typedChars = Array(typed)
            if expectedChars.count == typedChars.count {
                let diffs = expectedChars.indices.filter { expectedChars[$0] != typedChars[$0] }
                if diffs.count == 1, let pos = diffs.first {
                    let accented = expectedChars[pos]
                    let base = fadaToBase[accented] ?? typedChars[pos]
                    let sameBaseIndices = expectedChars.indices.filter {
                        (fadaToBase[expectedChars[$0]] ?? expectedChars[$0]) == base
                    }
                    let positionPhrase: String
                    if sameBaseIndices.count > 1 && pos == sameBaseIndices.last {
                        positionPhrase = "the last \(base)"
                    } else if sameBaseIndices.count > 1 && pos == sameBaseIndices.first {
                        positionPhrase = "the first \(base)"
                    } else {
                        positionPhrase = "the \(base)"
                    }
                    return .fadaNearMiss(
                        diagnostic: "The letters are right. Put the fada on \(positionPhrase) to make \(accented).",
                        affectedWords: affectedDisplay
                    )
                }
            }
        }

        let formattedWords = joinNaturally(affectedDisplay)
        let message: String
        if affectedDisplay.count == 1 {
            message = "The words are in order. Put the fada on \(formattedWords)."
        } else {
            message = "The words are in order. Put the fada on \(formattedWords)."
        }
        return .fadaNearMiss(diagnostic: message, affectedWords: affectedDisplay)
    }

    private static func diagnoseMutation(
        inputTokens: [String],
        targetTokens: [String],
        displayTokens: [String]
    ) -> IrishTextGradeResult? {
        var mismatchIndex: Int?
        for idx in targetTokens.indices {
            if foldFadas(inputTokens[idx]) != foldFadas(targetTokens[idx]) {
                if mismatchIndex != nil { return nil }
                mismatchIndex = idx
            }
        }
        guard let idx = mismatchIndex else { return nil }
        let typed = foldFadas(inputTokens[idx])
        let expected = foldFadas(targetTokens[idx])
        let displayExpected = idx < displayTokens.count ? displayTokens[idx] : targetTokens[idx]
        let displayTyped = inputTokens[idx]

        // Séimhiú check (expected is lenited, typed is radical; or vice versa)
        if let unlenited = stripLenition(expected), unlenited == typed {
            return .mutationMismatch(
                diagnostic: "Close — soften the initial consonant (séimhiú) to write \(displayExpected).",
                expectedWord: displayExpected,
                typedWord: displayTyped
            )
        }
        if let unlenited = stripLenition(typed), unlenited == expected {
            return .mutationMismatch(
                diagnostic: "Close — no séimhiú (h) is needed on \(displayExpected) here.",
                expectedWord: displayExpected,
                typedWord: displayTyped
            )
        }

        // Urú check (expected is eclipsed, typed is radical; or vice versa)
        for pair in eclipsisPairs {
            if expected.hasPrefix(pair.eclipsed) {
                let radical = pair.radical + expected.dropFirst(pair.eclipsed.count)
                if typed == radical {
                    return .mutationMismatch(
                        diagnostic: "Close — here the word takes urú at the front: \(displayExpected).",
                        expectedWord: displayExpected,
                        typedWord: displayTyped
                    )
                }
            }
            if typed.hasPrefix(pair.eclipsed) {
                let radical = pair.radical + typed.dropFirst(pair.eclipsed.count)
                if expected == radical {
                    return .mutationMismatch(
                        diagnostic: "Close — use the base form \(displayExpected) without urú here.",
                        expectedWord: displayExpected,
                        typedWord: displayTyped
                    )
                }
            }
        }
        return nil
    }

    private static func stripLenition(_ foldedWord: String) -> String? {
        guard foldedWord.count >= 3 else { return nil }
        let chars = Array(foldedWord)
        guard lenitableConsonants.contains(chars[0]), chars[1] == "h" else { return nil }
        return String([chars[0]] + chars.dropFirst(2))
    }

    private static func joinNaturally(_ items: [String]) -> String {
        switch items.count {
        case 0: return "the vowel"
        case 1: return items[0]
        case 2: return "\(items[0]) and \(items[1])"
        default:
            return items.dropLast().joined(separator: ", ") + ", and " + items.last!
        }
    }
}
