import SwiftUI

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
