import SwiftUI

extension CountyGrammarDiscoveryPayload {
    var endsWithTarget: Bool { workedCases.last?.irish == produceAnswer }
    var exampleCount: Int { workedCases.count - (endsWithTarget ? 1 : 0) }
}

struct CountyGrammarDiscoverySurface: View {
    let exercise: CountyExercise
    let locked: Bool
    let onPick: (CountyExerciseOption) -> Void
    let onCheck: (String) -> Void
    let onCheckReadyChange: (Bool, @escaping () -> Void) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject private var speech = SpeechService.shared
    @State private var revealedCount = 1
    @State private var placed: Set<Int> = []
    @State private var chosen: [Int] = []

    var body: some View {
        if let discovery = exercise.discovery {
            progressiveDiscoveryView(discovery)
        } else {
            legacyChoiceDiscoveryView
        }
    }

    @ViewBuilder
    private func progressiveDiscoveryView(_ discovery: CountyGrammarDiscoveryPayload) -> some View {
        // When the last example is the target, let the learner supply it.
        let exampleCount = discovery.exampleCount
        let visibleCount = locked ? discovery.workedCases.count : min(revealedCount, exampleCount)
        let allCasesRevealed = visibleCount >= exampleCount

        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(Array(discovery.workedCases.prefix(visibleCount))) { item in
                    workedCaseRow(item)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.sunk)
            .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.tileRadius))

            if !allCasesRevealed {
                Button {
                    Haptics.tap()
                    withAnimation(reduceMotion ? nil : Motion.settle) {
                        revealedCount = min(discovery.workedCases.count, revealedCount + 1)
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle")
                            .font(.subheadline.weight(.semibold))
                        Text("Compare the next example")
                            .font(.subheadline.weight(.semibold))
                    }
                    .foregroundStyle(Theme.moss)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 44)
                    .background(Theme.raised)
                    .clipShape(Capsule())
                    .overlay {
                        Capsule().stroke(Theme.line, lineWidth: ExerciseSurface.borderHairline)
                    }
                }
                .buttonStyle(CarvePress())
                .accessibilityIdentifier("discovery-reveal-next")
            } else if locked {
                if !discovery.endsWithTarget {
                    SpokenWordRow(irish: discovery.produceAnswer, meaning: discovery.produceTranslation)
                }
                DisclosureGroup("How the sentence works") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(discovery.ruleSummary)
                            .font(.body)
                            .foregroundStyle(Theme.ink)
                            .lineSpacing(2)
                            .fixedSize(horizontal: false, vertical: true)
                        if let scopeGuard = discovery.scopeGuard, !scopeGuard.isEmpty {
                            Text(scopeGuard)
                                .font(.footnote)
                                .foregroundStyle(Theme.inkSoft)
                                .lineSpacing(2)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("discovery-rule-card")
                }
                .tint(Theme.moss)
                .frame(minHeight: 44)
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    Text(discovery.producePrompt)
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if let translation = discovery.produceTranslation, !translation.isEmpty {
                        Text(translation)
                            .font(.subheadline)
                            .foregroundStyle(Theme.inkSoft)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                discoveryAnswerTray(tokens: discovery.produceTokens)

                discoveryTokenBank(tokens: discovery.produceTokens)
            }
        }
        .onAppear { publishDiscoveryCheck(tokens: discovery.produceTokens) }
        .onChange(of: locked) { _, _ in publishDiscoveryCheck(tokens: discovery.produceTokens) }
        .onChange(of: revealedCount) { _, _ in publishDiscoveryCheck(tokens: discovery.produceTokens) }
    }

    private func workedCaseRow(_ item: CountyDiscoveryCase) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                highlightedIrish(item.irish, highlight: item.highlight)
                    .font(.system(.title3, design: .serif, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if speech.canSpeak(item.irish) {
                    Button {
                        Haptics.tap()
                        speech.speak(item.irish)
                    } label: {
                        TurasGlyph(mark: .listen, size: 20, playing: speech.isSpeaking(item.irish))
                            .foregroundStyle(Theme.moss)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(CarvePress())
                    .accessibilityLabel("Hear \(item.irish)")
                }
            }
            Text(item.gloss)
                .font(.subheadline)
                .foregroundStyle(Theme.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func highlightedIrish(_ irish: String, highlight: String?) -> Text {
        guard let highlight, !highlight.isEmpty,
              let range = irish.range(of: highlight, options: [.caseInsensitive]) else {
            return Text(irish).foregroundStyle(Theme.ink)
        }
        let prefix = String(irish[..<range.lowerBound])
        let matched = String(irish[range])
        let suffix = String(irish[range.upperBound...])
        return Text(prefix).foregroundStyle(Theme.ink)
            + Text(matched).foregroundStyle(Theme.moss)
            + Text(suffix).foregroundStyle(Theme.ink)
    }

    private func discoveryAnswerTray(tokens: [String]) -> some View {
        FlowLayout(spacing: ExerciseSurface.tileGridSpacing) {
            ForEach(Array(chosen.enumerated()), id: \.offset) { position, slot in
                discoveryTile(tokens[slot], inAnswer: true) {
                    placed.remove(slot)
                    chosen.remove(at: position)
                    publishDiscoveryCheck(tokens: tokens)
                }
                .accessibilityLabel(tokens[slot])
                .accessibilityHint("In your answer. Double-tap to return it to the bank.")
            }
        }
        .frame(maxWidth: .infinity, minHeight: ExerciseSurface.builderTrayMinHeight, alignment: .leading)
        .padding(12)
        .background(Theme.sunk)
        .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.trayRadius))
        .overlay {
            RoundedRectangle(cornerRadius: ExerciseSurface.trayRadius)
                .stroke(Theme.line, lineWidth: ExerciseSurface.borderHairline)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(
            chosen.isEmpty
                ? "Your pattern answer. Tap words from the bank below."
                : "Your answer: \(chosen.map { tokens[$0] }.joined(separator: " "))"
        )
    }

    private func discoveryTokenBank(tokens: [String]) -> some View {
        FlowLayout(spacing: ExerciseSurface.tileGridSpacing) {
            ForEach(Array(tokens.enumerated()), id: \.offset) { slot, token in
                if !placed.contains(slot) {
                    discoveryTile(token, inAnswer: false) {
                        placed.insert(slot)
                        chosen.append(slot)
                        publishDiscoveryCheck(tokens: tokens)
                    }
                    .accessibilityIdentifier("builder-bank-\(token)")
                    .accessibilityLabel(token)
                    .accessibilityHint("Add to your answer.")
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: ExerciseSurface.chipMinHeight, alignment: .leading)
        .accessibilityElement(children: .contain)
    }

    private func discoveryTile(_ token: String, inAnswer: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(token)
                .font(.system(.title3, design: .serif))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, ExerciseSurface.optionPadH)
                .frame(minHeight: ExerciseSurface.chipMinHeight)
                .background(Theme.raised)
                .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.chipRadius))
                .overlay {
                    RoundedRectangle(cornerRadius: ExerciseSurface.chipRadius)
                        .stroke(
                            inAnswer ? Theme.moss : Theme.line,
                            lineWidth: inAnswer ? ExerciseSurface.borderState : ExerciseSurface.borderHairline
                        )
                }
                .tactileLip(radius: ExerciseSurface.chipRadius, active: !inAnswer)
        }
        .buttonStyle(CarvePress())
        .disabled(locked)
    }

    private func publishDiscoveryCheck(tokens: [String]) {
        guard let discovery = exercise.discovery else { return }
        let allRevealed = revealedCount >= discovery.exampleCount
        let ready = allRevealed && chosen.count == tokens.count && !locked
        onCheckReadyChange(ready) {
            onCheck(chosen.map { tokens[$0] }.joined(separator: " "))
        }
    }

    private var legacyChoiceDiscoveryView: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !workedExamples.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(workedExamples, id: \.self) { line in
                        Text(line)
                            .font(.system(.title3, design: .serif, weight: .semibold))
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.sunk)
                .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.tileRadius))
            }

            if let question = discoveryQuestion {
                Text(question)
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }

            CountyChoiceSurface(exercise: exercise, locked: locked, onPick: onPick)
        }
    }

    private var workedExamples: [String] {
        if let model = exercise.modelText, !model.isEmpty {
            return model.components(separatedBy: "\n").filter { !$0.isEmpty }
        }
        let prompt = exercise.prompt
        if let range = prompt.range(of: " What ", options: [.caseInsensitive]) {
            return String(prompt[..<range.lowerBound])
                .components(separatedBy: ". ")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
        }
        return []
    }

    private var discoveryQuestion: String? {
        let prompt = exercise.prompt
        if prompt.hasPrefix("What ") { return prompt }
        if let range = prompt.range(of: " What ", options: [.caseInsensitive]) {
            return String(prompt[range.lowerBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return nil
    }
}

/// Tile builder with a stable bank: picked tiles leave a sunk placeholder so
/// Sentence construction: ruled answer tray above, word bank below. Placed
/// tiles leave the bank entirely — no ghost placeholders. Audio-first steps
/// lead with ripple listen; the bank stays visually secondary until heard.
struct CountyBuilderSurface: View {
    let exercise: CountyExercise
    let locked: Bool
    let audioHandledByShell: Bool
    let rockfleetLanding: Bool
    private var startsWithAudio: Bool { !audioHandledByShell && exercise.audioText != nil }
    let onCheck: (String) -> Void
    let onCheckReadyChange: (Bool, @escaping () -> Void) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var placed: Set<Int> = []
    @State private var chosen: [Int] = []
    @State private var heard = false

    /// Two-Voice: bank tokens are working Irish except `ordering`, whose
    /// clause tiles are authored English (evidence-sequence steps) in every
    /// pack — interface text, so SF.
    private var usesWorkingIrish: Bool {
        exercise.authoredUse != "ordering"
    }

    private var tokenFont: Font {
        usesWorkingIrish ? .system(.title3, design: .serif) : .title3
    }

    private var bankDemoted: Bool {
        startsWithAudio && !heard && chosen.isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if startsWithAudio, let text = exercise.audioText {
                CountyAudioPromptControl(text: text, disabled: locked, onPlayed: {
                    heard = true
                    publishCheckState()
                })
            }

            if rockfleetLanding {
                landingSequence
            } else {
                answerTray
                    .padding(.top, startsWithAudio ? ExerciseSurface.choiceGap : 0)

                tokenBank
                    .padding(.top, ExerciseSurface.zoneGap)
                    .opacity(bankDemoted ? 0.84 : 1)
                    .animation(reduceMotion ? nil : Motion.settle, value: bankDemoted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .top)
        .fixedSize(horizontal: false, vertical: true)
        .onAppear { publishCheckState() }
        .onChange(of: locked) { _, _ in publishCheckState() }
    }

    private var landingSequence: some View {
        let events = exercise.answer.components(separatedBy: " | ")
        let selected = locked ? events : chosen.map { exercise.tokens[$0] }
        let scene = selected.last.flatMap { events.firstIndex(of: $0) }
        let image = switch scene {
        case 0: "mayo-galley-sea-passage"
        case 1: "mayo-rockfleet-sea-surge"
        case 2: "mayo-rockfleet-tide"
        default: "mayo-clew-bay-coastal"
        }
        return VStack(alignment: .leading, spacing: 10) {
            Color.clear.frame(height: 152)
                .overlay { StoryArtImage(name: image).scaledToFill().id(image) }
                .clipped()
                .overlay(alignment: .bottomLeading) {
                    Text("Generated illustration").font(.footnote)
                        .foregroundStyle(.white).padding(6).background(.black.opacity(0.72))
                }
                .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.tileRadius))
                .animation(reduceMotion ? nil : Motion.settle, value: image)
            if !locked {
                Text(selected.isEmpty ? "Tap the events in order." : "Tap a numbered event to put it back.")
                    .font(.subheadline).foregroundStyle(Theme.inkSoft)
            }
            ForEach(Array(selected.enumerated()), id: \.offset) { position, event in
                Button {
                    placed.remove(chosen.remove(at: position))
                    publishCheckState()
                } label: {
                    HStack(alignment: .firstTextBaseline) {
                        Text("\(position + 1)").bold().foregroundStyle(Theme.moss)
                        Text(event).fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        if !locked { Image(systemName: "arrow.uturn.backward") }
                    }
                    .padding(12).frame(minHeight: 44).background(Theme.sunk)
                    .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.tileRadius))
                }
                .buttonStyle(.plain)
                .disabled(locked)
                .padding(.horizontal, 8)
                .accessibilityLabel(event)
                .accessibilityValue("Event \(position + 1) of \(events.count)")
                .accessibilityHint(locked ? "" : "Return this event to the choices.")
            }
            if !locked {
                ForEach(Array(exercise.tokens.enumerated()), id: \.offset) { slot, token in
                    if !placed.contains(slot) {
                        tile(token, inAnswer: false) {
                            placed.insert(slot)
                            chosen.append(slot)
                            publishCheckState()
                        }
                        .accessibilityIdentifier("builder-bank-\(token)")
                        .accessibilityLabel(token)
                    }
                }
            }
        }
    }

    private var answerTray: some View {
        FlowLayout(spacing: ExerciseSurface.tileGridSpacing) {
            ForEach(Array(chosen.enumerated()), id: \.offset) { position, slot in
                tile(exercise.tokens[slot], inAnswer: true) {
                    placed.remove(slot)
                    chosen.remove(at: position)
                    publishCheckState()
                }
                .accessibilityLabel(exercise.tokens[slot])
                .accessibilityHint("In your answer. Double-tap to return it to the bank.")
            }
        }
        .frame(maxWidth: .infinity, minHeight: ExerciseSurface.builderTrayMinHeight, alignment: .leading)
        .padding(12)
        .background(alignment: .topLeading) {
            ZStack(alignment: .topLeading) {
                Theme.sunk
                VStack(spacing: ExerciseSurface.chipMinHeight + ExerciseSurface.tileGridSpacing - ExerciseSurface.borderHairline) {
                    ForEach(0..<4, id: \.self) { _ in
                        Rectangle()
                            .fill(Theme.line)
                            .frame(height: ExerciseSurface.borderHairline)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, 12 + ExerciseSurface.chipMinHeight + ExerciseSurface.tileGridSpacing / 2 - ExerciseSurface.borderHairline / 2)
                .accessibilityHidden(true)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.trayRadius))
        .overlay {
            RoundedRectangle(cornerRadius: ExerciseSurface.trayRadius)
                .stroke(Theme.line, lineWidth: ExerciseSurface.borderHairline)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(
            chosen.isEmpty
                ? "Your answer. Tap words from the bank below."
                : "Your answer: \(chosen.map { exercise.tokens[$0] }.joined(separator: " "))"
        )
    }

    private var tokenBank: some View {
        FlowLayout(spacing: ExerciseSurface.tileGridSpacing) {
            ForEach(Array(exercise.tokens.enumerated()), id: \.offset) { slot, token in
                if !placed.contains(slot) {
                    tile(token, inAnswer: false) {
                        placed.insert(slot)
                        chosen.append(slot)
                        publishCheckState()
                    }
                    .accessibilityIdentifier("builder-bank-\(token)")
                    .accessibilityLabel(token)
                    .accessibilityHint("Add to your answer.")
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: ExerciseSurface.chipMinHeight, alignment: .leading)
        .accessibilityElement(children: .contain)
    }

    private func publishCheckState() {
        let ready = chosen.count == exercise.tokens.count && !locked && (!startsWithAudio || heard)
        onCheckReadyChange(ready, performCheck)
    }

    private func performCheck() {
        let separator = exercise.authoredUse == "ordering" ? " | " : " "
        onCheck(chosen.map { exercise.tokens[$0] }.joined(separator: separator))
    }

    private func tile(_ token: String, inAnswer: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(token)
                .font(tokenFont)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, ExerciseSurface.optionPadH)
                .frame(minHeight: ExerciseSurface.chipMinHeight)
                .background(Theme.raised)
                .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.chipRadius))
                .overlay {
                    RoundedRectangle(cornerRadius: ExerciseSurface.chipRadius)
                        .stroke(
                            inAnswer ? Theme.moss : Theme.line,
                            lineWidth: inAnswer ? ExerciseSurface.borderState : ExerciseSurface.borderHairline
                        )
                }
                .tactileLip(radius: ExerciseSurface.chipRadius, active: !inAnswer)
        }
        .buttonStyle(CarvePress())
        .disabled(locked)
    }
}

/// Two-column matching: Irish stone in one column, shuffled chalk meanings in
/// the other. Columns are independent — the learner joins any word to any
/// meaning. A moss thread snaps across the gutter when a pair locks.
struct CountyMatchingSurface: View {
    let exercise: CountyExercise
    let locked: Bool
    let onWrong: (String) -> Void
    let onRepair: () -> Void
    let onComplete: (String?) -> Void

    @ObservedObject private var speech = SpeechService.shared
    @State private var selectedLeft: CountyExercisePair?
    @State private var matched: Set<String> = []
    @State private var missedRightID: String?
    @State private var meaningOrder: [String]
    @Environment(\.dynamicTypeSize) private var typeSize

    init(
        exercise: CountyExercise,
        locked: Bool,
        onWrong: @escaping (String) -> Void,
        onRepair: @escaping () -> Void,
        onComplete: @escaping (String?) -> Void
    ) {
        self.exercise = exercise
        self.locked = locked
        self.onWrong = onWrong
        self.onRepair = onRepair
        self.onComplete = onComplete
        _meaningOrder = State(initialValue: exercise.pairs.map(\.id).shuffled())
    }

    private var boardHeight: CGFloat? {
        typeSize > .large ? nil : ExerciseSurface.matchBoardHeight(pairCount: exercise.pairs.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: ExerciseSurface.choiceGap) {
            matchColumnHeaders

            HStack(alignment: .top, spacing: 30) {
                VStack(spacing: ExerciseSurface.tileGridSpacing) {
                    ForEach(exercise.pairs) { pair in
                        irishSlot(for: pair)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: boardHeight, alignment: .top)

                VStack(spacing: ExerciseSurface.tileGridSpacing) {
                    ForEach(meaningOrder, id: \.self) { pairID in
                        if let pair = exercise.pairs.first(where: { $0.id == pairID }) {
                            meaningSlot(for: pair)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: boardHeight, alignment: .top)
            }
            .frame(height: boardHeight, alignment: .top)
            .overlayPreferenceValue(MatchTileAnchorKey.self) { anchors in
                GeometryReader { geometry in
                    ForEach(exercise.pairs) { pair in
                        if matched.contains(pair.id),
                           let left = anchors[MatchTileAnchorKey.id(pairID: pair.id, irish: true)],
                           let right = anchors[MatchTileAnchorKey.id(pairID: pair.id, irish: false)] {
                            MatchPairThread(
                                from: CGPoint(x: geometry[left].maxX, y: geometry[left].midY),
                                to: CGPoint(x: geometry[right].minX, y: geometry[right].midY)
                            )
                        }
                    }
                }
                .allowsHitTesting(false)
            }
        }
        .frame(maxWidth: .infinity, alignment: .top)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Matched words stay in their slots. Larger type can grow beyond the
    /// standard row without compressing the text or the repair note.
    private func matchSlotContainer<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .frame(minHeight: ExerciseSurface.matchSlotHeight, alignment: .top)
    }

    @ViewBuilder
    private func irishSlot(for pair: CountyExercisePair) -> some View {
        let joined = matched.contains(pair.id)
        matchSlotContainer {
            matchTile(
                pairID: pair.id,
                side: .irish,
                text: pair.left,
                selected: selectedLeft?.id == pair.id,
                missed: false,
                awaiting: false,
                joined: joined
            ) {
                pickWord(pair)
            }
            .allowsHitTesting(!joined)
            .accessibilityLabel(joined ? "\(pair.left), \(pair.right), matched" : pair.left)
            .accessibilityValue(selectedLeft?.id == pair.id ? "selected" : "")
            .accessibilityAddTraits(selectedLeft?.id == pair.id ? .isSelected : [])
            .accessibilityRemoveTraits(joined ? .isButton : [])
        }
        .animation(nil, value: matched)
    }

    @ViewBuilder
    private func meaningSlot(for pair: CountyExercisePair) -> some View {
        let joined = matched.contains(pair.id)
        let missed = missedRightID == pair.id
        matchSlotContainer {
            VStack(alignment: .leading, spacing: 6) {
                matchTile(
                    pairID: pair.id,
                    side: .english,
                    text: pair.right,
                    selected: false,
                    missed: missed,
                    awaiting: selectedLeft != nil && !missed && !joined,
                    joined: joined
                ) {
                    pickMeaning(pair)
                }
                .allowsHitTesting(!joined)
                .accessibilityHidden(joined)
                .accessibilityLabel(pair.right)
                .accessibilityValue(missed ? "not a match" : "")
                .accessibilityHint(selectedLeft == nil ? "Choose an Irish word first." : "")

                Group {
                    if !joined, missed, let selectedLeft {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(mismatchNote(attempted: pair, selected: selectedLeft))
                                .font(.subheadline)
                                .foregroundStyle(Theme.rust)
                                .lineSpacing(3)
                                .fixedSize(horizontal: false, vertical: true)
                            if let hint = pairDiagnostic(attempted: pair, selected: selectedLeft) {
                                Text(hint)
                                    .font(.caption)
                                    .foregroundStyle(Theme.rust)
                                    .lineSpacing(2)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(.horizontal, ExerciseSurface.optionPadH)
                    } else {
                        Color.clear.frame(height: 0)
                    }
                }
                .frame(minHeight: ExerciseSurface.matchNoteBandHeight - 6, alignment: .top)
            }
        }
        .animation(nil, value: matched)
    }

    private var matchColumnHeaders: some View {
        HStack(spacing: ExerciseSurface.tileGridSpacing) {
            Text("Irish")
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("Meaning")
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(Theme.inkFaint)
        .textCase(.uppercase)
        .kerning(0.5)
        .padding(.horizontal, ExerciseSurface.optionPadH)
        .accessibilityHidden(true)
    }

    private func pickWord(_ pair: CountyExercisePair) {
        guard !locked, !matched.contains(pair.id) else { return }
        missedRightID = nil
        Haptics.tap()
        if selectedLeft?.id == pair.id {
            selectedLeft = nil
        } else {
            selectedLeft = pair
            if speech.canSpeak(pair.left) { speech.speak(pair.left) }
        }
    }

    private func pickMeaning(_ pair: CountyExercisePair) {
        guard !locked, !matched.contains(pair.id), let leftSelection = selectedLeft else { return }
        if leftSelection.id == pair.id {
            Haptics.chisel()
            missedRightID = nil
            matched.insert(pair.id)
            selectedLeft = nil
            onRepair()
            if matched.count == exercise.pairs.count {
                onComplete(exercise.feedback)
            }
        } else {
            missedRightID = pair.id
            onWrong(mismatchNote(attempted: pair, selected: leftSelection))
        }
    }

    private func mismatchNote(attempted: CountyExercisePair, selected: CountyExercisePair) -> String {
        "Not a match."
    }

    private func pairDiagnostic(attempted: CountyExercisePair, selected: CountyExercisePair) -> String? {
        guard let misconceptions = exercise.learningContract?.misconceptions else { return nil }
        let pairKey = "\(selected.id)->\(attempted.id)"
        if let exact = misconceptions.first(where: { $0.trigger == pairKey }) {
            return exact.feedback
        }
        if let wordHint = misconceptions.first(where: { $0.trigger == selected.id }) {
            return wordHint.feedback
        }
        return nil
    }

    private enum MatchTileSide {
        case irish
        case english
    }

    @ViewBuilder
    private func matchTile(
        pairID: String,
        side: MatchTileSide,
        text: String,
        selected: Bool,
        missed: Bool,
        awaiting: Bool,
        joined: Bool,
        action: @escaping () -> Void
    ) -> some View {
        let isIrish = side == .irish
        Button(action: action) {
            Text(text)
                .font(isIrish ? .system(.title3, design: .serif, weight: selected || joined ? .semibold : .regular) : .title3)
                .multilineTextAlignment(.center)
                .foregroundStyle(selected ? Theme.moss : Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, alignment: .center)
                .frame(minHeight: ExerciseSurface.matchTileMinHeight)
                .background(tileBackground(side: side, selected: selected, missed: missed, joined: joined))
                .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.tileRadius))
                .overlay {
                    RoundedRectangle(cornerRadius: ExerciseSurface.tileRadius)
                        .stroke(
                            tileBorder(selected: selected, missed: missed, awaiting: awaiting, joined: joined),
                            lineWidth: borderWidth(selected: selected, missed: missed, awaiting: awaiting, joined: joined)
                        )
                }
                .overlay(alignment: isIrish ? .trailing : .leading) {
                    if joined || selected || awaiting || missed {
                        ZStack {
                            Circle().fill(Theme.raised)
                            Circle().stroke(missed ? Theme.rust : Theme.moss, lineWidth: 1.4)
                            if joined {
                                FadaTick(size: 18)
                            } else if missed {
                                Image(systemName: "xmark").font(.system(size: 10, weight: .bold)).foregroundStyle(Theme.rust)
                            } else if selected {
                                Circle().fill(Theme.moss).padding(4)
                            }
                        }
                        .frame(width: 16, height: 16)
                        .offset(x: isIrish ? 8 : -8)
                        .accessibilityHidden(true)
                    }
                }
                .tactileLip(radius: ExerciseSurface.tileRadius, active: !selected && !missed && !joined && (isIrish || awaiting))
                .contentShape(RoundedRectangle(cornerRadius: ExerciseSurface.tileRadius))
        }
        .buttonStyle(ResponsePress())
        .frame(maxWidth: .infinity)
        .frame(minHeight: ExerciseSurface.matchTileMinHeight)
        .fixedSize(horizontal: false, vertical: true)
        .disabled(locked || joined || (!isIrish && selectedLeft == nil))
        .anchorPreference(
            key: MatchTileAnchorKey.self,
            value: .bounds,
            transform: { [MatchTileAnchorKey.id(pairID: pairID, irish: isIrish): $0] }
        )
    }

    private func tileBackground(side: MatchTileSide, selected: Bool, missed: Bool, joined: Bool) -> Color {
        if joined { return Theme.mossTintDeep }
        if missed { return Theme.rustTint }
        if selected { return Theme.mossTint }
        return side == .irish || selectedLeft != nil ? Theme.raised : Color.clear
    }

    private func tileBorder(selected: Bool, missed: Bool, awaiting: Bool, joined: Bool) -> Color {
        if joined { return Theme.moss }
        if missed { return Theme.rust }
        if selected { return Theme.moss }
        if awaiting { return Theme.inkSoft }
        return Theme.line
    }

    private func borderWidth(selected: Bool, missed: Bool, awaiting: Bool, joined: Bool) -> CGFloat {
        if joined || missed || selected { return ExerciseSurface.borderState }
        if awaiting { return ExerciseSurface.borderEmphasis }
        return ExerciseSurface.borderHairline
    }
}

private struct MatchTileAnchorKey: PreferenceKey {
    static var defaultValue: [String: Anchor<CGRect>] = [:]

    static func id(pairID: String, irish: Bool) -> String {
        "\(irish ? "L" : "R"):\(pairID)"
    }

    static func reduce(value: inout [String: Anchor<CGRect>], nextValue: () -> [String: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
    }
}

/// The thread follows the actual tile positions, including wrapped text.
private struct MatchPairThread: View {
    let from: CGPoint
    let to: CGPoint

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: CGFloat = 0

    var body: some View {
        MatchThreadCurve(from: CGPoint(x: from.x + 8, y: from.y), to: CGPoint(x: to.x - 8, y: to.y))
            .trim(from: 0, to: progress)
            .stroke(
                Theme.moss.opacity(0.55),
                style: StrokeStyle(lineWidth: 2, lineCap: .round)
            )
            .onAppear {
                if reduceMotion {
                    progress = 1
                } else {
                    withAnimation(.easeOut(duration: 0.26)) { progress = 1 }
                }
            }
    }
}

private struct MatchThreadCurve: Shape {
    let from: CGPoint
    let to: CGPoint

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: from)
        let midX = (from.x + to.x) / 2
        path.addCurve(
            to: to,
            control1: CGPoint(x: midX, y: from.y),
            control2: CGPoint(x: midX, y: to.y)
        )
        return path
    }
}

struct CountyKeyboardCheckKey: PreferenceKey {
    static let defaultValue = false
    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

struct CountyTypingSurface: View {
    let exercise: CountyExercise
    let locked: Bool
    /// The shell's recovery phase: the keyboard must yield so the restructured
    /// panel and the answer field share a coherent, fully reachable scroll
    /// composition (D3/D9). The next touch on the field restores the keyboard.
    var recoveryPresented: Bool = false
    /// The shell's incorrect verdict: the field wears rust, never moss, while
    /// a wrong answer stands uncorrected.
    var incorrectPresented: Bool = false
    let onCheck: (String) -> Void
    let onCheckReadyChange: (Bool, @escaping () -> Void) -> Void

    @State private var text = ""
    @FocusState private var focused: Bool

    init(
        exercise: CountyExercise,
        locked: Bool,
        recoveryPresented: Bool = false,
        incorrectPresented: Bool = false,
        onCheck: @escaping (String) -> Void,
        onCheckReadyChange: @escaping (Bool, @escaping () -> Void) -> Void
    ) {
        self.exercise = exercise
        self.locked = locked
        self.recoveryPresented = recoveryPresented
        self.incorrectPresented = incorrectPresented
        self.onCheck = onCheck
        self.onCheckReadyChange = onCheckReadyChange
    }

    /// Verdict-first field border: rust while an incorrect verdict stands,
    /// moss for completion or the live focus ring — never moss on a wrong
    /// answer.
    private var fieldBorder: Color {
        if incorrectPresented { return Theme.rust }
        if locked || focused { return Theme.moss }
        return .clear
    }

    private var fieldBorderWidth: CGFloat {
        incorrectPresented || locked || focused ? ExerciseSurface.borderState : 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("Type in Irish", text: $text, axis: .vertical)
                .font(.system(.title3, design: .serif))
                .textInputAutocapitalization(.sentences)
                .autocorrectionDisabled()
                .focused($focused)
                .padding(16)
                .frame(minHeight: 80)
                .background(incorrectPresented ? Theme.rustTint : Theme.sunk)
                .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.trayRadius))
                .overlay {
                    RoundedRectangle(cornerRadius: ExerciseSurface.trayRadius)
                        .stroke(fieldBorder, lineWidth: fieldBorderWidth)
                }
                .disabled(locked)
                .accessibilityLabel("Your Irish answer")
                .accessibilityIdentifier("irish-answer-field")
                .onChange(of: text) { _, _ in publishCheckState() }
            // One fada source at a time: the in-screen row stands in while the
            // keyboard is dismissed; once focused, the keyboard-accessory row
            // (with its Check affordance) takes over.
            if !focused && !locked {
                FadaKeyRow(text: $text, disabled: false)
            }
        }
        .onAppear { publishCheckState() }
        .onChange(of: locked) { _, _ in publishCheckState() }
        // Entering recovery swaps and shortens the feedback panel; with the
        // keyboard still up, the first-responder field can be left outside the
        // keyboard-constrained viewport with an invalid accessibility frame,
        // unreachable to VoiceOver and scroll-to-visible. Resigning focus lets
        // the composition recompose; tapping the field re-raises the keyboard
        // for the in-place repair.
        .onChange(of: recoveryPresented) { _, presented in
            if presented { focused = false }
        }
        .preference(key: CountyKeyboardCheckKey.self, value: focused && !locked)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                ForEach(["á", "é", "í", "ó", "ú"], id: \.self) { fada in
                    Button(fada) {
                        Haptics.tap()
                        // Let the first responder replace its selection, preserving undo.
                        UIApplication.shared.sendAction(#selector(UIKeyInput.insertText(_:)),
                                                        to: nil, from: fada as NSString, for: nil)
                    }
                    .tint(Theme.moss)
                    .disabled(locked)
                    .accessibilityLabel("Insert \(fada) from keyboard toolbar")
                }
                Button("Check") {
                    focused = false
                    onCheck(text)
                }
                .tint(Theme.moss)
                .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || locked)
                .accessibilityLabel(exercise.operatesOnSentence ? "Check the sentence" : "Check the word")
                .accessibilityIdentifier("Check answer from keyboard")
            }
        }
    }

    private func publishCheckState() {
        let ready = !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !locked
        onCheckReadyChange(ready, {
            // Any explicit Check drops the keyboard so the verdict panel,
            // which sits directly under the field, is never covered by the
            // keyboard or left floating oddly above it.
            focused = false
            onCheck(text)
        })
    }
}

/// Speak stage: Irish hero, a single listen control, then the mic as the only
/// record entry point. Skip is a quiet opt-out; the bottom bar carries Continue.
struct CountySpeakingSurface: View {
    let exercise: CountyExercise
    let locked: Bool
    let onComplete: (Bool) -> Void
    let onPrimaryChange: (_ title: String, _ isEnabled: Bool, _ action: (() -> Void)?) -> Void

    @StateObject private var recorder = EchoRecorder()
    @ObservedObject private var speech = SpeechService.shared
    @State private var hasPlayedModel = false

    private var forcedDenied: Bool {
        ProcessInfo.processInfo.arguments.contains("--microphone-denied")
    }

    private var micUnavailable: Bool { recorder.denied || forcedDenied }

    private var modelLine: String? { exercise.audioText ?? exercise.modelText }

    var body: some View {
        VStack(alignment: .leading, spacing: ExerciseSurface.zoneGap) {
            if let model = modelLine {
                VStack(spacing: 12) {
                    Text(model)
                        .font(.system(.largeTitle, design: .serif, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 72, alignment: .center)
                        .accessibilityLabel("Line to say: \(model)")
                        .accessibilityAddTraits(.isHeader)

                    if let meaning = exercise.translation {
                        Text(meaning).font(.body).foregroundStyle(Theme.inkSoft)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if speech.canSpeak(model) {
                        Button {
                            guard !locked else { return }
                            recorder.stopPlayback()
                            Haptics.tap()
                            speech.speak(model) { hasPlayedModel = $0 }
                        } label: {
                            HStack(spacing: 8) {
                                TurasGlyph(mark: hasPlayedModel ? .replay : .listen, size: 22, playing: speech.isSpeaking(model))
                                Text(hasPlayedModel ? "Listen again" : "Listen")
                                    .font(.subheadline.weight(.semibold))
                            }
                            .foregroundStyle(Theme.moss)
                            .frame(minHeight: 44)
                        }
                        .buttonStyle(CarvePress())
                        .disabled(locked)
                        .accessibilityLabel(hasPlayedModel ? "Listen again" : "Listen")
                    } else {
                        MissingAudioNotice()
                    }
                }
                .frame(maxWidth: .infinity)
            } else {
                MissingAudioNotice()
            }

            if micUnavailable {
                Label("Microphone access is off.", systemImage: "mic.slash")
                    .font(.subheadline)
                    .foregroundStyle(Theme.inkSoft)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .accessibilityElement(children: .combine)
            } else {
                VStack(spacing: 12) {
                    recordTarget
                    recordingStatus
                    if !locked, recorder.state != .recording {
                        Button(action: { finish() }) {
                            Text("Skip")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Theme.inkSoft)
                                .frame(minWidth: 44, minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .accessibilityIdentifier("speaking-continue-without-recording")
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .onAppear { publishPrimary() }
        .onChange(of: recorder.state) { _, _ in publishPrimary() }
        .onChange(of: recorder.denied) { _, _ in publishPrimary() }
        .onChange(of: locked) { _, _ in publishPrimary() }
        .onDisappear { recorder.discard() }
    }

    private var recordTarget: some View {
        Button {
            switch recorder.state {
            case .idle: startRecording()
            case .recording: stopRecording()
            case .recorded: break
            }
        } label: {
            Image(systemName: recorder.state == .recording ? "stop.fill" : "mic.fill")
                .font(.title)
                .foregroundStyle(recorder.state == .recording ? Theme.bg : Theme.moss)
                .frame(width: 96, height: 96)
                .background(recorder.state == .recording ? Theme.moss : Theme.sunk)
                .clipShape(RoundedRectangle(cornerRadius: 28))
                .tactileLip(radius: 28, active: recorder.state == .idle)
        }
        .buttonStyle(CarvePress())
        .disabled(locked || recorder.state == .recorded)
        .opacity(recorder.state == .recorded ? 0.55 : 1.0)
        .accessibilityLabel(recorder.state == .recording ? "Stop recording" : "Record")
    }

    @ViewBuilder
    private var recordingStatus: some View {
        switch recorder.state {
        case .idle:
            EmptyView()
        case .recording:
            Text("Recording…")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.rust)
                .frame(maxWidth: .infinity, alignment: .center)
        case .recorded:
            HStack(spacing: 8) {
                Button {
                    speech.stop()
                    recorder.playBack()
                } label: {
                    Label("Yours", systemImage: recorder.playing ? "waveform" : "play.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.moss)
                        .padding(.horizontal, 14)
                        .frame(minHeight: ExerciseSurface.slowCapsuleMinHeight)
                        .background(Theme.sunk)
                        .clipShape(Capsule())
                }
                .buttonStyle(CarvePress())
                .accessibilityLabel("Play your voice")

                Button {
                    recorder.toggle()
                } label: {
                    Text("Again")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.moss)
                        .padding(.horizontal, 14)
                        .frame(minHeight: ExerciseSurface.slowCapsuleMinHeight)
                        .background(Theme.sunk)
                        .clipShape(Capsule())
                }
                .buttonStyle(CarvePress())
                .accessibilityLabel("Record again")
            }
            .frame(maxWidth: .infinity)
            .disabled(locked)
        }
    }

    private func publishPrimary() {
        guard !locked else {
            onPrimaryChange("Continue", true, nil)
            return
        }
        if micUnavailable {
            onPrimaryChange("Continue", true, finish)
            return
        }
        switch recorder.state {
        case .idle:
            onPrimaryChange("Continue", false, nil)
        case .recording:
            onPrimaryChange("Stop", true, stopRecording)
        case .recorded:
            onPrimaryChange("Continue", true, finish)
        }
    }

    private func startRecording() {
        speech.stop()
        recorder.toggle()
    }

    private func stopRecording() {
        recorder.stop()
    }

    private func finish() {
        let recorded = recorder.state == .recorded
        recorder.discard()
        onComplete(recorded)
    }
}

