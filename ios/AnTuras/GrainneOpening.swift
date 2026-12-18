import SwiftUI

struct GrainneOpening: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    private enum Step { case portrait, island, bay }
    let begin: (CountyStoryMode) -> Void
    let onOpenName: () -> Void
    let onOpenPlace: () -> Void
    @State private var step = Step.portrait
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @AccessibilityFocusState private var readingTitle: Bool
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 44

    private let sea = Color(light: 0x10323C, dark: 0x0A252F)
    private let night = Color(light: 0x0B151D, dark: 0x080F16)
    private let brass = Color(light: 0xF6D396, dark: 0xF6D396)

    var body: some View {
        GeometryReader { geo in
            let h = geo.size.height
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 0) {
                        header.id("opening-top")
                        if step == .portrait {
                            if typeSize.isAccessibilitySize {
                                portrait(width: geo.size.width, height: 240, top: 0)
                            }
                            crossing(height: h)
                        } else {
                            island(height: h)
                        }
                        actions
                    }
                    .frame(maxWidth: 680, minHeight: h, alignment: .top)
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(Theme.salt)
                    .background(alignment: .top) {
                        if step == .portrait && !typeSize.isAccessibilitySize {
                            portrait(width: geo.size.width, height: max(430, h * 0.81),
                                     top: geo.safeAreaInsets.top)
                        }
                    }
                }
                .onChange(of: step) { _, _ in
                    proxy.scrollTo("opening-top", anchor: .top)
                    readingTitle = true
                }
            }
        }
        .background((step == .portrait ? night : sea).ignoresSafeArea())
        .statusBarHidden()
    }

    private var header: some View {
        let stacked = step == .portrait && typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(spacing: 4)) : AnyLayout(HStackLayout())
        return layout {
            if step == .portrait {
                AnTurasWordmark(color: Theme.salt, oghamColor: brass)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .padding(.leading, 8)
            } else {
                Button { move(to: step == .bay ? .island : .portrait) } label: {
                    Image(systemName: "chevron.left").font(.headline).frame(width: 44, height: 44)
                }
                .accessibilityLabel(step == .bay ? "Back to Ireland" : "Back to Gráinne")
            }
            if !stacked { Spacer() }
            Menu {
                Button("A name you carry", action: onOpenName)
                Button("A place you know", action: onOpenPlace)
            } label: {
                if step == .portrait {
                    Label("Find a name or place", systemImage: "magnifyingglass")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(brass)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(minHeight: 44)
                } else {
                    Image(systemName: "magnifyingglass").font(.title3).frame(width: 44, height: 44)
                }
            }
            .accessibilityLabel("Find a name or place")
        }
        .overlay {
            if step != .portrait && !typeSize.isAccessibilitySize {
                context(step == .island ? "Ireland" : "County Mayo")
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private func move(to next: Step) {
        Haptics.tap()
        readingTitle = false
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.32)) { step = next }
    }

    private func heading(_ text: String) -> some View {
        Text(text)
            .font(.tide(scaledSize: titleSize))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .accessibilityFocused($readingTitle)
    }

    private func context(_ title: String) -> some View {
        Text(title.uppercased()).font(.caption.weight(.bold))
            .tracking(2).foregroundStyle(brass)
    }

    private func prose(_ text: String) -> some View {
        Text(text).font(.body).lineSpacing(4).fixedSize(horizontal: false, vertical: true)
    }

    private func island(height: CGFloat) -> some View {
        let revealed = step == .bay
        return VStack(spacing: 12) {
            Spacer(minLength: 0)
            OpeningMap(zoom: revealed ? 1 : 0)
                .frame(height: max(265, height * (revealed ? 0.40 : 0.48)))
                .contentShape(Rectangle())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Clew Bay on the west coast of Mayo")
                .accessibilityAddTraits(.isImage)
                .accessibilityHidden(!revealed)
                .overlay {
                    if !revealed {
                        Button { move(to: .bay) } label: {
                            Color.clear.contentShape(Rectangle())
                        }
                        .accessibilityLabel("Explore Mayo on the island map")
                    }
                }
            Spacer(minLength: 0)
            if revealed {
                heading("Rockfleet")
                OpeningSound(irish: "farraige", english: "sea", tint: brass, offersSlowReplay: true)
                    .onAppear { atlas.progress.sawRockfleetBay = true }
                    .padding(.horizontal, 24)
                prose("On the shore of Clew Bay, a castle gave Gráinne’s household shelter and a way out to sea.")
                    .padding(.horizontal, 26)
            } else {
                heading("Her son was in prison.")
                    .padding(.horizontal, 12)
                prose("Her brother was being held too. Back on the Mayo coast, her livelihood was at risk.")
                    .padding(.horizontal, 28)
            }
        }
        .multilineTextAlignment(.center)
    }

    private func portrait(width: CGFloat, height: CGFloat, top: CGFloat) -> some View {
        let full = height + top
        return ZStack {
            StoryArtImage(name: "grainne-crossing")
                .scaledToFill()
                .frame(width: width, height: full)
                .offset(x: max(0, full * 1.6 - width) * 0.27)
            LinearGradient(stops: [
                .init(color: night.opacity(0.7), location: 0),
                .init(color: .clear, location: 0.22),
                .init(color: .clear, location: 0.52),
                .init(color: night.opacity(0.92), location: 0.84),
                .init(color: night, location: 1)
            ], startPoint: .top, endPoint: .bottom)
        }
        .frame(width: width, height: full)
        .clipped()
        .offset(y: -top)
        .accessibilityHidden(true)
    }

    private func crossing(height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            if !typeSize.isAccessibilitySize {
                Spacer(minLength: max(200, height * 0.34))
            }
            context("Mayo  ·  1593")
            heading("Gráinne Ní Mháille")
            OpeningSound(irish: "Gráinne Ní Mháille", english: nil, tint: brass, offersSlowReplay: true)
                .background(night, in: RoundedRectangle(cornerRadius: 8))
            prose("What made an Irish sea captain cross the water to petition Elizabeth I?")
            Text("Imagined portrait · Generated illustration")
                .font(.footnote).foregroundStyle(Theme.salt.opacity(0.78))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 26)
        .padding(.top, typeSize.isAccessibilitySize ? 18 : 0)
    }

    private var actionTitle: String {
        switch step {
        case .portrait: "Follow Gráinne"
        case .island: "Explore Mayo"
        case .bay: "Learn Irish at Rockfleet"
        }
    }

    private var actions: some View {
        VStack(spacing: 4) {
            Button {
                switch step {
                case .portrait: move(to: .island)
                case .island: move(to: .bay)
                case .bay: begin(.learning)
                }
            } label: {
                HStack(spacing: 10) {
                    Text(actionTitle).fixedSize(horizontal: false, vertical: true)
                    if !typeSize.isAccessibilitySize { Image(systemName: "arrow.right").accessibilityHidden(true) }
                }
                .font(.headline)
                .foregroundStyle(night)
                .padding(.vertical, 16).padding(.horizontal, 12)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(Theme.salt, in: RoundedRectangle(cornerRadius: 6))
            }
            .buttonStyle(CarvePress())
            if step == .bay {
                Button { begin(.story) } label: {
                    Text("Read the story without exercises")
                        .font(.subheadline.weight(.semibold))
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .contentShape(Rectangle())
                }
            }
        }
        .padding(.horizontal, 24).padding(.top, 22).padding(.bottom, 14)
    }
}

struct OpeningSound: View {
    let irish: String
    let english: String?
    let tint: Color
    var offersSlowReplay = false
    @ObservedObject private var speech = SpeechService.shared
    @State private var played = false
    @State private var playedSlowly = false
    @State private var slowPlayback = false

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 18) { controls }.fixedSize(horizontal: true, vertical: false)
            VStack(spacing: 4) { controls }
        }
        .disabled(!speech.canSpeak(irish))
        .onDisappear { if speech.currentText == irish { speech.stop() } }
    }

    @ViewBuilder private var controls: some View {
        let prompt = offersSlowReplay ? "Hear her name in Irish" : "Hear her name"
        let replay = offersSlowReplay ? "Listen again" : "Hear her name again"
        playback(english.map { "\(irish) · \($0)" } ?? (played ? replay : prompt), slow: false)
        if offersSlowReplay && played {
            playback("Slower", slow: true)
        }
    }

    private func playback(_ title: String, slow: Bool) -> some View {
        let active = slowPlayback == slow && speech.isSpeaking(irish)
        let label = slow ? "Play \(irish) slowly" : "Listen to \(irish)" + (english.map { ", \($0)" } ?? "")
        return Button {
            slowPlayback = slow
            speech.speak(irish, rate: slow ? 0.75 : 1) { started in
                guard started else { return }
                played = true
                if slow { playedSlowly = true }
            }
        } label: {
            HStack(spacing: 8) {
                TurasGlyph(mark: slow ? .slow : (played ? .replay : .listen), size: 26, playing: active)
                Text(title).fixedSize(horizontal: false, vertical: true)
            }
            .font(.headline).foregroundStyle(tint).frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(CarvePress())
        .accessibilityIdentifier(slow ? "opening-slow" : "opening-sound")
        .accessibilityLabel(label)
        .accessibilityValue((slow ? playedSlowly : played) ? "Played" : "Ready")
    }
}

private struct OpeningMap: View, Animatable {
    @ScaledMetric(relativeTo: .title3) private var labelSize: CGFloat = 21
    var zoom: CGFloat
    var animatableData: CGFloat {
        get { zoom }
        set { zoom = newValue }
    }
    private static let counties = ContentLoader.counties()

    var body: some View {
        Canvas { context, size in
            let frame = CGRect(origin: .zero, size: size)
            var box = Ireland.fit(in: frame.insetBy(dx: 16, dy: 14))
            let bay = Ireland.point(lat: 53.84, lon: -9.74)
            let near = zoom > 0.5
            let target = CGPoint(x: box.minX + bay.x * box.height, y: box.minY + bay.y * box.height)
            box.size = CGSize(width: box.width * (1 + 4.6 * zoom), height: box.height * (1 + 4.6 * zoom))
            box.origin = CGPoint(x: target.x + (frame.midX - target.x) * zoom - bay.x * box.height,
                                 y: target.y + (frame.midY - target.y) * zoom - bay.y * box.height)
            let pin = CGPoint(x: box.minX + bay.x * box.height, y: box.minY + bay.y * box.height)
            var grid = Path()
            for x in stride(from: frame.midX.truncatingRemainder(dividingBy: 48), to: frame.width, by: 48) {
                grid.move(to: CGPoint(x: x, y: 0))
                grid.addLine(to: CGPoint(x: x, y: frame.height))
            }
            for y in stride(from: CGFloat(0), to: frame.height, by: 48) {
                grid.move(to: CGPoint(x: 0, y: y))
                grid.addLine(to: CGPoint(x: frame.width, y: y))
            }
            context.stroke(grid, with: .color(.white.opacity(0.13)), lineWidth: 0.6)
            var land = Path()
            var mayo = Path()
            for county in Self.counties {
                guard let path = CountyBoundaryAtlas.path(for: county, in: box) else { continue }
                land.addPath(path)
                if county.en == "Mayo" { mayo = path }
            }
            for width in [28.0, 15, 6] {
                context.stroke(land, with: .color(.white.opacity(0.08)), style: .init(lineWidth: width, lineJoin: .round))
            }
            context.fill(land, with: .color(Color(red: 0.84, green: 0.88, blue: 0.78)))
            context.fill(mayo, with: .color(Color(red: 0.13, green: 0.48, blue: 0.42)))
            context.stroke(land, with: .color(.black.opacity(0.32)), lineWidth: 0.72)
            let gold = Color(red: 1, green: 0.84, blue: 0.55)
            let end = CGPoint(x: max(72, pin.x - 108), y: pin.y - (near ? 12 : 78))
            var leader = Path()
            leader.move(to: pin)
            leader.addLine(to: end)
            context.stroke(leader, with: .color(gold), lineWidth: 1.4)
            let ring = CGRect(x: pin.x - 11, y: pin.y - 11, width: 22, height: 22)
            context.stroke(Path(ellipseIn: ring), with: .color(gold), lineWidth: 1.5)
            context.fill(Path(ellipseIn: ring.insetBy(dx: 5, dy: 5)), with: .color(gold))
            let label = Text(near ? "Clew Bay" : "Maigh Eo")
                .font(.tide(scaledSize: min(labelSize, 28)))
                .foregroundColor(.white)
            let resolved = context.resolve(label)
            let textSize = resolved.measure(in: size)
            let bounds = CGRect(x: end.x - textSize.width / 2, y: end.y - textSize.height - 5,
                                width: textSize.width, height: textSize.height)
            context.fill(Path(roundedRect: bounds.insetBy(dx: -7, dy: -3), cornerRadius: 6),
                         with: .color(Theme.atlantic))
            context.draw(resolved, at: CGPoint(x: bounds.midX, y: bounds.midY))
        }
        .mask(LinearGradient(stops: [
            .init(color: .clear, location: 0), .init(color: .white, location: 0.06),
            .init(color: .white, location: 0.94), .init(color: .clear, location: 1)
        ], startPoint: .top, endPoint: .bottom))
    }
}
