import SwiftUI

private enum AtlasFilter: String, Identifiable {
    case all = "All stories"
    case tenth = "900s"
    case twelfth = "1100s"
    case sixteenth = "1500s"
    case power = "Power"
    case sea = "Sea routes"
    case writing = "Writing"
    case women = "Women’s lives"

    var id: String { rawValue }
}

private struct IslandStory: Identifiable {
    let id: String
    let name: String
    let date: String
    let location: CGPoint
    // Label positions are separate from the sites so Trim and Dublin stay selectable.
    let label: CGPoint
    let filters: [AtlasFilter]

    static let stories = [
        IslandStory(id: "Mayo", name: "Gráinne", date: "1593",
                    location: Ireland.point(lat: 53.88, lon: -9.58), label: .init(x: 0.255, y: 0.073),
                    filters: [.sixteenth, .sea, .women, .power, .writing]),
        IslandStory(id: "Offaly", name: "The cross", date: "c. 900",
                    location: Ireland.point(lat: 53.33, lon: -7.99), label: .init(x: 0.255, y: 0.927),
                    filters: [.tenth, .writing]),
        IslandStory(id: "Dublin", name: "The penny", date: "c. 997",
                    location: Ireland.point(lat: 53.34, lon: -6.27), label: .init(x: 0.745, y: 0.927),
                    filters: [.tenth, .sea, .power, .writing]),
        IslandStory(id: "Meath", name: "Trim Castle", date: "from 1172",
                    location: Ireland.point(lat: 53.55, lon: -6.79), label: .init(x: 0.745, y: 0.073),
                    filters: [.twelfth, .power])
    ]
}

struct IslandHeading: View {
    var body: some View {
        Text("An tOileán")
            .font(.tideDisplay)
            .foregroundStyle(Theme.ink)
            .accessibilityAddTraits(.isHeader)
    }
}

struct IslandAtlasView: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.journeyNamespace) private var journey
    let onOpenCounty: (String, AtlasOrigin?) -> Void
    let onOpenPersonalSearch: () -> Void

    @State private var filter: AtlasFilter = .all
    @State private var showCountyList = false

    private var stories: [IslandStory] {
        IslandStory.stories.filter { filter == .all || $0.filters.contains(filter) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                if dynamicTypeSize.isAccessibilitySize {
                    IslandHeading()
                }

                Button(action: onOpenPersonalSearch) {
                    Label("Search a name or place", systemImage: "magnifyingglass")
                        .font(.body).foregroundStyle(Theme.inkSoft)
                        .padding(.horizontal, 14)
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                        .background(Theme.raised, in: RoundedRectangle(cornerRadius: 12))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                ViewThatFits(in: .horizontal) {
                    HStack { filters.fixedSize(); Spacer(); countyList.fixedSize() }
                    VStack(alignment: .leading) { filters; countyList }
                }
                .font(.headline).foregroundStyle(Theme.moss)

                let stacked = dynamicTypeSize > .xLarge
                IslandMapSurface(stories: stories, filtered: filter != .all, completed: atlas.completedCountyNames,
                                 current: atlas.currentCountyName, onSelect: select)
                    .aspectRatio(stacked ? 1.05 : 0.75, contentMode: .fit)
                    // Keep the featured stories ahead of the 32 county paths.
                    .accessibilitySortPriority(stacked ? -1 : 0)
                    .padding(.horizontal, -16)

                if stacked {
                    ForEach(stories) { story in
                        EditorialRule()
                        let done = atlas.completedCountyNames.contains(story.id)
                        let current = atlas.currentCountyName == story.id
                        Button { select(story.id, .label(story.id)) } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(story.name).font(.tideSection)
                                Text("\(story.id) · \(story.date)").font(.body).foregroundStyle(Theme.inkSoft)
                                if done || current {
                                    Text(done ? "Completed" : "Current county")
                                        .font(.subheadline.weight(.semibold)).foregroundStyle(Theme.moss)
                                }
                            }
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .multilineTextAlignment(.leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(CarvePress())
                        .atlasSource(.label(story.id), in: journey)
                        .accessibilityLabel("\(story.name), \(story.id), \(story.date)")
                        .accessibilityValue(done ? "Completed" : current ? "Current county" : "")
                        .accessibilityIdentifier("story-\(story.id)")
                    }
                }
            }
            .padding(.horizontal, 20).padding(.vertical, 12)
            .frame(maxWidth: 580).frame(maxWidth: .infinity)
        }
        .foregroundStyle(Theme.ink)
        .background(Theme.bg.ignoresSafeArea())
        .sheet(isPresented: $showCountyList) {
            CountyListSheet { county in
                showCountyList = false
                select(county.en, nil)
            }
        }
    }

    private var filters: some View {
        HStack(spacing: 4) {
            filterMenu
            if filter != .all {
                Button { filter = .all } label: {
                    Image(systemName: "xmark.circle")
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Show all stories")
            }
        }
    }

    private var filterMenu: some View {
        Menu {
            Picker("Stories", selection: $filter) {
                Text(AtlasFilter.all.rawValue).tag(AtlasFilter.all)
                Section("By century") {
                    ForEach([AtlasFilter.tenth, .twelfth, .sixteenth]) { Text($0.rawValue).tag($0) }
                }
                Section("By theme") {
                    ForEach([AtlasFilter.power, .sea, .writing, .women]) { Text($0.rawValue).tag($0) }
                }
            }
        } label: {
            Label(filter == .all ? filter.rawValue : "\(filter.rawValue) · \(stories.count)",
                  systemImage: filter == .all ? "line.3.horizontal.decrease" : "line.3.horizontal.decrease.circle.fill")
                .frame(minHeight: 44)
        }
        .accessibilityValue(stories.count == 1 ? "1 matching story" : "\(stories.count) matching stories")
        .accessibilityIdentifier("atlas-filter")
    }

    private var countyList: some View {
        Button { showCountyList = true } label: {
            HStack { TurasGlyph(mark: .island); Text("32 counties") }.frame(minHeight: 44)
        }
    }

    private func select(_ county: String, _ origin: AtlasOrigin?) {
        Haptics.tap()
        onOpenCounty(county, origin)
    }
}

private struct IslandMapSurface: View {
    let stories: [IslandStory]
    let filtered: Bool
    let completed: Set<String>
    let current: String
    @Environment(\.journeyNamespace) private var journey
    let onSelect: (String, AtlasOrigin?) -> Void
    private static let counties = ContentLoader.counties()
    private static let outlines = counties.compactMap { county in
        let unit = CGRect(x: 0, y: 0, width: Ireland.aspect, height: 1)
        return CountyBoundaryAtlas.path(for: county, in: unit).map { (county.en, $0) }
    }
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pressed: String?

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let rect = Ireland.fit(in: CGRect(origin: .zero, size: size).insetBy(dx: 10, dy: largeLabels ? 12 : size.height * 0.15))
            let transform = CGAffineTransform(translationX: rect.minX, y: rect.minY)
                .scaledBy(x: rect.height, y: rect.height)
            let paths = Self.outlines.map { ($0.0, $0.1.applying(transform)) }
            let matches = Set(stories.map(\.id))
            let selectable = Self.counties.filter { !filtered || matches.contains($0.en) }
            ZStack {
                Canvas { ctx, _ in
                    let sea = Color(light: 0xD6E6E2, dark: 0x102932)
                    let ocean = CGRect(origin: .zero, size: size)
                    ctx.fill(Path(ocean), with: .radialGradient(Gradient(colors: [sea, sea, Theme.bg]),
                        center: CGPoint(x: rect.midX, y: rect.midY), startRadius: 0, endRadius: size.height * 0.56))
                    var grid = Path()
                    for n in -5...5 {
                        let x = rect.midX + CGFloat(n) * 42
                        let y = rect.midY + CGFloat(n) * 42
                        grid.move(to: CGPoint(x: x, y: rect.minY))
                        grid.addLine(to: CGPoint(x: x, y: rect.maxY))
                        grid.move(to: CGPoint(x: 12, y: y))
                        grid.addLine(to: CGPoint(x: size.width - 12, y: y))
                    }
                    ctx.stroke(grid, with: .color(Theme.inkSoft.opacity(0.15)), lineWidth: 0.5)
                    // Draw the coast and the interactive land from the same survey.
                    var land = Path()
                    for (_, path) in paths { land.addPath(path) }
                    for width: CGFloat in [23, 13, 6] {
                        ctx.stroke(land, with: .color(Theme.moss.opacity(0.085)),
                                   style: StrokeStyle(lineWidth: width, lineJoin: .round))
                    }
                    for (name, path) in paths {
                        ctx.fill(path, with: .color(Theme.raised))
                        let tone = completed.contains(name) ? Theme.atlasGold : Theme.moss
                        guard matches.contains(name) else { continue }
                        let opacity = name == current || completed.contains(name) ? 0.42 : 0.18
                        ctx.fill(path, with: .color(tone.opacity(opacity)))
                    }
                    for (name, path) in paths {
                        ctx.stroke(path, with: .color(Theme.inkSoft.opacity(0.56)),
                                   style: StrokeStyle(lineWidth: 0.8, lineJoin: .round))
                        if matches.contains(name) {
                            ctx.stroke(path, with: .color(completed.contains(name) ? Theme.atlasGold : Theme.moss),
                                       style: StrokeStyle(lineWidth: 1.3, lineJoin: .round))
                        }
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture { location in
                    func distance(_ story: IslandStory) -> CGFloat {
                        let p = sitePoint(story, in: rect)
                        return hypot(p.x - location.x, p.y - location.y)
                    }
                    if let nearest = stories.min(by: { distance($0) < distance($1) }), distance(nearest) <= 22 {
                        onSelect(nearest.id, .site(nearest.id))
                    } else if let hit = paths.first(where: { (!filtered || matches.contains($0.0)) && $0.1.contains(location) }) {
                        onSelect(hit.0, matches.contains(hit.0) ? .site(hit.0) : nil)
                    }
                }
                .accessibilityChildren {
                    ZStack {
                        ForEach(selectable) { county in
                            let center = Ireland.point(lat: county.lat, lon: county.lon)
                            Button { onSelect(county.en, matches.contains(county.en) ? .site(county.en) : nil) } label: {
                                Color.clear.frame(width: 44, height: 44)
                            }
                            .accessibilityLabel("\(county.ga), \(county.en)")
                            .accessibilityIdentifier("county-\(county.en)")
                            .position(x: rect.minX + center.x * rect.height,
                                      y: rect.minY + center.y * rect.height)
                        }
                    }
                }
                ForEach(stories) { story in
                    let active = pressed == story.id
                    let point = sitePoint(story, in: rect)
                    let label = CGPoint(x: story.label.x * size.width, y: story.label.y * size.height)
                    let color = completed.contains(story.id) ? Theme.atlasGold : Theme.moss
                    if let region = paths.first(where: { $0.0 == story.id }) {
                        region.1.fill(color.opacity(active ? 0.45 : 0))
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                    if !largeLabels {
                        Path { path in
                            path.move(to: label)
                            path.addLine(to: point)
                        }
                        .stroke(Theme.ink.opacity(active ? 1 : 0.76), style: StrokeStyle(lineWidth: active ? 2 : 1.1, lineCap: .round))
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                    }
                    ZStack {
                        Circle().fill(Theme.raised)
                        Circle().stroke(Theme.ink, lineWidth: 1.3)
                        if completed.contains(story.id) {
                            FadaTick(size: 16, color: color, draws: false)
                        } else {
                            Circle().fill(Theme.ink).padding(4)
                        }
                        if story.id == current {
                            Circle().stroke(color, lineWidth: 1.5).padding(-3)
                        }
                    }
                    .frame(width: 16, height: 16)
                    .scaleEffect(active && !reduceMotion ? 1.35 : 1)
                    .atlasSource(.site(story.id), in: journey)
                    .position(point)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                    if !largeLabels {
                        Button { onSelect(story.id, .label(story.id)) } label: {
                            HStack(spacing: 6) {
                                storyMark(story.id)
                                    .accessibilityHidden(true)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(story.name)
                                        .font(.custom(Font.tideName, size: 19, relativeTo: .body))
                                        .foregroundStyle(Theme.ink)
                                    Text("\(story.id) · \(story.date)")
                                        .font(.footnote)
                                        .foregroundStyle(Theme.ink)
                                }
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(.horizontal, 4)
                            .frame(width: size.width * 0.46)
                            .frame(minHeight: 58)
                            .foregroundStyle(Theme.ink)
                            .background {
                                // Keep the shadow off the text and symbol layers.
                                RoundedRectangle(cornerRadius: 9)
                                    .fill(Theme.raised)
                                    .shadow(color: .black.opacity(0.08), radius: 3, y: 2)
                            }
                            .overlay {
                                RoundedRectangle(cornerRadius: 9)
                                    .stroke(story.id == current || active ? color : Theme.line, lineWidth: story.id == current || active ? 1.5 : 0.8)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(StoryPress { down in
                            if down { pressed = story.id }
                            else if pressed == story.id { pressed = nil }
                        })
                        .atlasSource(.label(story.id), in: journey)
                        .accessibilityLabel("\(story.name), \(story.id), \(story.date)")
                        .accessibilityValue(completed.contains(story.id) ? "Completed" : story.id == current ? "Current county" : "")
                        .accessibilityIdentifier("story-\(story.id)")
                        .accessibilitySortPriority(1)
                        .position(label)
                    }
                }
            }
            .animation(reduceMotion ? nil : .easeOut(duration: 0.14), value: pressed)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: stories.map(\.id))
        }
    }

    @Environment(\.dynamicTypeSize) private var typeSize
    private var largeLabels: Bool { typeSize > .xLarge }

    @ViewBuilder private func storyMark(_ name: String) -> some View {
        if name == "Mayo" {
            StoryGlyph(sign: .ship, size: 34)
        } else if let story = LaunchCountyCatalog.story(county: name) {
            LaunchObjectMark(kind: story.objectKind, compact: true).frame(width: 36, height: 36)
        }
    }

    private func sitePoint(_ story: IslandStory, in rect: CGRect) -> CGPoint {
        CGPoint(x: rect.minX + story.location.x * rect.height, y: rect.minY + story.location.y * rect.height)
    }
}

private struct StoryPress: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var changed: (Bool) -> Void

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.965 : 1)
            .opacity(configuration.isPressed ? 0.82 : 1)
            .onChange(of: configuration.isPressed) { _, down in changed(down) }
            .onDisappear { changed(false) }
    }
}

private struct CountyListSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    let onSelect: (County) -> Void
    private let counties = ContentLoader.counties().sorted { $0.en < $1.en }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(counties) { county in
                        Button { onSelect(county) } label: {
                            let layout = typeSize.isAccessibilitySize
                                ? AnyLayout(VStackLayout(alignment: .leading))
                                : AnyLayout(HStackLayout())
                            layout {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(county.ga)
                                        .font(.system(.headline, design: .serif))
                                        .foregroundStyle(Theme.ink)
                                    Text("\(county.en) · \(county.province)")
                                        .font(.body)
                                        .foregroundStyle(Theme.inkSoft)
                                }
                                if !typeSize.isAccessibilitySize { Spacer() }
                                if !status(for: county.en).isEmpty {
                                    Text(status(for: county.en))
                                        .font(.footnote.weight(.medium))
                                        .foregroundStyle(statusColor(for: county.en))
                                }
                            }
                        }
                        .accessibilityIdentifier("county-list-\(county.en)")
                        .listRowBackground(Theme.bg)
                    }
                }

                if !CountyBoundaryAtlas.sources.isEmpty {
                    Section("Map & boundary data") {
                        ForEach(CountyBoundaryAtlas.sources) { source in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(source.publisher)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Theme.ink)
                                Text(source.attribution)
                                    .font(.caption)
                                    .foregroundStyle(Theme.inkSoft)
                                    .lineSpacing(2)
                            }
                            .padding(.vertical, 4)
                            .listRowBackground(Theme.bg)
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bg)
            .navigationTitle("32 counties")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done", systemImage: "checkmark") { dismiss() }
                        .labelStyle(.iconOnly)
                        .foregroundStyle(Theme.ink)
                }
            }
        }
        .presentationBackground(Theme.bg)
    }

    private func status(for county: String) -> String {
        if atlas.completedCountyNames.contains(county) { return "Completed" }
        if atlas.currentCountyName == county { return "Current" }
        if LaunchCountyCatalog.story(county: county) != nil { return "Preview" }
        return ""
    }

    private func statusColor(for county: String) -> Color {
        if atlas.completedCountyNames.contains(county) { return Theme.atlasGold }
        if atlas.currentCountyName == county { return Theme.atlasGreen }
        return Theme.inkFaint
    }
}

// MARK: - Story tab and unresearched county state

struct StoryChoices: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    @Environment(\.dynamicTypeSize) private var typeSize
    let excluding: String
    let onSelect: (String) -> Void

    var body: some View {
        ForEach(CountyStoryPackCatalog.packs.filter { $0.id != excluding }) { pack in
            let mode = atlas.mode(for: pack.id)
            let page = mode.flatMap { atlas.resumePageID(for: pack, mode: $0) }
                .flatMap { pack.page(id: $0) }
            Button { onSelect(pack.id) } label: {
                HStack(spacing: 14) {
                    if !typeSize.isAccessibilitySize {
                        Image(pack.introduction?.image ?? "grainne-crossing")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 68, height: 68)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .accessibilityHidden(true)
                    }
                    VStack(alignment: .leading, spacing: 5) {
                        Text(pack.presentation.countyEn)
                            .font(.headline)
                            .foregroundStyle(Theme.ink)
                        Text(page?.title ?? pack.introduction?.question ?? pack.presentation.question)
                            .font(.subheadline)
                            .foregroundStyle(Theme.inkSoft)
                        if let mode {
                            Text(mode == .story ? "Continue reading" : "Continue learning")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Theme.moss)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").foregroundStyle(Theme.inkSoft)
                        .accessibilityHidden(true)
                }
                .padding(.vertical, 8)
                .frame(minHeight: 44)
                .multilineTextAlignment(.leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(CarvePress())
            .accessibilityIdentifier("switch-\(pack.id)")
        }
    }
}

struct CurrentStoryView: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    let onOpenMayoStory: () -> Void
    let onOpenMayoDossier: () -> Void
    let onOpenCountyStory: (String) -> Void
    let onOpenCountyDossier: (String) -> Void

    private var nextStory: LaunchCountyStory? {
        guard atlas.progress.storyCompleted else { return nil }
        return LaunchCountyCatalog.stories.first { !atlas.isCountyComplete($0.id) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if let saved = atlas.savedStory {
                    launchCurrent(saved)
                } else if !atlas.progress.storyCompleted {
                    mayoCurrent
                } else if let nextStory {
                    launchCurrent(nextStory)
                } else {
                    completedRoad
                }
                if !atlas.progress.storyCompleted || nextStory != nil || atlas.savedStory != nil {
                    EditorialRule()
                    Text("Other stories").font(.tideSection).foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    StoryChoices(excluding: atlas.savedStory?.id ?? nextStory?.id ?? RockfleetMemory.packID) { id in
                        if id == RockfleetMemory.packID {
                            if atlas.mode(for: id) == nil { onOpenMayoDossier() } else { onOpenMayoStory() }
                        } else if atlas.mode(for: id) == nil {
                            onOpenCountyDossier(id)
                        } else {
                            onOpenCountyStory(id)
                        }
                    }
                }
            }
            .padding(20)
            .padding(.bottom, 28)
            .frame(maxWidth: 680)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.bg.ignoresSafeArea())
    }

    @ViewBuilder
    private var mayoCurrent: some View {
        if let pack = CountyStoryPackCatalog.pack(id: "mayo.grainne-1593") {
            let mode = atlas.mode(for: pack.id)
            let page = mode.flatMap { atlas.resumePageID(for: pack, mode: $0) }
                .flatMap { pack.page(id: $0) }
            let finished = mode.map { atlas.nextIncompleteVisiblePageID(in: pack, mode: $0) == nil } ?? false

            Text("An Scéal").font(.tideDisplay)
                .foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
            RockfleetCover()
            VStack(alignment: .leading, spacing: 14) {
                if let page, let mode {
                    Text(finished ? "Chapter complete" : mode.title).font(.headline).foregroundStyle(Theme.moss)
                    Text(finished ? pack.title : page.title)
                        .font(.tideSection)
                        .foregroundStyle(Theme.ink)
                } else {
                    Text(pack.presentation.question).font(.body).foregroundStyle(Theme.ink)
                }
                PrimaryButton(
                    title: finished ? "Revisit the chapter" : mode == nil ? "Begin in Mayo" : mode == .learning ? "Continue learning" : "Continue reading",
                    fullWidth: true
                ) {
                    if finished, let mode, let first = pack.pages(for: mode).first {
                        atlas.setActivePage(first.id, in: pack)
                    }
                    onOpenMayoStory()
                }
            }
            Button(action: onOpenMayoDossier) {
                Label("Explore Mayo", systemImage: "map")
                    .font(.headline)
                    .foregroundStyle(Theme.moss)
                    .frame(minHeight: 44)
            }
            .buttonStyle(CarvePress())
        }
    }


    private func launchCurrent(_ story: LaunchCountyStory) -> some View {
        let mode = atlas.mode(for: story.id)
        let page = mode.flatMap { atlas.resumePageID(for: story.pack, mode: $0) }
            .flatMap { story.pack.page(id: $0) }
        let finished = mode.map { atlas.nextIncompleteVisiblePageID(in: story.pack, mode: $0) == nil } ?? false
        return VStack(alignment: .leading, spacing: 16) {
            Text(story.countyGa).font(.tideDisplay)
                .foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
            if let opening = story.pack.introduction {
                Image(opening.image)
                    .resizable().scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .accessibilityLabel("Illustration. \(opening.imageDescription)")
                Text("Illustration · \(story.clearance.rawValue)").font(.caption).foregroundStyle(Theme.inkSoft)
            }
            Text(page?.title ?? story.pack.introduction?.question ?? story.question).font(.tideSection)
            if finished { Text("Chapter complete").foregroundStyle(Theme.inkSoft) }
            PrimaryButton(title: finished ? "Revisit the chapter" : mode == nil ? "Open the story" :
                            mode == .learning ? "Continue learning" : "Continue reading", fullWidth: true) {
                if finished, let mode, let first = story.pack.pages(for: mode).first {
                    atlas.setActivePage(first.id, in: story.pack)
                }
                onOpenCountyStory(story.id)
            }
            Button { onOpenCountyDossier(story.id) } label: {
                Label("Explore \(story.countyEn)", systemImage: "map")
                    .font(.headline).foregroundStyle(Theme.moss).frame(minHeight: 44)
            }
            if !story.pack.isReleaseCleared {
                Text("This story is a preview. Your place is saved without marking the county complete.")
                    .font(.footnote).foregroundStyle(Theme.inkSoft)
            }
        }.foregroundStyle(Theme.ink)
    }

    private var completedRoad: some View {
        Group {
            AtlasScreenHeader(
                "THE OPENING ROAD · FOUR COUNTIES",
                "Four stories, carried.",
                detail: "Mayo, Offaly, Dublin and Meath now live together as one county journey. Return to any story, evidence record, word or made object without losing your place."
            )
            ForEach(LaunchCountyCatalog.stories) { story in
                Button { onOpenCountyStory(story.id) } label: {
                    HStack(spacing: 14) {
                        LaunchObjectMark(kind: story.objectKind, compact: true).frame(width: 58, height: 58)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(story.countyEn).font(.headline).foregroundStyle(Theme.ink)
                            Text(story.title).font(.subheadline).foregroundStyle(Theme.inkSoft)
                        }
                        Spacer()
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.atlasGold)
                    }
                    .frame(minHeight: 64)
                    .contentShape(Rectangle())
                }
                .buttonStyle(CarvePress())
                EditorialRule()
            }
            Button(action: onOpenMayoStory) {
                Label("Return to Gráinne’s Mayo story", systemImage: "arrow.uturn.backward").font(.headline).foregroundStyle(Theme.moss).frame(minHeight: 44)
            }
            .buttonStyle(CarvePress())
        }
    }
}

struct AtlasCountyPreviewView: View {
    let countyName: String
    let onFindPlace: () -> Void
    private var county: County? { ContentLoader.counties().first { $0.en == countyName } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(county?.ga ?? countyName).font(.tideDisplay)
                    .foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
                Text("\(countyName) · \(county?.province ?? "Ireland")").font(.headline).foregroundStyle(Theme.moss)
                if let county {
                    Canvas { context, size in
                        let rect = CGRect(origin: .zero, size: size).insetBy(dx: 6, dy: 6)
                        let island = IrelandOutline().path(in: rect)
                        context.fill(island, with: .color(Theme.raised))
                        context.stroke(island, with: .color(Theme.inkSoft), lineWidth: 1)
                        if let area = CountyBoundaryAtlas.path(for: county, in: rect) {
                            context.fill(area, with: .color(Theme.moss))
                        }
                    }
                    .frame(height: 280)
                    .accessibilityLabel("\(countyName) on the island of Ireland")
                }
                Text("There’s no chapter for this county yet.").foregroundStyle(Theme.inkSoft)
                Button(action: onFindPlace) {
                    Label("Search for a place", systemImage: "magnifyingglass")
                        .font(.headline).foregroundStyle(Theme.moss).frame(minHeight: 44)
                }
            }
            .padding(22)
            .frame(maxWidth: 680)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle(countyName)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// Open the illustration through the same survey used by the map. At the
// chapter, the opening instead follows the waterline across Clew Bay.
struct AtlasReveal: ViewModifier {
    enum Opening {
        case county(String)
        case waterline
    }

    let opening: Opening
    @Environment(\.atlasOrigin) private var origin
    @State private var opened = false
    @State private var finished = false

    func body(content: Content) -> some View {
        content.overlay {
            if origin != nil && !finished {
                ZStack {
                    Theme.bg.opacity(0.96)
                    switch opening {
                    case .county(let name):
                        let outline = CountySilhouette(name: name)
                        outline.fill(.black)
                            .padding(24)
                            .scaleEffect(opened ? 2.3 : 0.76)
                            .offset(y: opened ? 0 : 28)
                            .blendMode(.destinationOut)
                    case .waterline:
                        BayOpening(progress: opened ? 1 : 0)
                            .fill(.black)
                            .blendMode(.destinationOut)
                    }
                }
                .compositingGroup()
                .opacity(opened ? 0 : 1)
                .clipped()
                .accessibilityHidden(true)
                .allowsHitTesting(false)
                .onAppear {
                    withAnimation(.timingCurve(0.42, 0, 0.15, 1, duration: 0.55).delay(0.18)) {
                        opened = true
                    } completion: {
                        finished = true
                    }
                }
            }
        }
    }
}

private struct BayOpening: Shape {
    var progress: CGFloat
    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let middle = rect.midY + 10 * (1 - progress)
        let spread = 7 + rect.height * 0.5 * progress
        let swell = 20 * (1 - progress)
        var p = Path()
        p.move(to: CGPoint(x: 0, y: middle - spread))
        p.addCurve(to: CGPoint(x: rect.width, y: middle - spread),
                   control1: CGPoint(x: rect.width * 0.33, y: middle - spread - swell),
                   control2: CGPoint(x: rect.width * 0.67, y: middle - spread + swell))
        p.addLine(to: CGPoint(x: rect.width, y: middle + spread))
        p.addCurve(to: CGPoint(x: 0, y: middle + spread),
                   control1: CGPoint(x: rect.width * 0.67, y: middle + spread + swell),
                   control2: CGPoint(x: rect.width * 0.33, y: middle + spread - swell))
        p.closeSubpath()
        return p
    }
}
