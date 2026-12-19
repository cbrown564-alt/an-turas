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
struct CountyAudioPromptControl: View {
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

struct MissingAudioNotice: View {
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

