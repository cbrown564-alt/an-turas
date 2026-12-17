import Foundation

enum OghamGroup { case right, left, across, vowel, peith }

struct OghamGlyph {
    let group: OghamGroup
    let strokes: Int
}

enum Ogham {
    static let alphabet: [Character: OghamGlyph] = [
        "b": .init(group: .right, strokes: 1), "l": .init(group: .right, strokes: 2),
        "f": .init(group: .right, strokes: 3), "s": .init(group: .right, strokes: 4),
        "n": .init(group: .right, strokes: 5),
        "h": .init(group: .left, strokes: 1), "d": .init(group: .left, strokes: 2),
        "t": .init(group: .left, strokes: 3), "c": .init(group: .left, strokes: 4),
        "q": .init(group: .left, strokes: 5),
        "m": .init(group: .across, strokes: 1), "g": .init(group: .across, strokes: 2),
        "ŋ": .init(group: .across, strokes: 3), "z": .init(group: .across, strokes: 4),
        "r": .init(group: .across, strokes: 5),
        "a": .init(group: .vowel, strokes: 1), "o": .init(group: .vowel, strokes: 2),
        "u": .init(group: .vowel, strokes: 3), "e": .init(group: .vowel, strokes: 4),
        "i": .init(group: .vowel, strokes: 5),
        "p": .init(group: .peith, strokes: 1),
    ]
}
