import SwiftUI

// MARK: - Brand marks
// Marks carried over from the Glyph Lab (art/exploration/glyph-lab). Each one is
// drawn from the same grammar as the rest of the app: a stemline, carved strokes,
// the island, a ring. None of them carries text that the app does not own.

// MARK: Wordmark — ogham underline

/// "An Turas" set in the story serif, with TURAS cut in ogham on a stemline
/// beneath the second word. The inscription carves itself in once, left to right;
/// Reduce Motion shows it already carved.
struct AnTurasWordmark: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .title) private var size: CGFloat = 30
    var color: Color = Theme.ink
    var oghamColor: Color = Theme.inkSoft
    var carves = true

    @State private var carved: CGFloat = 0

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text("An ")
                .font(font)
            VStack(alignment: .leading, spacing: size * 0.08) {
                Text("Turas")
                    .font(font)
                OghamUnderline(letters: Array("turas"), progress: carved)
                    .stroke(oghamColor, style: StrokeStyle(lineWidth: max(1, size * 0.04), lineCap: .round))
                    .frame(width: OghamUnderline.width(for: "turas", size: size),
                           height: size * 0.34)
                    // Pull the stemline under the T's stem rather than its bearing.
                    .padding(.leading, size * 0.12)
            }
        }
        .foregroundStyle(color)
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("An Turas")
        .accessibilityAddTraits(.isHeader)
        .onAppear {
            guard carved == 0 else { return }
            if reduceMotion || !carves {
                carved = 1
            } else {
                withAnimation(.easeInOut(duration: 1.1).delay(0.25)) { carved = 1 }
            }
        }
    }

    private var font: Font { .system(size: size, weight: .semibold, design: .serif) }
}

/// Ogham letters on a horizontal stemline. `B` strokes hang below, `H` strokes
/// stand above, `M` strokes cross diagonally and vowels are short notches across.
/// Units follow the Glyph Lab wordmark: 5 between strokes, 7 between letters,
/// 8-unit strokes, measured against a 52-unit type size. The stemline runs a
/// little past the last letter, as on a stone edge.
struct OghamUnderline: Shape {
    let letters: [Character]
    var progress: CGFloat = 1

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    private static let strokeGap: CGFloat = 5
    private static let letterGap: CGFloat = 7
    private static let lead: CGFloat = 10
    private static let tail: CGFloat = 18

    /// Width in points for the inscription at a given type size.
    static func width(for word: String, size: CGFloat) -> CGFloat {
        units(for: Array(word)) * size / 52
    }

    private static func units(for letters: [Character]) -> CGFloat {
        let strokes = letters.compactMap { Ogham.alphabet[$0]?.strokes }
        let body = strokes.reduce(0) { $0 + CGFloat($1) * strokeGap } + CGFloat(max(0, strokes.count - 1)) * letterGap
        return lead + body - strokeGap + tail
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let u = rect.width / Self.units(for: letters)
        let mid = rect.midY
        let half = min(rect.height / 2, 8 * u)
        let reach = rect.minX + rect.width * progress

        path.move(to: CGPoint(x: rect.minX, y: mid))
        path.addLine(to: CGPoint(x: reach, y: mid))

        var x = rect.minX + Self.lead * u
        for letter in letters {
            guard let glyph = Ogham.alphabet[letter] else { continue }
            for _ in 0..<glyph.strokes where x <= reach {
                switch glyph.group {
                case .right:
                    path.move(to: CGPoint(x: x, y: mid))
                    path.addLine(to: CGPoint(x: x, y: mid + half))
                case .left:
                    path.move(to: CGPoint(x: x, y: mid - half))
                    path.addLine(to: CGPoint(x: x, y: mid))
                case .across, .peith:
                    path.move(to: CGPoint(x: x - 2.5 * u, y: mid + half))
                    path.addLine(to: CGPoint(x: x + 2.5 * u, y: mid - half))
                case .vowel:
                    path.move(to: CGPoint(x: x, y: mid - half * 0.375))
                    path.addLine(to: CGPoint(x: x, y: mid + half * 0.375))
                }
                x += Self.strokeGap * u
            }
            x += Self.letterGap * u
        }
        return path
    }
}

#Preview("Wordmark") {
    VStack(alignment: .leading, spacing: 32) {
        AnTurasWordmark()
        AnTurasWordmark(carves: false)
            .environment(\.dynamicTypeSize, .accessibility3)
    }
    .padding()
    .background(Theme.bg)
}
