import SwiftUI

enum CountyExercisePhase: String, CaseIterable {
    case unanswered
    case incorrect
    case hint
    case recovery
    case complete
}

/// Bottom-bar state published by an exercise page to the county story shell.
struct CountyExerciseBarState: Equatable {
    var title: String
    var isEnabled: Bool
    var isCheck: Bool
}

/// One calm task shell for every county-pack mechanic. Correctness, retry,
/// hints and completion live here rather than being reinvented by each task.
struct CountyExerciseView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    /// VoiceOver focus targets owned by the shell: the task prompt (start of
    /// the documented reading order) and the feedback/support panel.
    private enum ShellFocus: Hashable {
        case prompt
        case feedback
    }

    let page: CountyStoryPage
    let alreadyComplete: Bool
    @Environment(\.coastNamespace) private var coast
    @State private var openingHeight: CGFloat?
    /// The first learning task may carry a short authored arrival cue. Later
    /// tasks keep the compact activity shell.
    let showsStoryContext: Bool
    let onComplete: () -> Void
    let onBarUpdate: (CountyExerciseBarState, (() -> Void)?) -> Void
    /// C3: the run's ordered struggle record, used to target contextual review.
    let struggledPageIDs: [String]
    /// C1: persisted turn-graph position for exact resume after interruption.
    let conversationState: CountyConversationState?
    let onConversationState: ((CountyConversationState) -> Void)?
    /// C5: words the completion container hands to the collection.
    let collectionWords: [AtlasWord]
    let collectionHandoff: String
    let onCollect: (() -> Void)?
    /// County target words used to surface optional sound-to-spelling notes.
    let targetWords: [AtlasWord]
    /// D27 struggle memory event: fires when a repair window closes uncorrected
    /// or an explicit Check fails. Prefer `onMemoryEvent` for the full quartet.
    let onStruggle: (() -> Void)?
    /// Exactly-once success/struggle/hint/recovery handoff (rebuild plan step 11).
    let onMemoryEvent: ((CountyMemoryEvent) -> Void)?

    /// The pure lifecycle engine owns correctness, support, retry, completion
    /// and exactly-once memory credit (rebuild plan step 3). The view keeps
    /// only presentation copy and family-local response state.
    @State private var engine: CountyActivityStateEngine
    @State private var panelMessage: String?
    @State private var heardWord = false
    @State private var playbackFailed = false
    @State private var checkReady = false
    @State private var checkAction: (() -> Void)?
    /// Shell-owned announcement/focus queue: one pending task at a time, so a
    /// batched state change (haptics + panel swap + engine transition) yields
    /// one concise VoiceOver announcement and one focus move.
    @State private var announcementTask: Task<Void, Never>?
    @AccessibilityFocusState private var a11yFocus: ShellFocus?

    init(
        page: CountyStoryPage,
        alreadyComplete: Bool,
        openingHeight: CGFloat? = nil,
        showsStoryContext: Bool = false,
        onComplete: @escaping () -> Void,
        onBarUpdate: @escaping (CountyExerciseBarState, (() -> Void)?) -> Void,
        struggledPageIDs: [String] = [],
        conversationState: CountyConversationState? = nil,
        onConversationState: ((CountyConversationState) -> Void)? = nil,
        collectionWords: [AtlasWord] = [],
        collectionHandoff: String = "",
        onCollect: (() -> Void)? = nil,
        targetWords: [AtlasWord] = [],
        onStruggle: (() -> Void)? = nil,
        onMemoryEvent: ((CountyMemoryEvent) -> Void)? = nil
    ) {
        self.page = page
        self.alreadyComplete = alreadyComplete
        _openingHeight = State(initialValue: openingHeight)
        self.showsStoryContext = showsStoryContext
        self.onComplete = onComplete
        self.onBarUpdate = onBarUpdate
        self.struggledPageIDs = struggledPageIDs
        self.conversationState = conversationState
        self.onConversationState = onConversationState
        self.collectionWords = collectionWords
        self.collectionHandoff = collectionHandoff
        self.onCollect = onCollect
        self.targetWords = targetWords
        self.onStruggle = onStruggle
        self.onMemoryEvent = onMemoryEvent
        let exercise = page.exercise!
        let reviewCandidate = CountyContextualReviewTargeting.candidate(
            from: exercise.reviewCandidates ?? [],
            struggledPageIDs: struggledPageIDs
        )
        _engine = State(initialValue: CountyActivityStateEngine(
            exerciseID: page.id,
            targetIDs: exercise.lexemeIDs,
            grading: Self.activityGrading(for: exercise, candidate: reviewCandidate),
            completionEvidence: exercise.resolvedContract(reviewCandidate: reviewCandidate).completionEvidence,
            restoringCompletion: alreadyComplete
        ))
        _panelMessage = State(initialValue: alreadyComplete ? "This exercise is complete. You can still revisit the task." : nil)
    }

    private var exercise: CountyExercise { page.exercise! }
    private var locksResponse: Bool { engine.isComplete }

    private var isGatedAudioBuild: Bool {
        exercise.requiresPlaybackBeforeBuild == true && exercise.audioText != nil
    }

    private var hasComparisonScaffold: Bool {
        !(page.displayItems ?? []).isEmpty && !isGatedAudioBuild
    }

    private var showsVisualAnchorBeforeComplete: Bool {
        exercise.visualAnchorImage != nil && exercise.showsVisualAnchorOnlyOnComplete != true
    }

    private var showsVisualAnchorOnComplete: Bool {
        exercise.visualAnchorImage != nil && exercise.showsVisualAnchorOnlyOnComplete == true
    }

    private var isSingleWordTyping: Bool {
        exercise.family == .freeTyping && !exercise.operatesOnSentence
    }

    private var singleTargetWord: AtlasWord? {
        guard !exercise.operatesOnSentence else { return nil }
        let candidates = [exercise.answer, exercise.audioText, exercise.modelText].compactMap { $0 }
        return targetWords.first { word in
            candidates.contains { $0.caseInsensitiveCompare(word.ga) == .orderedSame }
                || exercise.lexemeIDs == ["lex." + CountyStoryPackValidator.foldingFadas(word.ga)]
        }
    }

    private var requiredPlayback: CountyExercise? {
        isGatedAudioBuild ? exercise : listeningExercise
    }

    private var listeningExercise: CountyExercise? {
        let target = exercise.family == .contextualReview ? resolvedReviewCandidate?.exercise : exercise
        return target?.family == .listenChoose ? target : nil
    }

    /// C3: the deterministic target for this run's contextual review.
    private var resolvedReviewCandidate: CountyReviewCandidate? {
        CountyContextualReviewTargeting.candidate(
            from: exercise.reviewCandidates ?? [],
            struggledPageIDs: struggledPageIDs
        )
    }

    /// D27 grading: multi-part responses keep an explicit Check; everything
    /// else grades on the selection touch behind the repair window.
    private static func activityGrading(
        for exercise: CountyExercise,
        candidate: CountyReviewCandidate?
    ) -> CountyActivityGrading {
        switch exercise.family {
        case .sentenceConstruction, .freeTyping:
            return .explicitCheck
        case .grammarDiscovery:
            return exercise.discovery != nil ? .explicitCheck : .selectionTouch
        case .contextualReview:
            return candidate?.exercise.family == .freeTyping ? .explicitCheck : .selectionTouch
        default:
            return .selectionTouch
        }
    }

    /// The typed response kind this page's family supplies to the engine.
    private var familyResponseKind: CountyActivityResponse.Kind {
        switch exercise.family {
        case .sentenceConstruction: return .arrangement
        case .freeTyping: return .typedText
        case .matching: return .pairing
        case .conversation: return .dialogueTurn
        case .recordCompare: return .spokenComparison
        case .completion: return .containerAction
        case .contextualReview:
            return resolvedReviewCandidate?.exercise.family == .freeTyping ? .typedText : .selection
        case .grammarDiscovery:
            return exercise.discovery != nil ? .arrangement : .selection
        case .listenChoose, .fillGap, .readRespond:
            return .selection
        }
    }

    /// The feedback panel keeps the freeze's four-state vocabulary; the
    /// engine's richer lifecycle maps onto it. An unrepaired diagnostic stays
    /// on the affected target, so the panel only rises for a hint, an
    /// escalated diagnostic, or completion.
    private var presentationPhase: CountyExercisePhase {
        if engine.isComplete { return .complete }
        if engine.phase == .recovery { return .recovery }
        if engine.phase == .hint { return .hint }
        if engine.diagnosticEscalated { return .incorrect }
        return .unanswered
    }

    // MARK: Shell-owned announcements and VoiceOver focus

    /// Every state-change announcement and focus move funnels through the
    /// shell (rebuild plan step 4); response components never post their own.
    private func handlePresentationChange(from old: CountyExercisePhase, to new: CountyExercisePhase) {
        switch new {
        case .hint:
            announceAndFocus(panelMessage ?? exercise.hint)
        case .incorrect, .recovery:
            announceAndFocus(panelMessage ?? exercise.recovery)
        case .complete where old != .complete:
            announceAndFocus(panelMessage ?? exercise.feedback)
        case .unanswered where old != .unanswered:
            // A hint taken early, an in-place repair, or a retry reopening the
            // response: return focus to the start of the task's reading order.
            restorePromptFocus()
        default:
            break
        }
    }

    /// A concise announcement with no focus move (the on-target diagnostic of
    /// matching and conversation, whose note stays beside the response).
    private func announce(_ message: String) {
        announcementTask?.cancel()
        announcementTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else { return }
            AccessibilityNotification.Announcement(message).post()
        }
    }

    /// Move VoiceOver focus onto the freshly risen panel, then announce its
    /// message once the layout has settled.
    private func announceAndFocus(_ message: String) {
        announcementTask?.cancel()
        announcementTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            a11yFocus = .feedback
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled else { return }
            AccessibilityNotification.Announcement(message).post()
        }
    }

    private func restorePromptFocus() {
        announcementTask?.cancel()
        announcementTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            a11yFocus = .prompt
        }
    }

    /// Drives one formed response through the engine, reopening the response
    /// through retry when a diagnostic or recovery has closed it.
    @discardableResult
    private func formEngineResponse() -> CountyActivityTransition {
        if engine.requiresRetry {
            engine.retry()
        }
        return engine.updateResponse(CountyActivityResponse(familyResponseKind))
    }

    /// Memory events reach their consumers: struggle feeds the run's ordered
    /// C3 record; all four kinds persist through the learner-memory handoff
    /// (rebuild plan step 11) for debt-free review seeding.
    private func apply(_ transition: CountyActivityTransition) {
        for event in transition.memoryEvents {
            onMemoryEvent?(event)
            if event.kind == .struggle {
                onStruggle?()
            }
        }
    }

    private var completedDisplayTitle: String? {
        guard locksResponse else { return nil }
        if let title = exercise.completionTitle, !title.isEmpty {
            return title
        }
        if showsVisualAnchorBeforeComplete, exercise.family == .listenChoose {
            return exercise.audioText?.capitalized
        }
        return nil
    }

    private var taskTitle: String {
        completedDisplayTitle ?? page.title
    }

    /// Cold open is one imperative line (page title). Prompt and objective stay
    /// available to VoiceOver and to the hint path — they do not consume the
    /// first viewport.
    private var supportCopy: String {
        // The listening objective names the answer. Keep it out of the spoken prompt.
        if let requiredPlayback { return requiredPlayback.prompt }
        if isSingleWordTyping, !page.body.isEmpty { return page.body }
        return [exercise.prompt, exercise.objective]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: ". ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if showsVisualAnchorBeforeComplete, let imageName = exercise.visualAnchorImage {
                visualAnchorBanner(imageName: imageName)
            }
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(taskTitle)
                    .font(completedDisplayTitle != nil
                          ? .tideDisplay
                          : .system(.title2, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($a11yFocus, equals: .prompt)
                    .accessibilityHint(supportCopy)

                if presentationPhase == .unanswered, !exercise.hint.isEmpty, requiredPlayback == nil || heardWord {
                    Button {
                        withAnimation(feedbackAnimation) {
                            engine.requestHint()
                            panelMessage = exercise.hint
                        }
                    } label: {
                        Image(systemName: "lightbulb")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Theme.moss)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Show a hint")
                }
            }

            if let listeningExercise, showsVisualAnchorBeforeComplete {
                if locksResponse {
                    Text(listeningExercise.translation ?? listeningExercise.answer)
                        .font(.title2)
                        .foregroundStyle(Theme.inkSoft)
                } else {
                    Text(page.body)
                        .font(.body)
                        .foregroundStyle(Theme.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else if let listeningExercise {
                if locksResponse, let transcript = listeningExercise.audioText {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(transcript)
                            .font(.system(.title2, design: .serif, weight: .semibold))
                            .foregroundStyle(Theme.ink)
                        Text(listeningExercise.translation ?? listeningExercise.answer)
                            .font(.body).foregroundStyle(Theme.inkSoft)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(listeningExercise.prompt).font(.body).foregroundStyle(Theme.inkSoft)
                }
            } else if isGatedAudioBuild && !locksResponse {
                Text(exercise.prompt).font(.body).foregroundStyle(Theme.inkSoft)
            } else if hasComparisonScaffold {
                ForEach(page.displayItems ?? []) { item in
                    sentencePair(item.title, meaning: item.detail)
                }
                EditorialRule()
                if !locksResponse {
                    Text(page.body).font(.headline).foregroundStyle(Theme.ink)
                }
            } else if isSingleWordTyping && !locksResponse && !page.body.isEmpty {
                Text(page.body).font(.body).foregroundStyle(Theme.inkSoft)
            } else if showsStoryContext,
               (!page.context.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                || !page.body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) {
                VStack(alignment: .leading, spacing: 5) {
                    if !page.context.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text(page.context)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Theme.inkSoft)
                            .textCase(.uppercase)
                            .kerning(0.7)
                    }
                    if !page.body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text(page.body)
                            .font(.body)
                            .foregroundStyle(Theme.inkSoft)
                            .lineSpacing(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel(
                    [page.context, page.body]
                        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                        .filter { !$0.isEmpty }
                        .joined(separator: ". ")
                )
            }

            // Build / type: one soft English target under the imperative when
            // authored — replaces repeating it inside the prompt stack.
            if showsEnglishTarget, let translation = exercise.translation, !translation.isEmpty {
                Text(translation)
                    .font(.body)
                    .foregroundStyle(Theme.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let requiredPlayback {
                let text = requiredPlayback.audioText ?? ""
                CountyAudioPromptControl(text: text, compact: true, disabled: false, onPlayed: {
                    heardWord = true
                    playbackFailed = false
                }, onFailure: { playbackFailed = true })
                if playbackFailed && !heardWord {
                    Text("Audio didn’t start. Try again or skip this question.")
                        .foregroundStyle(Theme.rust)
                }
                EditorialRule()
                if isGatedAudioBuild {
                    if locksResponse {
                        SpokenWordRow(irish: exercise.answer, meaning: exercise.translation)
                        feedbackPanel
                        ForEach(page.displayItems ?? []) { item in
                            SpokenWordRow(irish: item.title, meaning: item.detail)
                        }
                    } else if heardWord {
                        responseSurface
                        feedbackPanel
                    }
                } else if let listeningExercise, !locksResponse {
                    CountyChoiceSurface(
                        exercise: listeningExercise, locked: !heardWord,
                        onPick: { option in
                            guard heardWord else { return }
                            grade(option, reviewFeedback: exercise.family == .contextualReview ? listeningExercise.feedback : nil)
                        },
                        showsSentenceTemplate: false, demoted: !heardWord,
                        rockfleet: showsVisualAnchorBeforeComplete
                    )
                        .disabled(!heardWord)
                }
                if !isGatedAudioBuild {
                    feedbackPanel
                    if locksResponse, let word = singleTargetWord {
                        SoundLensDisclosure(word: word)
                    }
                }
                Spacer(minLength: 0)
            } else if hasComparisonScaffold && locksResponse {
                SpokenWordRow(irish: exercise.answer, meaning: exercise.translation)
                feedbackPanel
                Spacer(minLength: 0)
            } else if exercise.family == .matching && locksResponse {
                ForEach(exercise.pairs) { pair in
                    EditorialRule()
                    SpokenWordRow(irish: pair.left, meaning: pair.right)
                }
                feedbackPanel
                Spacer(minLength: 0)
            } else if locksResponse, showsVisualAnchorOnComplete,
                      let image = exercise.visualAnchorImage,
                      exercise.family == .fillGap || exercise.authoredUse == "delayedRecall" {
                visualAnchorBanner(imageName: image)
                SpokenWordRow(irish: exercise.modelText ?? exercise.answer, meaning: exercise.translation)
                Spacer(minLength: 0)
            } else if isSingleWordTyping {
                if locksResponse {
                    if showsVisualAnchorOnComplete, let imageName = exercise.visualAnchorImage {
                        visualAnchorBanner(imageName: imageName)
                    }
                    SpokenWordRow(
                        irish: exercise.answer,
                        meaning: exercise.translation ?? singleTargetWord?.en
                    )
                    if let word = singleTargetWord {
                        SoundLensDisclosure(word: word)
                    }
                } else {
                    responseSurface
                }
                feedbackPanel
                if !locksResponse,
                   (presentationPhase == .hint || presentationPhase == .recovery),
                   SpeechService.shared.canSpeak(exercise.modelText ?? exercise.answer) {
                    CountyAudioPromptControl(
                        text: exercise.modelText ?? exercise.answer,
                        compact: true,
                        disabled: false
                    )
                }
                Spacer(minLength: 0)
            } else if exercise.family == .matching || exercise.family == .sentenceConstruction {
                responseSurface
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, ExerciseSurface.zoneGap)

                if locksResponse,
                   exercise.family == .sentenceConstruction,
                   exercise.authoredUse != "ordering",
                   SpeechService.shared.canSpeak(exercise.answer) {
                    SpokenWordRow(irish: exercise.answer, meaning: exercise.translation)
                }
                feedbackPanel
            } else {
                if exercise.discovery == nil && exercise.conversation == nil && !showsVisualAnchorBeforeComplete {
                    Spacer(minLength: ExerciseSurface.zoneGap)
                }
                responseSurface

                if locksResponse,
                   exercise.family == .freeTyping,
                   SpeechService.shared.canSpeak(exercise.answer) {
                    SpokenWordRow(irish: exercise.answer, meaning: exercise.translation)
                }
                feedbackPanel
                if !locksResponse,
                   exercise.family == .freeTyping,
                   presentationPhase == .recovery,
                   SpeechService.shared.canSpeak(exercise.modelText ?? exercise.answer) {
                    CountyAudioPromptControl(
                        text: exercise.modelText ?? exercise.answer,
                        compact: true,
                        disabled: false
                    )
                }

                Spacer(minLength: ExerciseSurface.zoneGap)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .task { syncBarState() }
        .onAppear { syncBarState() }
        .onChange(of: engine.phase) { _, _ in syncBarState() }
        .onChange(of: heardWord) { _, _ in syncBarState() }
        .onChange(of: playbackFailed) { _, _ in syncBarState() }
        .onChange(of: checkReady) { _, _ in syncBarState() }
        .onChange(of: presentationPhase) { old, new in
            handlePresentationChange(from: old, to: new)
        }
        // Rebuild plan step 4: the shell owns interruption. Back navigation,
        // page advance, the chapter menu and atlas exit all dismantle this
        // view; backgrounding reaches it through the scene phase. An open D27
        // repair window closes as unrepaired struggle; a completed engine
        // loses nothing. The emitted events route through `apply` like any
        // other engine signal.
        .onChange(of: scenePhase) { _, phase in
            if phase == .background {
                apply(engine.interrupt())
            }
        }
        .onDisappear {

            apply(engine.interrupt())
            announcementTask?.cancel()
        }
    }

    private func sentencePair(_ line: String, meaning: String?) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(line)
                .font(.system(.title2, design: .serif, weight: .semibold))
                .foregroundStyle(Theme.ink)
            if let meaning {
                Text(meaning).font(.body).foregroundStyle(Theme.inkSoft)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private func visualAnchorBanner(imageName: String) -> some View {
        ZStack(alignment: .bottomLeading) {
            GeometryReader { geometry in
                if let coast {
                    Color.clear.matchedGeometryEffect(id: "shore", in: coast)
                } else {
                    StoryArtImage(name: imageName)
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                }
            }
            LinearGradient(colors: [.clear, .black.opacity(0.86)], startPoint: .center, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 3) {
                Text(exercise.visualAnchorContext ?? page.context).font(.headline)
                Text("Generated illustration").font(.footnote)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, EditorialLayout.pageInset)
            .padding(.vertical, 14)
        }
        .frame(
            minHeight: openingHeight ?? (isGatedAudioBuild
                ? (locksResponse ? 166 : (heardWord ? 142 : 256))
                : (locksResponse ? 240 : 164)),
            alignment: .bottom
        )
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, -EditorialLayout.pageInset)
        .onAppear {
            guard openingHeight != nil else { return }
            withAnimation(reduceMotion ? nil : .timingCurve(0.2, 0.76, 0.26, 1, duration: 0.48)) {
                openingHeight = nil
            }
        }
    }

    /// English target line for construction / typing when the title is the
    /// short imperative and the prompt would otherwise restate the sentence.
    private var showsEnglishTarget: Bool {
        if (locksResponse && showsVisualAnchorOnComplete) || isGatedAudioBuild || (hasComparisonScaffold && locksResponse) { return false }
        switch exercise.family {
        case .sentenceConstruction, .freeTyping:
            return exercise.translation != nil
        default:
            return false
        }
    }

    @ViewBuilder
    private var responseSurface: some View {
        switch exercise.family {
        case .listenChoose:
            EmptyView() // The listening task owns both playback and choices above.
        case .sentenceConstruction:
            CountyBuilderSurface(
                exercise: exercise,
                locked: locksResponse,
                audioHandledByShell: isGatedAudioBuild,
                rockfleetLanding: page.id == "mayo.rockfleet.sequence-system",
                onCheck: { gradeText($0, for: exercise) },
                onCheckReadyChange: updateCheck
            )
        case .matching:
            CountyMatchingSurface(
                exercise: exercise,
                locked: locksResponse,
                onWrong: { noteSelectionWrong($0, escalates: false) },
                onRepair: noteSelectionRepair,
                onComplete: markCorrect
            )
        case .freeTyping:
            CountyTypingSurface(
                exercise: exercise,
                locked: locksResponse,
                recoveryPresented: engine.phase == .recovery,
                incorrectPresented: presentationPhase == .incorrect,
                onCheck: { gradeText($0, for: exercise) },
                onCheckReadyChange: updateCheck
            )
        case .conversation:
            if let graph = exercise.conversation {
                CountyConversationGraphSurface(
                    graph: graph,
                    locked: locksResponse,
                    restored: conversationState,
                    onStateChange: { onConversationState?($0) },
                    onMisfit: { noteSelectionWrong($0, escalates: false) },
                    onRepair: noteSelectionRepair,
                    onComplete: { markCorrect($0) },
                    feedbackMessage: exercise.feedback
                )
            } else {
                CountyConversationSurface(exercise: exercise, locked: locksResponse, onPick: grade)
            }
        case .grammarDiscovery:
            CountyGrammarDiscoverySurface(
                exercise: exercise,
                locked: locksResponse,
                onPick: grade,
                onCheck: { gradeText($0, for: exercise, expectedAnswer: exercise.discovery?.produceAnswer) },
                onCheckReadyChange: updateCheck
            )
        case .fillGap:
            CountyChoiceSurface(
                exercise: exercise,
                locked: locksResponse,
                onPick: grade,
                usesWorkingIrish: true
            )
        case .readRespond:
            CountyReadRespondSurface(exercise: exercise, locked: locksResponse, onPick: grade)
        case .completion:
            CountyCompletionSurface(
                capabilities: exercise.capabilities ?? [],
                collectionWords: collectionWords,
                handoffNote: collectionHandoff,
                locked: locksResponse,
                onCollect: { onCollect?() },
                onComplete: { markCorrect($0) },
                feedbackMessage: exercise.feedback
            )
        case .contextualReview:
            if let candidate = resolvedReviewCandidate {
                CountyContextualReviewSurface(
                    candidate: candidate,
                    locked: locksResponse,
                    recoveryPresented: engine.phase == .recovery,
                    incorrectPresented: presentationPhase == .incorrect,
                    onPick: { grade($0, reviewFeedback: candidate.exercise.feedback) },
                    onCheck: { gradeText($0, for: candidate.exercise) },
                    onCheckReadyChange: updateCheck
                )
            }
        case .recordCompare:
            CountySpeakingSurface(
                exercise: exercise,
                locked: locksResponse,
                onComplete: { recorded in
                    if recorded {
                        markCorrect("You recorded your voice on this device. Nothing was graded or uploaded.")
                    } else if engine.skipRecording().accepted {
                        panelMessage = "You continued without recording your voice."
                        onComplete()
                        syncBarState()
                    }
                },
                onPrimaryChange: { title, enabled, action in
                    onBarUpdate(
                        CountyExerciseBarState(title: title, isEnabled: enabled, isCheck: false),
                        action
                    )
                }
            )
        }
    }

    /// One stable panel identity across the lifecycle. State changes update
    /// icon, copy and color in place — instantly, not by cross-dissolve — so
    /// the incoming verdict can never overlap the panel it replaces (the D5
    /// ghost: the complete line rendered on top of the outgoing incorrect
    /// panel for the length of the settle animation). The recovery affordance
    /// exists only in the incorrect state; complete is exactly one line.
    @ViewBuilder
    private var feedbackPanel: some View {
        switch presentationPhase {
        case .complete where exercise.discovery?.endsWithTarget == true:
            EmptyView()
        case .unanswered:
            EmptyView()
        case .complete where (showsVisualAnchorBeforeComplete && exercise.family == .listenChoose) || hasComparisonScaffold || isGatedAudioBuild:
            Label(exercise.feedback, systemImage: "checkmark.circle.fill")
                .font(.body)
                .foregroundStyle(Theme.moss)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(exercise.feedback)
                .accessibilityFocused($a11yFocus, equals: .feedback)
        case .complete where exercise.family == .completion:
            // The completion surface already states the handoff under its
            // words list; a second support line below would repeat it.
            EmptyView()
        case .hint, .incorrect, .recovery, .complete:
            VStack(alignment: .leading, spacing: 2) {
                supportLine
                if presentationPhase == .incorrect {
                    QuietHintButton(title: "Hint") {
                        withAnimation(feedbackAnimation) {
                            engine.beginRecovery()
                            panelMessage = exercise.recovery
                        }
                    }
                    .accessibilityIdentifier("exercise-recovery-button")
                    .transition(.identity)
                }
            }
            .animation(feedbackAnimation, value: presentationPhase)
        }
    }

    private var panel: (icon: String, label: String, color: Color, text: String) {
        switch presentationPhase {
        case .hint:
            return ("lightbulb", "Hint", Theme.lichen, panelMessage ?? exercise.hint)
        case .incorrect:
            return ("arrow.uturn.left", "Not quite", Theme.rust, panelMessage ?? exercise.recovery)
        case .recovery:
            return ("arrow.uturn.left.circle", "Hint", Theme.lichen, panelMessage ?? exercise.recovery)
        case .complete, .unanswered:
            return ("checkmark", "Complete", Theme.moss, panelMessage ?? exercise.feedback)
        }
    }

    private var supportLine: some View {
        let (icon, accessibilityPrefix, color, text) = panel
        return HStack(alignment: .top, spacing: 10) {
            Group {
                if icon == "checkmark" {
                    FadaTick(size: 20, color: color)
                } else {
                    Image(systemName: icon)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(color)
                        .contentTransition(.identity)
                }
            }
            .frame(width: 20, height: 20)
            .padding(.top, 1)
            VStack(alignment: .leading, spacing: 2) {
                Text(accessibilityPrefix)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(color)
                    .contentTransition(.identity)
                if !text.isEmpty {
                    Text(text)
                        .font(.subheadline)
                        .foregroundStyle(Theme.inkSoft)
                        .lineSpacing(2)
                        .lineLimit(nil)
                        .contentTransition(.identity)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(.top, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(text.isEmpty ? accessibilityPrefix : "\(accessibilityPrefix). \(text)")
        .accessibilityFocused($a11yFocus, equals: .feedback)
    }

    private func updateCheck(_ ready: Bool, handler: @escaping () -> Void) {
        checkReady = ready
        checkAction = ready ? handler : nil
        syncBarState()
    }

    private func grade(_ option: CountyExerciseOption) {
        grade(option, reviewFeedback: nil)
    }

    private func grade(_ option: CountyExerciseOption, reviewFeedback: String?) {
        if option.isCorrect {
            acceptAnswer(reviewFeedback ?? option.rationale)
        } else {
            // A review keeps the correction on the option, without escalating.
            noteSelectionWrong(option.rationale, escalates: reviewFeedback == nil)
        }
    }

    private func gradeText(_ value: String, for target: CountyExercise, expectedAnswer: String? = nil) {
        let resolved = target.resolvedContract()
        let result = IrishTextGrader.grade(
            input: value,
            target: expectedAnswer ?? target.answer,
            misconceptions: target.learningContract?.misconceptions ?? [],
            fallbackRecovery: resolved.recovery.guidance
        )
        if result.isCorrect {
            acceptAnswer(resolved.successFeedback)
        } else {
            markWrong(result.diagnostic ?? resolved.recovery.guidance)
        }
    }

    private func acceptAnswer(_ message: String) {
        formEngineResponse()
        apply(engine.check(outcome: .correct, diagnosticShown: false))
        markCorrect(message)
    }

    private func markWrong(_ message: String) {
        Haptics.error()
        formEngineResponse()
        let transition = engine.check(outcome: .incorrect, diagnosticShown: true, escalatesDiagnostic: true)
        panelMessage = message
        apply(transition)
    }

    /// A wrong touch on a selection-graded family stays local: the diagnostic
    /// attaches to the affected target and the attempt remains open. Only a
    /// second wrong touch — the D27 repair window closing — records struggle,
    /// and only choice families raise the recovery panel for it. Matching keeps
    /// its brief on-target unlock instead of mastery-failure chrome.
    private func noteSelectionWrong(_ message: String, escalates: Bool) {
        Haptics.error()
        announce(message)
        formEngineResponse()
        let transition = withAnimation(feedbackAnimation) {
            let checked = engine.check(outcome: .incorrect, diagnosticShown: true, escalatesDiagnostic: escalates)
            if engine.diagnosticEscalated {
                panelMessage = nil
            }
            return checked
        }
        apply(transition)
    }

    private func noteSelectionRepair() {
        formEngineResponse()
        engine.registerRepair()
    }

    private func markCorrect(_ message: String? = nil) {
        // The freeze's quiet vocabulary: a soft chisel per item; the single
        // flourish is reserved for the run's completion container (C5).
        if exercise.family == .completion {
            Haptics.flourish()
        } else {
            Haptics.chisel()
        }
        // Commit feedback copy before the phase animation so the complete
        // panel never stacks on the outgoing incorrect line (D5 ghost).
        panelMessage = message ?? exercise.feedback
        formEngineResponse()
        let transition = engine.complete()
        apply(transition)
        if transition.accepted {
            onComplete()
        }
        syncBarState()
    }

    private func syncBarState() {
        // One ink primary (D2): selection families publish disabled Continue until
        // graded; multi-part families publish Check until accepted; speak owns the
        // slot via onPrimaryChange. Never put a second ink fill in the response
        // surface.
        if engine.isComplete {
            onBarUpdate(CountyExerciseBarState(title: "Continue", isEnabled: true, isCheck: false), nil)
            return
        }

        if let requiredPlayback, !heardWord,
           playbackFailed || !SpeechService.shared.canSpeak(requiredPlayback.audioText ?? "") {
            // Moving on without a playable clip must never record listening success.
            onBarUpdate(CountyExerciseBarState(title: "Skip listening", isEnabled: true, isCheck: false), nil)
            return
        }
        switch exercise.family {
        case .recordCompare:
            // The speaking surface publishes its own primary per recording state
            // (Record, Stop, I compared both, or the mic-denied escape).
            break
        case .sentenceConstruction, .freeTyping:
            let title = exercise.family == .sentenceConstruction
                ? "Check the order"
                : (isSingleWordTyping ? "Check the word" : "Check the sentence")
            onBarUpdate(
                CountyExerciseBarState(title: title, isEnabled: checkReady, isCheck: true),
                checkReady ? checkAction : nil
            )
        case .grammarDiscovery where exercise.discovery != nil:
            onBarUpdate(
                CountyExerciseBarState(title: "Check my sentence", isEnabled: checkReady, isCheck: true),
                checkReady ? checkAction : nil
            )
        case .contextualReview:
            // A typed re-entry owns the Check slot; a choice re-entry completes
            // on selection like its parent family.
            if resolvedReviewCandidate?.exercise.family == .freeTyping {
                onBarUpdate(
                    CountyExerciseBarState(title: "Check the line", isEnabled: checkReady, isCheck: true),
                    checkReady ? checkAction : nil
                )
            } else {
                onBarUpdate(CountyExerciseBarState(title: "Continue", isEnabled: false, isCheck: false), nil)
            }
        default:
            // listenChoose, matching, fillGap, conversation, readRespond,
            // grammarDiscovery, completion: Continue only after the surface
            // completes (matching auto-settles pairs; selection checks on tap).
            onBarUpdate(CountyExerciseBarState(title: "Continue", isEnabled: false, isCheck: false), nil)
        }
    }

    private var feedbackAnimation: Animation? {
        reduceMotion ? nil : Motion.settle
    }

    private func normalized(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .replacingOccurrences(of: " | ", with: " | ")
            .lowercased()
    }
}

/// A known word can be heard again without reopening an answer or changing credit.
struct SpokenWordRow: View {
    let irish: String
    let meaning: String?
    @ObservedObject private var speech = SpeechService.shared
    @State private var played = false

    var body: some View {
        if speech.canSpeak(irish) {
            Button {
                speech.speak(irish) { played = $0 }
            } label: {
                HStack(spacing: 12) {
                    definition
                    TurasGlyph(mark: played ? .replay : .listen, playing: speech.isSpeaking(irish))
                        .foregroundStyle(Theme.moss)
                        .accessibilityHidden(true)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(CarvePress())
            .accessibilityLabel(meaning.map { "Hear \(irish), \($0)" } ?? "Hear \(irish)")
            .accessibilityValue(played ? "Played" : "Ready")
            .onDisappear { if speech.currentText == irish { speech.stop() } }
        } else {
            definition.accessibilityElement(children: .combine)
        }
    }

    private var definition: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(irish).font(.tideSection).foregroundStyle(Theme.ink)
            if let meaning { Text(meaning).font(.body).foregroundStyle(Theme.inkSoft) }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
    }
}

/// Optional disclosure for non-obvious Irish orthography (lenition, eclipsis,
/// broad/slender consonants, fada vowel length) paired with 0.7x slow replay.
struct SoundLensDisclosure: View {
    let word: AtlasWord
    @State private var expanded = false
    @ObservedObject private var speech = SpeechService.shared
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if let note = word.soundNote, !note.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Button {
                    Haptics.tap()
                    withAnimation(reduceMotion ? nil : Motion.settle) {
                        expanded.toggle()
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: expanded ? "chevron.down" : "chevron.right")
                            .font(.caption.weight(.semibold))
                        Text("How the spelling works")
                            .font(.caption.weight(.semibold))
                    }
                    .foregroundStyle(Theme.moss)
                    .frame(minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("sound-lens-\(word.ga)")
                .accessibilityLabel("How the spelling works for \(word.ga)")
                .accessibilityValue(expanded ? "Expanded" : "Collapsed")

                if expanded {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            Text(word.sound)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                            if speech.canSpeak(word.ga) {
                                Button {
                                    Haptics.tap()
                                    speech.speak(word.ga, rate: 0.7)
                                } label: {
                                    HStack(spacing: 5) {
                                        TurasGlyph(mark: .slow, size: 18, playing: speech.isSpeaking(word.ga))
                                        Text("Slow")
                                            .font(.caption.weight(.semibold))
                                    }
                                    .foregroundStyle(Theme.moss)
                                    .frame(minWidth: 44, minHeight: 44)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(CarvePress())
                                .accessibilityLabel("Play \(word.ga) slowly")
                            }
                        }
                        Text(note)
                            .font(.footnote)
                            .foregroundStyle(Theme.inkSoft)
                            .lineSpacing(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.sunk)
                    .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.tileRadius))
                }
            }
        }
    }
}

/// Keep the Irish hidden until the learner has heard the recording.
private struct CountyAudioPromptControl: View {
    let text: String
    var compact = false
    let disabled: Bool
    var onPlayed: (() -> Void)?
    var onFailure: (() -> Void)? = nil

    @ObservedObject private var speech = SpeechService.shared
    @State private var hasPlayed = false
    @State private var slowPlayback = false

    private static let slowRate: Float = 0.7

    private var isPlaying: Bool { speech.isSpeaking(text) }
    private var normalPlaying: Bool { isPlaying && !slowPlayback }
    private var actionWord: String { hasPlayed ? "Listen again" : "Listen" }

    var body: some View {
        if !speech.canSpeak(text) {
            MissingAudioNotice()
        } else {
            Group {
                if compact {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 12) {
                            playButton.fixedSize(horizontal: true, vertical: false)
                            Spacer(minLength: 0)
                            slowTextButton.fixedSize(horizontal: true, vertical: false)
                        }
                        VStack(alignment: .leading) {
                            playButton
                            slowTextButton
                        }
                    }
                } else {
                    VStack(spacing: 4) {
                        playButton
                        slowTextButton
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
            }
            .disabled(disabled)
            .opacity(disabled ? 0.55 : 1)
            .onDisappear { if speech.currentText == text { speech.stop() } }
        }
    }

    private var playButton: some View {
        let layout = compact ? AnyLayout(HStackLayout(spacing: 12)) : AnyLayout(VStackLayout(spacing: 10))
        let diameter: CGFloat = compact ? 56 : 132
        return Button {
            play(rate: 1)
        } label: {
            layout {
                TurasGlyph(mark: hasPlayed ? .replay : .listen, size: compact ? 24 : 36,
                           playing: normalPlaying, rippleDiameter: diameter)
                    .foregroundStyle(Theme.moss)
                    .background(Theme.raised, in: Circle())
                    .clipShape(Circle())
                    .overlay {
                        Circle().stroke(normalPlaying ? Theme.moss : Theme.line,
                                        lineWidth: normalPlaying ? ExerciseSurface.borderState : ExerciseSurface.borderHairline)
                    }
                    .tactileLip(radius: diameter / 2, active: !disabled)
                Text(actionWord)
                    .font(.headline)
                    .foregroundStyle(compact ? Theme.moss : Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(CarvePress())
        .accessibilityLabel(actionWord)
        .accessibilityValue(normalPlaying ? "playing" : (hasPlayed ? "played" : "ready"))
    }

    private var slowTextButton: some View {
        let active = isPlaying && slowPlayback
        return Button {
            play(rate: Self.slowRate)
        } label: {
            HStack(spacing: 7) {
                TurasGlyph(mark: .slow, size: 22, playing: active)
                Text("Slow").font(.subheadline.weight(.semibold))
            }
            .foregroundStyle(active ? Theme.moss : Theme.inkSoft)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(CarvePress())
        .accessibilityLabel("Play slowly")
        .accessibilityValue(active ? "playing" : "")
        .accessibilityHint("Plays the same recording at a slower rate")
    }

    private func play(rate: Float) {
        guard !disabled else { return }
        Haptics.tap()
        speech.speak(text, rate: rate) { started in
            guard started else {
                onFailure?()
                return
            }
            slowPlayback = rate == Self.slowRate
            hasPlayed = true
            onPlayed?()
        }
    }
}

private struct MissingAudioNotice: View {
    var body: some View {
        Label {
            Text("The model recording is missing. You can still read the task, but listening is unavailable on this device.")
        } icon: {
            Image(systemName: "speaker.slash")
        }
        .font(.body)
        .foregroundStyle(Theme.rust)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.rustTint)
        .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.tileRadius))
        .accessibilityElement(children: .combine)
    }
}

private struct CountyChoiceSurface: View {
    let exercise: CountyExercise
    let locked: Bool
    let onPick: (CountyExerciseOption) -> Void
    /// Two-Voice: true when the options themselves are working Irish (serif);
    /// English meanings and interface choices stay in SF.
    var usesWorkingIrish: Bool = false

    /// When false, the parent surface owns the Irish prompt (read/respond).
    var showsSentenceTemplate: Bool = true
    /// Keep the focus on playback until the learner hears the word.
    var demoted: Bool = false
    let rockfleet: Bool

    @State private var wrongOptionIDs: Set<String> = []
    @State private var chosenCorrectID: String?

    // Keep the same positions through feedback, hints and repairs. A new page
    // gets a fresh order when the story shell changes the view identity.
    @State private var orderedOptions: [CountyExerciseOption]

    init(exercise: CountyExercise, locked: Bool,
         onPick: @escaping (CountyExerciseOption) -> Void,
         usesWorkingIrish: Bool = false, showsSentenceTemplate: Bool = true, demoted: Bool = false, rockfleet: Bool = false) {
        self.exercise = exercise
        self.locked = locked
        self.onPick = onPick
        self.usesWorkingIrish = usesWorkingIrish
        self.showsSentenceTemplate = showsSentenceTemplate
        self.demoted = demoted
        self.rockfleet = rockfleet
        _orderedOptions = State(initialValue: exercise.options.shuffled())
    }

    private var optionFont: Font {
        usesWorkingIrish ? .system(.title3, design: .serif) : .title3
    }

    var body: some View {
        VStack(spacing: ExerciseSurface.choiceGap) {
            if showsSentenceTemplate, let template = exercise.sentenceTemplate {
                Text(template)
                    .font(.system(.title, design: .serif, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
                    .padding(.bottom, 2)
                    .accessibilityAddTraits(.isHeader)
            }
            ForEach(orderedOptions) { option in
                choiceRow(option)
            }
        }
        .opacity(demoted ? 0.84 : 1)
    }

    @ViewBuilder
    private func choiceRow(_ option: CountyExerciseOption) -> some View {
        let isWrong = wrongOptionIDs.contains(option.id)
        let isCorrect = chosenCorrectID == option.id
        let settledAway = chosenCorrectID != nil && !isCorrect && !isWrong
        let sign = rockfleet ? rockfleetSign(option.id) : nil
        let shortLabel = sign == nil && option.text.split(whereSeparator: \.isWhitespace).count <= 3
        VStack(alignment: .leading, spacing: 6) {
            Button {
                guard !locked else { return }
                if option.isCorrect {
                    chosenCorrectID = option.id
                    wrongOptionIDs.removeAll()
                } else {
                    wrongOptionIDs.insert(option.id)
                }
                onPick(option)
            } label: {
                HStack(alignment: .center, spacing: 12) {
                    if let sign {
                        StoryGlyph(sign: sign, size: 44, accent: isWrong ? Theme.rust : Theme.moss)
                    } else {
                        RoundedRectangle(cornerRadius: 1.5)
                            .fill(leadingMark(for: option))
                            .frame(width: 4, height: 22)
                            .opacity(isCorrect || isWrong ? 1 : 0)
                            .accessibilityHidden(true)
                    }
                    Text(option.text)
                        .font(optionFont)
                        .multilineTextAlignment(shortLabel ? .center : .leading)
                        .frame(maxWidth: .infinity, alignment: shortLabel ? .center : .leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if isCorrect {
                        FadaTick(size: 22)
                    } else if isWrong {
                        Image(systemName: "xmark.circle")
                            .font(.body)
                            .foregroundStyle(Theme.rust)
                            .accessibilityHidden(true)
                    } else {
                        Color.clear.frame(width: 22, height: 22)
                    }
                }
                .foregroundStyle(Theme.ink)
                .padding(.vertical, sign == nil ? ExerciseSurface.optionPadV : 10)
                .padding(.horizontal, ExerciseSurface.optionPadH)
                .frame(maxWidth: .infinity, minHeight: ExerciseSurface.choiceMinHeight, alignment: .center)
                .background(rowBackground(for: option))
                .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.tileRadius))
                .overlay {
                    RoundedRectangle(cornerRadius: ExerciseSurface.tileRadius)
                        .stroke(rowBorder(for: option), lineWidth: rowBorderWidth(for: option))
                }
                .tactileLip(radius: ExerciseSurface.tileRadius, active: !isCorrect && !isWrong)
            }
            .buttonStyle(ResponsePress())
            .disabled(locked)
            .opacity(settledAway ? 0.42 : 1)
            .accessibilityLabel(option.text)
            .accessibilityValue(isWrong ? "Not correct" : (isCorrect ? "Correct" : ""))
            .accessibilityAddTraits(choiceTraits(for: option))

            if isWrong, !locked {
                Text(option.rationale)
                    .font(.subheadline)
                    .foregroundStyle(Theme.rust)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, ExerciseSurface.optionPadH)
                    .transition(.identity)
            }
        }
    }

    private func rockfleetSign(_ id: String) -> StorySign? {
        switch id {
        case "castle": .tower
        case "ship": .ship
        case "coast": .shore
        default: nil
        }
    }

    private func choiceTraits(for option: CountyExerciseOption) -> AccessibilityTraits {
        chosenCorrectID == option.id ? .isSelected : []
    }

    private func leadingMark(for option: CountyExerciseOption) -> Color {
        if chosenCorrectID == option.id { return Theme.moss }
        if wrongOptionIDs.contains(option.id) { return Theme.rust }
        return .clear
    }

    private func rowBackground(for option: CountyExerciseOption) -> Color {
        if chosenCorrectID == option.id { return Theme.mossTintDeep }
        if wrongOptionIDs.contains(option.id) { return Theme.rustTint }
        return Theme.raised
    }

    private func rowBorder(for option: CountyExerciseOption) -> Color {
        if chosenCorrectID == option.id { return Theme.moss }
        if wrongOptionIDs.contains(option.id) { return Theme.rust }
        return Theme.line
    }

    private func rowBorderWidth(for option: CountyExerciseOption) -> CGFloat {
        if chosenCorrectID == option.id { return ExerciseSurface.borderState }
        if wrongOptionIDs.contains(option.id) { return ExerciseSurface.borderState }
        return ExerciseSurface.borderHairline
    }
}

private struct CountyConversationSurface: View {
    let exercise: CountyExercise
    let locked: Bool
    let onPick: (CountyExerciseOption) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("They ask")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.inkSoft)
                Text(conversationPrompt)
                    .font(.system(.title3, design: .serif, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.sunk)
            .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.tileRadius))

            Text("Your reply")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.inkSoft)

            CountyChoiceSurface(
                exercise: exercise,
                locked: locked,
                onPick: onPick,
                usesWorkingIrish: true
            )
        }
    }

    private var conversationPrompt: String {
        let prompt = exercise.prompt
        if let range = prompt.range(of: ". Choose", options: [.caseInsensitive]) {
            return String(prompt[..<range.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if let question = prompt.split(separator: "?").first, prompt.contains("?") {
            return "\(question)?"
        }
        return prompt
    }
}

/// C1 conversation: a finite authored turn graph rendered as one living
/// transcript. Partner lines keep their sunk cards; fitting learner replies
/// join the transcript as moss rows. A mismatched reply carries its diagnostic
/// on that turn and the graph never advances until a fitting reply lands, so
/// any acceptable branch can be tried without clearing prior turns. The state
/// persists after every turn, and an interrupted conversation resumes at the
/// exact node with its transcript intact.
private struct CountyConversationGraphSurface: View {
    let graph: CountyConversationGraph
    let locked: Bool
    let restored: CountyConversationState?
    let onStateChange: (CountyConversationState) -> Void
    let onMisfit: (String) -> Void
    let onRepair: () -> Void
    let onComplete: (String?) -> Void
    let feedbackMessage: String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject private var speech = SpeechService.shared
    @State private var state: CountyConversationState
    @State private var misfitReplyID: String?

    init(
        graph: CountyConversationGraph,
        locked: Bool,
        restored: CountyConversationState?,
        onStateChange: @escaping (CountyConversationState) -> Void,
        onMisfit: @escaping (String) -> Void,
        onRepair: @escaping () -> Void,
        onComplete: @escaping (String?) -> Void,
        feedbackMessage: String
    ) {
        self.graph = graph
        self.locked = locked
        self.restored = restored
        self.onStateChange = onStateChange
        self.onMisfit = onMisfit
        self.onRepair = onRepair
        self.onComplete = onComplete
        self.feedbackMessage = feedbackMessage
        let valid = restored.flatMap { graph.node(id: $0.currentNodeID) != nil ? $0 : nil }
        _state = State(initialValue: valid ?? CountyConversationEngine.initialState(for: graph))
        _misfitReplyID = State(initialValue: nil)
    }

    private var isConversationComplete: Bool {
        guard let last = state.turns.last,
              let node = graph.node(id: last.nodeID),
              let reply = node.replies.first(where: { $0.id == last.replyID }) else { return false }
        return reply.next == nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if !state.turns.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(Array(state.turns.enumerated()), id: \.offset) { _, turn in
                        if let node = graph.node(id: turn.nodeID),
                           let reply = node.replies.first(where: { $0.id == turn.replyID }) {
                            partnerCard(node.partner, gloss: node.partnerGloss, settled: true)
                            learnerRow(reply.text, gloss: reply.gloss)
                        }
                    }
                }
                .accessibilityElement(children: .contain)
            }

            if !isConversationComplete, let node = CountyConversationEngine.currentNode(in: state, graph: graph) {
                partnerCard(node.partner, gloss: node.partnerGloss, audioText: node.audioText, settled: false)

                VStack(spacing: 10) {
                    ForEach(node.replies) { reply in
                        replyRow(reply)
                    }
                }
            }
        }
    }

    private func pick(_ reply: CountyConversationReply) {
        switch CountyConversationEngine.choose(replyID: reply.id, in: state, graph: graph) {
        case .misfit(let message):
            misfitReplyID = reply.id
            onMisfit(message)
        case .advanced(let next):
            settle(into: next, reply: reply)
        case .completed(let next):
            settle(into: next, reply: reply)
            onComplete(feedbackMessage)
        }
    }

    private func settle(into next: CountyConversationState, reply: CountyConversationReply) {
        if let audioText = reply.audioText, speech.canSpeak(audioText) {
            speech.speak(audioText)
        } else {
            Haptics.tap()
        }
        misfitReplyID = nil
        withAnimation(reduceMotion ? nil : Motion.settle) {
            state = next
        }
        onRepair()
        onStateChange(next)
    }

    private func partnerCard(
        _ line: String,
        gloss: String?,
        audioText: String? = nil,
        settled: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(line)
                    .font(.system(.title3, design: .serif, weight: .semibold))
                    .foregroundStyle(settled ? Theme.inkSoft : Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let audioText, speech.canSpeak(audioText) {
                    Button {
                        speech.speak(audioText)
                    } label: {
                        TurasGlyph(mark: .listen, playing: speech.isSpeaking(audioText))
                            .foregroundStyle(Theme.moss)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(CarvePress())
                    .accessibilityLabel("Hear the line: \(line)")
                }
            }
            if let gloss, !gloss.isEmpty {
                Text(gloss)
                    .font(.subheadline)
                    .foregroundStyle(Theme.inkFaint)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.raised)
        // Transcript alignment: partner turns hug the leading edge with a
        // tightened bottom-leading corner — the speaker's side of the page.
        .clipShape(UnevenRoundedRectangle(
            topLeadingRadius: ExerciseSurface.tileRadius,
            bottomLeadingRadius: 4,
            bottomTrailingRadius: ExerciseSurface.tileRadius,
            topTrailingRadius: ExerciseSurface.tileRadius
        ))
        .overlay {
            UnevenRoundedRectangle(
                topLeadingRadius: ExerciseSurface.tileRadius,
                bottomLeadingRadius: 4,
                bottomTrailingRadius: ExerciseSurface.tileRadius,
                topTrailingRadius: ExerciseSurface.tileRadius
            )
            .stroke(Theme.line, lineWidth: ExerciseSurface.borderHairline)
        }
        .opacity(settled ? 0.75 : 1.0)
        .padding(.trailing, 40)
        .accessibilityElement(children: .contain)
    }

    private func learnerRow(_ text: String, gloss: String?) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            FadaTick(size: 16)
                .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 2 }
            VStack(alignment: .leading, spacing: 3) {
                Text(text)
                    .font(.system(.body, design: .serif, weight: .semibold))
                    .foregroundStyle(Theme.moss)
                    .fixedSize(horizontal: false, vertical: true)
                if let gloss, !gloss.isEmpty {
                    Text(gloss)
                        .font(.subheadline)
                        .foregroundStyle(Theme.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 8)
        }
        .padding(.vertical, 11)
        .padding(.horizontal, ExerciseSurface.optionPadH)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.mossTint)
        // Learner turns hug the trailing edge, corner tightened to match.
        .clipShape(UnevenRoundedRectangle(
            topLeadingRadius: ExerciseSurface.tileRadius,
            bottomLeadingRadius: ExerciseSurface.tileRadius,
            bottomTrailingRadius: 4,
            topTrailingRadius: ExerciseSurface.tileRadius
        ))
        .opacity(0.75)
        .padding(.leading, 40)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("You said: \(text)")
    }

    private func replyRow(_ reply: CountyConversationReply) -> some View {
        let misfit = misfitReplyID == reply.id
        return VStack(alignment: .leading, spacing: 6) {
            Button {
                guard !locked else { return }
                pick(reply)
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(reply.text)
                            .font(.system(.title3, design: .serif, weight: .semibold))
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        if let gloss = reply.gloss, !gloss.isEmpty {
                            Text(gloss)
                                .font(.subheadline)
                                .foregroundStyle(Theme.inkSoft)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Spacer(minLength: 8)
                }
                .foregroundStyle(Theme.ink)
                .padding(.vertical, ExerciseSurface.optionPadV)
                .padding(.horizontal, ExerciseSurface.optionPadH)
                .frame(maxWidth: .infinity, minHeight: ExerciseSurface.choiceMinHeight, alignment: .leading)
                .background(misfit ? Theme.rustTint : Theme.raised)
                .clipShape(UnevenRoundedRectangle(
                    topLeadingRadius: ExerciseSurface.tileRadius,
                    bottomLeadingRadius: ExerciseSurface.tileRadius,
                    bottomTrailingRadius: 4,
                    topTrailingRadius: ExerciseSurface.tileRadius
                ))
                .overlay {
                    UnevenRoundedRectangle(
                        topLeadingRadius: ExerciseSurface.tileRadius,
                        bottomLeadingRadius: ExerciseSurface.tileRadius,
                        bottomTrailingRadius: 4,
                        topTrailingRadius: ExerciseSurface.tileRadius
                    )
                    .stroke(
                        misfit ? Theme.rust : Theme.line,
                        lineWidth: misfit ? ExerciseSurface.borderState : ExerciseSurface.borderHairline
                    )
                }
                .tactileLip(radius: ExerciseSurface.tileRadius, active: !misfit, bottomTrailingRadius: 4)
            }
            .buttonStyle(CarvePress())
            .disabled(locked)
            .accessibilityLabel(reply.gloss.map { "\(reply.text) — \($0)" } ?? reply.text)
            .accessibilityValue(misfit ? "Does not fit this turn" : "")

            if misfit, let diagnostic = reply.diagnostic {
                Text(diagnostic)
                    .font(.subheadline)
                    .foregroundStyle(Theme.rust)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, ExerciseSurface.optionPadH)
            }
        }
        .padding(.leading, 40)
    }
}

/// F6 read or listen and respond: the Irish line is the hero; a compact listen
/// control sits beneath it when audio is available. Context notes belong on
/// story pages, not inside the exercise surface.
private struct CountyReadRespondSurface: View {
    let exercise: CountyExercise
    let locked: Bool
    let onPick: (CountyExerciseOption) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: ExerciseSurface.zoneGap) {
            if let line = exercise.sentenceTemplate {
                VStack(alignment: .leading, spacing: 10) {
                    Text(line)
                        .font(.system(.title, design: .serif, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
                        .accessibilityAddTraits(.isHeader)

                    if let text = exercise.audioText {
                        CountyAudioPromptControl(text: text, compact: true, disabled: locked)
                    }
                }
            } else if let text = exercise.audioText {
                CountyAudioPromptControl(text: text, disabled: locked)
            } else if let note = exercise.modelText, !note.isEmpty {
                Text(note)
                    .font(.body)
                    .foregroundStyle(Theme.inkSoft)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(16)
                    .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
                    .background(Theme.sunk)
                    .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.tileRadius))
            }

            CountyChoiceSurface(
                exercise: exercise,
                locked: locked,
                onPick: onPick,
                showsSentenceTemplate: false
            )
        }
    }
}

/// C5 completion: states what the run has made possible and hands its words to
/// the collection — capabilities, not points theatre. No response is required;
/// the page completes as it appears so the bottom slot carries one live
/// Continue.
private struct CountyCompletionSurface: View {
    let capabilities: [CountyCompletionCapability]
    let collectionWords: [AtlasWord]
    let handoffNote: String
    let locked: Bool
    let onCollect: () -> Void
    let onComplete: (String?) -> Void
    let feedbackMessage: String

    @State private var gathered = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(capabilities) { capability in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: capability.symbol)
                            .font(.headline)
                            .foregroundStyle(Theme.moss)
                            .frame(width: 28, height: 28)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(capability.title)
                                .font(.headline)
                                .foregroundStyle(Theme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 8)
                        FadaTick(size: 18)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.raised)
                    .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.tileRadius))
                    .accessibilityElement(children: .combine)
                }
            }

            if !collectionWords.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Words you carry from this run")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.inkSoft)
                    ForEach(collectionWords) { word in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(word.ga)
                                .font(.system(.body, design: .serif, weight: .semibold))
                                .foregroundStyle(Theme.ink)
                            Text("· \(word.en)")
                                .font(.body)
                                .foregroundStyle(Theme.inkSoft)
                            Spacer(minLength: 8)
                        }
                        .frame(minHeight: 32)
                        .accessibilityElement(children: .combine)
                    }
                    Text(handoffNote)
                        .font(.footnote)
                        .foregroundStyle(Theme.inkSoft)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.sunk)
                .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.tileRadius))
            }
        }
        .onAppear {
            guard !gathered else { return }
            gathered = true
            onCollect()
            if !locked {
                onComplete(feedbackMessage)
            }
        }
    }
}

/// C3 contextual mistake review: the run's own struggle record chooses one
/// authored target, and the learner re-enters it from the original sound or
/// sentence — context first, then the original response method. It is never a
/// bare delayed retype.
private struct CountyContextualReviewSurface: View {
    let candidate: CountyReviewCandidate
    let locked: Bool
    var recoveryPresented: Bool = false
    var incorrectPresented: Bool = false
    let onPick: (CountyExerciseOption) -> Void
    let onCheck: (String) -> Void
    let onCheckReadyChange: (Bool, @escaping () -> Void) -> Void

    private var embedded: CountyExercise { candidate.exercise }

    var body: some View {
        VStack(alignment: .leading, spacing: ExerciseSurface.zoneGap) {
            switch embedded.family {
            case .freeTyping:
                CountyTypingSurface(
                    exercise: embedded,
                    locked: locked,
                    recoveryPresented: recoveryPresented,
                    incorrectPresented: incorrectPresented,
                    onCheck: onCheck,
                    onCheckReadyChange: onCheckReadyChange
                )
            default:
                CountyChoiceSurface(
                    exercise: embedded,
                    locked: locked,
                    onPick: onPick,
                    usesWorkingIrish: embedded.family == .fillGap
                )
            }
        }
    }
}

private extension CountyGrammarDiscoveryPayload {
    var endsWithTarget: Bool { workedCases.last?.irish == produceAnswer }
    var exampleCount: Int { workedCases.count - (endsWithTarget ? 1 : 0) }
}

private struct CountyGrammarDiscoverySurface: View {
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
private struct CountyBuilderSurface: View {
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
private struct CountyMatchingSurface: View {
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

private struct CountyTypingSurface: View {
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
private struct CountySpeakingSurface: View {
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

// MARK: - Internal exercise gallery

/// Manifest entry for the foundation-gate mechanics gallery. Deep-links into
/// the Clew Bay freeze fixture for operable C1/C3/C5 and failure inspection.
struct CountyGalleryManifestEntry: Identifiable, Equatable {
    enum Kind: String {
        case container
        case family
        case failure
    }

    let id: String
    let kind: Kind
    let title: String
    let detail: String
    /// Freeze page to open, when the entry is operable on the shared shell.
    let freezePageID: String?
}

enum CountyExerciseGalleryManifest {
    static let entries: [CountyGalleryManifestEntry] = [
        CountyGalleryManifestEntry(
            id: "c1",
            kind: .container,
            title: "C1 Conversation",
            detail: "Turn graph, misfit diagnostic, branch that changes a later partner line, exact-node resume.",
            freezePageID: "mayo.clew-bay.conversation-origin"
        ),
        CountyGalleryManifestEntry(
            id: "c3",
            kind: .container,
            title: "C3 Contextual review",
            detail: "Re-enters the earliest struggled target from its original sound or sentence.",
            freezePageID: "mayo.clew-bay.review-struggle"
        ),
        CountyGalleryManifestEntry(
            id: "c5",
            kind: .container,
            title: "C5 Completion",
            detail: "Capability summary and fixture collection handoff — no gold, no scheduler.",
            freezePageID: "mayo.clew-bay.completion"
        ),
        CountyGalleryManifestEntry(
            id: "f1",
            kind: .family,
            title: "Listen and choose",
            detail: "Cold open → wrong repair window → complete.",
            freezePageID: "mayo.clew-bay.listen-farraige"
        ),
        CountyGalleryManifestEntry(
            id: "f2",
            kind: .family,
            title: "Sentence construction",
            detail: "Tile build with Check / Continue primacy.",
            freezePageID: "mayo.clew-bay.build-origin"
        ),
        CountyGalleryManifestEntry(
            id: "f3",
            kind: .family,
            title: "Free typed production",
            detail: "Fada toolbar and in-place recovery.",
            freezePageID: "mayo.clew-bay.type-origin"
        ),
        CountyGalleryManifestEntry(
            id: "f5",
            kind: .family,
            title: "Matching",
            detail: "Thumb-native board; brief wrong-pair unlock.",
            freezePageID: "mayo.clew-bay.match-coast"
        ),
        CountyGalleryManifestEntry(
            id: "f6",
            kind: .family,
            title: "Read or listen and respond",
            detail: "Comprehension with listen-or-read route.",
            freezePageID: "mayo.clew-bay.comprehend-coast"
        ),
        CountyGalleryManifestEntry(
            id: "f7",
            kind: .family,
            title: "Record and compare",
            detail: "Record owns ink; quiet escape unless mic denied.",
            freezePageID: "mayo.clew-bay.speak-origin"
        ),
        CountyGalleryManifestEntry(
            id: "missing-audio",
            kind: .failure,
            title: "Missing audio",
            detail: "Authored fallback keeps the task completable without sound.",
            freezePageID: nil
        ),
        CountyGalleryManifestEntry(
            id: "mic-denied",
            kind: .failure,
            title: "Denied microphone",
            detail: "Listening remains available; progress is never trapped. Launch freeze with --microphone-denied.",
            freezePageID: "mayo.clew-bay.speak-origin"
        ),
        CountyGalleryManifestEntry(
            id: "long-copy",
            kind: .failure,
            title: "Long-copy accessibility",
            detail: "Diagnostic wrap must leave the response and primary action reachable at largest Dynamic Type.",
            freezePageID: nil
        ),
    ]
}

struct CountyExerciseGalleryView: View {
    let onOpenFreezePage: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {
                EditorialScreenHeader(
                    context: "Internal exercise gallery",
                    title: "Foundation gate matrix",
                    detail: "Operate C1, C3, and C5 on the shared shell, then walk families and failure states. Each operable row opens the Clew Bay freeze fixture at that page."
                )

                section(title: "Containers", entries: CountyExerciseGalleryManifest.entries.filter { $0.kind == .container })
                section(title: "Response families", entries: CountyExerciseGalleryManifest.entries.filter { $0.kind == .family })
                section(title: "Failure and edge states", entries: CountyExerciseGalleryManifest.entries.filter { $0.kind == .failure })

                MissingAudioNotice()
                    .accessibilityLabel("Missing audio failure state")

                Text("Long-copy and accessibility-size check: a diagnostic explanation can wrap across several lines without covering the response or pushing the only primary action beneath the home indicator.")
                    .font(.body)
                    .foregroundStyle(Theme.ink)
                    .lineSpacing(4)
                    .padding(16)
                    .background(Theme.raised)
                    .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.tileRadius))
                    .accessibilityLabel("Long copy accessibility size state")
            }
            .padding(.horizontal, EditorialLayout.pageInset)
            .padding(.vertical, 24)
            .frame(maxWidth: EditorialLayout.readingWidth)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("Exercise gallery")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func section(title: String, entries: [CountyGalleryManifestEntry]) -> some View {
        EditorialSectionHeader(context: nil, title: title, detail: nil)
        VStack(alignment: .leading, spacing: 10) {
            ForEach(entries) { entry in
                if let pageID = entry.freezePageID {
                    Button {
                        onOpenFreezePage(pageID)
                    } label: {
                        entryRow(entry, actionable: true)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Open \(entry.title)")
                } else {
                    entryRow(entry, actionable: false)
                }
            }
        }
    }

    private func entryRow(_ entry: CountyGalleryManifestEntry, actionable: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: actionable ? "play.circle" : "info.circle")
                .foregroundStyle(Theme.moss)
                .frame(width: 28, height: 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.title).font(.headline).foregroundStyle(Theme.ink)
                Text(entry.detail).font(.body).foregroundStyle(Theme.inkSoft)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .background(Theme.raised)
        .clipShape(RoundedRectangle(cornerRadius: ExerciseSurface.tileRadius))
        .contentShape(Rectangle())
    }
}
