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

    private var font: Font { .tide(scaledSize: size) }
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

// MARK: - Reading and listening

/// Optical square shared by inline marks. The enclosing button owns the label.
enum TurasMark: CaseIterable {
    case listen, replay, slow, chapters, story, practice, island

    func draw(in context: inout GraphicsContext, side: CGFloat, phase: Double? = nil) {
        context.scaleBy(x: side / 24, y: side / 24)
        let ink = GraphicsContext.Shading.foreground
        let weight = max(1.45, 29 / side)
        func stroke(_ path: Path, _ width: CGFloat = 1) {
            context.stroke(path, with: ink, style: .init(lineWidth: weight * width, lineCap: .round, lineJoin: .round))
        }
        func line(_ x: CGFloat, _ y: CGFloat, _ end: CGFloat, _ bottom: CGFloat, _ width: CGFloat = 1) {
            var p = Path()
            p.move(to: CGPoint(x: x, y: y))
            p.addLine(to: CGPoint(x: end, y: bottom))
            stroke(p, width)
        }
        func play(_ x: CGFloat, _ y: CGFloat, _ height: CGFloat) {
            var p = Path()
            p.move(to: CGPoint(x: x, y: y - height / 2))
            p.addLine(to: CGPoint(x: x + height * 0.78, y: y))
            p.addLine(to: CGPoint(x: x, y: y + height / 2))
            p.closeSubpath()
            context.fill(p, with: ink)
            stroke(p, 0.94)
        }
        switch self {
        case .listen:
            play(3, 12, 11)
            for i in 0..<2 {
                let h = CGFloat(4 + 4 * i)
                let x = CGFloat(14 + 4 * i)
                var arc = Path()
                arc.move(to: CGPoint(x: x, y: 12 - h))
                arc.addQuadCurve(to: CGPoint(x: x, y: 12 + h), control: CGPoint(x: x + h * 0.82, y: 12))
                stroke(arc, 1.15)
            }
        case .replay:
            play(10, 12.5, 7)
            var arc = Path()
            arc.addArc(center: CGPoint(x: 12, y: 12.5), radius: 9,
                       startAngle: .degrees(193), endAngle: .degrees(-90), clockwise: true)
            stroke(arc, 1.12)
            line(12, 3.5, 8.5, 3.5)
            line(8.5, 3.5, 11.3, 1.3)
            line(8.5, 3.5, 11.3, 6)
        case .slow:
            if phase == nil {
                play(10, 7.5, 7)
            } else {
                // Keep the slow speed identifiable even with the tracer at rest.
                line(8.5, 6, 8.5, 9, 1.4)
                line(12, 3.5, 12, 11.5, 1.4)
                line(15.5, 5, 15.5, 10, 1.4)
            }
            let swell = SlowWave().path(in: CGRect(x: 2, y: 14, width: 20, height: 6))
            stroke(swell, 1.13)
            if let phase, let crest = swell.trimmedPath(from: 0, to: 0.5 - 0.48 * cos(phase * 2 * .pi)).currentPoint {
                context.fill(Path(ellipseIn: CGRect(x: crest.x - 2, y: crest.y - 2, width: 4, height: 4)), with: ink)
            }
        case .chapters:
            let cover = Path(roundedRect: CGRect(x: 4, y: 2.5, width: 16, height: 19), cornerRadius: 2.3)
            stroke(cover)
            line(8, 3, 8, 21, 0.86)
            for y: CGFloat in [8, 12, 16] { line(11.5, y, y == 16 ? 14 : 16.5, y) }
        case .story, .practice:
            for sign: CGFloat in [-1, 1] {
                func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: 12 + x * sign, y: y) }
                var leaf = Path()
                leaf.move(to: pt(0, 7.5))
                leaf.addQuadCurve(to: pt(10, 5), control: pt(4, 4.3))
                leaf.addLine(to: pt(10, 17.8))
                leaf.addQuadCurve(to: pt(0, 20.5), control: pt(4, 17))
                leaf.closeSubpath()
                stroke(leaf)
                if self == .story || sign < 0 {
                    for y: CGFloat in [9, 12.5] {
                        var rule = Path()
                        rule.move(to: pt(3, y + 1))
                        rule.addQuadCurve(to: pt(7, y), control: pt(5, y))
                        stroke(rule, 0.78)
                    }
                } else {
                    play(15, 11.8, 5.1)
                }
            }
        case .island:
            stroke(Path(ellipseIn: CGRect(x: 1.5, y: 1.5, width: 21, height: 21)), 0.86)
            context.fill(IrelandOutline().path(in: CGRect(x: 4, y: 4.6, width: 16, height: 14.8)), with: ink)
        }
    }
}

struct TurasGlyph: View {
    let mark: TurasMark
    var size: CGFloat = 24
    var playing = false
    var animates = true
    var rippleDiameter: CGFloat?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if playing && animates && !reduceMotion {
                PlaybackClock { seconds in drawing(at: seconds) }
            } else {
                drawing(at: nil)
            }
        }
        .frame(width: rippleDiameter ?? size, height: rippleDiameter ?? size)
        .accessibilityHidden(true)
    }

    private func drawing(at seconds: TimeInterval?) -> some View {
        Canvas { context, bounds in
            if let diameter = rippleDiameter {
                for ring in 0..<3 {
                    let i = Double(ring)
                    let phase = seconds.map { ($0 / 1.6 + i / 3).truncatingRemainder(dividingBy: 1) }
                    let inner = size + 6
                    let d = phase.map { diameter - (diameter - inner) * pow(1 - $0, 2.2) }
                        ?? (inner + (diameter - inner) * (i + 1) / 4)
                    let circle = CGRect(x: (diameter - d) / 2, y: (diameter - d) / 2, width: d, height: d)
                    let color = phase.map { Theme.moss.opacity(0.72 * (1 - $0)) }
                        ?? Theme.line.opacity((playing ? 0.95 : 0.6) - i * 0.16)
                    context.stroke(Path(ellipseIn: circle), with: .color(color), lineWidth: 1)
                }
            }
            context.translateBy(x: (bounds.width - size) / 2, y: (bounds.height - size) / 2)
            let period = mark == .slow ? 1.65 : 0.85
            let phase = seconds.map { ($0 / period).truncatingRemainder(dividingBy: 1) }
            if playing && (mark == .listen || mark == .replay) {
                context.scaleBy(x: size / 24, y: size / 24)
                for (index, peak) in [4.0, 7, 10, 6, 3.5].enumerated() {
                    let wave = phase.map { 0.72 + 0.28 * sin(2 * .pi * ($0 - Double(index) * 0.22)) } ?? 1
                    let h = peak * wave
                    let bar = CGRect(x: Double(index) * 4.5 + 1.75, y: 12 - h, width: 2.5, height: h * 2)
                    context.fill(Path(roundedRect: bar, cornerRadius: 1.25), with: .foreground)
                }
            } else {
                mark.draw(in: &context, side: size, phase: playing ? (phase ?? 0.25) : nil)
            }
        }
    }
}

/// Exists only while the clip is active. Each playback starts at the same
/// position, and the rings and waveform share one refresh schedule.
private struct PlaybackClock<Content: View>: View {
    @State private var start = Date()
    let content: (TimeInterval) -> Content

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30)) { tick in
            content(max(0, tick.date.timeIntervalSince(start)))
        }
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

// MARK: Quarter days and the year as a ring

/// The four old quarter days that divide the Irish year.
enum QuarterDay: Int, CaseIterable, Identifiable {
    case imbolc, bealtaine, lunasa, samhain

    var id: Int { rawValue }

    var name: String {
        switch self {
        case .imbolc: return "Imbolc"
        case .bealtaine: return "Bealtaine"
        case .lunasa: return "Lúnasa"
        case .samhain: return "Samhain"
        }
    }

    var month: Int { [2, 5, 8, 11][rawValue] }
    var dateLabel: String { "1 \(["February", "May", "August", "November"][rawValue])" }

    func date(inYearOf reference: Date, calendar: Calendar = .current) -> Date {
        let year = calendar.component(.year, from: reference)
        return calendar.date(from: DateComponents(year: year, month: month, day: 1)) ?? reference
    }

    /// The next quarter day on or after `date`, wrapping into the next year.
    static func next(after date: Date, calendar: Calendar = .current) -> QuarterDay {
        let today = calendar.startOfDay(for: date)
        return allCases.first { $0.date(inYearOf: today, calendar: calendar) >= today } ?? .imbolc
    }
}

/// A small drawing for each quarter day on a horizon line: the first shoot,
/// the high sun, three bending stalks, a crescent over the darkening half.
struct QuarterDayGlyph: View {
    let day: QuarterDay
    var size: CGFloat = 24

    var body: some View {
        let u = size / 24
        let line = StrokeStyle(lineWidth: max(1, 1.5 * u), lineCap: .round, lineJoin: .round)
        let thin = StrokeStyle(lineWidth: max(0.75, 1 * u), lineCap: .round)
        Canvas { context, _ in
            func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * u, y: y * u) }
            func segment(_ a: CGPoint, _ b: CGPoint) -> Path {
                var path = Path(); path.move(to: a); path.addLine(to: b); return path
            }
            let ink = GraphicsContext.Shading.color(Theme.ink)
            let faint = GraphicsContext.Shading.color(Theme.inkFaint)
            let gold = GraphicsContext.Shading.color(Theme.atlasGold)
            let moss = GraphicsContext.Shading.color(Theme.moss)

            switch day {
            case .imbolc:
                context.stroke(segment(p(2.5, 15.5), p(21.5, 15.5)), with: ink, style: line)
                context.stroke(segment(p(12, 15.5), p(12, 10)), with: ink, style: line)
                var leaf = Path()
                leaf.move(to: p(12, 12))
                leaf.addCurve(to: p(8, 8.6), control1: p(12, 9.5), control2: p(9.8, 8.3))
                leaf.addCurve(to: p(12, 12), control1: p(8, 10.8), control2: p(9.8, 12))
                leaf.move(to: p(12, 10.5))
                leaf.addCurve(to: p(16.2, 7), control1: p(12, 8), control2: p(14.2, 6.7))
                leaf.addCurve(to: p(12, 10.5), control1: p(16.2, 9.3), control2: p(14.2, 10.5))
                context.stroke(leaf, with: moss, style: line)
                context.stroke(segment(p(7, 18.5), p(17, 18.5)), with: faint, style: thin)
            case .bealtaine:
                context.stroke(segment(p(2.5, 17), p(21.5, 17)), with: ink, style: line)
                context.stroke(Path(ellipseIn: CGRect(x: 8.8 * u, y: 5.8 * u, width: 6.4 * u, height: 6.4 * u)), with: gold, style: line)
                var rays = Path()
                for k in 0..<8 {
                    let a = Double(k) * .pi / 4
                    rays.move(to: p(12 + 4.9 * sin(a), 9 - 4.9 * cos(a)))
                    rays.addLine(to: p(12 + 6.4 * sin(a), 9 - 6.4 * cos(a)))
                }
                context.stroke(rays, with: gold, style: thin)
            case .lunasa:
                context.stroke(segment(p(2.5, 17), p(21.5, 17)), with: ink, style: line)
                var stalks = Path()
                stalks.move(to: p(8.5, 17))
                stalks.addCurve(to: p(5.5, 7.5), control1: p(8.5, 12.5), control2: p(7.5, 9.5))
                stalks.move(to: p(12, 17)); stalks.addLine(to: p(12, 5.5))
                stalks.move(to: p(15.5, 17))
                stalks.addCurve(to: p(18.5, 7.5), control1: p(15.5, 12.5), control2: p(16.5, 9.5))
                context.stroke(stalks, with: ink, style: line)
                for (x, y, degrees) in [(5.2, 6.6, -40.0), (12, 4.4, 0), (18.8, 6.6, 40)] {
                    let head = Path(ellipseIn: CGRect(x: -1.1 * u, y: -1.9 * u, width: 2.2 * u, height: 3.8 * u))
                        .applying(CGAffineTransform(rotationAngle: degrees * .pi / 180))
                        .applying(CGAffineTransform(translationX: x * u, y: y * u))
                    context.fill(head, with: gold)
                }
            case .samhain:
                context.stroke(segment(p(2.5, 17), p(21.5, 17)), with: ink, style: line)
                let disc = Path(ellipseIn: CGRect(x: 6.94 * u, y: 3.5 * u, width: 12 * u, height: 12 * u))
                let bite = Path(ellipseIn: CGRect(x: 10.92 * u, y: 2.62 * u, width: 9.76 * u, height: 9.76 * u))
                context.stroke(disc.subtracting(bite), with: ink, style: line)
                for x in [5.0, 9, 13, 17] {
                    context.stroke(segment(p(x, 19.6), p(x + 2, 19.6)), with: faint, style: thin)
                }
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Roth na bliana: the year as a ring. Twelve month notches, the four quarter
/// days cut deeper and named outside the ring, and a gold mark for today that
/// travels round from the turn of the year when it first appears. The whole
/// wheel is one accessibility element that reads today and the quarter days.
struct YearWheel: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var today: Date = Date()
    var calendar: Calendar = .current

    @State private var shownAngle: Double = 0

    private let ring: CGFloat = 76

    var body: some View {
        let angle = Self.angle(for: today, calendar: calendar)
        let next = QuarterDay.next(after: today, calendar: calendar)
        ZStack {
            Circle()
                .stroke(Theme.inkFaint, lineWidth: 1)
                .frame(width: ring * 2, height: ring * 2)
            WheelTicks(radius: ring, angles: (0..<12).map { Double($0) * 30 }, inner: 0, outer: 4)
                .stroke(Theme.inkFaint, lineWidth: 1)
            WheelTicks(radius: ring, angles: QuarterDay.allCases.map { Self.angle(for: $0.date(inYearOf: today, calendar: calendar), calendar: calendar) }, inner: -8, outer: 10)
                .stroke(Theme.ink, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))

            ForEach(QuarterDay.allCases) { day in
                let a = Self.angle(for: day.date(inYearOf: today, calendar: calendar), calendar: calendar)
                VStack(spacing: 2) {
                    QuarterDayGlyph(day: day, size: 26)
                    Text(day.name)
                        .font(.system(size: 13, weight: .semibold, design: .serif))
                        .foregroundStyle(day == next ? Theme.ink : Theme.inkSoft)
                        .fixedSize()
                }
                .offset(Self.offset(angle: a, radius: ring + 48))
            }

            Circle()
                .fill(Theme.atlasGold)
                .overlay(Circle().stroke(Theme.bg, lineWidth: 2))
                .frame(width: 13, height: 13)
                .offset(y: -ring)
                .rotationEffect(.degrees(shownAngle))

            VStack(spacing: 2) {
                Text("Inniu")
                    .font(.system(size: 19, weight: .semibold, design: .serif))
                    .foregroundStyle(Theme.ink)
                Text(today.formatted(.dateTime.day().month(.wide)))
                    .font(.caption)
                    .foregroundStyle(Theme.inkSoft)
            }
        }
        .frame(width: (ring + 86) * 2, height: (ring + 70) * 2)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("The year as a ring")
        .accessibilityValue(
            "Today, \(today.formatted(.dateTime.day().month(.wide))). Next quarter day: \(next.name), \(next.dateLabel). "
            + QuarterDay.allCases.map { "\($0.name), \($0.dateLabel)" }.joined(separator: "; ")
        )
        .onAppear {
            guard shownAngle != angle else { return }
            if reduceMotion {
                shownAngle = angle
            } else {
                withAnimation(.easeOut(duration: 0.5 + angle / 360 * 0.9).delay(0.2)) { shownAngle = angle }
            }
        }
    }

    /// Degrees clockwise from twelve o'clock, where the year turns.
    static func angle(for date: Date, calendar: Calendar = .current) -> Double {
        let day = Double(calendar.ordinality(of: .day, in: .year, for: date) ?? 1) - 1
        let days = Double(calendar.range(of: .day, in: .year, for: date)?.count ?? 365)
        return day / days * 360
    }

    private static func offset(angle: Double, radius: CGFloat) -> CGSize {
        let a = angle * .pi / 180
        return CGSize(width: radius * sin(a), height: -radius * cos(a))
    }
}

private struct WheelTicks: Shape {
    let radius: CGFloat
    let angles: [Double]
    let inner: CGFloat
    let outer: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let c = CGPoint(x: rect.midX, y: rect.midY)
        for degrees in angles {
            let a = degrees * .pi / 180
            path.move(to: CGPoint(x: c.x + sin(a) * (radius + inner), y: c.y - cos(a) * (radius + inner)))
            path.addLine(to: CGPoint(x: c.x + sin(a) * (radius + outer), y: c.y - cos(a) * (radius + outer)))
        }
        return path
    }
}

#Preview("Year") {
    VStack(spacing: 24) {
        HStack(spacing: 18) {
            ForEach(QuarterDay.allCases) { QuarterDayGlyph(day: $0, size: 44) }
        }
        YearWheel()
    }
    .padding()
    .background(Theme.bg)
}

// MARK: - County objects
// Interpretive signs, never facsimiles. Avoid invented inscriptions and figures.
// The small cuts disappear at list size so the silhouette stays legible.
struct LaunchObjectMark: View {
    let kind: LaunchObjectKind
    var compact = false

    var body: some View {
        Canvas { context, size in
            let side = min(size.width, size.height)
            let detail = !compact && side >= 84
            let scale = side / 64
            context.translateBy(x: (size.width - side) / 2, y: (size.height - side) / 2)
            context.scaleBy(x: scale, y: scale)
            let edge: CGFloat = detail ? 1.05 : 1.8
            let gold = Theme.weatheredGold
            let stone = Theme.stone
            func cut(_ path: Path, _ color: Color = Theme.ink, _ width: CGFloat = 1) {
                context.stroke(path, with: .color(color), style: .init(lineWidth: edge * width, lineCap: .round, lineJoin: .round))
            }
            func face(_ path: Path, _ tint: Color) {
                context.fill(path, with: .color(Theme.raised))
                context.fill(path, with: .color(tint.opacity(0.19)))
                cut(path)
            }
            func circle(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat) -> Path {
                Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: 2 * radius, height: 2 * radius))
            }
            func lines(_ vertices: [(CGFloat, CGFloat)], closed: Bool = false) -> Path {
                var path = Path()
                path.addLines(vertices.map { CGPoint(x: $0.0, y: $0.1) })
                if closed { path.closeSubpath() }
                return path
            }
            func dot(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, _ color: Color) {
                context.fill(circle(x, y, radius), with: .color(color))
            }
            switch kind {
            case .cross:
                cut(circle(32, 23, 13), stone, 4 / edge)
                cut(circle(32, 23, 15))
                cut(circle(32, 23, 11))
                face(lines([(27, 4), (37, 4), (36, 18), (50, 17), (50, 29), (36, 28),
                            (38, 52), (26, 52), (28, 28), (14, 29), (14, 17), (28, 18)], closed: true), stone)
                face(lines([(22, 52), (42, 52), (45, 59), (19, 59)], closed: true), stone)
                cut(circle(32, 23, 4), gold)
                dot(32, 23, 1.5, Theme.ink)
                if detail {
                    for y: CGFloat in [31, 38, 45] {
                        cut(Path(CGRect(x: 29.5, y: y, width: 5, height: 5)), stone, 0.72)
                    }
                    for x: CGFloat in [20, 44] { cut(circle(x, 23, 2.5), stone, 0.85) }
                    cut(lines([(32, 8), (32, 15)]), stone)
                    cut(lines([(24, 55), (40, 55)]), stone, 0.7)
                }
            case .penny:
                context.translateBy(x: 32, y: 32)
                context.rotate(by: .degrees(-12))
                face(circle(0, 0, 25.5), gold)
                cut(circle(0, 0, 18), gold)
                let count = detail ? 36 : 20
                for i in 0..<count {
                    let a = CGFloat(i) * 2 * .pi / CGFloat(count)
                    dot(cos(a) * 22, sin(a) * 22, detail ? 0.86 : 1.25, gold)
                }
                for _ in 0..<4 {
                    cut(lines([(0, 0), (0, 16)]), Theme.ink, detail ? 2 : 1.5)
                    cut(lines([(-3, 15), (3, 15)]))
                    cut(circle(7, 7, 2.4), gold)
                    if detail {
                        dot(7, 7, 0.8, Theme.ink)
                        cut(lines([(2.6, 3), (2.6, 12)]), gold, 0.7)
                    }
                    context.rotate(by: .degrees(90))
                }
                face(circle(0, 0, 3), gold)
            case .castle:
                let keep = lines([(10, 46), (13, 24), (13, 18), (18, 18), (18, 22), (23, 22),
                                  (23, 9), (28, 9), (28, 13), (35, 13), (35, 9), (41, 9),
                                  (41, 22), (46, 22), (46, 18), (51, 18), (51, 24), (54, 46)], closed: true)
                face(keep, stone)
                context.fill(lines([(35, 14), (40, 11), (40, 23), (43, 45), (35, 45)], closed: true), with: .color(stone.opacity(0.3)))
                cut(lines([(23, 22), (21, 46)]))
                cut(lines([(41, 22), (43, 46)]))
                for x: CGFloat in [17, 29, 35, 47] {
                    let y: CGFloat = x == 17 || x == 47 ? 30 : 21
                    cut(lines([(x, y), (x, y + 4)]), Theme.ink, 1.3)
                }
                var arch = Path()
                arch.move(to: CGPoint(x: 28, y: 46))
                arch.addLine(to: CGPoint(x: 28, y: 37))
                arch.addQuadCurve(to: CGPoint(x: 32, y: 32), control: CGPoint(x: 28, y: 34))
                arch.addQuadCurve(to: CGPoint(x: 36, y: 37), control: CGPoint(x: 36, y: 34))
                arch.addLine(to: CGPoint(x: 36, y: 46))
                context.fill(arch, with: .color(Theme.ink))
                if detail {
                    cut(lines([(24, 16), (40, 16)]), stone, 0.7)
                    for x: CGFloat in [14, 44] {
                        cut(lines([(x, 26), (x + 6, 26)]), stone, 0.7)
                        cut(lines([(x, 39), (x + 4, 39)]), stone, 0.7)
                    }
                }
                for i in 0..<2 {
                    let x = CGFloat(6 + i * 8)
                    cut(SlowWave().path(in: CGRect(x: x, y: 49 + CGFloat(i) * 5, width: 64 - 2 * x, height: 4)), Theme.moss)
                }
            }
        }
    }
}

#if DEBUG
struct GlyphStudy: View {
    @State private var active: TurasMark?
    @State private var reduced = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                AnTurasWordmark()
                Toggle("Still playback marks", isOn: $reduced)
                HStack {
                    ForEach([TurasMark.listen, .replay, .slow], id: \.self) { mark in
                        Button {
                            active = active == mark ? nil : mark
                        } label: {
                            VStack {
                                TurasGlyph(mark: mark, size: 40, playing: active == mark, animates: !reduced)
                                Text(String(describing: mark).capitalized)
                            }
                            .frame(maxWidth: .infinity, minHeight: 88)
                        }
                        .buttonStyle(CarvePress())
                        .accessibilityValue(active == mark ? "Active" : "Idle")
                    }
                }
                .foregroundStyle(Theme.salt)
                .background(Theme.atlantic, in: RoundedRectangle(cornerRadius: 12))
                ForEach([20, 28, 40], id: \.self) { size in
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 7), spacing: 16) {
                        ForEach(TurasMark.allCases, id: \.self) { mark in
                            TurasGlyph(mark: mark, size: CGFloat(size))
                        }
                    }
                    .foregroundStyle(Theme.moss)
                }
                Divider()
                HStack {
                    ForEach(StorySign.allCases, id: \.self) { sign in
                        StoryGlyph(sign: sign).frame(maxWidth: .infinity)
                    }
                }
                ForEach([false, true], id: \.self) { compact in
                    HStack {
                        ForEach([LaunchObjectKind.cross, .penny, .castle], id: \.self) { kind in
                            LaunchObjectMark(kind: kind, compact: compact)
                                .frame(height: compact ? 52 : 110)
                        }
                    }
                }
                HStack {
                    ForEach(QuarterDay.allCases) { day in
                        QuarterDayGlyph(day: day, size: 42).frame(maxWidth: .infinity)
                    }
                    FadaTick(size: 38)
                }
            }
            .padding(20)
        }
        .background(Theme.bg)
    }
}

#Preview("Glyph Lab") { GlyphStudy() }
#endif

// MARK: - Rockfleet and the source shelf

/// Small interpretive drawings. The tower, ship and shore share a waterline.
/// The two source marks identify media without supplying text or inscriptions.
enum StorySign: CaseIterable {
    case ship, tower, shore, papers, stone
}

struct StoryGlyph: View {
    let sign: StorySign
    var size: CGFloat = 44
    var ink = Theme.ink
    var accent = Theme.moss

    var body: some View {
        Canvas { ctx, _ in
            let scale = size / 48
            ctx.scaleBy(x: scale, y: scale)
            let weight = max(1.45, 1.25 / scale)
            func trace(_ path: Path, _ color: Color, _ width: CGFloat = 1) {
                ctx.stroke(path, with: .color(color), style: .init(lineWidth: weight * width, lineCap: .round, lineJoin: .round))
            }
            func line(_ points: [(CGFloat, CGFloat)], _ color: Color, fill: Double = 0, width: CGFloat = 1) {
                var p = Path()
                p.addLines(points.map { CGPoint(x: $0.0, y: $0.1) })
                if fill > 0 {
                    p.closeSubpath()
                    ctx.fill(p, with: .color(color.opacity(fill)))
                }
                trace(p, color, width)
            }
            func water(_ x: CGFloat, _ y: CGFloat, _ length: CGFloat) {
                trace(SlowWave().path(in: CGRect(x: x, y: y, width: length, height: 3.5)), accent)
            }
            switch sign {
            case .ship:
                line([(23, 5), (23, 32)], ink)
                line([(23, 5), (34, 7), (23, 10)], accent, fill: 0.85)
                var sail = Path()
                sail.move(to: CGPoint(x: 19, y: 9))
                sail.addQuadCurve(to: CGPoint(x: 6, y: 27), control: CGPoint(x: 13, y: 21))
                sail.addQuadCurve(to: CGPoint(x: 19, y: 25), control: CGPoint(x: 12, y: 24))
                sail.closeSubpath()
                ctx.fill(sail, with: .color(accent.opacity(0.25)))
                trace(sail, ink)
                line([(27, 13), (39, 26), (27, 25)], ink, fill: 0.12)
                line([(3, 30), (16, 32), (33, 31), (45, 27), (38, 35), (13, 36)], ink, fill: 0.85)
                water(6, 38, 35)
            case .tower:
                line([(10, 35), (13, 25), (13, 7), (18, 7), (18, 10), (23, 10),
                      (23, 7), (29, 7), (35, 11), (35, 28), (38, 35)], ink, fill: 0.12)
                line([(29, 7), (29, 27), (31, 35), (38, 35), (35, 28), (35, 11)], ink, fill: 0.48)
                line([(13, 14), (29, 14)], ink, width: 0.8)
                line([(19, 18), (19, 21)], ink, width: 1.4)
                line([(24, 24), (24, 27)], ink)
                line([(16, 35), (16, 30), (18, 28), (20, 30), (20, 35)], ink, fill: 0.8)
                line([(4, 35), (44, 35)], ink)
                water(7, 38, 34)
            case .shore:
                line([(3, 19), (12, 12), (21, 15), (28, 22), (36, 21), (45, 26)], ink)
                line([(3, 26), (13, 21), (23, 23), (26, 27), (33, 29), (3, 29)], ink, fill: 0.19)
                line([(12, 25), (10, 29)], ink)
                line([(19, 26), (18, 29)], ink)
                line([(34, 29), (45, 29)], accent)
                water(7, 32, 24)
                water(18, 38, 25)
                ctx.fill(Path(ellipseIn: CGRect(x: 32, y: 9, width: 7, height: 7)), with: .color(accent))
            case .papers:
                line([(8, 10), (31, 4), (40, 36), (16, 43)], accent, fill: 0.18)
                let sheet = Path(CGRect(x: 12, y: 9, width: 25, height: 31))
                ctx.fill(sheet, with: .color(Theme.raised))
                trace(sheet, ink)
                for y: CGFloat in [16, 21, 26, 31] {
                    line([(17, y), (y == 31 ? 23 : 31, y)], ink, width: 0.8)
                }
                line([(29, 34), (28, 44), (32, 41), (36, 44), (35, 34)], accent, fill: 0.8)
                ctx.fill(Path(ellipseIn: CGRect(x: 27, y: 29, width: 10, height: 10)), with: .color(accent))
            case .stone:
                line([(10, 41), (14, 10), (24, 4), (34, 9), (38, 41)], ink, fill: 0.10)
                line([(24, 4), (27, 41), (38, 41), (34, 9)], ink, fill: 0.28)
                line([(17, 34), (19, 15)], ink, width: 0.8)
                line([(5, 41), (43, 41)], accent)
                line([(9, 37), (5, 33)], accent)
                line([(39, 38), (42, 32)], accent)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// The same surveyed outline as the map, fitted inside a word ring.
struct CountySilhouette: Shape {
    let name: String
    private static let counties = ContentLoader.counties()

    func path(in rect: CGRect) -> Path {
        guard let county = Self.counties.first(where: { $0.en == name }),
              let outline = CountyBoundaryAtlas.path(for: county, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        else { return Path() }
        let bounds = outline.boundingRect
        guard !bounds.isEmpty else { return Path() }
        let scale = min(rect.width / bounds.width, rect.height / bounds.height)
        return outline.applying(CGAffineTransform(translationX: rect.midX, y: rect.midY)
            .scaledBy(x: scale, y: scale)
            .translatedBy(x: -bounds.midX, y: -bounds.midY))
    }
}

// MARK: Atlas tabs

extension AtlasTab {
    var title: String {
        switch self {
        case .island: "An tOileán"
        case .story: "An Scéal"
        case .collection: "An Cnuasach"
        case .returning: "Ar Ais"
        }
    }

    /// The system tab bar takes a template image. Keep every frame on the
    /// same optical centre so a moving page never shifts the tab caption.
    func glyph(selected: Bool, progress t: CGFloat, scale: CGFloat) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        return UIGraphicsImageRenderer(size: CGSize(width: 28, height: 26), format: format).image { renderer in
            let c = renderer.cgContext
            c.setLineJoin(.round)
            c.setLineCap(.round)
            c.setLineWidth(selected ? 2.1 : 1.7)
            let lift = sin(.pi * t)
            func stroke(_ points: [CGPoint]) {
                c.addLines(between: points)
                c.strokePath()
            }
            func cut(_ draw: () -> Void) {
                c.saveGState()
                c.setBlendMode(.clear)
                draw()
                c.restoreGState()
            }
            switch self {
            case .island:
                let radius = 11.25 + 0.65 * lift
                let start = -CGFloat.pi / 2
                c.addArc(center: CGPoint(x: 14, y: 13), radius: radius, startAngle: start,
                         endAngle: start + .pi * 2 * (0.68 + 0.32 * t), clockwise: false)
                c.strokePath()
                let height = (selected ? 16.5 : 15) + 1.6 * lift
                let coast = IrelandOutline().path(in: CGRect(x: 4, y: 13 - height / 2, width: 20, height: height))
                c.addPath(coast.cgPath)
                c.fillPath()
            case .story:
                // The two leaves meet at a low spine. The loose leaf travels
                // over the gutter as the story opens.
                for side in [-1.0, 1.0] as [CGFloat] {
                    c.saveGState()
                    c.translateBy(x: 14, y: 0)
                    c.scaleBy(x: side, y: 1)
                    c.move(to: CGPoint(x: 0, y: 6))
                    c.addQuadCurve(to: CGPoint(x: 12, y: 4), control: CGPoint(x: 5, y: 2.5))
                    c.addLine(to: CGPoint(x: 12, y: 20))
                    c.addQuadCurve(to: CGPoint(x: 0, y: 22.5), control: CGPoint(x: 5, y: 19))
                    c.closePath()
                    c.drawPath(using: selected ? .fillStroke : .stroke)
                    if selected {
                        cut { c.fill(CGRect(x: 0, y: 5, width: 0.85, height: 18.5)) }
                    }
                    c.restoreGState()
                }
                let leaf = 8 * cos(.pi * t)
                func page() {
                    stroke([CGPoint(x: 14, y: 6), CGPoint(x: 14 + leaf, y: 3.5 - 2 * lift),
                            CGPoint(x: 14 + leaf, y: 19 - 2 * lift), CGPoint(x: 14, y: 22)])
                }
                c.setLineWidth(1.45)
                if selected { cut(page) } else { page() }
            case .collection:
                // Pivot the saved pieces around their common foot.
                for side in [-1.0, 1.0] as [CGFloat] {
                    c.saveGState()
                    c.translateBy(x: 14, y: 22)
                    c.rotate(by: side * (0.36 + lift * 0.19))
                    c.addPath(CGPath(roundedRect: CGRect(x: -7, y: -17, width: 14, height: 17),
                                     cornerWidth: 1.8, cornerHeight: 1.8, transform: nil))
                    c.strokePath()
                    c.restoreGState()
                }
                let card = CGRect(x: 6.8, y: 4 - 2 * lift, width: 14.4, height: 19)
                cut { c.fill(card.insetBy(dx: -1, dy: -1)) }
                c.addPath(CGPath(roundedRect: card, cornerWidth: 2, cornerHeight: 2, transform: nil))
                c.drawPath(using: selected ? .fillStroke : .stroke)
                func ribbon() {
                    c.addLines(between: [CGPoint(x: 11, y: card.minY), CGPoint(x: 11, y: card.minY + 10),
                                         CGPoint(x: 14, y: card.minY + 8), CGPoint(x: 17, y: card.minY + 10),
                                         CGPoint(x: 17, y: card.minY)])
                    c.fillPath()
                }
                if selected { cut(ribbon) } else { ribbon() }
            case .returning:
                c.translateBy(x: 14, y: 13)
                c.saveGState()
                c.rotate(by: (1 - t) * 1.45)
                c.addArc(center: .zero, radius: 10.6, startAngle: 2.72, endAngle: -2.45, clockwise: true)
                c.strokePath()
                stroke([CGPoint(x: -8.5, y: -12), CGPoint(x: -8.5, y: -6), CGPoint(x: -2.5, y: -6)])
                c.restoreGState()
                // The rising and falling stroke echoes slow replay.
                c.move(to: CGPoint(x: -5.5, y: 1))
                c.addCurve(to: CGPoint(x: 5.5, y: 1),
                           control1: CGPoint(x: -1, y: -6 - 3 * lift),
                           control2: CGPoint(x: 1, y: 8 + 3 * lift))
                c.strokePath()
            }
        }.withRenderingMode(.alwaysTemplate)
    }
}
