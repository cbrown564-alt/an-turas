import SwiftUI
import UIKit

extension HistoricalCertainty {
    /// Adaptive mineral/botanical tints under DESIGN.md's Evidence-Mark and
    /// Flag-without-a-Flag rules (never atlasGreen/atlasGold progress colors).
    var tintColor: Color {
        switch self {
        case .recorded: return Theme.moss
        case .supportedInterpretation: return Theme.lichen
        case .possible: return Color(light: 0x476B7A, dark: 0x8BB8C8)
        case .tradition, .afterlife: return Color(light: 0x75568B, dark: 0xBDA0CF)
        case .disputed: return Theme.rust
        case .unknown: return Theme.stone
        case .reconstruction: return Theme.inkSoft
        }
    }
}

/// Compact 7pt-corner boundary tag reserved strictly for disputed, traditional,
/// afterlife, reconstructed, or consequential unknown material (DESIGN.md).
struct EvidenceBoundaryTag: View {
    let certainty: HistoricalCertainty

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: certainty.symbolName)
                .font(.caption.weight(.semibold))
            Text(certainty.shortLabel)
                .font(.caption.weight(.semibold))
        }
        .foregroundStyle(certainty.tintColor)
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(certainty.tintColor.opacity(0.11))
        .clipShape(RoundedRectangle(cornerRadius: 7))
        .overlay(
            RoundedRectangle(cornerRadius: 7)
                .stroke(certainty.tintColor.opacity(0.38), lineWidth: 0.8)
        )
    }
}

/// Quiet 44×44 pt inspectable evidence mark (DESIGN.md Evidence-Mark Rule).
/// Shows only the SF Symbol for recorded/interpreted claims, and pairs with a
/// persistent boundary label when misunderstanding would change the account.
struct EvidenceMarkButton: View {
    let certainty: HistoricalCertainty
    var showPersistentLabelWhenRequired: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            if showPersistentLabelWhenRequired && certainty.requiresPersistentLabel {
                EvidenceBoundaryTag(certainty: certainty)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            } else {
                Image(systemName: certainty.symbolName)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(certainty.tintColor)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(certainty.shortLabel). Open source and evidence record")
    }
}

struct TNAInterrogatoryFolio: View {
    let highlightName: Bool

    var body: some View {
        Image("SP63170F201")
            .resizable()
            .scaledToFit()
            .overlay {
                GeometryReader { geometry in
                    if highlightName {
                        RoundedRectangle(cornerRadius: 5)
                            .stroke(Theme.rust, lineWidth: 3)
                            .background(Theme.rust.opacity(0.10))
                            .frame(
                                width: geometry.size.width * 0.205,
                                height: geometry.size.height * 0.052
                            )
                            .offset(
                                x: geometry.size.width * 0.635,
                                y: geometry.size.height * 0.031
                            )
                            .transition(.opacity)
                            .accessibilityHidden(true)
                    }
                }
            }
            .background(Color.black.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .accessibilityLabel(
                "Original manuscript page. The first page of the July 1593 interrogatory, The National Archives, SP 63/170, folio 201, showing articles 1 to 16 and the clerkly heading Grany Nimaly."
            )
    }
}

/// Loads shipped stills from `Assets.xcassets`. Working copies live under
/// repo-root `art/` and are never the runtime source of truth.
struct StoryArtImage: View {
    let name: String

    var body: some View {
        if let image = UIImage(named: name) {
            Image(uiImage: image).resizable()
        } else {
            ZStack {
                Theme.sunk
                Image(systemName: "photo")
                    .font(.largeTitle)
                    .foregroundStyle(Theme.inkFaint)
            }
            .accessibilityLabel("Illustration unavailable")
        }
    }
}

// MARK: - Unified D15 3-Level Evidence Ladder & D24 Provenance View

struct CountyEvidenceView: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    let pack: CountyStoryPack
    var page: CountyStoryPage? = nil
    var objectKind: LaunchObjectKind? = nil
    var onShowMayoManuscript: (() -> Void)? = nil

    private var isMayo: Bool { pack.id == "mayo.grainne-1593" }

    private var matchingResources: [CountyPackResource] {
        let items = pack.evidenceResources(for: page)
        if items.isEmpty && page != nil {
            return pack.evidenceResources
        }
        return items
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: EditorialLayout.sectionGap) {
                if !isMayo {
                    EditorialScreenHeader(
                        context: "Evidence record · \(pack.presentation.countyEn)",
                        title: page?.title ?? pack.presentation.sourceTitle,
                        detail: page == nil ? pack.presentation.sourceDetail : nil,
                        accent: Theme.lichen
                    )
                    countyObjectExplorerSection
                }

                ForEach(Array(matchingResources.enumerated()), id: \.element.id) { index, resource in
                    resourceSection(resource, showMayoManuscriptAction: index == 0)
                        .onAppear {
                            atlas.markEvidenceInspected(resource.id)
                            if !isMayo { atlas.markEvidenceInspected(pack.id) }
                        }
                }

                if isMayo, matchingResources.isEmpty, let onShowMayoManuscript {
                    EvidenceTextLink(
                        title: "See the July 1593 questions",
                        certainty: .recorded,
                        action: onShowMayoManuscript
                    )
                }

                if !isMayo {
                    VStack(alignment: .leading, spacing: 8) {
                        EditorialContextLabel(text: "What this does not prove", color: Theme.rust)
                        Text(pack.presentation.evidenceLimit)
                            .font(.body)
                            .foregroundStyle(Theme.ink)
                            .lineSpacing(4)
                    }
                    .padding(16)
                    .background(Theme.rustTint)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                CountyReviewProvenanceSection(pack: pack)

                if !isMayo {
                    Button {
                        atlas.markEvidenceInspected(pack.id)
                        Haptics.tap()
                    } label: {
                        Label(
                            atlas.hasInspectedEvidence(pack.id) ? "Evidence record inspected" : "Mark this record inspected",
                            systemImage: atlas.hasInspectedEvidence(pack.id) ? "checkmark" : "eye"
                        )
                        .font(.headline)
                        .foregroundStyle(Theme.moss)
                        .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(CarvePress())
                }
            }
            .padding(EditorialLayout.pageInset)
            .padding(.bottom, 34)
            .frame(maxWidth: EditorialLayout.readingWidth)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle(isMayo ? "Source guide" : "Evidence")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if !isMayo { atlas.markEvidenceInspected(pack.id) }
        }
    }

    @ViewBuilder
    private var countyObjectExplorerSection: some View {
        switch pack.id {
        case "offaly.cross-of-the-scriptures":
            OffalyCrossExplorerView()
        case "dublin.sihtric-penny":
            DublinPennyExplorerView()
        case "meath.trim-de-lacy":
            MeathTrimPhasingExplorerView()
        default:
            if let objectKind {
                LaunchObjectMark(kind: objectKind)
                    .frame(height: 190)
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel("Interpretive diagram identifying the evidence type; not the historical object")
            }
        }
    }

    @ViewBuilder
    private func resourceSection(_ resource: CountyPackResource, showMayoManuscriptAction: Bool = false) -> some View {
        if let record = resource.evidenceRecord {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Image(systemName: record.certainty.symbolName)
                        .font(.headline)
                        .foregroundStyle(record.certainty.tintColor)
                        .accessibilityHidden(true)
                    Text(record.title)
                        .font(.system(.title2, design: .serif, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 0)
                    if record.certainty.requiresPersistentLabel {
                        EvidenceBoundaryTag(certainty: record.certainty)
                    }
                }

                if let bounds = record.dateBounds, !bounds.isEmpty {
                    Text("\(record.evidenceKind.label) · \(bounds)")
                        .font(.caption.monospaced().weight(.medium))
                        .foregroundStyle(Theme.inkSoft)
                }

                // L2 — Closer look
                Text(record.summary)
                    .font(.body)
                    .foregroundStyle(Theme.ink)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)

                if isMayo, showMayoManuscriptAction, let onShowMayoManuscript {
                    EvidenceTextLink(
                        title: "See the July 1593 questions",
                        certainty: .recorded,
                        action: onShowMayoManuscript
                    )
                }

                if let transcription = record.transcription, !transcription.isEmpty {
                    inscriptionOrTranscriptBox(
                        heading: record.evidenceKind == .inscription || record.evidenceKind == .coin
                            ? "Surviving text / legend"
                            : "Source wording",
                        primary: transcription,
                        normalized: record.calendarOrNormalizedText,
                        translation: record.translation
                    )
                }

                if let bias = record.sourceBiasNote, !bias.isEmpty {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "info.circle")
                            .foregroundStyle(Theme.lichen)
                            .padding(.top, 2)
                            .accessibilityHidden(true)
                        Text(bias)
                            .font(.subheadline)
                            .foregroundStyle(Theme.inkSoft)
                            .lineSpacing(3)
                    }
                    .padding(12)
                    .background(Theme.sunk)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                VStack(alignment: .leading, spacing: 8) {
                    ForEach(record.supports, id: \.self) { point in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "doc.text")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Theme.moss)
                                .padding(.top, 3)
                                .accessibilityHidden(true)
                            Text("Supports: \(point)")
                                .font(.subheadline)
                                .foregroundStyle(Theme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    ForEach(record.leavesUncertain, id: \.self) { limit in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "questionmark.circle")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Theme.rust)
                                .padding(.top, 3)
                                .accessibilityHidden(true)
                            Text("Leaves open: \(limit)")
                                .font(.subheadline)
                                .foregroundStyle(Theme.inkSoft)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }

                SourceFooter(source: record.attributionCredit)

                // L3 — Editorial record (progressive disclosure)
                DisclosureGroup {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Certainty: \(record.certainty.shortLabel) — \(record.certainty.explanation)")
                            .font(.footnote)
                            .foregroundStyle(Theme.inkSoft)
                        Text("Ledger claims: \(record.claimIDs.joined(separator: ", "))")
                            .font(.caption.monospaced())
                            .foregroundStyle(Theme.inkFaint)

                        if let readings = record.competingReadings, !readings.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Competing accounts & scholarly readings")
                                    .font(.footnote.weight(.semibold))
                                    .foregroundStyle(Theme.rust)
                                ForEach(readings, id: \.self) { item in
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.attribution)
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(Theme.ink)
                                        Text(item.reading)
                                            .font(.footnote)
                                            .foregroundStyle(Theme.inkSoft)
                                            .lineSpacing(2)
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Archival & scholarly citations")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                            ForEach(record.citations, id: \.self) { cite in
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(cite.repository) · \(cite.reference)")
                                        .font(.footnote)
                                        .foregroundStyle(Theme.ink)
                                    if let edition = cite.editionOrCalendar, !edition.isEmpty {
                                        Text(edition)
                                            .font(.caption)
                                            .foregroundStyle(Theme.inkSoft)
                                    }
                                    if let rawURL = cite.url, let url = URL(string: rawURL) {
                                        Link("Open catalogue record", destination: url)
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(Theme.moss)
                                            .frame(minHeight: 44, alignment: .leading)
                                    }
                                }
                            }
                        }

                        Text("Rights posture: \(record.rightsPosture.label)")
                            .font(.caption)
                            .foregroundStyle(Theme.inkFaint)
                    }
                    .padding(.top, 8)
                } label: {
                    Text("Editorial record and citations")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.moss)
                        .frame(minHeight: 44, alignment: .leading)
                }
                .tint(Theme.moss)

                EditorialRule()
            }
        } else {
            // Fallback for pre-v2.1 synthetic fixture resources
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: resource.kind == .source ? "doc.text" : "info.circle")
                    .foregroundStyle(resource.kind == .source ? Theme.moss : Theme.lichen)
                    .frame(width: 24, height: 44, alignment: .top)
                VStack(alignment: .leading, spacing: 4) {
                    Text(resource.value).font(.body).foregroundStyle(Theme.ink)
                    Text(resource.status.replacingOccurrences(of: "-", with: " ").capitalized)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.inkSoft)
                }
            }
            .accessibilityElement(children: .combine)
        }
    }

    private func inscriptionOrTranscriptBox(
        heading: String,
        primary: String,
        normalized: String?,
        translation: String?
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(heading)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.lichen)
            Text(primary)
                .font(.system(.callout, design: .monospaced).weight(.medium))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let normalized, !normalized.isEmpty {
                Text(normalized)
                    .font(.footnote)
                    .foregroundStyle(Theme.inkSoft)
            }
            if let translation, !translation.isEmpty {
                Text("“\(translation)”")
                    .font(.system(.callout, design: .serif))
                    .foregroundStyle(Theme.ink)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.raised)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Theme.line, lineWidth: 1)
        )
    }
}

/// D24 public review provenance block: displays named reviewer (with consent) or
/// qualified role + scope + completion date on closed gates, and honestly names
/// every open specialist, audio, or rights gate.
struct CountyReviewProvenanceSection: View {
    let pack: CountyStoryPack

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(
                pack.isReleaseCleared ? "Specialist review complete" : (pack.scope == .representativeChapter ? "Representative chapter · open county gates" : "Review draft"),
                systemImage: pack.isReleaseCleared ? "checkmark.seal" : "person.2.badge.gearshape"
            )
            .font(.headline)
            .foregroundStyle(pack.isReleaseCleared ? Theme.moss : Theme.rust)

            ForEach(pack.reviewGates) { gate in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: gate.status == "complete" ? "checkmark.circle" : "clock")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(gate.status == "complete" ? Theme.moss : Theme.rust)
                        .padding(.top, 3)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(gate.title) — \(gate.status == "complete" ? "complete" : "open")")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(Theme.ink)
                        if let disposition = gate.disposition {
                            Text(disposition.publicAttributionLine)
                                .font(.caption)
                                .foregroundStyle(Theme.inkSoft)
                        }
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(pack.isReleaseCleared ? Theme.mossTint : Theme.rustTint)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Signature Primary-Object Explorers (Offaly, Dublin, Meath)

struct OffalyCrossExplorerView: View {
    private enum Face: String, CaseIterable, Identifiable {
        case west = "West face"
        case east = "East face"
        var id: String { rawValue }
    }

    @State private var face: Face = .west
    @State private var showWeatheredLacunae = true

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                EditorialContextLabel(text: "Object study · Clonmacnoise sandstone cross", color: Theme.lichen)
                Spacer()
            }

            Picker("Cross face", selection: $face) {
                ForEach(Face.allCases) { item in
                    Text(item.rawValue).tag(item)
                }
            }
            .pickerStyle(.segmented)

            HStack(alignment: .center, spacing: 16) {
                LaunchObjectMark(kind: .cross)
                    .frame(width: 96, height: 148)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 8) {
                    Text(face == .west ? "Passion & Arrest shaft" : "Last Judgement & Foundation shaft")
                        .font(.system(.headline, design: .serif))
                        .foregroundStyle(Theme.ink)
                    if face == .west {
                        Text("• Head: Crucifixion with lance and sponge bearers\n• Shaft: Arrest of Christ, mocking/flagellation, and soldiers guarding Christ in the Tomb")
                            .font(.footnote)
                            .foregroundStyle(Theme.inkSoft)
                            .lineSpacing(3)
                    } else {
                        Text("• Head: Christ in Majesty at the Last Judgement\n• Shaft: Two figures clasping a staff (the debated traditio / foundation panel: St Ciarán & Diarmait mac Cerbaill or Abbot Colmán & King Flann Sinna) above David playing music")
                            .font(.footnote)
                            .foregroundStyle(Theme.inkSoft)
                            .lineSpacing(3)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(face == .west ? "West plinth prayer (UCC Text & Image Clonmacnois19-N165)" : "East plinth prayer (damaged Old Irish)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.moss)
                Text(plinthTranscription)
                    .font(.system(.footnote, design: .monospaced).weight(.semibold))
                    .foregroundStyle(Theme.ink)
                Text(face == .west
                     ? "Conventional reading: “A prayer for Flann son of Máel Sechnaill…” (bracketed strokes are heavily weathered)."
                     : "Conventional reading: “…a prayer for Colmán who made this cross for the king Flann.” Harbison questions whether every worn letter forces a single c. 909 reading; Henry and Stalley pair it with the 909 stone Cathedral.")
                    .font(.caption)
                    .foregroundStyle(Theme.inkSoft)
                    .lineSpacing(2)
            }
            .padding(12)
            .background(Theme.sunk)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Toggle("Bracket weathered / uncertain letters", isOn: $showWeatheredLacunae)
                .font(.subheadline)
                .frame(minHeight: 44)
                .tint(Theme.moss)
        }
        .padding(16)
        .background(Theme.raised)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.line, lineWidth: 1))
    }

    private var plinthTranscription: String {
        switch (face, showWeatheredLacunae) {
        case (.west, true): return "OR DO [FLANN] M[AC] MAELSECHNAILL […]"
        case (.west, false): return "OR DO FLANN MAC MAELSECHNAILL"
        case (.east, true): return "[OR DO] CHOLMAN DORRO[INDI IN CHROIS]SI AR IN RI [FLAND]"
        case (.east, false): return "OR DO CHOLMAN DORROINDI IN CHROISSI AR IN RI FLAND"
        }
    }
}

struct DublinPennyExplorerView: View {
    private enum Side: String, CaseIterable, Identifiable {
        case obverse = "Obverse (King)"
        case reverse = "Reverse (Moneyer & Mint)"
        var id: String { rawValue }
    }

    @State private var side: Side = .obverse

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            EditorialContextLabel(text: "Numismatic study · Hiberno-Norse Phase I silver penny (c. 997)", color: Theme.lichen)

            Picker("Coin side", selection: $side) {
                ForEach(Side.allCases) { item in
                    Text(item.rawValue).tag(item)
                }
            }
            .pickerStyle(.segmented)

            HStack(alignment: .center, spacing: 16) {
                LaunchObjectMark(kind: .penny)
                    .frame(width: 96, height: 96)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 6) {
                    Text(side == .obverse ? "+SIHTRC REX DYFLNI" : "+FAENEMIN MO DYFLI")
                        .font(.system(.callout, design: .monospaced).weight(.bold))
                        .foregroundStyle(Theme.ink)
                    Text(side == .obverse
                         ? "“Sihtric, King of Dublin” — draped bust left, modelled on Æthelred II’s English Crux / Long Cross coinage."
                         : "“Faenemin, moneyer at Dublin” — voided long cross dividing the field; names the die-cutter/moneyer responsible for silver weight (~1.4–1.7 g, ~20 mm flan) and the Dublin mint (DYFLI = Dubhlinn).")
                        .font(.footnote)
                        .foregroundStyle(Theme.inkSoft)
                        .lineSpacing(3)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Lead archaeological witness: National Museum of Ireland E4431:1115:112 (excavated at Glendalough, Co. Wicklow, UCD 2016) · Comparative die witness: British Museum C.1838,0919.8.")
                    .font(.caption)
                    .foregroundStyle(Theme.inkSoft)
            }
            .padding(10)
            .background(Theme.sunk)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .padding(16)
        .background(Theme.raised)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.line, lineWidth: 1))
    }
}

struct MeathTrimPhasingExplorerView: View {
    private enum Phase: Int, CaseIterable, Identifiable {
        case gaelicFord = 0
        case ringwork1172 = 1
        case stoneKeep = 2
        var id: Int { rawValue }
        var shortTitle: String {
            switch self {
            case .gaelicFord: return "Ford"
            case .ringwork1172: return "Timber"
            case .stoneKeep: return "Stone"
            }
        }
        var dates: String {
            switch self {
            case .gaelicFord: return "Before 1172"
            case .ringwork1172: return "1172–74"
            case .stoneKeep: return "c. 1180–1220"
            }
        }
    }

    @State private var phase: Phase = .gaelicFord

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            EditorialContextLabel(text: "Site phasing & charter study · Áth Troim / Trim", color: Theme.lichen)

            Picker("Trim phase", selection: $phase) {
                ForEach(Phase.allCases) { item in
                    Text(item.shortTitle).tag(item)
                }
            }
            .pickerStyle(.segmented)

            HStack(alignment: .top, spacing: 14) {
                LaunchObjectMark(kind: .castle)
                    .frame(width: 88, height: 88)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 6) {
                    Text(phase.dates)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.inkSoft)
                    Text(phaseHeadline)
                        .font(.system(.headline, design: .serif))
                        .foregroundStyle(Theme.ink)
                    Text(phaseDetail)
                        .font(.footnote)
                        .foregroundStyle(Theme.inkSoft)
                        .lineSpacing(3)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("1172 Wexford Charter clause (NLI MS_UR_038189, 14th-c. copy)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.moss)
                Text("“…terram de Midia cum omnibus pertinentiis suis per servitium quinquaginta militum… sicut Murchardus Hu-Melachlin eam tenuit…”")
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(Theme.ink)
                Text("“…the land of Meath with all its appurtenances for the service of fifty knights… just as Murchad Ua Máel Sechlainn held it…” — anchoring Anglo-Norman feudal title in a Gaelic king’s prior territory.")
                    .font(.caption)
                    .foregroundStyle(Theme.inkSoft)
            }
            .padding(10)
            .background(Theme.sunk)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .padding(16)
        .background(Theme.raised)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.line, lineWidth: 1))
    }

    private var phaseHeadline: String {
        switch phase {
        case .gaelicFord:
            return "Áth Troim & Gaelic Mide before Henry II"
        case .ringwork1172:
            return "Hugh de Lacy’s 1172 ringwork & the 1174 burning"
        case .stoneKeep:
            return "20-sided stone keep & Walter de Lacy’s curtain"
        }
    }

    private var phaseDetail: String {
        switch phase {
        case .gaelicFord:
            return "Named for the elder-tree ford on the Boyne, beside St Loman’s early church inside the Ua Máel Sechlainn kingdom of Mide—already contested by Tigernán Ua Ruairc before de Lacy’s arrival."
        case .ringwork1172:
            return "Timber stockade and ditch raised under Hugh Tyrrel; abandoned and burned in 1174 during Ruaidrí Ua Conchobair’s coalition attack, leaving the charred grain/timber horizon excavated by Alan Hayden (1995–98)."
        case .stoneKeep:
            return "Keep foundation trenches cut straight through the 1174 burnt layer. Begun under Hugh de Lacy (killed 1186 at Durrow), raised and enclosed with the Dublin Gate curtain by Walter de Lacy (c. 1196–1206) and D-shaped towers (c. 1220)."
        }
    }
}

// MARK: - D15 Progressive Mayo Voyage Chart ("What you made")

struct MayoVoyageChartView: View {
    let completedChaptersCount: Int
    let isCompleteCounty: Bool
    let learnerName: String
    let inspectedFolio201: Bool
    let inspectedRockfleet: Bool

    private static let stages: [(place: String, note: String)] = [
        ("Cuan Mó · Clew Bay", "Islands and sea roads of Umhaill"),
        ("Teaghlach · Kin alliances", "O’Flaherty and Bourke ties around the bay"),
        ("Carraig an Chabhlaigh · Rockfleet", "Tidal harbour, tower and household"),
        ("Long · Atlantic routes", "Maintenance by land and sea"),
        ("Bingham’s prisons", "Tibbott and Donal na Píopa held in 1593"),
        ("Sea road to London", "Petition carried past Connacht"),
        ("SP 63/170, f. 201", "Eighteen articles headed ‘Grany Nimaly’ / ‘Grany Ne Malley’"),
        ("6 Sept 1593 draft", "Release on bonds ordered; local force still contested"),
        ("Ar ais go Maigh Eo", "Unfinished return and 1595 persistence"),
    ]

    private var unlockedCount: Int {
        if isCompleteCounty { return Self.stages.count }
        return min(max(completedChaptersCount, 1), Self.stages.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 3) {
                    EditorialContextLabel(
                        text: isCompleteCounty ? "Completed county artifact" : "Voyage chart in progress",
                        color: isCompleteCounty ? Theme.atlasGold : Theme.moss
                    )
                    Text("Mayo voyage chart")
                        .font(.system(.title3, design: .serif, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                }
                Spacer()
                Text("Learner work · not a historical replica")
                    .font(.caption)
                    .foregroundStyle(Theme.inkSoft)
            }

            chartCanvas
                .frame(height: 120)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 8) {
                ForEach(0..<unlockedCount, id: \.self) { idx in
                    let stage = Self.stages[idx]
                    HStack(alignment: .top, spacing: 10) {
                        Circle()
                            .fill(idx + 1 == unlockedCount && !isCompleteCounty ? Theme.moss : Theme.atlasGold)
                            .frame(width: 8, height: 8)
                            .padding(.top, 6)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(stage.place)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                            Text(stage.note)
                                .font(.caption)
                                .foregroundStyle(Theme.inkSoft)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }

            if inspectedRockfleet || inspectedFolio201 {
                HStack(spacing: 12) {
                    if inspectedRockfleet {
                        Label("Rockfleet record handled", systemImage: "building.2")
                            .font(.caption)
                            .foregroundStyle(Theme.moss)
                    }
                    if inspectedFolio201 {
                        Label("SP 63/170 f. 201 inspected", systemImage: "doc.text")
                            .font(.caption)
                            .foregroundStyle(Theme.moss)
                    }
                }
            }

            EditorialRule()

            VStack(alignment: .leading, spacing: 4) {
                Text("Is mise Gráinne · As Maigh Eo mé.")
                    .font(.system(.callout, design: .serif).weight(.semibold))
                    .foregroundStyle(Theme.ink)
                if !learnerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("Is mise \(learnerName).")
                        .font(.system(.callout, design: .serif))
                        .foregroundStyle(Theme.moss)
                }
                Text(isCompleteCounty
                     ? "Clew Bay → London → Mayo traced in full, keeping the 1593 papers distinct from later Greenwich legend."
                     : "Rockfleet mark placed on the Clew Bay shore. Completing all nine Mayo Learning chapters completes the Clew Bay–London–Mayo route.")
                    .font(.caption)
                    .foregroundStyle(Theme.inkSoft)
                    .lineSpacing(2)
            }
        }
        .padding(16)
        .background(Theme.raised, in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.line, lineWidth: 1))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Mayo voyage chart. Learner work, not a historical replica. \(unlockedCount) of \(Self.stages.count) stages traced.")
    }

    private var chartCanvas: some View {
        Canvas { ctx, size in
            let padX: CGFloat = 20
            let midY = size.height * 0.52
            let w = max(size.width - padX * 2, 40)
            let points: [CGPoint] = (0..<Self.stages.count).map { idx in
                let t = CGFloat(idx) / CGFloat(Self.stages.count - 1)
                let arc = sin(t * .pi) * (idx >= 6 ? 22 : -24)
                return CGPoint(x: padX + w * t, y: midY + arc)
            }

            var fullTrack = Path()
            if let first = points.first {
                fullTrack.move(to: first)
                for pt in points.dropFirst() { fullTrack.addLine(to: pt) }
            }
            ctx.stroke(
                fullTrack,
                with: .color(Theme.stone.opacity(0.45)),
                style: StrokeStyle(lineWidth: 1.4, dash: [4, 4])
            )

            if unlockedCount > 1 {
                var activeTrack = Path()
                activeTrack.move(to: points[0])
                for pt in points[1..<unlockedCount] { activeTrack.addLine(to: pt) }
                ctx.stroke(
                    activeTrack,
                    with: .color(isCompleteCounty ? Theme.atlasGold : Theme.moss),
                    style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round)
                )
            }

            for (idx, pt) in points.enumerated() {
                let active = idx < unlockedCount
                let rect = CGRect(x: pt.x - 5, y: pt.y - 5, width: 10, height: 10)
                ctx.fill(
                    Path(ellipseIn: rect),
                    with: .color(active ? (isCompleteCounty ? Theme.atlasGold : Theme.moss) : Theme.sunk)
                )
                ctx.stroke(
                    Path(ellipseIn: rect),
                    with: .color(active ? Theme.ink.opacity(0.35) : Theme.stone),
                    lineWidth: 1
                )
            }
        }
        .background(Theme.sunk)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
