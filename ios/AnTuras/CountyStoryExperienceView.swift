import SwiftUI

/// Start with ink on the page, even on the first frame after the choices clear.
private struct StoryEntrance: ViewModifier {
    let entering: Bool

    func body(content: Content) -> some View {
        content.opacity(entering ? 0.58 : 1)
            .offset(y: entering ? 12 : 0)
    }
}

private enum PageTurn {
    case forward, backward, intoExercise, intoReading, coast

    var travel: CGSize {
        switch self {
        case .forward: CGSize(width: 24, height: 0)
        case .backward: CGSize(width: -24, height: 0)
        case .intoExercise: CGSize(width: 0, height: 22)
        case .intoReading: CGSize(width: 0, height: -16)
        case .coast: .zero
        }
    }
}

/// Animate the incoming ink independently of the scroll position, player
/// and controls. Outgoing text and exercise actions leave on the same tap.
private struct PageArrival: ViewModifier {
    let turn: PageTurn?
    @State private var settled = false

    func body(content: Content) -> some View {
        let start = !settled && turn != nil
        content
            .opacity(start ? 0.48 : 1)
            .offset(start ? turn?.travel ?? .zero : .zero)
            .onAppear {
                guard start else { return }
                withAnimation(.timingCurve(0.18, 0.76, 0.26, 1, duration: 0.36)) { settled = true }
            }
    }
}

struct CountyStoryExperienceView: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let pack: CountyStoryPack
    let onOpenEvidence: (CountyStoryPage?) -> Void
    let onExit: () -> Void
    var onSwitchStory: ((String) -> Void)?
    @State private var nextStoryID: String?
    @Namespace private var shoreline
    @State private var turn: PageTurn?
    @Environment(\.dynamicTypeSize) private var typeSize

    @State private var keyboardOwnsCheck = false
    @State private var showingChapterMenu = false
    @State private var finishedMode: CountyStoryMode?
    @State private var locallyCompletedPageIDs: Set<String> = []
    @State private var exerciseBar = CountyExerciseBarState(title: "Continue", isEnabled: false, isCheck: false)
    @State private var exerciseBarAction: (() -> Void)?

    private var mode: CountyStoryMode? { atlas.mode(for: pack.id) }

    private var demoStoryPageIDs: [String] {
        [
            "mayo.rockfleet.tide-detail",
            "mayo.rockfleet.record-detail",
            "mayo.rockfleet.limit",
        ]
    }

    private var demoLearningPageIDs: [String] {
        [
            "mayo.rockfleet.household",
            "mayo.rockfleet.match-household",
            "mayo.rockfleet.build-household",
            "mayo.rockfleet.type-castle",
        ]
    }

    private func visiblePages(for mode: CountyStoryMode) -> [CountyStoryPage] {
        let pages = pack.pages(for: mode)
        #if DEBUG
        guard atlas.demoMode, pack.id == "mayo.grainne-1593" else { return pages }
        let ids = mode == .story ? demoStoryPageIDs : demoLearningPageIDs
        return ids.compactMap { pack.page(id: $0) }
        #else
        return pages
        #endif
    }

    var body: some View {
        Group {
            if let finishedMode {
                completionView(finishedMode)
            } else if let mode, let page = activePage(for: mode) {
                pageExperience(page, mode: mode)
            } else {
                CountyModeOpeningView(pack: pack, onOpenEvidence: { onOpenEvidence(nil) }) { selected in
                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.32)) {
                        _ = atlas.begin(pack, mode: selected)
                    }
                }
                // Clear the choices before the first lines come into view.
                .transition(.identity)
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if mode != nil, finishedMode == nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingChapterMenu = true
                    } label: {
                        TurasGlyph(mark: .chapters)
                    }
                    .accessibilityLabel("Chapter menu")
                }
            }
        }
        .sheet(isPresented: $showingChapterMenu, onDismiss: {
            if let id = nextStoryID {
                nextStoryID = nil
                onSwitchStory?(id)
            }
        }) {
            CountyChapterMenuView(pack: pack, visiblePages: visiblePages(for:), onSwitchStory: onSwitchStory == nil ? nil : { id in
                nextStoryID = id
                showingChapterMenu = false
            }) { selectedMode in
                turn = nil
                _ = atlas.switchMode(in: pack, to: selectedMode)
                finishedMode = nil
                showingChapterMenu = false
            } onSelectPage: { pageID in
                turn = nil
                atlas.setActivePage(pageID, in: pack)
                showingChapterMenu = false
            } onReturnToIsland: {
                showingChapterMenu = false
                onExit()
            }
            .environmentObject(atlas)
        }
        .onChange(of: mode, initial: true) { _, chosen in
            // Browsing the mode chooser must leave the last reading position intact.
            guard chosen != nil else { return }
            atlas.progress.activeCountyStoryID = pack.id
            atlas.progress.storyInProgress = true
        }
    }

    private func activePage(for mode: CountyStoryMode) -> CountyStoryPage? {
        guard let pageID = atlas.resumePageID(for: pack, mode: mode) else { return nil }
        return visiblePages(for: mode).first { $0.id == pageID }
            ?? visiblePages(for: mode).first
    }

    private func pageExperience(_ page: CountyStoryPage, mode: CountyStoryMode) -> some View {
        let visible = visiblePages(for: mode)
        let index = visible.firstIndex(where: { $0.id == page.id }) ?? 0
        let isComplete = locallyCompletedPageIDs.contains(page.id)
            || atlas.isPageComplete(page.id, in: pack.id)
        let isExercise = page.kind == .exercise && page.exercise != nil
        let coast = sharedCoast(in: visible, at: index)
        let finishTitle = pack.id == RockfleetMemory.packID ? "Finish at Rockfleet" : "Complete this chapter path"

        return VStack(spacing: 0) {
            CountyStoryChrome(
                pack: pack,
                mode: mode,
                chapter: pack.chapter(containing: page.id),
                current: index + 1,
                total: visible.count,
                compact: isExercise
            )

            ScrollViewReader { proxy in
                GeometryReader { geometry in
                    ScrollView {
                        VStack(alignment: .leading, spacing: isExercise ? 0 : 24) {
                            Color.clear.frame(height: 0).id("county-page-top")
                            if isExercise {
                                exercisePage(
                                    page,
                                    isComplete: isComplete,
                                    sharesOpening: coast != nil,
                                    topPadding: 8,
                                    showsStoryContext: index == 0 || page.id == visible.first(where: { $0.kind == .exercise })?.id
                                )
                                    // Stage zoning: a short exercise page fills the
                                    // viewport so the shell can center its working area;
                                    // AX-size content outgrows this and scrolls as one
                                    // composition, and keyboard avoidance keeps the
                                    // focused field visible on top of it.
                                    .frame(minHeight: max(geometry.size.height - 108, 0), alignment: .top)
                            } else {
                                CountyNarrativePage(
                                    page: page,
                                    pack: pack,
                                    hasEvidence: page.resourceIDs.contains { resourceID in
                                        pack.resources.contains { $0.id == resourceID && ($0.kind == .evidence || $0.kind == .source) }
                                    },
                                    onOpenEvidence: { onOpenEvidence(page) },
                                    onRevealManuscript: { scrollToTaskStart(proxy, page: page) }
                                )
                            }
                            Color.clear.frame(height: 0).id("county-page-bottom")
                        }
                        .padding(.bottom, 108)
                        .frame(maxWidth: .infinity)
                        .modifier(PageArrival(turn: reduceMotion ? nil : turn))
                        // A fresh activity engine prevents a completed page from
                        // leaving the next exercise locked.
                        .id(page.id)
                        .transition(.identity)
                        .environment(\.coastNamespace, coast == nil ? nil : shoreline)
                        .background(alignment: .top) {
                            if let coast {
                                // Only the mask resizes. Keep the player at its original
                                // size and outside the changing page identity.
                                CountyVisualMedia(visual: coast, paused: isExercise)
                                    .scaledToFill()
                                    .frame(width: geometry.size.width, height: CountyNarrativePage.coastHeight(typeSize))
                                    .clipped()
                                    .mask {
                                        Rectangle().matchedGeometryEffect(id: "shore", in: shoreline, isSource: false)
                                    }
                                    .accessibilityHidden(true)
                                    .allowsHitTesting(false)
                            }
                        }
                    }
                    .clipped()
                    .scrollDismissesKeyboard(.interactively)
                    .onAppear { scrollToTaskStart(proxy, page: page) }
                    .onChange(of: isComplete) { wasComplete, complete in
                        guard !wasComplete, complete, isExercise,
                              pack.id == "mayo.grainne-1593", pack.scope == .representativeChapter else { return }
                        // When the answer replaces the controls, start at the result
                        // even if the learner scrolled down to reach the last choice.
                        if page.id == "mayo.rockfleet.listen-build-together"
                            || page.id == "mayo.rockfleet.build-household"
                            || page.exercise?.discovery != nil
                            || page.exercise?.showsVisualAnchorOnlyOnComplete == true {
                            scrollToTaskStart(proxy, page: page)
                            return
                        }
                        guard page.id == visible.first(where: { $0.kind == .exercise })?.id else { return }
                        // The first success must be readable before continuing,
                        // including when large text puts feedback below the fold.
                        Task { @MainActor in
                            await Task.yield()
                            guard activePage(for: mode)?.id == page.id else { return }
                            if reduceMotion {
                                proxy.scrollTo("county-page-bottom", anchor: .bottom)
                            } else {
                                withAnimation(Motion.settle) {
                                    proxy.scrollTo("county-page-bottom", anchor: .bottom)
                                }
                            }
                        }
                    }
                    .onChange(of: page.id) { _, _ in
                        scrollToTaskStart(proxy, page: page)
                    }
                }
            }
        }
        .onPreferenceChange(CountyKeyboardCheckKey.self) { keyboardOwnsCheck = $0 }
        .safeAreaInset(edge: .bottom) {
            if !keyboardOwnsCheck {
                CountyPageControls(
                    canGoBack: index > 0 && !isExercise,
                    canContinue: page.kind == .narrative ? true : (isComplete || exerciseBar.isEnabled),
                    continueTitle: page.kind == .exercise
                        ? (index == visible.count - 1 && isComplete ? finishTitle : exerciseBar.title)
                        : (page.advanceLabel ?? (index == visible.count - 1 ? "Complete this chapter path" : "Continue")),
                    continueEnabled: page.kind == .narrative ? true : (isComplete || exerciseBar.isEnabled),
                    onBack: {
                        guard index > 0 else { return }
                        move(from: page, to: visible[index - 1], backwards: true)
                    },
                    onContinue: {
                        if page.kind == .exercise, !isComplete {
                            if exerciseBar.isCheck, let exerciseBarAction {
                                exerciseBarAction()
                                return
                            }
                            if exerciseBarAction != nil, page.exercise?.family == .recordCompare {
                                exerciseBarAction?()
                                return
                            }
                        }
                        if page.kind == .narrative { atlas.markPageComplete(page.id, in: pack) }
                        if index == visible.count - 1 {
                            atlas.finish(pack, mode: mode)
                            withAnimation(reduceMotion ? nil : Motion.settle) { finishedMode = mode }
                        } else {
                            move(from: page, to: visible[index + 1])
                        }
                    }
                )
                .id(page.id)
                .transition(.identity)
            }
        }
        .onChange(of: page.id) { _, _ in
            exerciseBar = CountyExerciseBarState(title: "Continue", isEnabled: false, isCheck: false)
            exerciseBarAction = nil
        }
        .transition(reduceMotion ? .identity : .asymmetric(
            insertion: .modifier(active: StoryEntrance(entering: true), identity: StoryEntrance(entering: false)),
            removal: .identity
        ))
    }

    @ViewBuilder
    private func exercisePage(
        _ page: CountyStoryPage,
        isComplete: Bool,
        sharesOpening: Bool,
        topPadding: CGFloat,
        showsStoryContext: Bool
    ) -> some View {
        CountyExerciseView(
            page: page,
            alreadyComplete: isComplete,
            openingHeight: sharesOpening && turn == .coast && !reduceMotion
                ? CountyNarrativePage.coastHeight(typeSize) : nil,
            showsStoryContext: showsStoryContext,
            onComplete: {
                locallyCompletedPageIDs.insert(page.id)
                atlas.markPageComplete(page.id, in: pack)
            },
            onBarUpdate: { bar, action in
                exerciseBar = bar
                exerciseBarAction = action
            },
            struggledPageIDs: atlas.struggledPageIDs(in: pack),
            conversationState: atlas.conversationState(for: page.id),
            onConversationState: { atlas.saveConversationState($0, for: page.id) },
            collectionWords: collectionWords,
            collectionHandoff: collectionHandoff,
            onCollect: {
                atlas.recordFixtureCollection(collectionWords.map(\.ga), in: pack)
            },
            targetWords: pack.targetWords,
            onStruggle: nil,
            onMemoryEvent: { event in
                atlas.recordMemoryEvent(event, in: pack)
            }
        )
        .padding(.horizontal, EditorialLayout.pageInset)
        .padding(.top, topPadding)
        .frame(maxWidth: EditorialLayout.readingWidth)
        .frame(maxWidth: .infinity)
    }

    // Match authored resources, never chapter or page IDs. An unrelated
    // image, a jump from the menu or a resumed exercise uses its own artwork.
    private func sharedCoast(in pages: [CountyStoryPage], at index: Int) -> CountyVisual? {
        guard !reduceMotion, pages.indices.contains(index) else { return nil }
        if pages[index].kind == .exercise && turn != .coast { return nil }
        let start = pages[index].kind == .exercise ? index - 1 : index
        guard pages.indices.contains(start), pages.indices.contains(start + 1),
              pages[start].presentation == .coastalOpening,
              let visual = pack.visual(for: pages[start]),
              let exercise = pages[start + 1].exercise,
              exercise.showsVisualAnchorOnlyOnComplete != true else { return nil }
        let name: String
        switch visual {
        case .image(let image): name = image
        case .video(_, let fallback): name = fallback
        }
        return exercise.visualAnchorImage == name ? visual : nil
    }

    private func move(from current: CountyStoryPage, to next: CountyStoryPage, backwards: Bool = false) {
        Haptics.tap()
        if backwards {
            turn = .backward
        } else if current.kind == .narrative && next.kind == .exercise {
            turn = current.presentation == .coastalOpening ? .coast : .intoExercise
        } else if current.kind == .exercise && next.kind == .narrative {
            turn = .intoReading
        } else {
            turn = current.kind == .exercise ? nil : .forward
        }
        atlas.setActivePage(next.id, in: pack)
    }

    /// Conversations land on the current turn (a restored graph reads bottom-up
    /// like any transcript); every other task starts at its prompt.
    private func scrollToTaskStart(_ proxy: ScrollViewProxy, page: CountyStoryPage) {
        Task { @MainActor in
            await Task.yield()
            guard let mode, activePage(for: mode)?.id == page.id else { return }
            if page.exercise?.family == .conversation {
                proxy.scrollTo("county-page-bottom", anchor: .bottom)
            } else {
                proxy.scrollTo("county-page-top", anchor: .top)
            }
        }
    }

    /// C5: the words a completion container hands over — the pack's headwords
    /// that the run's exercises actually worked.
    private var collectionWords: [AtlasWord] {
        atlas.practisedWords(in: pack, pages: visiblePages(for: .learning))
    }

    private var collectionHandoff: String {
        #if DEBUG
        if atlas.demoMode {
            return "This recording slice keeps the words in a demo collection only — no county gold, made object or scheduled reviews."
        }
        if isInternalFixture {
            return "For this fixture run they sit in a fixture collection only — no county gold, no made object and no scheduled reviews."
        }
        #endif
        if !pack.isReleaseCleared {
            return "This chapter is a preview. These words stay out of scheduled reviews."
        }
        return "Finish the learning path to add these words to your collection."
    }

    private var isFreezeFixture: Bool {
        pack.id == CountyFreezeRunFixture.packID
    }

    private var isInternalFixture: Bool {
        pack.id == CountyFreezeRunFixture.packID
            || pack.id == CountyFarraigeFamilyBFixture.packID
            || pack.id == CountyFarraigeFamilyCFixture.packID
    }

    private func standardCompletion(_ mode: CountyStoryMode) -> some View {
        VStack(alignment: .leading, spacing: 28) {
            EditorialScreenHeader(
                context: "\(pack.presentation.countyGa) · \(mode.title) mode",
                title: completionTitle,
                detail: completionDetail(for: mode),
                accent: Theme.moss
            )

            if mode == .learning, !isInternalFixture, !collectionWords.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Words you practised")
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(Array(collectionWords.prefix(4)), id: \.ga) { word in
                        VStack(alignment: .leading, spacing: 3) {
                            Text(word.ga)
                                .font(.tideSection)
                                .foregroundStyle(Theme.ink)
                            Text(word.en)
                                .font(.body)
                                .foregroundStyle(Theme.inkSoft)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }

            Text("Your place is saved. Come back whenever you like.")
                .font(.body)
                .foregroundStyle(Theme.inkSoft)

            Text(isInternalFixture ? completionStatus : completionEffectLabel)
                .font(.footnote)
                .foregroundStyle(Theme.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, EditorialLayout.pageInset)
        .padding(.vertical, 30)
        .frame(maxWidth: EditorialLayout.readingWidth)
        .frame(maxWidth: .infinity)
    }

    private func completionView(_ mode: CountyStoryMode) -> some View {
        ScrollView {
            if let memory = RockfleetMemory(atlas: atlas, pack: pack) {
                RockfleetMemoryView(memory: memory, completing: true)
                    .padding(.horizontal, EditorialLayout.pageInset)
                    .padding(.bottom, 30)
                    .frame(maxWidth: EditorialLayout.readingWidth)
            } else {
                standardCompletion(mode)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 4) {
                PrimaryButton(
                    title: mode == .story ? "Try the Irish" : "Return to the island",
                    fullWidth: true
                ) {
                    if mode == .story { openOtherMode(from: mode) } else { onExit() }
                }
                Button {
                    if mode == .story { onExit() } else { openOtherMode(from: mode) }
                } label: {
                    Text(mode == .story ? "Return to the island" : "Read the full story")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.moss)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(CarvePress())
            }
            .padding(.horizontal, EditorialLayout.pageInset)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .frame(maxWidth: EditorialLayout.readingWidth)
            .frame(maxWidth: .infinity)
            .background(Theme.bg)
        }
    }

    private func openOtherMode(from mode: CountyStoryMode) {
        let other: CountyStoryMode = mode == .story ? .learning : .story
        #if DEBUG
        if atlas.demoMode {
            _ = atlas.begin(pack, mode: other)
            if let firstPage = visiblePages(for: other).first {
                atlas.setActivePage(firstPage.id, in: pack)
            }
        } else {
            _ = atlas.switchMode(in: pack, to: other)
        }
        #else
        _ = atlas.switchMode(in: pack, to: other)
        #endif
        finishedMode = nil
    }

    private var completionTitle: String {
        #if DEBUG
        if atlas.demoMode { return "Rockfleet demo route complete" }
        #endif
        if isFreezeFixture { return "Clew Bay fixture run complete" }
        if pack.id == CountyFarraigeFamilyBFixture.packID {
            return "Farraige family B fixture complete"
        }
        if pack.id == CountyFarraigeFamilyCFixture.packID {
            return "Farraige family C fixture complete"
        }
        if pack.scope == .representativeChapter { return "You’ve reached the end of Rockfleet" }
        if pack.isReviewDraft { return "You’ve reached the end of \(pack.presentation.countyEn)" }
        return "\(pack.presentation.countyEn) path complete"
    }

    private func completionDetail(for mode: CountyStoryMode) -> String {
        #if DEBUG
        if atlas.demoMode {
            return mode == .story
                ? "You followed a short, source-bounded Rockfleet passage. Next, try the learning loop and carry a few words back to the atlas."
                : "You completed three small Irish activities, including a recoverable wrong answer, without awarding county completion."
        }
        #endif
        if isFreezeFixture {
            return "You walked all nine frozen steps — cold opens, in-place repairs, a branching conversation and an exact resume — on the shared county shell."
        }
        if pack.id == CountyFarraigeFamilyBFixture.packID {
            return "You heard farraige in a ship surround and built a different Clew Bay line — D30 pattern B on the shared shell."
        }
        if pack.id == CountyFarraigeFamilyCFixture.packID {
            return "You built one farraige surround, walked the bay, then typed a different question — D30 pattern C on the shared shell."
        }
        if pack.scope == .representativeChapter {
            if mode == .story {
                return "You explored how the castle, boats and household connected Rockfleet to the water."
            }
            return "You practised Irish for the places and people around Rockfleet, through listening, building words into sentences and trying them for yourself."
        }
        if mode == .story {
            return "You followed the people, places and surviving evidence through this story."
        }
        return "You followed the story and practised the Irish it introduced along the way."
    }

    private var completionEffectLabel: String {
        #if DEBUG
        if atlas.demoMode {
            return "Recording demo only · no county completion, gold, made object or scheduled words."
        }
        #endif
        if isInternalFixture {
            return "The words sit in a fixture collection; this run awards no county gold, made objects or scheduled words."
        }
        if pack.isReleaseCleared {
            return "Your progress is recorded in the atlas."
        }
        if pack.isReviewDraft {
            return "This draft does not yet add a completed county or words to your collection."
        }
        if pack.id == RockfleetMemory.packID {
            return "Revisit your words in An Cnuasach. This preview doesn’t complete Mayo or schedule reviews."
        }
        return "This sample does not complete the county or add words to your collection."
    }

    private var completionStatus: String {
        #if DEBUG
        if atlas.demoMode {
            return "This bounded vertical slice demonstrates the Mayo/Rockfleet route. Content and media remain subject to their visible review or rights status; it does not represent a complete 32-county course."
        }
        #endif
        if isFreezeFixture {
            return "This is the D29 representative-run proof. Production Mayo promotion is untouched, and the fixture collection stays separate from Words you carry and the review scheduler."
        }
        if pack.id == CountyFarraigeFamilyBFixture.packID {
            return "This is the D30 farraige phrase-family B proof. Teaching claims stay blocked until pedagogue and native audio QA; production Mayo is untouched."
        }
        if pack.id == CountyFarraigeFamilyCFixture.packID {
            return "This is the D30 farraige phrase-family C proof (delayed reuse). Teaching claims stay blocked until pedagogue and native audio QA; production Mayo is untouched."
        }
        if pack.isReviewDraft {
            return "This story is still being reviewed. You can return to its pages and explore the evidence."
        }
        if pack.scope == .representativeChapter {
            return "Rockfleet is a sample of the Mayo journey. You can return to the chapter or explore more of the island."
        }
        if pack.isReleaseCleared {
            return "Return to the island to choose where to go next."
        }
        return "This editorial preview remains available for inspection without awarding county completion."
    }
}

private struct CountyModeOpeningView: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let pack: CountyStoryPack
    let onOpenEvidence: () -> Void
    let onSelect: (CountyStoryMode) -> Void

    private var isMayoSample: Bool {
        pack.id == "mayo.grainne-1593" && pack.scope == .representativeChapter
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                if isMayoSample {
                    mayoArrival
                } else if let opening = pack.introduction {
                    EditorialScreenHeader(
                        context: pack.presentation.countyGa,
                        title: opening.question,
                        detail: nil,
                        accent: Theme.moss
                    )
                } else {
                    EditorialScreenHeader(
                        context: pack.presentation.countyGa,
                        title: pack.title,
                        detail: pack.presentation.question,
                        accent: Theme.moss
                    )
                }

                VStack(spacing: 12) {
                    modeOption(
                        mode: .story,
                        title: "Read the story",
                        detail: isMayoSample
                            ? "Read this chapter at your own pace. No language exercises."
                            : "The full telling, at your own pace. No language exercises."
                    )
                    modeOption(
                        mode: .learning,
                        title: "Learn Irish with the story",
                        detail: isMayoSample
                            ? "Begin with one word for this place. Listen, try it, and get help as you go. No Irish needed."
                            : "A shorter telling with listening, word building and help along the way."
                    )
                }

                #if DEBUG
                if atlas.demoMode {
                    Text("Recording route · short story passage + three learning activities")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Theme.moss)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 12)
                        .background(Theme.sunk)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                #endif

                Text("Take breaks anytime. Switch between reading and learning from the chapter menu.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)

                EditorialRule()

                VStack(alignment: .leading, spacing: 12) {
                    Text("About this story")
                        .font(.tideSection)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    if isMayoSample {
                        Text(pack.title)
                            .font(.headline)
                            .foregroundStyle(Theme.ink)
                    }
                    Text(pack.presentation.opening)
                        .font(.body)
                        .foregroundStyle(Theme.inkSoft)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if isMayoSample {
                    EvidenceTextLink(title: "What survives of Gráinne’s story", action: onOpenEvidence)
                }

                Text(openingFootnote)
                    .font(.footnote)
                    .foregroundStyle(Theme.inkSoft)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, EditorialLayout.pageInset)
            .padding(.vertical, 24)
            .frame(maxWidth: EditorialLayout.readingWidth)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("Your journey")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var mayoArrival: some View {
        VStack(alignment: .leading, spacing: 16) {
            GeometryReader { geometry in
                StoryArtImage(name: "grainne-clew-bay")
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: 140)
                    .clipped()
            }
            .frame(height: 140)
            .modifier(AtlasReveal(opening: .waterline))
            .accessibilityHidden(true)
            Text("Generated illustration of Clew Bay")
                .font(.caption)
                .foregroundStyle(Theme.inkSoft)

            EditorialScreenHeader(
                context: "Maigh Eo · Mayo · 1593",
                title: "Gráinne Ní Mháille",
                detail: "Her family and livelihood were under pressure. She took her case to the English queen. Begin at Rockfleet, on the Mayo coast.",
                accent: Theme.moss
            )
        }
    }

    private func duration(for mode: CountyStoryMode) -> String {
        let seconds = pack.pages(for: mode).reduce(0) { $0 + $1.estimatedSeconds }
        let minutes = Int(ceil(Double(seconds) / 60))
        return "About \(minutes) minutes"
    }

    private var openingFootnote: String {
        if pack.isReviewDraft {
            return "Draft story · Your place is saved. County completion and collected words are not yet available."
        }
        if pack.scope == .representativeChapter {
            return "Sample chapter · Revisit your words in An Cnuasach. This preview doesn’t complete Mayo or schedule reviews."
        }
        if pack.isReleaseCleared {
            return "Your place is saved, so you can come back whenever you like."
        }
        return "Preview · County completion is not yet available."
    }

    private func modeOption(mode: CountyStoryMode, title: String, detail: String) -> some View {
        Button { onSelect(mode) } label: {
            HStack(alignment: .top, spacing: 14) {
                if !dynamicTypeSize.isAccessibilitySize {
                    TurasGlyph(mark: mode == .story ? .story : .practice, size: 28)
                        .foregroundStyle(Theme.moss)
                        .frame(width: 28)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(Theme.inkSoft)
                    Text(duration(for: mode))
                        .font(.caption)
                        .foregroundStyle(Theme.inkSoft)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                if !dynamicTypeSize.isAccessibilitySize {
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.inkSoft)
                        .accessibilityHidden(true)
                }
            }
            .multilineTextAlignment(.leading)
            .padding(18)
            .frame(maxWidth: .infinity, minHeight: 72, alignment: .leading)
            .background(Theme.raised)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(CarvePress())
        .accessibilityLabel("\(mode.title) mode. \(title). \(detail) \(duration(for: mode)).")
    }
}

private struct CountyStoryChrome: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let pack: CountyStoryPack
    let mode: CountyStoryMode
    let chapter: CountyStoryChapter?
    let current: Int
    let total: Int
    var compact: Bool = false

    var body: some View {
        // Keep the chapter and position in the spoken label even when the
        // fixed heading would take up most of the reading area.
        let showLabels = !compact && !dynamicTypeSize.isAccessibilitySize
        VStack(spacing: showLabels ? 8 : 0) {
            if showLabels {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(mode.title).fixedSize()
                    Text(chapter?.title ?? pack.title)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                    Text("\(current)/\(total)").monospacedDigit().fixedSize()
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.inkSoft)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    let end = geometry.size.width * CGFloat(current) / CGFloat(max(total, 1))
                    Capsule().fill(Theme.line).frame(height: 3)
                    Capsule().fill(Theme.atlasGreen).frame(width: end, height: 3)
                    // Echo the island pin. A filled centre marks a task.
                    Circle().fill(compact ? Theme.atlasGreen : Theme.bg)
                        .overlay { Circle().stroke(Theme.atlasGreen, lineWidth: 1.6) }
                        .frame(width: 8, height: 8)
                        .offset(x: max(0, min(end - 4, geometry.size.width - 8)))
                }
            }
            .frame(height: 8)
            .animation(reduceMotion ? nil : .smooth(duration: 0.4), value: current)
        }
        .padding(.horizontal, EditorialLayout.pageInset)
        .padding(.top, compact ? 6 : 11)
        .padding(.bottom, compact ? 8 : 11)
        .animation(reduceMotion ? nil : .smooth(duration: 0.32), value: compact)
        .background(Theme.bg)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(mode.title) mode, \(chapter?.title ?? pack.title), page \(current) of \(total)")
    }
}

private struct CountyPageControls: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    let canGoBack: Bool
    let canContinue: Bool
    let continueTitle: String
    var continueEnabled: Bool? = nil
    let onBack: () -> Void
    let onContinue: () -> Void

    private var visibleContinueTitle: String {
        guard dynamicTypeSize.isAccessibilitySize else { return continueTitle }
        if continueTitle.contains("Complete") { return "Complete" }
        // Only narrative pages after the first have a preceding-page control.
        return canGoBack ? "Continue" : continueTitle
    }

    private var isPrimaryEnabled: Bool {
        continueEnabled ?? canContinue
    }

    var body: some View {
        HStack(spacing: 12) {
            if canGoBack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                        .frame(width: 44, height: 44)
                        .background(Theme.raised)
                        .clipShape(RoundedRectangle(cornerRadius: 7))
                }
                .buttonStyle(CarvePress())
                .accessibilityLabel("Previous page")
            }
            PrimaryButton(title: visibleContinueTitle, fullWidth: true, enabled: isPrimaryEnabled, action: onContinue)
                .accessibilityLabel(continueTitle)
                // Bar-label swaps (Check the order → Continue) apply instantly:
                // the settle-transaction cross-dissolve rendered both titles at
                // once — the D2 stale-label ghost.
                .animation(nil, value: visibleContinueTitle)
        }
        .padding(.horizontal, EditorialLayout.pageInset)
        .padding(.vertical, 12)
        .background(Theme.bg)
    }
}

private struct CountyChapterMenuView: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    @Environment(\.dismiss) private var dismiss
    let pack: CountyStoryPack
    let visiblePages: (CountyStoryMode) -> [CountyStoryPage]
    let onSwitchStory: ((String) -> Void)?
    let onSelectMode: (CountyStoryMode) -> Void
    let onSelectPage: (String) -> Void
    let onReturnToIsland: () -> Void

    private var mode: CountyStoryMode { atlas.mode(for: pack.id) ?? .story }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(CountyStoryMode.allCases) { candidate in
                        Button { onSelectMode(candidate) } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("\(candidate.title) mode").foregroundStyle(Theme.ink)
                                    Text(modeDetail(candidate)).font(.caption).foregroundStyle(Theme.inkSoft)
                                }
                                Spacer()
                                if candidate == mode { Image(systemName: "checkmark").foregroundStyle(Theme.moss) }
                            }
                            .frame(minHeight: 44)
                        }
                        .accessibilityValue(candidate == mode ? "Selected" : "")
                    }
                } header: {
                    Text("Mode").foregroundStyle(Theme.inkSoft)
                }

                if let onSwitchStory {
                    Section {
                        NavigationLink {
                            List {
                                StoryChoices(excluding: pack.id, onSelect: onSwitchStory)
                            }
                            .navigationTitle("Other stories")
                            .navigationBarTitleDisplayMode(.inline)
                        } label: {
                            Label("Switch story", systemImage: "books.vertical")
                                .frame(minHeight: 44)
                        }
                    } footer: {
                        Text("Your place in each story is saved.")
                    }
                }

                let visibleIDs = Set(visiblePages(mode).map(\.id))
                let required = Set(pack.requiredPageIDs(for: mode))
                ForEach(pack.chapters) { chapter in
                    Section {
                        ForEach(chapter.pages.filter { visibleIDs.contains($0.id) }) { page in
                            Button { onSelectPage(page.id) } label: {
                                HStack(alignment: .firstTextBaseline, spacing: 10) {
                                    Image(systemName: atlas.isPageComplete(page.id, in: pack.id) ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(atlas.isPageComplete(page.id, in: pack.id) ? Theme.moss : Theme.inkFaint)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(page.title).foregroundStyle(Theme.ink)
                                        if !required.contains(page.id) {
                                            Text("Optional").font(.subheadline).foregroundStyle(Theme.inkSoft)
                                        }
                                    }
                                    Spacer()
                                    if page.kind == .exercise { TurasGlyph(mark: .practice, size: 20).foregroundStyle(Theme.inkFaint) }
                                }
                                .frame(minHeight: 44)
                            }
                            .accessibilityLabel(page.title)
                            .accessibilityValue(
                                [
                                    atlas.resumePageID(for: pack, mode: mode) == page.id ? "Current page" : nil,
                                    atlas.isPageComplete(page.id, in: pack.id) ? "Completed" : nil,
                                    required.contains(page.id) ? nil : "Optional",
                                    page.kind == .exercise ? "Practice" : nil
                                ].compactMap { $0 }.joined(separator: ", ")
                            )
                        }
                    } header: {
                        Text(chapter.title).foregroundStyle(Theme.inkSoft)
                    }
                }

            }
            .navigationTitle("Chapter menu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done", systemImage: "checkmark") { dismiss() }
                        .labelStyle(.iconOnly)
                        .foregroundStyle(Theme.ink)
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Button(action: onReturnToIsland) {
                    HStack(spacing: 8) {
                        TurasGlyph(mark: .island)
                        Text("Return to the island")
                    }
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .contentShape(Rectangle())
                }
                .buttonStyle(CarvePress())
                .background(Theme.bg)
                .accessibilityHint("Your place is saved so you can continue later.")
            }
        }
    }

    private func modeDetail(_ mode: CountyStoryMode) -> String {
        let pages = visiblePages(mode)
        let completed = pages.filter { atlas.isPageComplete($0.id, in: pack.id) }.count
        let total = pages.count
        return "\(completed) of \(total) pages complete"
    }
}
