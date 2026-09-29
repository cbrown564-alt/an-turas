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
