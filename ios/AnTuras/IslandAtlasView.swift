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
                    location: Ireland.point(lat: 53.88, lon: -9.58), label: .init(x: 0.18, y: 0.16),
                    filters: [.sixteenth, .sea, .women, .power, .writing]),
        IslandStory(id: "Offaly", name: "The cross", date: "c. 900",
                    location: Ireland.point(lat: 53.33, lon: -7.99), label: .init(x: 0.46, y: 0.929),
                    filters: [.tenth, .writing]),
        IslandStory(id: "Dublin", name: "The penny", date: "c. 997",
                    location: Ireland.point(lat: 53.34, lon: -6.27), label: .init(x: 0.81, y: 0.77),
                    filters: [.tenth, .sea, .power, .writing]),
        IslandStory(id: "Meath", name: "Trim Castle", date: "from 1172",
                    location: Ireland.point(lat: 53.55, lon: -6.79), label: .init(x: 0.8, y: 0.068),
                    filters: [.twelfth, .power])
    ]
}

struct IslandAtlasView: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let onOpenMayo: () -> Void
    let onOpenCounty: (String) -> Void
    let onOpenPersonalSearch: () -> Void

    @State private var filter: AtlasFilter = .all
    @State private var showCountyList = false

    private var stories: [IslandStory] {
        IslandStory.stories.filter { filter == .all || $0.filters.contains(filter) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("An tOileán")
                    .font(.system(.largeTitle, design: .serif, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)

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

                IslandMapSurface(stories: stories, completed: atlas.completedCountyNames,
                                 current: atlas.currentCountyName, onSelect: select)
                    .aspectRatio(0.75, contentMode: .fit)
                    .padding(.horizontal, -16)

                if dynamicTypeSize.isAccessibilitySize {
                    ForEach(stories) { story in
                        Button("\(story.name) · \(story.id), \(story.date)") { select(story.id) }
                            .frame(minHeight: 44).foregroundStyle(Theme.moss)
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
                select(county.en)
            }
        }
    }

    private var filters: some View {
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
            Label(filter.rawValue, systemImage: "line.3.horizontal.decrease")
                .frame(minHeight: 44)
        }
        .accessibilityIdentifier("atlas-filter")
    }

    private var countyList: some View {
        Button { showCountyList = true } label: {
            Label("32 counties", systemImage: "list.bullet").frame(minHeight: 44)
        }
    }

    private func select(_ county: String) {
        Haptics.tap()
        if county == "Mayo" { onOpenMayo() } else { onOpenCounty(county) }
    }
}

private struct IslandMapSurface: View {
    let stories: [IslandStory]
    let completed: Set<String>
    let current: String
    let onSelect: (String) -> Void
    private let counties = ContentLoader.counties()

    var body: some View {
        GeometryReader { proxy in
            let rect = Ireland.fit(in: CGRect(origin: .zero, size: proxy.size).insetBy(dx: 10, dy: proxy.size.height * 0.115))
            ZStack {
                Canvas { ctx, _ in
                    let island = IrelandOutline().path(in: rect)
                    ctx.fill(island, with: .color(Theme.raised))
                    ctx.drawLayer { layer in
                        layer.clip(to: island)
                        for county in counties {
                            guard let path = CountyBoundaryAtlas.path(for: county, in: rect) else { continue }
                            let featured = stories.contains { $0.id == county.en }
                            let tone = completed.contains(county.en) ? Theme.atlasGold : Theme.moss
                            if county.en == current || completed.contains(county.en) {
                                layer.fill(path, with: .color(tone.opacity(0.46)))
                            }
                            layer.stroke(path, with: .color(featured ? tone : Theme.inkSoft.opacity(0.4)),
                                         lineWidth: featured ? 1.3 : 0.75)
                        }
                    }
                    ctx.stroke(island, with: .color(Theme.inkSoft), lineWidth: 1)
                    for story in stories {
                        let site = sitePoint(story, in: rect)
                        var line = Path()
                        line.move(to: site)
                        line.addLine(to: labelPoint(story, in: proxy.size))
                        ctx.stroke(line, with: .color(Theme.ink), lineWidth: 1.2)
                        let dot = Path(ellipseIn: CGRect(x: site.x - 5, y: site.y - 5, width: 10, height: 10))
                        ctx.fill(dot, with: .color(Theme.ink))
                        ctx.stroke(dot, with: .color(Theme.bg), lineWidth: 1.5)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture { location in
                    // A pin near the shoreline may lie just outside a simplified polygon.
                    if let story = stories.first(where: {
                        let site = sitePoint($0, in: rect)
                        return hypot(site.x - location.x, site.y - location.y) <= 12
                    }) {
                        onSelect(story.id)
                    } else if let county = counties.first(where: {
                        CountyBoundaryAtlas.path(for: $0, in: rect)?.contains(location) == true
                    }) { onSelect(county.en) }
                }
                .accessibilityChildren {
                    ZStack {
                        ForEach(counties) { county in
                            let center = Ireland.point(lat: county.lat, lon: county.lon)
                            Button { onSelect(county.en) } label: {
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
                    Button { onSelect(story.id) } label: {
                        VStack(spacing: 2) {
                            Text(story.name).font(.system(.body, design: .serif, weight: .semibold))
                            Text("\(story.id) · \(story.date)").font(.footnote)
                        }
                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 4).padding(.vertical, 5)
                        .frame(width: proxy.size.width * 0.35)
                        .frame(minHeight: 48)
                        .foregroundStyle(story.id == current ? Theme.bg : Theme.ink)
                        .background(story.id == current ? Theme.ink : Theme.bg, in: RoundedRectangle(cornerRadius: 6))
                        .overlay(alignment: story.label.y < 0.5 ? .bottom : .top) {
                            if story.id != current { Rectangle().fill(Theme.moss).frame(height: 1.5) }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(story.name), \(story.id), \(story.date)")
                    .accessibilityIdentifier("story-\(story.id)")
                    .accessibilitySortPriority(1)
                    .position(labelPoint(story, in: proxy.size))
                }
            }
        }
    }

    private func sitePoint(_ story: IslandStory, in rect: CGRect) -> CGPoint {
        CGPoint(x: rect.minX + story.location.x * rect.height, y: rect.minY + story.location.y * rect.height)
    }

    private func labelPoint(_ story: IslandStory, in size: CGSize) -> CGPoint {
        CGPoint(x: story.label.x * size.width, y: story.label.y * size.height)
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
            List(counties) { county in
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
            .scrollContentBackground(.hidden)
            .background(Theme.bg)
            .navigationTitle("32 counties")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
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

            Text("An Scéal").font(.system(.largeTitle, design: .serif, weight: .semibold))
                .foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
            RockfleetCover()
            VStack(alignment: .leading, spacing: 14) {
                if let page, let mode {
                    Text(finished ? "Chapter complete" : mode.title).font(.headline).foregroundStyle(Theme.moss)
                    Text(finished ? pack.title : page.title)
                        .font(.system(.title2, design: .serif, weight: .semibold))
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
            Text(story.countyGa).font(.system(.largeTitle, design: .serif, weight: .semibold))
                .foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
            LaunchObjectMark(kind: story.objectKind)
                .frame(height: 200).frame(maxWidth: .infinity)
                .accessibilityHidden(true)
            Text(story.title).font(.system(.title2, design: .serif, weight: .semibold))
            Text(finished ? "Chapter complete" : page?.title ?? story.question)
                .foregroundStyle(Theme.inkSoft)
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
                Text(county?.ga ?? countyName).font(.system(.largeTitle, design: .serif, weight: .semibold))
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
