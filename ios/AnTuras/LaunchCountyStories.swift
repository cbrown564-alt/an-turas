import SwiftUI

// MARK: - Pack-backed atlas presentation

enum LaunchStoryClearance: String, Equatable {
    case cleared = "Reviewed story"
    case reviewDraft = "Review draft"
    case editorialPreview = "Editorial preview"
}

enum LaunchObjectKind: String, Equatable {
    case cross, penny, castle
}

struct LaunchSourceFact: Identifiable {
    let id: String
    let certainty: EvidenceCertainty
    let text: String
}

struct LaunchEpisode: Identifiable {
    let id: String
    let title: String
    let place: String
}

/// A read-only presentation adapter for atlas surfaces that predate the version-two
/// page renderer. All story, language, evidence and review copy remains owned by the
/// county pack.
struct LaunchCountyStory: Identifiable {
    let pack: CountyStoryPack

    var id: String { pack.id }
    var countyGa: String { pack.presentation.countyGa }
    var countyEn: String { pack.presentation.countyEn }
    var province: String { pack.presentation.province }
    var title: String { pack.title }
    var era: String { pack.presentation.era }
    var anchor: String { pack.presentation.anchor }
    var question: String { pack.presentation.question }
    var opening: String { pack.presentation.opening }
    var sourceTitle: String { pack.presentation.sourceTitle }
    var sourceDetail: String { pack.presentation.sourceDetail }
    var evidenceLimit: String { pack.presentation.evidenceLimit }
    var tegLevel: String { pack.presentation.tegLevel }
    var tegCanDo: String { pack.presentation.tegCanDo }
    var artifactTitle: String { pack.presentation.artifactTitle }
    var artifactPrompt: String { pack.presentation.artifactPrompt }
    var words: [AtlasWord] { pack.targetWords }

    var objectKind: LaunchObjectKind {
        switch pack.id {
        case let id where id.hasPrefix("offaly."): return .cross
        case let id where id.hasPrefix("dublin."): return .penny
        default: return .castle
        }
    }

    var clearance: LaunchStoryClearance {
        if pack.isReleaseCleared { return .cleared }
        if pack.isReviewDraft { return .reviewDraft }
        return .editorialPreview
    }

    var reviewGate: String {
        let open = pack.openReviewGateTitles
        if open.isEmpty { return "The recorded history, language, audio and rights reviews are complete." }
        return "Open review gates: \(open.joined(separator: ", "))."
    }

    var episodes: [LaunchEpisode] {
        pack.chapters.map { .init(id: $0.id, title: $0.title, place: $0.place) }
    }

    var sourceFacts: [LaunchSourceFact] {
        let evidence = pack.resources.filter { $0.kind == .evidence || $0.kind == .source }
        if evidence.isEmpty {
            return [
                .init(
                    id: "\(pack.id).source",
                    certainty: .unknown,
                    text: "\(sourceTitle). \(sourceDetail)"
                ),
            ]
        }
        return evidence.map { resource in
            let cleanedValue = Self.cleanEvidenceValue(resource.value)
            let statusNote = Self.humanizeResourceStatus(resource.status)
            let text = statusNote.isEmpty ? "\(cleanedValue)." : "\(cleanedValue). \(statusNote)."
            return .init(
                id: resource.id,
                certainty: resource.kind == .evidence ? .material : .documented,
                text: text
            )
        }
    }

    private static func cleanEvidenceValue(_ raw: String) -> String {
        let parts = raw
            .components(separatedBy: " · ")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { segment in
                guard !segment.isEmpty else { return false }
                if segment.hasPrefix("http://") || segment.hasPrefix("https://") { return false }
                if segment.hasPrefix("content/") || segment.hasSuffix(".md") { return false }
                if segment.range(of: #"^[A-Z]\d{2}$"#, options: .regularExpression) != nil { return false }
                return true
            }
        let joined = (parts.isEmpty ? raw : parts.joined(separator: " · "))
            .trimmingCharacters(in: CharacterSet(charactersIn: ". "))
        guard let first = joined.first else { return joined }
        return first.uppercased() + joined.dropFirst()
    }

    private static func humanizeResourceStatus(_ raw: String) -> String {
        switch raw {
        case "verified", "approved", "cleared":
            return ""
        case "specialist-review-open":
            return "Specialist review open"
        case "official-source-specialist-review-open":
            return "Official source · specialist review open"
        case "numismatist-review-open":
            return "Numismatist review open"
        case "official-source-numismatist-review-open":
            return "Official source · numismatist review open"
        case "museum-source-numismatist-review-open":
            return "Museum record · numismatist review open"
        case "historian-review-open":
            return "Historian review open"
        case "castle-specialist-review-open":
            return "Architectural review open"
        case "official-source-castle-review-open":
            return "Official source · architectural review open"
        case "primary-text-historian-review-open":
            return "Primary text · historian review open"
        case "source-identification-open":
            return "Manuscript copy citation in review"
        case "sensitivity-review-open":
            return "Historical framing review open"
        case "internal-research-draft":
            return "Research brief in review"
        default:
            let plain = raw.replacingOccurrences(of: "-", with: " ").trimmingCharacters(in: .whitespacesAndNewlines)
            guard let first = plain.first else { return "" }
            return first.uppercased() + plain.dropFirst()
        }
    }
}

enum LaunchCountyCatalog {
    static let stories: [LaunchCountyStory] = CountyStoryPackCatalog.packs
        .filter { $0.id != "mayo.grainne-1593" }
        .map(LaunchCountyStory.init(pack:))

    static func story(id: String) -> LaunchCountyStory? {
        stories.first { $0.id == id }
    }

    static func story(county: String) -> LaunchCountyStory? {
        stories.first { $0.countyEn == county }
    }
}

struct AtlasReviewCandidate: Identifiable {
    let storyID: String
    let county: String
    let word: AtlasWord

    var id: String { "\(storyID)|\(word.ga)" }
}

// MARK: - Shared county dossier

struct LaunchCountyDossierView: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    let story: LaunchCountyStory
    let onBegin: () -> Void
    let onEvidence: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: EditorialLayout.sectionGap) {
                if story.id == "dublin.sihtric-penny" {
                    pennyOpening
                } else {
                    EditorialScreenHeader(
                        context: "\(story.countyGa) · \(story.countyEn) · \(story.era)",
                        title: story.title,
                        detail: story.anchor,
                        accent: atlas.isCountyComplete(story.id) ? Theme.atlasGold : Theme.atlasGreen
                    )

                    objectOpening

                    EditorialSectionHeader(
                        context: "The question",
                        title: story.question,
                        detail: story.opening
                    )
                }

                launchState

                VStack(alignment: .leading, spacing: 12) {
                    Text("\(story.episodes.count) chapter preview · twenty provisional words")
                        .font(.system(.title2, design: .serif, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                    ForEach(Array(story.episodes.enumerated()), id: \.element.id) { index, episode in
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text("\(index + 1)")
                                .font(.caption.monospacedDigit().weight(.bold))
                                .foregroundStyle(Theme.inkFaint)
                                .frame(width: 20, alignment: .leading)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(episode.title).font(.headline).foregroundStyle(Theme.ink)
                                Text(episode.place).font(.caption).foregroundStyle(Theme.inkSoft)
                            }
                        }
                        .padding(.vertical, 6)
                        if index < story.episodes.count - 1 { EditorialRule() }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    EditorialContextLabel(text: "External progress", color: Theme.moss)
                    Text(story.tegLevel)
                        .font(.system(.title2, design: .serif, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                    Text(story.tegCanDo).font(.body).foregroundStyle(Theme.inkSoft)
                }

                if story.id != "dublin.sihtric-penny" {
                    beginButton
                }
            }
            .padding(EditorialLayout.pageInset)
            .padding(.bottom, 34)
            .frame(maxWidth: EditorialLayout.readingWidth)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle(story.countyEn)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var beginButton: some View {
        PrimaryButton(
            title: atlas.mode(for: story.id) == nil ? "Choose a mode" : "Continue in \(story.countyEn)",
            fullWidth: true,
            action: onBegin
        )
    }

    private var pennyOpening: some View {
        VStack(alignment: .leading, spacing: 14) {
            Color.clear
                .aspectRatio(1.45, contentMode: .fit)
                .overlay {
                    Image("dublin-coin-relief")
                        .resizable()
                        .scaledToFill()
                }
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Illustration of a silver penny in dark soil, with a king’s profile at its centre.")

            ViewThatFits(in: .horizontal) {
                HStack {
                    objectName.fixedSize()
                    Spacer()
                    illustrationCredit.fixedSize()
                }
                VStack(alignment: .leading, spacing: 4) {
                    objectName
                    illustrationCredit
                }
            }
            EditorialRule()
            EditorialContextLabel(text: story.countyGa, color: Theme.moss)
            Text("How did a Dublin penny reach Glendalough?")
                .font(.system(.largeTitle, design: .serif, weight: .semibold))
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Text("Sihtric’s silver penny bears the name of a king and his city. We know where it was found. Who carried it there remains a mystery.")
                .font(.body)
                .foregroundStyle(Theme.inkSoft)
            beginButton
            Button(action: onEvidence) {
                Label("Open the evidence record", systemImage: "doc.text.magnifyingglass")
                    .font(.headline)
                    .foregroundStyle(Theme.moss)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(CarvePress())
            .accessibilityHint("Opens provenance, certainty and release status")
            EditorialRule()
            EditorialScreenHeader(context: story.era, title: story.title, detail: story.opening)
        }
    }

    private var objectName: some View {
        Text("pingin · penny")
            .font(.system(.title3, design: .serif, weight: .semibold))
            .foregroundStyle(Theme.ink)
    }

    private var illustrationCredit: some View {
        Text("Illustration · \(story.clearance.rawValue)")
            .font(.caption)
            .foregroundStyle(Theme.inkSoft)
    }

    private var objectOpening: some View {
        Button(action: onEvidence) {
            HStack(spacing: 20) {
                LaunchObjectMark(kind: story.objectKind)
                    .frame(width: 116, height: 116)
                VStack(alignment: .leading, spacing: 7) {
                    Text(story.sourceTitle)
                        .font(.system(.title3, design: .serif, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                    Text(story.sourceDetail)
                        .font(.subheadline)
                        .foregroundStyle(Theme.inkSoft)
                    Label("Open the evidence record", systemImage: "doc.text.magnifyingglass")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.moss)
                        .frame(minHeight: 44)
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(CarvePress())
        .accessibilityLabel("Open the evidence record")
        .accessibilityHint("Opens provenance, certainty and release status")
    }

    private var launchState: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(
                story.clearance.rawValue,
                systemImage: story.clearance == .cleared ? "checkmark.seal" : "person.2.badge.gearshape"
            )
            .font(.headline)
            .foregroundStyle(story.clearance == .cleared ? Theme.moss : Theme.rust)
            Text(story.reviewGate)
                .font(.subheadline)
                .foregroundStyle(Theme.inkSoft)
                .lineSpacing(3)
        }
        .padding(16)
        .background(story.clearance == .cleared ? Theme.mossTint : Theme.rustTint)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Evidence record

struct LaunchEvidenceView: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    let story: LaunchCountyStory
    var page: CountyStoryPage? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: EditorialLayout.sectionGap) {
                EditorialScreenHeader(
                    context: "Evidence record · \(story.countyEn)",
                    title: page?.title ?? story.sourceTitle,
                    detail: page == nil ? story.sourceDetail : nil,
                    accent: Theme.lichen
                )

                LaunchObjectMark(kind: story.objectKind)
                    .frame(height: 190)
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel("Interpretive diagram identifying the evidence type; not the historical object")

                VStack(alignment: .leading, spacing: 16) {
                    ForEach(story.sourceFacts.filter { page?.resourceIDs.contains($0.id) ?? true }) { fact in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: fact.certainty.icon)
                                .foregroundStyle(fact.certainty.color)
                                .frame(width: 24, height: 44, alignment: .top)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(fact.text).font(.body).foregroundStyle(Theme.ink)
                                Text(fact.certainty.rawValue.capitalized)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(Theme.inkSoft)
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    EditorialContextLabel(text: "What this does not prove", color: Theme.rust)
                    Text(story.evidenceLimit)
                        .font(.body)
                        .foregroundStyle(Theme.ink)
                        .lineSpacing(4)
                }
                .padding(16)
                .background(Theme.rustTint)
                .clipShape(RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 8) {
                    Label(
                        story.clearance.rawValue,
                        systemImage: story.clearance == .cleared ? "checkmark.seal" : "person.2.badge.gearshape"
                    )
                    .font(.headline)
                    .foregroundStyle(story.clearance == .cleared ? Theme.moss : Theme.rust)
                    Text(story.reviewGate).font(.subheadline).foregroundStyle(Theme.inkSoft)
                }

                Button {
                    atlas.markEvidenceInspected(story.id)
                    Haptics.tap()
                } label: {
                    Label(
                        atlas.hasInspectedEvidence(story.id) ? "Evidence record inspected" : "Mark this record inspected",
                        systemImage: atlas.hasInspectedEvidence(story.id) ? "checkmark" : "eye"
                    )
                    .font(.headline)
                    .foregroundStyle(Theme.moss)
                    .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(CarvePress())
            }
            .padding(EditorialLayout.pageInset)
            .padding(.bottom, 34)
            .frame(maxWidth: EditorialLayout.readingWidth)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("Evidence")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { atlas.markEvidenceInspected(story.id) }
    }
}

// MARK: - Evidence symbols

private extension EvidenceCertainty {
    var icon: String {
        switch self {
        case .documented: return "doc.text"
        case .material: return "cube"
        case .later: return "clock"
        case .tradition: return "quote.bubble"
        case .disputed: return "arrow.triangle.branch"
        case .reconstruction: return "scope"
        case .unknown: return "questionmark.circle"
        }
    }
}
