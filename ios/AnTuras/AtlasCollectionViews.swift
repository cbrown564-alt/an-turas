import SwiftUI

// MARK: - First encounter takeaway

struct FirstEncounterTakeawayView: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                AtlasScreenHeader(
                    "THE ISLAND OPENS",
                    "You began with a name.",
                    detail: "Gráinne’s name crossed the sea and entered the record. Yours has entered Irish."
                )

                AtlasCard(accent: Theme.moss) {
                    VStack(alignment: .leading, spacing: 13) {
                        Image(systemName: "quote.opening")
                            .font(.system(size: 25, weight: .light))
                            .foregroundStyle(Theme.moss)
                        Text("Is mise \(atlas.learnerName).")
                            .font(.system(size: 36, weight: .semibold, design: .serif))
                            .foregroundStyle(Theme.moss)
                        Text("I am \(atlas.learnerName).")
                            .font(.system(size: 16, design: .serif))
                            .foregroundStyle(Theme.inkSoft)
                    }
                    .padding(.vertical, 8)
                }

                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "doc.text")
                        .foregroundStyle(Theme.atlasGreen)
                        .frame(width: 24)
                    Text("From a castle at the edge of Clew Bay, Gráinne turned loss into a journey to the centre of English power — and made the state answer her.")
                        .font(.system(size: 16, design: .serif))
                        .foregroundStyle(Theme.ink)
                        .lineSpacing(4)
                }

                PrimaryButton(title: "Explore the island", fullWidth: true) {
                    Haptics.tap()
                    onContinue()
                }
            }
            .padding(20)
            .padding(.bottom, 36)
            .frame(maxWidth: 680)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
    }
}

// MARK: - An Cnuasach

private enum CollectionShelf: String, CaseIterable, Identifiable {
    case saved = "Saved"
    case sources = "Sources"
    case made = "Made"
    case words = "Words"
    var id: String { rawValue }
}

struct AtlasCollectionView: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    @EnvironmentObject private var appState: AppState
    let onOpenEvidence: () -> Void
    var onOpenLaunchEvidence: (String) -> Void = { _ in }
    let onOpenFieldNote: () -> Void
    var onOpenPersonalSubject: (String) -> Void = { _ in }
    var onOpenPersonalSearch: () -> Void = {}
    @State private var shelf: CollectionShelf = .sources
    @State private var showingMemory = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("An Cnuasach").font(.system(.largeTitle, design: .serif, weight: .semibold))
                    .foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
                if let pack = CountyStoryPackCatalog.pack(id: RockfleetMemory.packID),
                   let memory = RockfleetMemory(atlas: atlas, pack: pack) {
                    Button { showingMemory = true } label: {
                        VStack(alignment: .leading, spacing: 12) {
                            RockfleetCover()
                            HStack {
                                Text("Revisit Rockfleet").font(.headline)
                                Spacer()
                                Image(systemName: "arrow.right")
                            }
                            .frame(minHeight: 44)
                            .foregroundStyle(Theme.moss)
                        }
                        .multilineTextAlignment(.leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(CarvePress())
                    .accessibilityLabel("Revisit Rockfleet")
                    .accessibilityHint("Opens your chapter preview with Gráinne Ní Mháille. Generated illustration.")
                    .sheet(isPresented: $showingMemory) {
                        NavigationStack {
                            ScrollView {
                                RockfleetMemoryView(memory: memory, completing: false)
                                    .padding(.horizontal, EditorialLayout.pageInset)
                                    .padding(.bottom, 32)
                                    .frame(maxWidth: EditorialLayout.readingWidth)
                            }
                            .background(Theme.bg.ignoresSafeArea())
                            .navigationTitle("An Cnuasach")
                            .navigationBarTitleDisplayMode(.inline)
                            .toolbar { Button("Done") { showingMemory = false } }
                        }
                    }
                }

                if typeSize.isAccessibilitySize {
                    shelfPicker.pickerStyle(.menu)
                } else {
                    shelfPicker.pickerStyle(.segmented)
                }

                Group {
                    switch shelf {
                    case .saved: savedShelf
                    case .sources: sourcesShelf
                    case .made: madeShelf
                    case .words: wordsShelf
                    }
                }
            }
            .padding(20)
            .padding(.bottom, 34)
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.bg.ignoresSafeArea())
    }

    private var shelfPicker: some View {
        Picker("Collection shelf", selection: $shelf) {
            ForEach(CollectionShelf.allCases) { Text($0.rawValue).tag($0) }
        }
        .tint(Theme.moss)
    }

    private var savedShelf: some View {
        VStack(alignment: .leading, spacing: 14) {
            if appState.savedPersonalSubjects.isEmpty {
                Text("Bookmark a name or place to find it here.").foregroundStyle(Theme.inkSoft)
                Button(action: onOpenPersonalSearch) {
                    Label("Search a name or place", systemImage: "magnifyingglass")
                        .font(.headline).frame(minHeight: 44)
                }.tint(Theme.moss)
            } else {
                ForEach(appState.savedPersonalSubjects, id: \.self) { id in
                    if let subject = PersonalAtlasLoader.subject(id: id) {
                        Button {
                            onOpenPersonalSubject(id)
                        } label: {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(subject.canonicalDisplay)
                                        .font(.system(.headline, design: .serif))
                                        .foregroundStyle(Theme.ink)
                                    Text(subject.subtitle)
                                        .font(.subheadline)
                                        .foregroundStyle(Theme.inkSoft)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(Theme.inkFaint)
                            }
                            .padding(14)
                            .background(Theme.raised)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(CarvePress())
                    }
                }
            }
        }
    }

    private var sourcesShelf: some View {
        VStack(alignment: .leading, spacing: 14) {
            sourceLink("The July 1593 questions", detail: "Gráinne Ní Mháille · The National Archives",
                       sign: .papers, action: onOpenEvidence)
            EditorialRule()
            sourceLink("Breastagh Ogham stone", detail: "Mayo · Inscription and reconstruction",
                       sign: .stone, action: onOpenFieldNote)

            ForEach(atlas.evidenceStories()) { story in
                Button { onOpenLaunchEvidence(story.id) } label: {
                    HStack(spacing: 14) {
                        LaunchObjectMark(kind: story.objectKind, compact: true)
                            .frame(width: 52, height: 52)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(story.sourceTitle)
                                .font(.system(.headline, design: .serif))
                                .foregroundStyle(Theme.ink)
                            Text("\(story.countyEn) · \(story.sourceDetail)")
                                .font(.caption)
                                .foregroundStyle(Theme.inkSoft)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(Theme.inkFaint)
                    }
                    .frame(minHeight: 64)
                    .contentShape(Rectangle())
                }
                .buttonStyle(CarvePress())
                EditorialRule()
            }

        }
    }

    private func sourceLink(_ title: String, detail: String, sign: StorySign, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                StoryGlyph(sign: sign, size: 52)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.system(.headline, design: .serif)).foregroundStyle(Theme.ink)
                    Text(detail).font(.subheadline).foregroundStyle(Theme.inkSoft)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Theme.moss)
            }
            .multilineTextAlignment(.leading)
            .frame(minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(CarvePress())
    }

    private var madeShelf: some View {
        VStack(alignment: .leading, spacing: 14) {
            if atlas.progress.storyCompleted, !atlas.learnerName.isEmpty {
                Text("Is mise \(atlas.learnerName).")
                    .font(.system(.title2, design: .serif)).foregroundStyle(Theme.ink)
            }
            if atlas.progress.fieldNoteVisited {
                sourceLink("Ogham tracing study", detail: "Revisit the Breastagh reconstruction",
                           sign: .stone, action: onOpenFieldNote)
            } else if atlas.progress.madeArtifactIDs.isEmpty && (!atlas.progress.storyCompleted || atlas.learnerName.isEmpty) {
                Text("You haven’t made anything yet.").foregroundStyle(Theme.inkSoft)
                sourceLink("Explore the Breastagh stone", detail: "Follow the surviving marks in the inscription.",
                           sign: .stone, action: onOpenFieldNote)
            }
            ForEach(LaunchCountyCatalog.stories.filter { atlas.progress.madeArtifactIDs.contains($0.id) }) { story in
                HStack(spacing: 14) {
                    LaunchObjectMark(kind: story.objectKind, compact: true)
                        .frame(width: 54, height: 54)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(story.artifactTitle)
                            .font(.system(.headline, design: .serif))
                            .foregroundStyle(Theme.ink)
                        Text("Made during the \(story.countyEn) story · learner work, not historical evidence")
                            .font(.caption)
                            .foregroundStyle(Theme.inkSoft)
                    }
                }
                .padding(.vertical, 8)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var wordsShelf: some View {
        VStack(alignment: .leading, spacing: 14) {
            let countyWords = atlas.carriedWordsByCounty()
            let wordCount = countyWords.reduce(0) { $0 + $1.words.count }
            if let pack = CountyStoryPackCatalog.pack(id: RockfleetMemory.packID),
               let memory = RockfleetMemory(atlas: atlas, pack: pack), !memory.words.isEmpty {
                HStack(spacing: 12) {
                    StoryGlyph(sign: .tower)
                    Text("From the Rockfleet preview")
                        .font(.system(.title2, design: .serif, weight: .semibold))
                        .accessibilityAddTraits(.isHeader)
                }
                RockfleetWords(memory: memory)
            } else if wordCount == 0 {
                Text("Words from completed counties will appear here.")
                    .foregroundStyle(Theme.inkSoft)
            }
            if wordCount > 0 {
                Text("\(wordCount) WORDS · \(countyWords.count) COUNTIES")
                    .font(.subheadline).foregroundStyle(Theme.inkSoft)
                tegProgress(countyCount: countyWords.count)
            }

            ForEach(Array(countyWords.enumerated()), id: \.offset) { _, group in
                DisclosureGroup {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(group.words) { word in
                            SpokenWordRow(irish: word.ga, meaning: word.en)
                            Text("Say it like · \(word.sound)").font(.subheadline).foregroundStyle(Theme.moss)
                            Text(word.anchor).font(.footnote).foregroundStyle(Theme.inkSoft)
                            EditorialRule()
                        }
                    }
                    .padding(.top, 10)
                } label: {
                    HStack {
                        Text(group.county)
                            .font(.system(.title3, design: .serif, weight: .semibold))
                            .foregroundStyle(Theme.ink)
                        Spacer()
                        RingOfTwenty(carried: group.words.count, size: 46)
                            .overlay {
                                CountySilhouette(name: group.county)
                                    .fill(Theme.moss).frame(width: 25, height: 25)
                                    .accessibilityHidden(true)
                            }
                    }
                    .frame(minHeight: 44)
                }
                .tint(Theme.moss)
            }
        }
    }

    private func tegProgress(countyCount: Int) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            EditorialContextLabel(text: "TEG-aligned progress", color: Theme.moss)
            Text(countyCount >= 4 ? "A1 foundations carried into an A2 bridge" : "Building the A1 foundation")
                .font(.system(.title3, design: .serif, weight: .semibold))
                .foregroundStyle(Theme.ink)
            ProgressView(value: Double(countyCount), total: 4)
                .tint(Theme.moss)
                .accessibilityLabel("Launch-path TEG progress")
                .accessibilityValue("\(countyCount) of 4 county can-do groups carried")
            Text(tegDetail(countyCount))
                .font(.subheadline)
                .foregroundStyle(Theme.inkSoft)
                .lineSpacing(3)
        }
        .padding(16)
        .background(Theme.mossTint)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func tegDetail(_ countyCount: Int) -> String {
        switch countyCount {
        case 0: return "Complete Mayo to begin identifying yourself, your origin and familiar people."
        case 1: return "You have practised identity, origin, family and a supported request."
        case 2: return "You have added place, size, work and simple attention language."
        case 3: return "You have added movement, exchange and supported past actions."
        default: return "You have added possession, location and old/new description. This is product guidance, not an awarded TEG qualification."
        }
    }

}

// MARK: - Ar Ais

struct AtlasReturnView: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    let onOpenEvidence: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var answer = ""
    @State private var reviewCandidate: AtlasReviewCandidate?
    @State private var reviewComplete = false
    @State private var reviewStruggled = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Ar Ais")
                    .font(.system(.largeTitle, design: .serif, weight: .semibold))
                    .foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
                reviewReturn
                if let pack = CountyStoryPackCatalog.pack(id: RockfleetMemory.packID),
                   let memory = RockfleetMemory(atlas: atlas, pack: pack) {
                    RockfleetCover()
                    if !memory.words.isEmpty || !memory.sentences.isEmpty {
                        RockfleetRecall(memory: memory)
                            .id(memory.words.map(\.id) + memory.sentences.map(\.id))
                    } else {
                        Button("Open your story") { atlas.tab = .story }
                            .frame(minHeight: 44).foregroundStyle(Theme.moss)
                    }
                    if memory.sources.contains(.questions) {
                        Button(action: onOpenEvidence) {
                            Label("Reopen the July 1593 questions", systemImage: "doc.text")
                                .frame(minHeight: 44).foregroundStyle(Theme.moss)
                        }
                    }
                } else if !atlas.progress.storyCompleted && reviewCandidate == nil {
                    Text("Return to the shore at Rockfleet with Gráinne.")
                        .font(.system(.title2, design: .serif)).foregroundStyle(Theme.ink)
                    Button("Open your story") { atlas.tab = .story }
                        .frame(minHeight: 44).foregroundStyle(Theme.moss)
                }
                if atlas.progress.storyCompleted { phraseReturn }
                EditorialRule()
                NavigationLink {
                    AtlasCalendarView()
                        .navigationTitle("An Féilire")
                        .navigationBarTitleDisplayMode(.inline)
                } label: {
                    HStack(spacing: 12) {
                        if !typeSize.isAccessibilitySize { Image(systemName: "calendar").font(.title2) }
                        VStack(alignment: .leading, spacing: 4) {
                            Text("An Féilire").font(.headline)
                            Text(AtlasCalendarRitual.current().context).font(.subheadline).foregroundStyle(Theme.inkSoft)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .foregroundStyle(Theme.moss)
                    .frame(minHeight: 54)
                    .contentShape(Rectangle())
                }
                .accessibilityLabel("An Féilire")
            }
            .padding(20)
            .padding(.bottom, 34)
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.bg.ignoresSafeArea())
        .onAppear { chooseReview() }
    }

    @ViewBuilder
    private var reviewReturn: some View {
        if let candidate = reviewCandidate {
            AtlasCard(accent: Theme.moss) {
                VStack(alignment: .leading, spacing: 13) {
                    HStack {
                        EditorialContextLabel(text: "A word from \(candidate.county)", color: Theme.moss)
                        Spacer()
                        Text(reviewDueLabel(candidate)).font(.caption).foregroundStyle(Theme.inkFaint)
                    }
                    Text(candidate.word.anchor)
                        .font(.system(.title3, design: .serif, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                    if reviewComplete {
                        SpokenWordRow(irish: candidate.word.ga, meaning: candidate.word.en)
                        Text("Say it like · \(candidate.word.sound)").font(.subheadline).foregroundStyle(Theme.moss)
                    } else {
                        Button {
                            SpeechService.shared.speak(candidate.word.ga)
                        } label: {
                            Label("Hear the word", systemImage: "speaker.wave.2.fill").frame(minHeight: 44)
                        }
                        .disabled(!SpeechService.shared.canSpeak(candidate.word.ga))
                        .foregroundStyle(Theme.moss)
                    }

                    if reviewComplete {
                        Label {
                            Text(reviewStruggled ? "You’ll see this word again tomorrow." : "That’s right.")
                        } icon: {
                            FadaTick(size: 18)
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.moss)
                        Button("Visit the next word") { chooseReview(excluding: candidate.id) }
                            .font(.headline)
                            .foregroundStyle(Theme.moss)
                            .frame(minHeight: 44)
                            .buttonStyle(CarvePress())
                    } else {
                        Text("What does \(candidate.word.ga) mean here?")
                            .font(.headline)
                            .foregroundStyle(Theme.ink)
                        ForEach(reviewOptions(for: candidate), id: \.self) { option in
                            Button {
                                if option == candidate.word.en {
                                    atlas.completeReview(candidate, struggled: reviewStruggled)
                                    reviewComplete = true
                                    Haptics.chisel()
                                } else {
                                    reviewStruggled = true
                                    Haptics.error()
                                }
                            } label: {
                                Text(option)
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(Theme.ink)
                                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                                    .padding(.horizontal, 14)
                                    .background(Theme.bg)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(CarvePress())
                        }
                        if reviewStruggled {
                            Label("Listen again and try another meaning.", systemImage: "arrow.counterclockwise")
                                .font(.subheadline)
                                .foregroundStyle(Theme.rust)
                        }
                    }
                }
            }
        }
    }

    private func chooseReview(excluding excludedID: String? = nil) {
        let due = atlas.dueReviewCandidates().first { $0.id != excludedID }
        reviewCandidate = due
        reviewComplete = false
        reviewStruggled = false
    }

    private func reviewOptions(for candidate: AtlasReviewCandidate) -> [String] {
        let distractors = atlas.reviewCandidates()
            .map(\.word.en)
            .filter { $0 != candidate.word.en }
        let uniqueDistractors = uniqueStrings(distractors)
        let seed = candidate.id.utf8.reduce(0) { ($0 &* 31 &+ Int($1)) & 0x7fffffff }
        let chosen = uniqueDistractors.isEmpty ? ["another meaning"] : uniqueStrings([
            uniqueDistractors[seed % uniqueDistractors.count],
            uniqueDistractors[(seed / 7 + 1) % uniqueDistractors.count],
        ])
        return ([candidate.word.en] + chosen).sorted()
    }

    private func uniqueStrings(_ values: [String]) -> [String] {
        var seen = Set<String>()
        return values.filter { seen.insert($0).inserted }
    }

    private func reviewDueLabel(_ candidate: AtlasReviewCandidate) -> String {
        guard let due = atlas.progress.atlasReviews[candidate.id]?.due else { return "ready" }
        return due <= Date() ? "ready now" : "rests until \(due.formatted(date: .abbreviated, time: .omitted))"
    }

    private var phraseReturn: some View {
        AtlasCard(accent: Theme.moss) {
            VStack(alignment: .leading, spacing: 13) {
                HStack {
                    Eyebrow(text: "A NEW INTRODUCTION", color: Theme.moss)
                    Spacer()
                    Text("FROM MAYO").font(.system(size: 9, weight: .bold)).kerning(1).foregroundStyle(Theme.inkFaint)
                }
                Text("You meet someone on the next road. Say who you are.")
                    .font(.system(size: 19, weight: .semibold, design: .serif)).foregroundStyle(Theme.ink)
                TextField("Is mise…", text: $answer)
                    .textInputAutocapitalization(.sentences)
                    .font(.system(size: 18, design: .serif))
                    .padding(13)
                    .background(Theme.bg)
                    .clipShape(RoundedRectangle(cornerRadius: 7))
                if atlas.progress.returnAnswered {
                    Text("Tá tú ar ais · the phrase now belongs to another meeting.")
                        .font(.system(size: 13.5, weight: .semibold, design: .serif)).foregroundStyle(Theme.moss)
                } else {
                    PrimaryButton(title: "Say it") {
                        let normalized = answer.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
                        if normalized.hasPrefix("is mise") {
                            atlas.progress.returnAnswered = true
                            Haptics.chisel()
                        } else { Haptics.error() }
                    }
                }
            }
        }
    }

}

// A preview is a view of existing progress. It never seeds reviews or awards a county.
struct RockfleetMemory {
    static let packID = "mayo.grainne-1593"
    let words: [CountyNarrativeDisplayItem]
    let sources: [MayoEvidence]
    struct Sentence: Identifiable {
        let id: String
        let irish: String
        let meaning: String
    }
    let sentences: [Sentence]

    @MainActor
    init?(atlas: AtlasPrototypeModel, pack: CountyStoryPack) {
        guard pack.id == Self.packID, !pack.isReleaseCleared, !atlas.demoMode else { return nil }
        let household = pack.page(id: "mayo.rockfleet.household")
        let readHousehold = atlas.isPageComplete("mayo.rockfleet.household", in: pack.id)
        let practised = Set(atlas.practisedWords(in: pack, pages: pack.pages(for: .learning)).map(\.ga))
        words = (household?.displayItems ?? []).filter { readHousehold || practised.contains($0.title) }
        // The coast page used to teach a different line. Match the recorded
        // target as well as the page so an old completion cannot add it.
        let successes = atlas.memoryEvents(for: pack).filter { $0.kind == .success }
        var seen = Set<String>()
        sentences = pack.pages(for: .learning).compactMap { page -> Sentence? in
            guard atlas.isPageComplete(page.id, in: pack.id),
                  let task = page.exercise, let meaning = task.translation,
                  task.family == .freeTyping || task.family == .sentenceConstruction,
                  task.operatesOnSentence, task.authoredUse != "ordering",
                  successes.contains(where: { $0.exerciseID == page.id && $0.targetIDs == task.lexemeIDs }),
                  seen.insert(task.answer).inserted else { return nil }
            return Sentence(id: page.id, irish: task.answer, meaning: meaning)
        }
        sources = MayoEvidence.allCases.filter { atlas.hasInspectedEvidence($0.id) }
        guard !words.isEmpty || !sentences.isEmpty || !sources.isEmpty || atlas.isPageComplete("mayo.rockfleet.arrival", in: pack.id) else { return nil }
    }
}

/// A local recall aid only. Covering or revealing the English never writes progress.
private struct RockfleetWords: View {
    let memory: RockfleetMemory
    private var words: [CountyNarrativeDisplayItem] { memory.words }
    @State private var covered = Set<String>()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button {
                Haptics.tick()
                covered = covered.isEmpty ? Set(words.map(\.id)) : []
            } label: {
                HStack(spacing: 8) {
                    TurasGlyph(mark: covered.isEmpty ? .practice : .story)
                    Text(covered.isEmpty ? "Hide meanings" : "Show all meanings")
                        .font(.subheadline.weight(.semibold))
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(CarvePress())
            .foregroundStyle(Theme.moss)

            ForEach(words) { item in
                EditorialRule()
                let hidden = covered.contains(item.id)
                SpokenWordRow(irish: item.title, meaning: hidden ? nil : item.detail)
                if hidden {
                    Button {
                        Haptics.tick()
                        covered.remove(item.id)
                    } label: {
                        HStack(spacing: 12) {
                            SlowWave().stroke(Theme.moss, style: .init(lineWidth: 1.6, lineCap: .round))
                                .frame(width: 34, height: 10)
                            Text("Show meaning").font(.subheadline.weight(.medium))
                        }
                        .frame(minHeight: 44)
                        .foregroundStyle(Theme.moss)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(CarvePress())
                    .accessibilityLabel("Show meaning of \(item.title)")
                    .transition(.opacity)
                }
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.16), value: covered)
    }
}

private struct RockfleetRecall: View {
    let memory: RockfleetMemory
    @State private var index = 0
    @State private var revealed = false
    @AccessibilityFocusState private var promptFocused: Bool

    private var count: Int { memory.words.count + memory.sentences.count }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if index < count {
                let isWord = index < memory.words.count
                let irish = isWord ? memory.words[index].title : memory.sentences[index - memory.words.count].irish
                let meaning = isWord ? memory.words[index].detail : memory.sentences[index - memory.words.count].meaning
                if count > 1 {
                    Text("\(index + 1) of \(count)")
                        .font(.subheadline).foregroundStyle(Theme.inkSoft)
                }
                if revealed {
                    SpokenWordRow(irish: irish, meaning: meaning)
                        .accessibilityFocused($promptFocused)
                } else {
                    Text(isWord ? "What’s the Irish for “\(meaning)”?" : "How would you say this in Irish?")
                        .font(.system(.title2, design: .serif, weight: .semibold))
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($promptFocused)
                    if !isWord { Text(meaning).font(.body) }
                }
                PrimaryButton(title: buttonTitle, fullWidth: true) {
                    if revealed {
                        index = count == 1 ? 0 : index + 1
                    }
                    revealed.toggle()
                    promptFocused = true
                }
            } else {
                Text("Back at Rockfleet")
                    .font(.system(.title2, design: .serif, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($promptFocused)
                Text("Your words are in An Cnuasach whenever you want to hear them again.")
                    .foregroundStyle(Theme.inkSoft)
                Button("Try again") {
                    index = 0
                    promptFocused = true
                }
                .font(.headline).foregroundStyle(Theme.moss).frame(minHeight: 44)
            }
        }
        .foregroundStyle(Theme.ink)
    }

    private var buttonTitle: String {
        if !revealed { return index < memory.words.count ? "Show the word" : "Show the sentence" }
        if count == 1 { return "Try again" }
        if index + 1 == count { return "Finish" }
        if index + 1 < memory.words.count { return "Next word" }
        return index + 1 == memory.words.count ? "Try a sentence" : "Next sentence"
    }
}

struct RockfleetCover: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 0) {
                coast.frame(height: 160)
                caption.foregroundStyle(Theme.ink).padding(16)
            }
            .background(Theme.raised)
        } else {
            ZStack(alignment: .bottomLeading) {
                coast
                LinearGradient(colors: [.clear, .black.opacity(0.92)], startPoint: .top, endPoint: .bottom)
                caption.foregroundStyle(.white).padding(20)
            }
            .frame(minHeight: 225, alignment: .bottom)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var coast: some View {
        GeometryReader { proxy in
            StoryArtImage(name: "mayo-rockfleet-sea-surge")
                .scaledToFill()
                .frame(width: proxy.size.width, height: proxy.size.height)
                .clipped()
                .accessibilityHidden(true)
        }
    }

    private var caption: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Rockfleet")
                .font(.system(.largeTitle, design: .serif, weight: .semibold))
                .accessibilityAddTraits(.isHeader)
            Text("Gráinne Ní Mháille · Mayo").font(.headline)
            Text("Chapter preview · Generated illustration").font(.footnote)
        }
    }
}

struct RockfleetMemoryView: View {
    let memory: RockfleetMemory
    let completing: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            RockfleetCover().padding(.horizontal, -EditorialLayout.pageInset)
            VStack(alignment: .leading, spacing: 6) {
                Text(completing ? "Saved in An Cnuasach" : "Your Rockfleet memory")
                    .font(.system(.title2, design: .serif, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)
                Text("At Rockfleet, a boat could come close to the castle walls. Gráinne’s household had a way out to sea.")
                    .foregroundStyle(Theme.inkSoft)
            }

            if !memory.sentences.isEmpty {
                Text("Sentences you practised").font(.headline).accessibilityAddTraits(.isHeader)
                ForEach(memory.sentences) { line in
                    SpokenWordRow(irish: line.irish, meaning: line.meaning)
                }
            }
            if !memory.words.isEmpty { RockfleetWords(memory: memory) }
            if !memory.sources.isEmpty {
                Text("Sources you opened").font(.headline).accessibilityAddTraits(.isHeader)
                ForEach(memory.sources) { record in
                    DisclosureGroup {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(record.account).foregroundStyle(Theme.ink)
                            Text(record.source).font(.footnote).foregroundStyle(Theme.inkSoft)
                            if record == .questions {
                                NavigationLink {
                                    PetitionEvidenceView()
                                } label: {
                                    Text("See the July 1593 questions")
                                        .font(.headline).frame(minHeight: 44)
                                }
                            }
                        }
                        .padding(.vertical, 10)
                    } label: {
                        Text(record.title).frame(minHeight: 44, alignment: .leading)
                    }
                    .tint(Theme.moss)
                }
            }
            Text("This preview stays on your device. It doesn’t mark Mayo complete or add words to your reviews.")
                .font(.footnote).foregroundStyle(Theme.inkSoft)
        }
        .foregroundStyle(Theme.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
