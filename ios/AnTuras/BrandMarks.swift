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

// MARK: Fada tick — the correct verdict

/// A tick whose long stroke is a síneadh fada: the accent that lengthens a vowel
/// carries the verdict. The short stroke lands first, then the fada is drawn
/// upward. Reduce Motion shows it whole. Decorative; the verdict text owns
/// the accessible meaning.
struct FadaTick: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var size: CGFloat = 20
    var color: Color = Theme.moss
    var draws = true

    @State private var progress: CGFloat = 0

    var body: some View {
        let u = size / 24
        ZStack {
            FadaTickShort()
                .trim(from: 0, to: min(1, progress / 0.3))
                .stroke(color, style: StrokeStyle(lineWidth: 1.8 * u, lineCap: .round))
            FadaTickAccent(progress: max(0, (progress - 0.3) / 0.7))
                .fill(color)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
        .onAppear {
            guard progress == 0 else { return }
            if reduceMotion || !draws {
                progress = 1
            } else {
                withAnimation(.easeOut(duration: 0.42)) { progress = 1 }
            }
        }
    }
}

private struct FadaTickShort: Shape {
    func path(in rect: CGRect) -> Path {
        let u = rect.width / 24
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + 5.4 * u, y: rect.minY + 12.4 * u))
        path.addLine(to: CGPoint(x: rect.minX + 9.7 * u, y: rect.minY + 17.1 * u))
        return path
    }
}

/// The accent itself: a stroke that widens toward a rounded head, grown from
/// its foot as `progress` runs 0 → 1.
private struct FadaTickAccent: Shape {
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        guard progress > 0 else { return Path() }
        let u = rect.width / 24
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * u, y: rect.minY + y * u) }
        let foot = (x: 9.7, y: 17.1)
        let head = (x: 18.6, y: 5.5)
        let t = min(1, progress)
        let tip = (x: foot.x + (head.x - foot.x) * t, y: foot.y + (head.y - foot.y) * t)
        // Unit normal to the stroke's axis.
        let dx = head.x - foot.x, dy = head.y - foot.y
        let len = (dx * dx + dy * dy).squareRoot()
        let nx = -dy / len, ny = dx / len
        let footHalf = 0.55
        let headHalf = 0.55 + 1.0 * t
        var path = Path()
        path.move(to: p(foot.x + nx * footHalf, foot.y + ny * footHalf))
        path.addLine(to: p(tip.x + nx * headHalf, tip.y + ny * headHalf))
        path.addQuadCurve(
            to: p(tip.x - nx * headHalf, tip.y - ny * headHalf),
            control: p(tip.x + dx / len * headHalf * 1.6, tip.y + dy / len * headHalf * 1.6)
        )
        path.addLine(to: p(foot.x - nx * footHalf, foot.y - ny * footHalf))
        path.addQuadCurve(
            to: p(foot.x + nx * footHalf, foot.y + ny * footHalf),
            control: p(foot.x - dx / len * footHalf, foot.y - dy / len * footHalf)
        )
        path.closeSubpath()
        return path
    }
}

// MARK: Slow wave — the same sound, drawn out

/// One long, low swell: the recording played at a gentler rate.
struct SlowWave: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let y = rect.midY, h = rect.height / 2, w = rect.width
        path.move(to: CGPoint(x: rect.minX, y: y))
        path.addCurve(to: CGPoint(x: rect.minX + w / 2, y: y),
                      control1: CGPoint(x: rect.minX + w * 0.14, y: y - h * 1.1),
                      control2: CGPoint(x: rect.minX + w * 0.36, y: y - h * 1.1))
        path.addCurve(to: CGPoint(x: rect.maxX, y: y),
                      control1: CGPoint(x: rect.minX + w * 0.64, y: y + h * 1.1),
                      control2: CGPoint(x: rect.minX + w * 0.86, y: y + h * 1.1))
        return path
    }
}

// MARK: Ring of twenty — words carried from a county

/// Twenty notches around a ring, one for each word a county road carries. Carried
/// notches are longer and in the accent, so the count never rides on colour
/// alone. The notches fill in
/// order on first appearance; Reduce Motion shows them filled.
struct RingOfTwenty: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let carried: Int
    var total: Int = 20
    var size: CGFloat = 44
    var accent: Color = Theme.atlasGold
    /// A numeral set inside the ring at larger sizes.
    var numeral: Int? = nil
    var fills = true

    @State private var shown: Double = 0

    var body: some View {
        ZStack {
            // The ring the notches are cut into; without it a full set reads as a spinner.
            Circle()
                .inset(by: size * 0.5 / 12)
                .stroke(Theme.inkFaint.opacity(0.7), lineWidth: max(0.75, size / 44))
            RingNotches(total: total, from: 0, to: shown, long: true)
                .stroke(accent, style: StrokeStyle(lineWidth: max(1.2, size / 22), lineCap: .round))
            RingNotches(total: total, from: shown, to: Double(total), long: false)
                .stroke(Theme.inkFaint, style: StrokeStyle(lineWidth: max(0.8, size / 36), lineCap: .round))
            if let numeral {
                Text("\(numeral)")
                    .font(.system(size: size * 0.24, weight: .semibold, design: .serif))
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
            }
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(carried) of \(total) words carried")
        .onAppear {
            let target = Double(min(carried, total))
            guard shown != target else { return }
            if reduceMotion || !fills {
                shown = target
            } else {
                withAnimation(.easeInOut(duration: 0.9).delay(0.15)) { shown = target }
            }
        }
    }
}

/// Radial notches `from ..< to` around a 24-unit ring, starting at twelve o'clock
/// and running clockwise. Fractional bounds let the fill animate notch by notch.
private struct RingNotches: Shape {
    let total: Int
    var from: Double
    var to: Double
    let long: Bool

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(from, to) }
        set { from = newValue.first; to = newValue.second }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let u = min(rect.width, rect.height) / 24
        let c = CGPoint(x: rect.midX, y: rect.midY)
        // Short notches at the rim read as a cut ring, not rays around a disc.
        let inner = (long ? 8.2 : 9.3) * u
        let outer = 11 * u
        for i in 0..<total where Double(i) >= from.rounded(.down) && Double(i) < to.rounded(.down) {
            let degrees = (Double(i) + 0.5) * 360 / Double(total)
            let a = (degrees - 90) * .pi / 180
            path.move(to: CGPoint(x: c.x + cos(a) * inner, y: c.y + sin(a) * inner))
            path.addLine(to: CGPoint(x: c.x + cos(a) * outer, y: c.y + sin(a) * outer))
        }
        return path
    }
}

#Preview("Verdict and carry") {
    HStack(spacing: 24) {
        FadaTick(size: 44)
        RingOfTwenty(carried: 7, size: 64, numeral: 7)
        RingOfTwenty(carried: 20, size: 24)
    }
    .padding()
    .background(Theme.bg)
}
