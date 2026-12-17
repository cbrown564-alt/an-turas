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

                PrimaryButton(title: "Continue the authored road", fullWidth: true) {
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
    case matters = "Matters"
    case survives = "Survives"
    case made = "Made"
    case words = "Words"
    var id: String { rawValue }

    var fullTitle: String {
        switch self {
        case .matters: return "What matters to you"
        case .survives: return "What survives"
        case .made: return "What you made"
        case .words: return "Words you carry"
        }
    }
}

struct AtlasCollectionView: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    @EnvironmentObject private var appState: AppState
    let onOpenEvidence: () -> Void
    var onOpenLaunchEvidence: (String) -> Void = { _ in }
    let onOpenFieldNote: () -> Void
    var onOpenPersonalSubject: (String) -> Void = { _ in }
    var onOpenPersonalSearch: () -> Void = {}
    @State private var shelf: CollectionShelf = .survives
    @State private var showingMemory = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if let pack = CountyStoryPackCatalog.pack(id: RockfleetMemory.packID),
                   let memory = RockfleetMemory(atlas: atlas, pack: pack) {
                    Text("An Cnuasach").font(.system(.title, design: .serif, weight: .semibold))
                        .foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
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
                    .buttonStyle(.plain)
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
                } else {
                    AtlasScreenHeader("AN CNUASACH · THE COLLECTION", "Evidence, making, language.", detail: "What survived is never confused with what you made. Saved names and places sit apart under what matters to you.")
                }

                Picker("Collection shelf", selection: $shelf) {
                    ForEach(CollectionShelf.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)

                Group {
                    switch shelf {
                    case .matters: mattersShelf
                    case .survives: survivesShelf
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

    private var mattersShelf: some View {
        VStack(alignment: .leading, spacing: 14) {
            ShelfIntroduction(
                number: appState.savedPersonalSubjects.isEmpty ? "WAITING" : "\(appState.savedPersonalSubjects.count) SAVED",
                text: "Names and places you chose to keep. Separate from historical evidence and from learner-made objects."
            )

            if appState.savedPersonalSubjects.isEmpty {
                Button(action: onOpenPersonalSearch) {
                    AtlasCard(accent: Theme.moss) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Nothing saved yet")
                                .font(.system(size: 18, weight: .semibold, design: .serif))
                                .foregroundStyle(Theme.ink)
                            Text("Open the personal atlas and save a name or place that matters.")
                                .font(.system(size: 13.5))
                                .foregroundStyle(Theme.inkSoft)
                        }
                    }
                }
                .buttonStyle(CarvePress())
            } else {
                ForEach(appState.savedPersonalSubjects, id: \.self) { id in
                    if let subject = PersonalAtlasLoader.subject(id: id) {
                        Button {
                            onOpenPersonalSubject(id)
                        } label: {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(subject.canonicalDisplay)
                                        .font(.system(size: 17, weight: .semibold, design: .serif))
                                        .foregroundStyle(Theme.ink)
                                    Text(subject.subtitle)
                                        .font(.system(size: 12.5))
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

    private var survivesShelf: some View {
        VStack(alignment: .leading, spacing: 14) {
            let evidenceCount = (atlas.evidenceInspected ? 1 : 0) + atlas.evidenceStories().count
            ShelfIntroduction(number: evidenceCount > 0 ? "\(evidenceCount) ENCOUNTERED" : "A SHELF WAITING", text: "Documents, objects, places and recordings retain provenance, certainty and the question they answered.")

            Button(action: onOpenEvidence) {
                EvidenceCollectionCard(unlocked: atlas.evidenceInspected)
            }
            .buttonStyle(CarvePress())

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

            Button(action: onOpenFieldNote) {
                AtlasCard(accent: Theme.stone) {
                    HStack(spacing: 14) {
                        Image(systemName: "line.diagonal")
                            .font(.system(size: 30, weight: .light))
                            .foregroundStyle(Theme.stone)
                            .frame(width: 48)
                        VStack(alignment: .leading, spacing: 4) {
                            HStack { Text("Breastagh Ogham stone").font(.system(size: 17, weight: .semibold, design: .serif)); CertaintyPill(certainty: .material) }
                            Text(atlas.fieldNoteVisited ? "Field note visited · damaged marks and their limits" : "A field note remains available on the island")
                                .font(.system(size: 12.5)).foregroundStyle(Theme.inkSoft)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(Theme.inkFaint)
                    }
                }
            }
            .buttonStyle(CarvePress())

            futureEvidence
        }
    }

    private var madeShelf: some View {
        VStack(alignment: .leading, spacing: 14) {
            ShelfIntroduction(number: "YOURS, CLEARLY LABELLED", text: "Traces, recordings, maps and crafted responses belong here — beside evidence, never disguised as it.")
            AtlasCard(accent: Theme.moss) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "signature").font(.system(size: 32, weight: .light)).foregroundStyle(Theme.moss)
                        Spacer()
                        Text("MADE BY YOU").font(.system(size: 9, weight: .bold)).kerning(1.1).foregroundStyle(Theme.moss)
                    }
                    Text(atlas.learnerName.isEmpty ? "Your first Irish introduction" : "Is mise \(atlas.learnerName).")
                        .font(.system(size: 25, weight: .semibold, design: .serif))
                        .foregroundStyle(Theme.ink)
                    Text(atlas.storyCompleted ? "Carried from the Mayo story · reusable anywhere" : "Complete the Mayo story to carry your introduction here.")
                        .font(.system(size: 12.5)).foregroundStyle(Theme.inkSoft)
                }
            }
            AtlasCard(accent: Theme.stone) {
                HStack(spacing: 13) {
                    Image(systemName: "hand.draw").font(.system(size: 27, weight: .light)).foregroundStyle(Theme.stone)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Ogham tracing study").font(.system(size: 17, weight: .semibold, design: .serif)).foregroundStyle(Theme.ink)
                        Text(atlas.fieldNoteVisited ? "Made during the Breastagh reconstruction register." : "Available inside the Breastagh field note.")
                            .font(.system(size: 12.5)).foregroundStyle(Theme.inkSoft)
                    }
                }
            }
            ForEach(LaunchCountyCatalog.stories.filter { atlas.madeArtifactIDs.contains($0.id) }) { story in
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
            ShelfIntroduction(number: wordCount > 0 ? "\(wordCount) WORDS · \(countyWords.count) COUNTIES" : "WORDS BEGIN IN STORIES", text: "Vocabulary is a growing personal map: first encounter, later uses, pronunciation and return state.")

            tegProgress(countyCount: countyWords.count)

            ForEach(Array(countyWords.enumerated()), id: \.offset) { _, group in
                DisclosureGroup {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(group.words) { word in
                            WordCarryCard(word: word, unlocked: true)
                        }
                    }
                    .padding(.top, 10)
                } label: {
                    HStack {
                        Text(group.county)
                            .font(.system(.title3, design: .serif, weight: .semibold))
                            .foregroundStyle(Theme.ink)
                        Spacer()
                        RingOfTwenty(carried: group.words.count, size: 30)
                    }
                    .frame(minHeight: 44)
                }
                .tint(Theme.moss)
            }
            AtlasCard(accent: Theme.inkFaint) {
                HStack(spacing: 12) {
                    RingOfTwenty(carried: 0, size: 56, numeral: 20)
                        .accessibilityHidden(true)
                    Text("Each completed county road carries twenty useful words here for later return.")
                        .font(.system(size: 13)).foregroundStyle(Theme.inkSoft).lineSpacing(3)
                }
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

    private var futureEvidence: some View {
        VStack(alignment: .leading, spacing: 10) {
            let pending = LaunchCountyCatalog.stories.filter { !atlas.isCountyComplete($0.id) }
            Eyebrow(text: "STILL AHEAD")
            if pending.isEmpty {
                Text("The four launch-road evidence records are in hand. The remaining counties stay white while their stories are researched and reviewed.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.inkSoft)
                    .lineSpacing(3)
            } else {
                HStack(spacing: 10) {
                    ForEach(pending) { story in
                        FutureObject(
                            icon: story.objectKind == .cross ? "plus" : (story.objectKind == .penny ? "circle" : "building.columns"),
                            title: story.sourceTitle,
                            place: "\(story.countyEn) · \(story.era)"
                        )
                    }
                }
            }
        }
        .padding(.top, 8)
    }
}

private struct ShelfIntroduction: View {
    let number: String
    let text: String
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Eyebrow(text: number)
            Text(text).font(.system(size: 14)).foregroundStyle(Theme.inkSoft).lineSpacing(3)
        }
        .padding(.vertical, 4)
    }
}

private struct EvidenceCollectionCard: View {
    let unlocked: Bool
    var body: some View {
        AtlasCard(accent: unlocked ? Theme.lichen : Theme.stone) {
            HStack(spacing: 15) {
                ZStack {
                    RoundedRectangle(cornerRadius: 4).fill(Color(light: 0xD9C99E, dark: 0x76694C))
                    VStack(spacing: 5) {
                        ForEach(0..<6, id: \.self) { i in
                            Rectangle().fill(Theme.ink.opacity(0.35)).frame(width: CGFloat(28 + (i % 2) * 7), height: 1)
                        }
                    }
                }
                .frame(width: 70, height: 92)
                VStack(alignment: .leading, spacing: 5) {
                    HStack { CertaintyPill(certainty: .documented); Spacer() }
                    Text("1593 state-paper record")
                        .font(.system(size: 19, weight: .semibold, design: .serif)).foregroundStyle(Theme.ink)
                    Text(unlocked ? "Mayo · Gráinne Ní Mháille · original State Paper inspected" : "Encounter it inside the Mayo documentary")
                        .font(.system(size: 12.5)).foregroundStyle(Theme.inkSoft).lineSpacing(3)
                    Text("Question · What did she ask for?")
                        .font(.system(size: 11.5, weight: .semibold)).foregroundStyle(Theme.lichen)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(Theme.inkFaint)
            }
        }
    }
}

private struct FutureObject: View {
    let icon: String
    let title: String
    let place: String
    var body: some View {
        VStack(spacing: 7) {
            Image(systemName: icon).font(.system(size: 25, weight: .ultraLight)).foregroundStyle(Theme.stone)
            Text(title).font(.system(size: 13, weight: .semibold, design: .serif)).foregroundStyle(Theme.ink)
            Text(place).font(.system(size: 8.5)).foregroundStyle(Theme.inkFaint).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 110)
        .background(Theme.sunk)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.line, style: StrokeStyle(lineWidth: 0.8, dash: [3, 4])))
    }
}

private struct WordCarryCard: View {
    let word: AtlasWord
    let unlocked: Bool
    @State private var expanded = false
    var body: some View {
        Button {
            guard unlocked else { return }
            Haptics.tap()
            withAnimation(Motion.settle) { expanded.toggle() }
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    Text(unlocked ? word.ga : "••••")
                        .font(.system(size: 22, weight: .semibold, design: .serif)).foregroundStyle(unlocked ? Theme.moss : Theme.inkFaint)
                    Text(unlocked ? word.en : "carried after the story")
                        .font(.system(size: 12.5)).foregroundStyle(Theme.inkSoft)
                    Spacer()
                    Image(systemName: unlocked ? (expanded ? "chevron.up" : "chevron.down") : "lock")
                        .font(.system(size: 11, weight: .semibold)).foregroundStyle(Theme.inkFaint)
                }
                if expanded && unlocked {
                    AtlasRule()
                    Text("Say it like · \(word.sound)").font(.system(size: 11.5, weight: .medium)).foregroundStyle(Theme.inkFaint)
                    Label(word.anchor, systemImage: "mappin.and.ellipse")
                        .font(.system(size: 12.5)).foregroundStyle(Theme.inkSoft)
                }
            }
            .padding(15)
            .background(Theme.raised)
            .clipShape(RoundedRectangle(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9).stroke(Theme.line, lineWidth: 0.8))
        }
        .buttonStyle(CarvePress())
    }
}

// MARK: - Ar Ais

struct AtlasReturnView: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    let onOpenEvidence: () -> Void
    @State private var answer = ""
    @State private var pennyRestored = false
    @State private var reviewCandidate: AtlasReviewCandidate?
    @State private var reviewComplete = false
    @State private var reviewStruggled = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                AtlasScreenHeader("AR AIS · RETURN", atlas.returnAnswered ? "The groove is clear again." : "Return to meaning, not task debt.", detail: "People, places, phrases and sources reappear when a new connection can make them sharper.")

                reviewReturn

                if atlas.storyCompleted {
                    phraseReturn
                } else {
                    AtlasCard(accent: Theme.atlasGreen) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Nothing is overdue.")
                                .font(.system(size: 24, weight: .semibold, design: .serif)).foregroundStyle(Theme.ink)
                            Text("Complete the Mayo documentary and this place will remember the phrase, question and evidence you carried out.")
                                .font(.system(size: 14.5)).foregroundStyle(Theme.inkSoft).lineSpacing(4)
                        }
                    }
                }

                evidenceReturn
                futureReturn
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
                        EditorialContextLabel(text: "A word asks from \(candidate.county)", color: Theme.moss)
                        Spacer()
                        Text(reviewDueLabel(candidate)).font(.caption).foregroundStyle(Theme.inkFaint)
                    }
                    Text(candidate.word.anchor)
                        .font(.system(.title3, design: .serif, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                    AtlasAudioLine(ga: candidate.word.ga, en: candidate.word.en, sound: candidate.word.sound)

                    if reviewComplete {
                        Label {
                            Text(reviewStruggled ? "Restored. This word will return tomorrow." : "Clear again. The next return will wait longer.")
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
                            Label("Not that meaning here. Listen or read once more, then recover it.", systemImage: "arrow.counterclockwise")
                                .font(.subheadline)
                                .foregroundStyle(Theme.rust)
                        }
                    }
                }
            }
        } else {
            AtlasCard(accent: Theme.stone) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("No word is asking yet.")
                        .font(.system(.title3, design: .serif, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                    Text(atlas.completedLaunchCountyCount == 0
                         ? "Complete the Mayo documentary and its language will return through place and meaning."
                         : "The words already carried are resting. There is no overdue count and nothing to clear.")
                        .font(.body)
                        .foregroundStyle(Theme.inkSoft)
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
        guard let due = atlas.atlasReviews[candidate.id]?.due else { return "ready" }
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
                if atlas.returnAnswered {
                    Text("Tá tú ar ais · the phrase now belongs to another meeting.")
                        .font(.system(size: 13.5, weight: .semibold, design: .serif)).foregroundStyle(Theme.moss)
                } else {
                    PrimaryButton(title: "Say it") {
                        let normalized = answer.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
                        if normalized.hasPrefix("is mise") {
                            atlas.returnAnswered = true
                            Haptics.chisel()
                        } else { Haptics.error() }
                    }
                }
            }
        }
    }

    private var evidenceReturn: some View {
        Button(action: onOpenEvidence) {
            AtlasCard(accent: Theme.lichen) {
                HStack(spacing: 14) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 30, weight: .light)).foregroundStyle(Theme.lichen).frame(width: 46)
                    VStack(alignment: .leading, spacing: 4) {
                        Eyebrow(text: "SOURCE RETURN", color: Theme.lichen)
                        Text("Which claim did the 1593 record support?")
                            .font(.system(size: 17, weight: .semibold, design: .serif)).foregroundStyle(Theme.ink)
                        Text("Open the evidence beside the later account again.")
                            .font(.system(size: 12.5)).foregroundStyle(Theme.inkSoft)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(Theme.inkFaint)
                }
            }
        }
        .buttonStyle(CarvePress())
    }

    private var futureReturn: some View {
        AtlasCard(accent: Theme.stone) {
            VStack(alignment: .leading, spacing: 11) {
                HStack {
                    Eyebrow(text: "A FUTURE CONNECTION")
                    Spacer()
                    CertaintyPill(certainty: .material)
                }
                Text("Sihtric’s penny has lost part of its legend.")
                    .font(.system(size: 19, weight: .semibold, design: .serif)).foregroundStyle(Theme.ink)
                HStack(spacing: 3) {
                    ForEach(Array("SITRIC REX DUBLIN".enumerated()), id: \.offset) { index, character in
                        Text(pennyRestored || index % 5 != 2 ? String(character) : "·")
                            .font(.system(size: 11, weight: .semibold, design: .monospaced)).foregroundStyle(Theme.inkSoft)
                    }
                }
                .padding(12)
                .background(Theme.sunk)
                .clipShape(Capsule())
                Button(pennyRestored ? "Legend restored" : "Preview the return interaction") {
                    pennyRestored = true
                    Haptics.tick()
                }
                .font(.system(size: 12.5, weight: .semibold))
                .foregroundStyle(Theme.moss)
                .buttonStyle(CarvePress())
            }
        }
    }
}

// A preview is a view of existing progress. It never seeds reviews or awards a county.
struct RockfleetMemory {
    static let packID = "mayo.grainne-1593"
    let words: [CountyNarrativeDisplayItem]
    let sources: [MayoEvidence]

    @MainActor
    init?(atlas: AtlasPrototypeModel, pack: CountyStoryPack) {
        guard pack.id == Self.packID, !pack.isReleaseCleared, !atlas.demoMode else { return nil }
        let household = pack.page(id: "mayo.rockfleet.household")
        let readHousehold = atlas.isPageComplete("mayo.rockfleet.household", in: pack.id)
        let practised = Set(atlas.practisedWords(in: pack, pages: pack.pages(for: .learning)).map(\.ga))
        words = (household?.displayItems ?? []).filter { readHousehold || practised.contains($0.title) }
        sources = MayoEvidence.allCases.filter { atlas.hasInspectedEvidence($0.id) }
        guard !words.isEmpty || !sources.isEmpty || atlas.isPageComplete("mayo.rockfleet.arrival", in: pack.id) else { return nil }
    }
}

private struct RockfleetCover: View {
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            GeometryReader { proxy in
                StoryArtImage(name: "mayo-rockfleet-sea-surge")
                    .scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .clipped()
                    .accessibilityHidden(true)
            }
            LinearGradient(colors: [.clear, .black.opacity(0.92)], startPoint: .top, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 4) {
                Text("Rockfleet")
                    .font(.system(.largeTitle, design: .serif, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)
                Text("Gráinne Ní Mháille · Mayo").font(.headline)
                Text("Chapter preview · Generated illustration").font(.footnote)
            }
            .foregroundStyle(.white)
            .padding(20)
        }
        .frame(minHeight: 225, alignment: .bottom)
        .fixedSize(horizontal: false, vertical: true)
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

            if !memory.words.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(memory.words) { item in
                        EditorialRule()
                        SpokenWordRow(irish: item.title, meaning: item.detail)
                    }
                }
            }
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
