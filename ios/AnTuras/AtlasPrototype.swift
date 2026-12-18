import SwiftUI

// MARK: - Living atlas prototype shell

/// First-time learners see one authored encounter before the wider atlas opens.
struct AtlasPrototypeView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var atlas = AtlasPrototypeModel()
    @Environment(\.dynamicTypeSize) private var typeSize
    @Namespace private var journey
    @State private var path: [AtlasRoute] = []
    @State private var restoredProgress = false

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if atlas.progress.hasOpenedAtlas {
                    atlasTabs
                } else {
                    GrainneOpening(
                        begin: { mode in
                            guard let pack = CountyStoryPackCatalog.pack(id: "mayo.grainne-1593") else { return }
                            _ = atlas.begin(pack, mode: mode)
                            beginStory()
                        },
                        onOpenName: { path.append(.personalSearch(.name)) },
                        onOpenPlace: { path.append(.personalSearch(.place)) }
                    )
                }
            }
            .navigationDestination(for: AtlasRoute.self) { route in
                destination(route)
                    .atlasArrival(from: reduceMotion ? nil : route.origin, in: journey)
            }
        }
        .environment(\.journeyNamespace, journey)
        .environmentObject(atlas)
        .background(Theme.bg.ignoresSafeArea())
        .onChange(of: atlas.tab) { _, _ in
            if !path.isEmpty { path.removeAll() }
        }
        .onChange(of: atlas.learnerName) { _, name in
            if !name.isEmpty, appState.learnerName != name {
                appState.learnerName = name
            }
        }
        .onChange(of: atlas.progressSnapshot) { _, progress in
            #if DEBUG
            let arguments = ProcessInfo.processInfo.arguments
            guard !arguments.contains("--transient-test-state"),
                  !arguments.contains("--first-run"),
                  !arguments.contains("--demo") else { return }
            #endif
            guard restoredProgress, appState.atlasProgress != progress else { return }
            appState.atlasProgress = progress
        }
        .onAppear {
            guard !restoredProgress else { return }
            #if DEBUG
            // UI checks start independently without reading or overwriting saved progress.
            let isolated = ProcessInfo.processInfo.arguments.contains("--first-run")
                || ProcessInfo.processInfo.arguments.contains("--transient-test-state")
            atlas.restore(isolated ? .init() : appState.atlasProgress)
            #else
            atlas.restore(appState.atlasProgress)
            #endif
            restoredProgress = true
            let args = ProcessInfo.processInfo.arguments
            if !args.contains("--demo"), atlas.learnerName.isEmpty {
                atlas.learnerName = appState.learnerName
            }
            #if DEBUG
            if args.contains("--demo") {
                atlas.resetForDemo()
                path.removeAll()
                if args.contains("--demo-county"),
                   let pack = CountyStoryPackCatalog.pack(id: "mayo.grainne-1593") {
                    atlas.progress.hasOpenedAtlas = true
                    atlas.progress.storyInProgress = true
                    let mode = args.value(after: "--mode").flatMap(CountyStoryMode.init(rawValue:))
                    atlas.begin(pack, mode: mode ?? .story)
                    if let page = args.value(after: "--page") { atlas.setActivePage(page, in: pack) }
                    path = [.countyPack(pack.id)]
                }
            }
            if args.contains("--launch-road-complete") {
                atlas.progress.storyCompleted = true
                atlas.progress.storyInProgress = false
                if !atlas.progress.completedCountyStoryIDs.contains("mayo.grainne-1593") {
                    atlas.progress.completedCountyStoryIDs.append("mayo.grainne-1593")
                }
                for story in LaunchCountyCatalog.stories where !atlas.progress.completedCountyStoryIDs.contains(story.id) {
                    atlas.progress.completedCountyStoryIDs.append(story.id)
                    atlas.progress.inspectedEvidenceIDs.append(story.id)
                    atlas.progress.madeArtifactIDs.append(story.id)
                }
            }
            if let id = args.value(after: "--county-story"),
               let pack = CountyStoryPackCatalog.pack(id: id),
               let beat = args.value(after: "--county-story-beat").flatMap(Int.init) {
                _ = atlas.begin(pack, mode: .learning)
                if let page = pack.pages(for: .learning)
                    .first(where: { $0.legacyBeatIndex == beat }) {
                    atlas.setActivePage(page.id, in: pack)
                    if !args.contains("--completed-county-beat") {
                        atlas.progress.completedCountyPageIDs[pack.id, default: []].removeAll { $0 == page.id }
                    }
                }
            }
            if args.contains("--atlas-due") {
                if !atlas.progress.storyCompleted { atlas.completeStory() }
                if let candidate = atlas.reviewCandidates().first {
                    let stability = args.value(after: "--atlas-due-stability").flatMap(Double.init) ?? 1.0
                    let reps = stability >= 1.5 ? 2 : 0
                    atlas.progress.atlasReviews[candidate.id] = .init(
                        due: Date().addingTimeInterval(-60),
                        stability: stability,
                        reps: reps
                    )
                }
            }
            if let pack = requestedFixture(in: args) {
                atlas.progress.hasOpenedAtlas = true
                atlas.progress.storyInProgress = true
                if args.contains("--fresh-county-pack") { resetRun(pack) }
                atlas.begin(pack, mode: .learning)
                openRequestedPage(in: pack, arguments: args)
                path = [.fixture(pack.id)]
            } else if args.contains("--exercise-gallery") {
                atlas.progress.hasOpenedAtlas = true
                path = [.exerciseGallery]
            } else if let id = args.value(after: "--county-pack"),
                      let pack = CountyStoryPackCatalog.pack(id: id) {
                atlas.progress.hasOpenedAtlas = true
                atlas.progress.storyInProgress = true
                if args.contains("--fresh-county-pack") {
                    resetRun(pack)
                    atlas.progress.storyReadCountyIDs.removeAll { $0 == pack.id }
                    atlas.progress.completedCountyStoryIDs.removeAll { $0 == pack.id }
                }
                if args.contains("--mode-opening") {
                    atlas.progress.countyStoryModes.removeValue(forKey: pack.id)
                    atlas.progress.activeCountyPageIDs.removeValue(forKey: pack.id)
                }
                let mode = args.value(after: "--mode").flatMap(CountyStoryMode.init(rawValue:))
                if let mode {
                    atlas.progress.countyStoryModes[pack.id] = mode.rawValue
                    atlas.progress.activeCountyStoryID = pack.id
                }
                if !openRequestedPage(in: pack, arguments: args), let mode {
                    atlas.begin(pack, mode: mode)
                }
                path = [.countyPack(pack.id)]
            } else if args.contains("--mayo-dossier") {
                atlas.progress.hasOpenedAtlas = true
                path = [.county("Mayo")]
            } else if args.contains("--grainne-person") {
                atlas.progress.hasOpenedAtlas = true
                path = [.grainnePerson()]
            } else if args.contains("--first-takeaway") {
                atlas.progress.storyCompleted = true
                path = [.firstTakeaway]
            } else if args.contains("--atlas-open") {
                atlas.progress.hasOpenedAtlas = true
                atlas.progress.storyInProgress = false
            } else if let id = args.value(after: "--county-story"),
                      let pack = CountyStoryPackCatalog.pack(id: id) {
                atlas.progress.hasOpenedAtlas = true
                path = [.countyPack(pack.id)]
            } else if let id = args.value(after: "--county-dossier"),
                      let story = LaunchCountyCatalog.story(id: id) {
                atlas.progress.hasOpenedAtlas = true
                path = [.launchCountyDossier(story.id)]
            } else if let id = args.value(after: "--county-evidence"),
                      let story = LaunchCountyCatalog.story(id: id) {
                atlas.progress.hasOpenedAtlas = true
                path = [.launchEvidence(story.id)]
            } else if let id = args.value(after: "--personal"),
               PersonalAtlasLoader.subject(id: id) != nil {
                atlas.progress.hasOpenedAtlas = true
                path = [.personalSubject(id)]
            } else if args.contains("--personal-search") {
                atlas.progress.hasOpenedAtlas = true
                path = [.personalSearch(.either)]
            }
            #endif
            if args.contains("--demo") {
                // The demo deliberately stays at the portrait so the
                // recording begins with the public journey, not a deep link.
            } else if path.isEmpty, atlas.progress.storyCompleted, !atlas.progress.hasOpenedAtlas {
                path = [.firstTakeaway]
            } else if path.isEmpty, let packID = atlas.interruptedCountyPackID {
                path = [.countyPack(packID)]
            }
        }
        .onOpenURL { url in
            guard let id = PersonalAtlasDeepLink.subjectID(from: url),
                  PersonalAtlasLoader.subject(id: id) != nil else { return }
            atlas.progress.hasOpenedAtlas = true
            path = [.personalSubject(id)]
        }
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.displayScale) private var displayScale
    private func tabLabel(_ tab: AtlasTab, progress: CGFloat) -> some View {
        Label {
            Text(tab.title)
        } icon: {
            Image(uiImage: tab.glyph(selected: atlas.tab == tab,
                                     progress: atlas.tab == tab ? progress : 1,
                                     scale: displayScale))
        }
    }

    private var atlasTabs: some View {
        KeyframeAnimator(initialValue: CGFloat(1), trigger: atlas.tab) { phase in
            atlasTabs(progress: reduceMotion ? 1 : phase)
        } keyframes: { _ in
            MoveKeyframe(CGFloat(0))
            CubicKeyframe(CGFloat(1), duration: reduceMotion ? 0 : 0.46, endVelocity: 0)
        }
    }

    private func atlasTabs(progress: CGFloat) -> some View {
        TabView(selection: $atlas.tab) {
            IslandAtlasView(
                onOpenCounty: { path.append(.county($0, origin: $1)) },
                onOpenPersonalSearch: { path.append(.personalSearch(.either)) }
            )
            .tag(AtlasTab.island)
            .tabItem { tabLabel(.island, progress: progress) }

            CurrentStoryView(
                onOpenMayoStory: beginStory,
                onOpenMayoDossier: { path.append(.county("Mayo")) },
                onOpenCountyStory: { path.append(.countyPack($0)) },
                onOpenCountyDossier: { path.append(.launchCountyDossier($0)) }
            )
            .tag(AtlasTab.story)
            .tabItem { tabLabel(.story, progress: progress) }

            AtlasCollectionView(
                onOpenEvidence: { path.append(.evidence) },
                onOpenLaunchEvidence: { path.append(.launchEvidence($0)) },
                onOpenFieldNote: { path.append(.fieldNote) },
                onOpenPersonalSubject: { path.append(.personalSubject($0)) },
                onOpenPersonalSearch: { path.append(.personalSearch(.either)) }
            )
            .tag(AtlasTab.collection)
            .tabItem { tabLabel(.collection, progress: progress) }

            AtlasReturnView(onOpenEvidence: { path.append(.evidence) })
                .tag(AtlasTab.returning)
                .tabItem { tabLabel(.returning, progress: progress) }
        }
        .tint(Theme.moss)
        .toolbarBackground(Theme.bg, for: .tabBar)
        // Keep the inline bar at the same height through the zoom into a
        // dossier. Accessibility headings need the full scrolling column.
        .navigationTitle(atlas.tab == .island && !typeSize.isAccessibilitySize ? AtlasTab.island.title : "")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if atlas.tab == .island && !typeSize.isAccessibilitySize {
                ToolbarItem(placement: .principal) {
                    IslandHeading().frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    @ViewBuilder
    private func destination(_ route: AtlasRoute) -> some View {
        switch route {
        case .grainnePerson:
            GrainnePersonView(
                onBegin: { beginStory(from: .biography) },
                onOpenEvidence: { path.append(.evidence) }
            )
        case .countyPack(let id, _):
            if let pack = CountyStoryPackCatalog.pack(id: id) {
                CountyStoryExperienceView(
                    pack: pack,
                    onOpenEvidence: { showEvidence(for: pack, page: $0) },
                    onExit: returnToIsland,
                    onSwitchStory: switchStory
                )
            }
        case .fixture(let id):
            if let pack = CountyFixturePackLoader.pack(id: id) {
                CountyStoryExperienceView(
                    pack: pack,
                    onOpenEvidence: { _ in path.append(.evidence) },
                    onExit: returnToIsland
                )
            }
        case .exerciseGallery:
            CountyExerciseGalleryView { pageID in
                guard let pack = CountyFreezeRunFixture.pack() else { return }
                atlas.progress.hasOpenedAtlas = true
                atlas.progress.storyInProgress = true
                _ = atlas.begin(pack, mode: .learning)
                atlas.setActivePage(pageID, in: pack)
                atlas.progress.completedCountyPageIDs[pack.id, default: []].removeAll { $0 == pageID }
                path.append(.fixture(pack.id))
            }
        case .firstTakeaway:
            FirstEncounterTakeawayView(onContinue: returnToIsland)
        case .evidence:
            PetitionEvidenceView()
        case .pageEvidence(let packID, let pageID):
            if let pack = CountyStoryPackCatalog.pack(id: packID), let page = pack.page(id: pageID) {
                if packID == "mayo.grainne-1593" {
                    CountyEvidenceView(pack: pack, page: page) { path.append(.evidence) }
                } else {
                    LaunchEvidenceView(story: LaunchCountyStory(pack: pack), page: page)
                }
            }
        case .fieldNote:
            BreastaghFieldNoteView()
        case .county(let name, _):
            if name == "Mayo" {
                mayoDossier
            } else if let story = LaunchCountyCatalog.story(county: name) {
                dossier(for: story)
            } else {
                AtlasCountyPreviewView(countyName: name) {
                    path.append(.personalSearch(.place))
                }
            }
        case .launchCountyDossier(let id):
            if let story = LaunchCountyCatalog.story(id: id) {
                dossier(for: story)
            }
        case .launchEvidence(let id):
            if let story = LaunchCountyCatalog.story(id: id) {
                LaunchEvidenceView(story: story)
            }
        case .personalSearch(let focus):
            PersonalAtlasSearchView(focus: focus) { subjectId in
                path.append(.personalSubject(subjectId))
            }
        case .personalSubject(let id):
            PersonalSubjectResultView(subjectId: id) { handoff in
                appendHandoff(handoff)
            }
        }
    }

    private var mayoDossier: some View {
        MayoDossierView(
            onMeetGrainne: { path.append(.grainnePerson(origin: .person)) },
            onBegin: { beginStory(from: .chapter(RockfleetMemory.packID)) },
            onFieldNote: { path.append(.fieldNote) },
            onOpenEvidence: {
                path.append(.pageEvidence(packID: RockfleetMemory.packID, pageID: "mayo.rockfleet.pressure"))
            }
        )
    }

    private func dossier(for story: LaunchCountyStory) -> some View {
        LaunchCountyDossierView(
            story: story,
            onBegin: { path.append(.countyPack(story.id, origin: .chapter(story.id))) },
            onEvidence: { path.append(.launchEvidence(story.id)) }
        )
    }

    private func switchStory(to id: String) {
        atlas.progress.hasOpenedAtlas = true
        // Replace the old stack so Back cannot walk through unrelated stories.
        if atlas.mode(for: id) != nil {
            path = [.countyPack(id)]
        } else {
            path = [id == RockfleetMemory.packID ? .county("Mayo") : .launchCountyDossier(id)]
        }
    }

    private func returnToIsland() {
        atlas.progress.hasOpenedAtlas = true
        atlas.progress.storyInProgress = false
        atlas.tab = .island
        path.removeAll()
    }

    #if DEBUG
    private func requestedFixture(in args: [String]) -> CountyStoryPack? {
        if args.contains("--freeze-run"), let pack = CountyFreezeRunFixture.pack() { return pack }
        if args.contains("--farraige-family-b"), let pack = CountyFarraigeFamilyBFixture.pack() { return pack }
        if args.contains("--farraige-family-c") { return CountyFarraigeFamilyCFixture.pack() }
        return nil
    }

    private func resetRun(_ pack: CountyStoryPack) {
        atlas.progress.countyStoryModes.removeValue(forKey: pack.id)
        atlas.progress.activeCountyPageIDs.removeValue(forKey: pack.id)
        atlas.progress.completedCountyPageIDs.removeValue(forKey: pack.id)
        atlas.clearRunRecords(for: pack)
    }

    @discardableResult
    private func openRequestedPage(in pack: CountyStoryPack, arguments: [String]) -> Bool {
        guard let id = arguments.value(after: "--page"), pack.page(id: id) != nil else { return false }
        atlas.setActivePage(id, in: pack)
        if !arguments.contains("--completed-page") {
            atlas.progress.completedCountyPageIDs[pack.id, default: []].removeAll { $0 == id }
        }
        return true
    }
    #endif

    private func appendHandoff(_ routeName: String) {
        switch routeName {
        case "mayoDossier":
            path.append(.county("Mayo"))
        case "grainnePerson":
            path.append(.grainnePerson())
        case "grainneStory":
            beginStory()
        default:
            break
        }
    }

    private func showEvidence(for pack: CountyStoryPack, page: CountyStoryPage?) {
        if let page {
            path.append(.pageEvidence(packID: pack.id, pageID: page.id))
        } else {
            path.append(pack.id == "mayo.grainne-1593" ? .evidence : .launchEvidence(pack.id))
        }
    }

    private func beginStory() { beginStory(from: nil) }

    private func beginStory(from origin: AtlasOrigin?) {
        atlas.progress.storyInProgress = true
        path.append(.countyPack(RockfleetMemory.packID, origin: origin))
    }
}

#if DEBUG
private extension Array where Element == String {
    func value(after flag: String) -> String? {
        guard let index = firstIndex(of: flag), indices.contains(index + 1) else { return nil }
        return self[index + 1]
    }
}
#endif

enum AtlasTab: Hashable {
    case island, story, collection, returning
}

// Only a visible control can serve as the destination for a reverse zoom.
// Search, restoration and the county sheet keep the standard stack transition.
enum AtlasOrigin: Hashable {
    case label(String), site(String), person, biography, chapter(String)
}

extension EnvironmentValues {
    @Entry var atlasOrigin: AtlasOrigin? = nil
    @Entry var journeyNamespace: Namespace.ID? = nil
}

extension View {
    @ViewBuilder
    func atlasSource(_ origin: AtlasOrigin, in namespace: Namespace.ID?) -> some View {
        if #available(iOS 18, *), let namespace {
            matchedTransitionSource(id: origin, in: namespace)
        } else {
            self
        }
    }

    @ViewBuilder
    fileprivate func atlasArrival(from origin: AtlasOrigin?, in namespace: Namespace.ID) -> some View {
        if #available(iOS 18, *), let origin {
            environment(\.atlasOrigin, origin)
                .navigationTransition(.zoom(sourceID: origin, in: namespace))
        } else {
            environment(\.atlasOrigin, origin)
        }
    }
}

enum AtlasRoute: Hashable {
    case grainnePerson(origin: AtlasOrigin? = nil)
    case countyPack(String, origin: AtlasOrigin? = nil)
    case fixture(String)
    case exerciseGallery
    case firstTakeaway
    case evidence
    case pageEvidence(packID: String, pageID: String)
    case fieldNote
    case county(String, origin: AtlasOrigin? = nil)
    case launchCountyDossier(String)
    case launchEvidence(String)
    case personalSearch(PersonalSearchFocus)
    case personalSubject(String)

    var origin: AtlasOrigin? {
        switch self {
        case .county(_, let origin), .grainnePerson(let origin), .countyPack(_, let origin): origin
        default: nil
        }
    }
}

@MainActor
final class AtlasPrototypeModel: ObservableObject {
    @Published var tab: AtlasTab = .island
    @Published var progress = AppState.AtlasProgress()
    @Published var learnerName = ""
    /// DEBUG-only bounded recording route. This never enters the persisted
    /// atlas contract and only changes which already-authored pages are shown.
    @Published var demoMode = false
    /// Exactly-once Learning memory credits and per-target review seed flags.
    /// Stored without `@Published` so recording a success/hint/recovery mid-task
    /// cannot recreate the exercise view and wipe matching/builder state.
    private var countyMemoryEvents: [CountyPersistedMemoryEvent] = []
    private var countyTargetMemory: [String: CountyTargetMemoryFlags] = [:]

    var carriedWords: [AtlasWord] {
        CountyStoryPackCatalog.pack(id: "mayo.grainne-1593")?.targetWords ?? []
    }

    #if DEBUG
    func resetForDemo() {
        restore(AppState.AtlasProgress())
        learnerName = ""
        tab = .island
        progress.hasOpenedAtlas = false
        demoMode = true
    }
    #endif

    func completeStory() {
        progress.evidenceInspected = true
        progress.storyCompleted = true
        progress.storyInProgress = false
        if !progress.completedCountyStoryIDs.contains("mayo.grainne-1593") {
            progress.completedCountyStoryIDs.append("mayo.grainne-1593")
        }
        seedReviews(storyID: "mayo.grainne-1593", words: carriedWords)
        Haptics.flourish()
    }

    var completedCountyNames: Set<String> {
        var names = Set<String>()
        if progress.storyCompleted || progress.completedCountyStoryIDs.contains("mayo.grainne-1593") {
            names.insert("Mayo")
        }
        for story in LaunchCountyCatalog.stories where progress.completedCountyStoryIDs.contains(story.id) {
            names.insert(story.countyEn)
        }
        return names
    }

    var savedStory: LaunchCountyStory? {
        guard let id = progress.activeCountyStoryID, mode(for: id) != nil,
              progress.activeCountyPageIDs[id] != nil else { return nil }
        return LaunchCountyCatalog.story(id: id)
    }

    var currentCountyName: String {
        if let savedStory { return savedStory.countyEn }
        if !progress.storyCompleted { return "Mayo" }
        return LaunchCountyCatalog.stories.first(where: { !isCountyComplete($0.id) })?.countyEn ?? "Meath"
    }

    var completedLaunchCountyCount: Int { completedCountyNames.count }

    func isCountyComplete(_ storyID: String) -> Bool {
        progress.completedCountyStoryIDs.contains(storyID)
    }

    // MARK: Stable county-pack progress

    /// Preserve the last county on relaunch; old saves without a valid county
    /// still resume the original Mayo encounter.
    var interruptedCountyPackID: String? {
        guard progress.storyInProgress else { return nil }
        if let id = progress.activeCountyStoryID, CountyStoryPackCatalog.pack(id: id) != nil {
            return id
        }
        return "mayo.grainne-1593"
    }

    func mode(for packID: String) -> CountyStoryMode? {
        progress.countyStoryModes[packID].flatMap(CountyStoryMode.init(rawValue:))
    }

    @discardableResult
    func begin(_ pack: CountyStoryPack, mode: CountyStoryMode) -> String? {
        progress.countyStoryModes[pack.id] = mode.rawValue
        progress.activeCountyStoryID = pack.id
        let pageID = resumePageID(for: pack, mode: mode)
        if let pageID { progress.activeCountyPageIDs[pack.id] = pageID }
        return pageID
    }

    @discardableResult
    func switchMode(in pack: CountyStoryPack, to mode: CountyStoryMode) -> String? {
        progress.countyStoryModes[pack.id] = mode.rawValue
        let pageID = nextIncompleteVisiblePageID(in: pack, mode: mode)
            ?? pack.pages(for: mode).last?.id
        if let pageID { progress.activeCountyPageIDs[pack.id] = pageID }
        return pageID
    }

    func setActivePage(_ pageID: String, in pack: CountyStoryPack) {
        guard pack.page(id: pageID) != nil else { return }
        progress.activeCountyStoryID = pack.id
        progress.activeCountyPageIDs[pack.id] = pageID
    }

    func isPageComplete(_ pageID: String, in packID: String) -> Bool {
        progress.completedCountyPageIDs[packID, default: []].contains(pageID)
    }

    func markPageComplete(_ pageID: String, in pack: CountyStoryPack) {
        guard pack.page(id: pageID) != nil else { return }
        var pages = progress.completedCountyPageIDs[pack.id, default: []]
        if !pages.contains(pageID) {
            pages.append(pageID)
            progress.completedCountyPageIDs[pack.id] = pages
        }
        if mode(for: pack.id) != .story {
            graduateClearedChapters(in: pack)
        }
    }

    func nextIncompleteVisiblePageID(in pack: CountyStoryPack, mode: CountyStoryMode) -> String? {
        let completed = Set(progress.completedCountyPageIDs[pack.id, default: []])
        return pack.pages(for: mode).first { !completed.contains($0.id) }?.id
    }

    func resumePageID(for pack: CountyStoryPack, mode: CountyStoryMode) -> String? {
        let visible = pack.pages(for: mode)
        if let current = progress.activeCountyPageIDs[pack.id], visible.contains(where: { $0.id == current }) {
            return current
        }
        return nextIncompleteVisiblePageID(in: pack, mode: mode) ?? visible.last?.id
    }

    func completedRequiredPages(in pack: CountyStoryPack, mode: CountyStoryMode) -> Int {
        let completed = Set(progress.completedCountyPageIDs[pack.id, default: []])
        return pack.requiredPageIDs(for: mode).filter { completed.contains($0) }.count
    }

    func hasCompleted(_ pack: CountyStoryPack, mode: CountyStoryMode) -> Bool {
        let completed = Set(progress.completedCountyPageIDs[pack.id, default: []])
        return Set(pack.requiredPageIDs(for: mode)).isSubset(of: completed)
    }

    /// Review drafts can be read end to end, but only a complete county pack with
    /// every recorded review gate closed can open the route or award gold.
    /// D39: individual cleared chapters may still graduate lifecycle-complete
    /// words into Words you carry and Ar Ais before county gold is awarded.
    func finish(_ pack: CountyStoryPack, mode: CountyStoryMode) {
        if mode == .learning {
            graduateClearedChapters(in: pack)
        }
        guard hasCompleted(pack, mode: mode), pack.isReleaseCleared else { return }
        if mode == .story {
            if !progress.storyReadCountyIDs.contains(pack.id) { progress.storyReadCountyIDs.append(pack.id) }
            markEvidenceInspected(pack.id)
        } else {
            if !progress.completedCountyStoryIDs.contains(pack.id) { progress.completedCountyStoryIDs.append(pack.id) }
            markEvidenceInspected(pack.id)
            markArtifactMade(pack.id)
            seedReviews(storyID: pack.id, words: pack.targetWords)
        }
    }

    /// D39: graduate lifecycle-complete words at the end of any cleared chapter
    /// whose required Learning pages are all complete, without awarding county
    /// gold or the county artifact prematurely.
    func graduateClearedChapters(in pack: CountyStoryPack, now: Date = Date()) {
        let completed = Set(progress.completedCountyPageIDs[pack.id, default: []])
        let requiredLearning = Set(pack.requiredPageIDs(for: .learning))
        let clearedCompletedPageIDs = Set(
            pack.chapters.filter { chapter in
                guard pack.isChapterLanguageCleared(chapter) else { return false }
                let chapterRequired = Set(chapter.pages.map(\.id)).intersection(requiredLearning)
                return !chapterRequired.isEmpty && chapterRequired.isSubset(of: completed)
            }
            .flatMap { $0.pages.map(\.id) }
        )
        guard !clearedCompletedPageIDs.isEmpty else { return }

        let eligibleLifecycles = Set(
            pack.lifecycle.filter { entry in
                completed.contains(entry.introducedPageID)
                    && completed.contains(entry.heardPageID)
                    && completed.contains(entry.producedPageID)
                    && completed.contains(entry.reusedPageID)
                    && clearedCompletedPageIDs.contains(entry.reusedPageID)
            }.map(\.id)
        )
        let eligibleWords = pack.targetWords.filter { word in
            eligibleLifecycles.contains("lex." + CountyStoryPackValidator.foldingFadas(word.ga))
        }
        guard !eligibleWords.isEmpty else { return }

        var map = progress.graduatedCountyWords ?? [:]
        var existing = map[pack.id] ?? []
        for word in eligibleWords where !existing.contains(word.ga) {
            existing.append(word.ga)
        }
        map[pack.id] = existing
        progress.graduatedCountyWords = map
        seedReviews(storyID: pack.id, words: eligibleWords, now: now)
    }

    func graduatedWords(for pack: CountyStoryPack) -> [AtlasWord] {
        let saved = Set(progress.graduatedCountyWords?[pack.id] ?? [])
        guard !saved.isEmpty else { return [] }
        return pack.targetWords.filter { saved.contains($0.ga) }
    }

    func markEvidenceInspected(_ storyID: String) {
        if !progress.inspectedEvidenceIDs.contains(storyID) {
            progress.inspectedEvidenceIDs.append(storyID)
        }
    }

    func hasInspectedEvidence(_ storyID: String) -> Bool {
        progress.inspectedEvidenceIDs.contains(storyID)
    }

    func markArtifactMade(_ storyID: String) {
        if !progress.madeArtifactIDs.contains(storyID) {
            progress.madeArtifactIDs.append(storyID)
        }
    }

    func completeCountyStory(_ story: LaunchCountyStory) {
        let pack = story.pack
        for pageID in pack.completion.learningPageIDs {
            markPageComplete(pageID, in: pack)
        }
        finish(pack, mode: .learning)
        progress.activeCountyStoryID = LaunchCountyCatalog.stories
            .first(where: { !progress.completedCountyStoryIDs.contains($0.id) })?.id
    }

    func carriedWordsByCounty() -> [(county: String, words: [AtlasWord])] {
        var result: [(String, [AtlasWord])] = []
        if progress.storyCompleted || isCountyComplete("mayo.grainne-1593") {
            result.append(("Mayo", carriedWords))
        } else if let mayoPack = CountyStoryPackCatalog.pack(id: "mayo.grainne-1593") {
            let partial = graduatedWords(for: mayoPack)
            if !partial.isEmpty { result.append(("Mayo", partial)) }
        }
        for story in LaunchCountyCatalog.stories {
            if isCountyComplete(story.id) {
                result.append((story.countyEn, story.words))
            } else {
                let partial = graduatedWords(for: story.pack)
                if !partial.isEmpty { result.append((story.countyEn, partial)) }
            }
        }
        return result
    }

    func evidenceStories() -> [LaunchCountyStory] {
        LaunchCountyCatalog.stories.filter { hasInspectedEvidence($0.id) || isCountyComplete($0.id) }
    }

    func reviewCandidates() -> [AtlasReviewCandidate] {
        var candidates: [AtlasReviewCandidate] = []
        if progress.storyCompleted || isCountyComplete("mayo.grainne-1593") {
            candidates += carriedWords.map { .init(storyID: "mayo.grainne-1593", county: "Mayo", word: $0) }
        } else if let mayoPack = CountyStoryPackCatalog.pack(id: "mayo.grainne-1593") {
            candidates += graduatedWords(for: mayoPack).map {
                .init(storyID: "mayo.grainne-1593", county: "Mayo", word: $0)
            }
        }
        for story in LaunchCountyCatalog.stories {
            if isCountyComplete(story.id) {
                candidates += story.words.map { .init(storyID: story.id, county: story.countyEn, word: $0) }
            } else {
                candidates += graduatedWords(for: story.pack).map {
                    .init(storyID: story.id, county: story.countyEn, word: $0)
                }
            }
        }
        return candidates
    }

    func reviewPhraseFrame(for candidate: AtlasReviewCandidate) -> AtlasReviewPhraseFrame? {
        guard let pack = CountyStoryPackCatalog.pack(id: candidate.storyID) else { return nil }
        let targetLexeme = "lex." + CountyStoryPackValidator.foldingFadas(candidate.word.ga)
        for page in pack.pages(for: .learning) {
            guard let exercise = page.exercise,
                  exercise.operatesOnSentence,
                  exercise.authoredUse != "ordering",
                  exercise.lexemeIDs.contains(targetLexeme),
                  let meaning = exercise.translation,
                  !meaning.isEmpty else { continue }
            let rawLine: String
            if let discovery = exercise.discovery {
                rawLine = discovery.produceAnswer
            } else if exercise.family == .fillGap, let model = exercise.modelText, !model.isEmpty {
                rawLine = model
            } else {
                rawLine = exercise.answer
            }
            let words = rawLine
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .split(whereSeparator: \.isWhitespace)
                .map(String.init)
            if words.count >= 2 && words.count <= 8 {
                return AtlasReviewPhraseFrame(
                    targetSentence: words.joined(separator: " "),
                    englishMeaning: meaning,
                    tokens: words
                )
            }
        }
        return nil
    }

    func reviewTier(for candidate: AtlasReviewCandidate) -> AtlasReviewTier {
        let state = progress.atlasReviews[candidate.id]
        return AtlasReviewTier.tier(
            for: state,
            hasPhraseFrame: reviewPhraseFrame(for: candidate) != nil
        )
    }

    func dueReviewCandidates(now: Date = Date()) -> [AtlasReviewCandidate] {
        reviewCandidates()
            .filter { progress.atlasReviews[$0.id]?.due ?? .distantPast <= now }
            .sorted { (progress.atlasReviews[$0.id]?.due ?? .distantPast) < (progress.atlasReviews[$1.id]?.due ?? .distantPast) }
    }

    /// A compact, deterministic scheduler using the FSRS memory variables
    /// (stability and difficulty). The interface presents place and meaning;
    /// these values remain entirely underneath that experience.
    func completeReview(_ candidate: AtlasReviewCandidate, struggled: Bool, now: Date = Date()) {
        var review = progress.atlasReviews[candidate.id] ?? .init(due: now)
        review.reps += 1
        if struggled {
            review.lapses += 1
            review.difficulty = min(10, review.difficulty + 0.8)
            review.stability = max(0.6, review.stability * 0.55)
        } else {
            review.difficulty = max(1, review.difficulty - 0.25)
            let growth = review.reps == 1 ? 2.5 : max(1.35, 2.15 - review.difficulty * 0.06)
            review.stability = max(1, review.stability * growth)
        }
        let intervalDays = struggled ? 1 : max(1, min(180, Int(review.stability.rounded())))
        review.due = Calendar.current.date(byAdding: .day, value: intervalDays, to: now)
            ?? now.addingTimeInterval(Double(intervalDays) * 86_400)
        progress.atlasReviews[candidate.id] = review
    }

    func markCalendarDayVisited(_ key: String) {
        if !progress.calendarDaysVisited.contains(key) {
            progress.calendarDaysVisited.append(key)
        }
    }

    func hasVisitedCalendarDay(_ key: String) -> Bool {
        progress.calendarDaysVisited.contains(key)
    }

    // MARK: Run-scoped activity records (struggles, conversations, fixture collection)

    /// D27 struggle memory event, recorded once per exercise page in run order.
    func recordStruggle(_ pageID: String, in pack: CountyStoryPack) {
        guard pack.page(id: pageID) != nil else { return }
        var struggles = progress.countyExerciseStruggles[pack.id, default: []]
        guard !struggles.contains(pageID) else { return }
        struggles.append(pageID)
        progress.countyExerciseStruggles[pack.id] = struggles
    }

    func struggledPageIDs(in pack: CountyStoryPack) -> [String] {
        progress.countyExerciseStruggles[pack.id, default: []]
    }

    /// Persist one engine memory signal and update per-target review seed flags.
    /// Struggle still publishes via `recordStruggle` for C3; other kinds stay
    /// silent to the view graph until the next ordinary atlas publish.
    func recordMemoryEvent(_ event: CountyMemoryEvent, in pack: CountyStoryPack) {
        _ = CountyLearnerMemory.record(
            event,
            packID: pack.id,
            into: &countyMemoryEvents,
            flags: &countyTargetMemory
        )
        if event.kind == .struggle {
            recordStruggle(event.exerciseID, in: pack)
        }
    }

    /// A chapter-menu jump does not count as practice. Speaking can be
    /// skipped, so it needs an actual response as well as a page visit.
    func practisedWords(in pack: CountyStoryPack, pages: [CountyStoryPage]) -> [AtlasWord] {
        let completed = Set(progress.completedCountyPageIDs[pack.id, default: []])
        let successes = Set(memoryEvents(for: pack).filter { $0.kind == .success }.map(\.exerciseID))
        let used = Set(pages.compactMap { page -> CountyExercise? in
            guard completed.contains(page.id), let exercise = page.exercise,
                  exercise.family != .recordCompare || successes.contains(page.id) else { return nil }
            return exercise
        }.flatMap(\.lexemeIDs))
        return pack.targetWords.filter { word in
            used.contains("lex." + word.ga.folding(options: .diacriticInsensitive, locale: nil).lowercased())
        }
    }

    func memoryEvents(for pack: CountyStoryPack) -> [CountyPersistedMemoryEvent] {
        countyMemoryEvents.filter { $0.packID == pack.id }
    }

    func targetMemoryFlags(for pack: CountyStoryPack) -> [String: CountyTargetMemoryFlags] {
        let prefix = pack.id + "|"
        return countyTargetMemory.filter { $0.key.hasPrefix(prefix) }
    }

    /// C1: persist the turn-graph position after every fitting reply so an
    /// interrupted conversation resumes at the exact node with its transcript.
    func saveConversationState(_ state: CountyConversationState, for pageID: String) {
        progress.countyConversationStates[pageID] = state
    }

    func conversationState(for pageID: String) -> CountyConversationState? {
        progress.countyConversationStates[pageID]
    }

    /// C5 fixture handoff: the completion container files its words into the
    /// fixture collection only — no county gold, no scheduled reviews.
    func recordFixtureCollection(_ words: [String], in pack: CountyStoryPack) {
        var collected = progress.fixtureCollections[pack.id, default: []]
        for word in words where !collected.contains(word) {
            collected.append(word)
        }
        progress.fixtureCollections[pack.id] = collected
    }

    /// Debug resets (`--fresh-county-pack`) clear every run-scoped record for
    /// one pack alongside its page progress.
    func clearRunRecords(for pack: CountyStoryPack) {
        let resourceIDs = Set(pack.evidenceResources.map(\.id)).union([pack.id])
        progress.inspectedEvidenceIDs.removeAll { resourceIDs.contains($0) }
        if pack.id == RockfleetMemory.packID {
            progress.sawRockfleetBay = false
            progress.storyFoundName = false
            progress.lastRockfleetPrompt = nil
        }
        progress.countyExerciseStruggles.removeValue(forKey: pack.id)
        progress.fixtureCollections.removeValue(forKey: pack.id)
        if !isCountyComplete(pack.id) {
            progress.graduatedCountyWords?.removeValue(forKey: pack.id)
        }
        let pageIDs = Set(pack.pages.map(\.id))
        progress.countyConversationStates = progress.countyConversationStates.filter { !pageIDs.contains($0.key) }
        countyMemoryEvents = countyMemoryEvents.filter { $0.packID != pack.id }
        let flagPrefix = pack.id + "|"
        countyTargetMemory = countyTargetMemory.filter { !$0.key.hasPrefix(flagPrefix) }
    }

    private func seedReviews(storyID: String, words: [AtlasWord], now: Date = Date()) {
        for (index, word) in words.enumerated() {
            let key = "\(storyID)|\(word.ga)"
            guard progress.atlasReviews[key] == nil else { continue }
            let flags = CountyLearnerMemory.flags(for: word, packID: storyID, in: countyTargetMemory)
            let seed = CountyLearnerMemory.reviewSeed(from: flags, staggerIndex: index)
            progress.atlasReviews[key] = .init(
                due: Calendar.current.date(byAdding: .day, value: seed.intervalDays, to: now)
                    ?? now.addingTimeInterval(Double(seed.intervalDays) * 86_400),
                stability: seed.stability,
                difficulty: seed.difficulty,
                reps: 0,
                lapses: flags.struggle ? 1 : 0
            )
        }
    }

    var progressSnapshot: AppState.AtlasProgress {
        var snapshot = progress
        snapshot.countyMemoryEvents = countyMemoryEvents
        snapshot.countyTargetMemory = countyTargetMemory
        return snapshot
    }

    func restore(_ saved: AppState.AtlasProgress) {
        var restored = saved
        if saved.storyArcVersion < 2, saved.storyInProgress {
            // The original four-step encounter became Episode 4.
            restored.storyStep = 9 + min(max(saved.storyStep, 0), 2)
        } else {
            restored.storyStep = min(max(saved.storyStep, 0), 17)
        }
        restored.storyArcVersion = 2
        restored.completedStoryBeats = saved.completedStoryBeats.filter { (0..<18).contains($0) }.uniqued().sorted()
        restored.completedCountyStoryIDs = saved.completedCountyStoryIDs.uniqued()
        if saved.storyCompleted, !restored.completedCountyStoryIDs.contains("mayo.grainne-1593") {
            restored.completedCountyStoryIDs.append("mayo.grainne-1593")
        }
        restored.storyReadCountyIDs = saved.storyReadCountyIDs.uniqued()
        restored.inspectedEvidenceIDs = saved.inspectedEvidenceIDs.uniqued()
        restored.madeArtifactIDs = saved.madeArtifactIDs.uniqued()
        restored.calendarDaysVisited = saved.calendarDaysVisited.uniqued()
        countyMemoryEvents = saved.countyMemoryEvents
        countyTargetMemory = saved.countyTargetMemory
        progress = restored

        if progress.storyCompleted { seedReviews(storyID: "mayo.grainne-1593", words: carriedWords) }
        for story in LaunchCountyCatalog.stories where progress.completedCountyStoryIDs.contains(story.id) {
            seedReviews(storyID: story.id, words: story.words)
        }
        for pack in CountyStoryPackCatalog.packs {
            migrateLegacyProgress(into: pack)
        }
    }

    /// Maps old flat beat indexes to stable page ids once. Legacy progress,
    /// evidence, artifacts and review schedules remain untouched alongside it.
    private func migrateLegacyProgress(into pack: CountyStoryPack) {
        guard progress.countyPackVersions[pack.id, default: 0] < pack.revision else { return }
        var completed = progress.completedCountyPageIDs[pack.id, default: []]

        let legacyCompleted: [Int]
        let legacyCurrent: Int?
        if pack.id == "mayo.grainne-1593" {
            legacyCompleted = progress.completedStoryBeats
            legacyCurrent = progress.storyInProgress ? progress.storyStep : nil
        } else {
            legacyCompleted = progress.completedCountyStoryBeats[pack.id, default: []]
            legacyCurrent = progress.countyStorySteps[pack.id]
        }

        for page in pack.pages {
            if let legacy = page.legacyBeatIndex,
               legacyCompleted.contains(legacy),
               !completed.contains(page.id) {
                completed.append(page.id)
            }
        }

        // The old contract awarded gold after its whole beat path. Preserve
        // that earned state through the reset without awarding it to new saves.
        if progress.completedCountyStoryIDs.contains(pack.id) || (pack.id == "mayo.grainne-1593" && progress.storyCompleted) {
            for id in pack.completion.learningPageIDs where !completed.contains(id) {
                completed.append(id)
            }
            if !progress.storyReadCountyIDs.contains(pack.id) { progress.storyReadCountyIDs.append(pack.id) }
        }

        progress.completedCountyPageIDs[pack.id] = completed
        if progress.activeCountyPageIDs[pack.id] == nil,
           let legacyCurrent,
           let mapped = pack.pages.first(where: { $0.legacyBeatIndex == legacyCurrent }) {
            progress.activeCountyPageIDs[pack.id] = mapped.id
        }
        progress.countyPackVersions[pack.id] = pack.revision
    }
}

private extension Array where Element: Hashable {
    func uniqued() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}

struct AtlasWord: Identifiable, Codable, Equatable {
    let ga: String
    let en: String
    let sound: String
    let anchor: String
    var soundNote: String? = nil
    var id: String { ga }
}

/// D39: stability-adaptive response depth for Ar Ais returns.
enum AtlasReviewTier: String, Equatable {
    case recognition
    case phraseFrame
    case typedRecall

    static func tier(
        for progress: AppState.AtlasReviewProgress?,
        hasPhraseFrame: Bool = true
    ) -> AtlasReviewTier {
        guard let progress else { return .recognition }
        if progress.reps == 0 || progress.stability < 1.5 {
            return .recognition
        }
        if progress.stability < 4.0 {
            return hasPhraseFrame ? .phraseFrame : .typedRecall
        }
        return .typedRecall
    }
}

struct AtlasReviewPhraseFrame: Equatable {
    let targetSentence: String
    let englishMeaning: String
    let tokens: [String]
}

// MARK: - Shared atlas language

enum EvidenceCertainty: String, CaseIterable, Codable {
    case documented = "Recorded source"
    case material = "Material evidence"
    case later = "Later account"
    case tradition = "Tradition"
    case disputed = "Competing accounts"
    case reconstruction = "Reconstruction"
    case unknown = "Open in the record"

    var color: Color {
        switch self {
        case .documented: return Theme.moss
        case .material: return Theme.lichen
        case .later: return Color(light: 0x476B7A, dark: 0x8BB8C8)
        case .tradition: return Color(light: 0x75568B, dark: 0xBDA0CF)
        case .disputed: return Theme.rust
        case .reconstruction: return Theme.inkSoft
        case .unknown: return Theme.stone
        }
    }
}

struct CertaintyPill: View {
    let certainty: EvidenceCertainty
    var body: some View {
        Text(certainty.rawValue)
            .font(.caption.weight(.semibold))
            .foregroundStyle(certainty.color)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(certainty.color.opacity(0.11))
            .clipShape(RoundedRectangle(cornerRadius: 7))
            .overlay(RoundedRectangle(cornerRadius: 7).stroke(certainty.color.opacity(0.38), lineWidth: 0.8))
            .accessibilityLabel("Evidence status: \(certainty.rawValue.lowercased())")
    }
}

struct AtlasScreenHeader: View {
    let eyebrow: String
    let title: String
    let detail: String?

    init(_ eyebrow: String, _ title: String, detail: String? = nil) {
        self.eyebrow = eyebrow
        self.title = title
        self.detail = detail
    }

    var body: some View {
        EditorialScreenHeader(context: eyebrow, title: title, detail: detail)
    }
}

struct AtlasCard<Content: View>: View {
    var accent: Color = Theme.line
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(17)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.raised)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(accent.opacity(0.45), lineWidth: 0.8))
    }
}

struct AtlasRule: View {
    var body: some View {
        EditorialRule()
    }
}

struct AtlasAudioLine: View {
    @ObservedObject private var speech = SpeechService.shared
    let ga: String
    let en: String
    let sound: String
    @State private var heard = false

    private var canPlay: Bool { speech.canSpeak(ga) }

    var body: some View {
        Button {
            guard canPlay else { return }
            Haptics.tap()
            speech.speak(ga) { heard = $0 }
        } label: {
            VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .firstTextBaseline) {
                    Text(ga)
                        .font(.tideDisplay)
                        .foregroundStyle(Theme.moss)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                    if canPlay {
                        TurasGlyph(mark: heard ? .replay : .listen, playing: speech.isSpeaking(ga))
                            .foregroundStyle(Theme.moss)
                    } else {
                        Image(systemName: "waveform.slash").foregroundStyle(Theme.inkFaint)
                    }
                }
                Text("Say it like · \(sound)")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Theme.ink)
                Text(en)
                    .font(.system(.body, design: .serif))
                    .foregroundStyle(Theme.inkSoft)
                if !canPlay {
                    Text("Audio coming soon")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Theme.rust)
                }
            }
            .padding(18)
            .background(Theme.mossTint)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(alignment: .bottom) {
                Rectangle().fill(Theme.moss.opacity(0.45)).frame(height: 1)
                    .padding(.horizontal, 18)
            }
        }
        .buttonStyle(CarvePress())
        .disabled(!canPlay)
        .accessibilityLabel(canPlay ? "Hear \(ga), meaning \(en)" : "Audio unavailable for \(ga), meaning \(en)")
        .accessibilityHint(canPlay ? "Plays the Irish Cultural Guide recording" : "The written form and meaning remain available")
    }
}

struct SourceFooter: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var source: String
    var onOpen: (() -> Void)?

    var body: some View {
        Group {
            if let onOpen {
                Button(action: onOpen) { content }
                    .buttonStyle(CarvePress())
                    .accessibilityHint("Opens the source guide and provenance")
            } else {
                content
            }
        }
    }

    private var content: some View {
        HStack(alignment: .top, spacing: 9) {
            if !typeSize.isAccessibilitySize {
                Image(systemName: "building.columns")
                    .foregroundStyle(Theme.inkSoft)
                    .accessibilityHidden(true)
            }
            Text(source)
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(Theme.inkSoft)
                .lineSpacing(3)
        }
        .padding(13)
        .frame(minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
        .background(Theme.sunk)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .combine)
    }
}
