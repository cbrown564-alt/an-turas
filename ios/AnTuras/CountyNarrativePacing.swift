import AVFoundation
import SwiftUI
import UIKit

/// Narrative pages share navigation and evidence behavior, but not a template.
/// The pack chooses a composition that matches what the reader is attending to.
struct CountyNarrativePage: View {
    static func coastHeight(_ size: DynamicTypeSize) -> CGFloat { size.isAccessibilitySize ? 220 : 330 }

    let page: CountyStoryPage
    let pack: CountyStoryPack
    let hasEvidence: Bool
    let onOpenEvidence: () -> Void
    let onRevealManuscript: () -> Void
    @Environment(\.coastNamespace) private var coast

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var items: [CountyNarrativeDisplayItem] { page.displayItems ?? [] }
    private var visual: CountyVisual? { pack.visual(for: page) }

    private func heading(_ accent: Color, ink: Color = Theme.ink) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            EditorialContextLabel(text: page.context, color: accent)
            Text(page.title)
                .font(.tideDisplay)
                .foregroundStyle(ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        }
    }

    @ViewBuilder
    private func evidence(_ title: String, inverted: Bool = false) -> some View {
        if hasEvidence {
            EvidenceTextLink(
                title: title,
                certainty: pack.primaryCertainty(for: page),
                inverted: inverted,
                action: onOpenEvidence
            )
        }
    }

    var body: some View {
        Group {
            if pack.id == RockfleetMemory.packID, pack.scope == .representativeChapter,
               page.presentation != .coastalOpening, page.presentation != .archive {
                rockfleetReading
            } else {
                standardReading
            }
        }
        .frame(maxWidth: 760)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var standardReading: some View {
        switch page.presentation ?? .editorial {
        case .coastalOpening: coastalOpening
        case .tidalMeasure: editorial
        case .movementLine: movementLine
        case .languageField: languageField
        case .relationshipField: relationshipField
        case .connectedSystem: connectedSystem
        case .archive:
            if case .image("SP63170F201") = visual {
                GrainneManuscript(page: page, onOpenEvidence: onOpenEvidence, onReveal: onRevealManuscript)
            } else {
                archive
            }
        case .evidenceBoundary: evidenceBoundary
        case .pressureField: pressureField
        case .closingQuestion: closingQuestion
        case .editorial: editorial
        }
    }
}

// MARK: - Place: a wide interpretive field

private extension CountyNarrativePage {
    var imageInk: Color { Color(light: 0x172019, dark: 0x172019) }

    var coastalOpening: some View {
        VStack(alignment: .leading, spacing: 0) {
            if dynamicTypeSize.isAccessibilitySize {
                image(height: Self.coastHeight(dynamicTypeSize))
                imageCaption
                openingText
                    .padding(.horizontal, EditorialLayout.pageInset)
                    .padding(.top, 24)
            } else {
                ZStack(alignment: .topLeading) {
                    image(height: Self.coastHeight(dynamicTypeSize))
                    LinearGradient(
                        colors: [Color.white.opacity(0.88), Color.white.opacity(0.38), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    openingText
                        .foregroundStyle(imageInk)
                        .frame(maxWidth: 330, alignment: .leading)
                        .padding(24)
                }
                .frame(height: Self.coastHeight(dynamicTypeSize))
                .clipped()
                imageCaption
            }

            VStack(alignment: .leading, spacing: 24) {
                NarrativeProse(page: page)
                evidence(pack.id == RockfleetMemory.packID ? "Where is Rockfleet?" : "Why this place can support the claim")
            }
            .padding(.horizontal, EditorialLayout.pageInset)
            .padding(.top, 32)
        }
    }

    private var openingText: some View {
        VStack(alignment: .leading, spacing: 10) {
            EditorialContextLabel(text: page.context, color: dynamicTypeSize.isAccessibilitySize ? Theme.moss : imageInk.opacity(0.78))
            Text(page.title)
                .font(.tideDisplay)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        }
    }

    @ViewBuilder
    private func image(height: CGFloat) -> some View {
        GeometryReader { geometry in
            if let coast {
                Color.clear.matchedGeometryEffect(id: "shore", in: coast)
            } else if let visual {
                CountyVisualMedia(visual: visual)
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: height)
                    .clipped()
            } else {
                Theme.sunk
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(page.visualCaption ?? "Editorial landscape")
        .accessibilityIdentifier("county-visual-\(page.id)")
    }

    private var imageCaption: some View {
        Text(page.visualCaption ?? "Editorial landscape")
            .font(.caption)
            .foregroundStyle(Theme.inkSoft)
            .padding(.horizontal, EditorialLayout.pageInset)
            .padding(.vertical, 8)
            .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Rockfleet

private extension CountyNarrativePage {
    // Lead with the shore on the approach and return to Gráinne at the close.
    // Keep each account and its source together in the reading order.
    var rockfleetReading: some View {
        let openingImage = page.presentation == .tidalMeasure || page.presentation == .closingQuestion
            || page.presentation == .pressureField || page.presentation == .evidenceBoundary
        let dark = page.presentation == .pressureField
        let inset = EditorialLayout.pageInset
        return VStack(alignment: .leading, spacing: 20) {
            if openingImage { scene }

            Text(page.title)
                .font(.tideDisplay)
                .foregroundStyle(dark ? Theme.salt : Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, inset)

            if !openingImage, visual != nil { scene }

            VStack(alignment: .leading, spacing: 14) {
                switch page.presentation {
                case .languageField where page.id == "mayo.rockfleet.household":
                    storyParagraph(page.body)
                    // Keep the word for this family beside their names. The pack
                    // retains the original order for Collection and Return.
                    if let household = items.first(where: { $0.id == "teaghlach" }) {
                        householdWord(household)
                    }
                    if let detail = page.detail {
                        Text(detail).font(.body).foregroundStyle(Theme.inkSoft)
                    }
                    ForEach(items.filter { $0.id != "teaghlach" }) { householdWord($0) }
                case .relationshipField:
                    RockfleetFamily(page: page)
                case .pressureField:
                    pressureAccounts
                case .closingQuestion:
                    storyParagraph(page.body)
                    aftermath
                default:
                    NarrativeProse(page: page, detailStyle: .turn)
                    if page.id == "mayo.rockfleet.learning-consequence" { aftermath }
                }
                evidence(rockfleetSource, inverted: dark)
            }
            .padding(.horizontal, inset)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, openingImage ? 0 : 24)
        .padding(.bottom, 24)
        .background(dark ? Theme.atlantic : Color.clear)
        .transformEnvironment(\.colorScheme) { scheme in
            if dark { scheme = .dark }
        }
    }

    var scene: some View {
        VStack(alignment: .leading, spacing: 8) {
            image(height: dynamicTypeSize.isAccessibilitySize ? 146 : 176)
            Text(page.visualCaption ?? "")
                .font(.footnote)
                .foregroundStyle(page.presentation == .pressureField ? Theme.salt : Theme.inkSoft)
                .padding(.horizontal, EditorialLayout.pageInset)
                .accessibilityHidden(true)
        }
    }

    func householdWord(_ item: CountyNarrativeDisplayItem) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            SpokenWordRow(irish: item.title, meaning: item.detail)
            if let word = pack.targetWords.first(where: {
                $0.ga.caseInsensitiveCompare(item.title) == .orderedSame
            }) {
                SoundLensDisclosure(word: word)
            }
        }
    }

    func storyParagraph(_ text: String, inverted: Bool = false) -> some View {
        Text(text)
            .font(.system(.title3, design: .serif))
            .foregroundStyle(inverted ? Theme.salt : Theme.ink)
            .lineSpacing(4)
            .fixedSize(horizontal: false, vertical: true)
    }

    var pressureAccounts: some View {
        VStack(alignment: .leading, spacing: 18) {
            storyParagraph(page.body, inverted: true)
            ForEach(items) { account in
                VStack(alignment: .leading, spacing: 5) {
                    Text(account.title).font(.headline).foregroundStyle(Theme.weatheredGold)
                    Text(account.detail).font(.body).foregroundStyle(Theme.salt).lineSpacing(3)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
            }
            if let detail = page.detail {
                Divider().overlay(Theme.salt.opacity(0.5))
                storyParagraph(detail, inverted: true)
            }
        }
    }

    @ViewBuilder
    var aftermath: some View {
        // The same dated account follows the question in Story and the recall cue in Learning.
        if let ending = pack.page(id: "mayo.rockfleet.story-consequence"),
           let events = ending.displayItems, !events.isEmpty {
            DisclosureGroup {
                VStack(alignment: .leading, spacing: 20) {
                    ForEach(events) { event in
                        VStack(alignment: .leading, spacing: 5) {
                            Text(event.title).font(.headline).foregroundStyle(Theme.moss)
                            Text(event.detail).font(.body).foregroundStyle(Theme.ink).lineSpacing(3)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityElement(children: .combine)
                        .padding(.leading, 22)
                        .overlay(alignment: .topLeading) {
                            Circle().fill(Theme.moss).frame(width: 9, height: 9).padding(.top, 7)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 12)
            } label: {
                Text(page.presentation == .closingQuestion ? (ending.detail ?? "What happened next?") : "How did they go free?")
                    .font(.system(.title3, design: .serif, weight: .semibold))
                    .foregroundStyle(Theme.moss)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            }
            .tint(Theme.moss)
        }
    }

    var rockfleetSource: String {
        switch page.presentation {
        case .tidalMeasure, .movementLine: "The inlet at Rockfleet"
        case .relationshipField: "Gráinne’s family in the record"
        case .connectedSystem: "The castle and the family"
        case .evidenceBoundary: "The walls and the papers"
        case .closingQuestion: "The petition and the release"
        default: page.resourceIDs.contains("evidence.pressure-c08")
            ? "Gráinne’s July petition" : "Her family in the July papers"
        }
    }
}

private extension CountyNarrativePage {
    var movementLine: some View {
        VStack(alignment: .leading, spacing: 32) {
            EditorialSectionHeader(context: page.context, title: page.title, accent: Theme.moss)
            NarrativeRoute(items: items)
            NarrativeProse(page: page, detailStyle: .turn)
            evidence("See the evidence behind the route")
        }
        .padding(.horizontal, EditorialLayout.pageInset)
        .padding(.top, 40)
    }
}

/// Keep names and relationships readable even with all the notes closed.
private struct RockfleetFamily: View {
    let page: CountyStoryPage
    @State private var expanded: String?

    private func role(_ id: String) -> String {
        switch id {
        case "first-husband": "First husband"
        case "second-husband": "Second husband"
        case "son": "Son with Risdeárd"
        case "brother": "Brother"
        default: "Family"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(page.body).font(.system(.title3, design: .serif)).foregroundStyle(Theme.ink)
            VStack(alignment: .leading, spacing: 0) {
                Text("Gráinne Ní Mháille")
                    .font(.system(.title2, design: .serif, weight: .bold))
                    .foregroundStyle(Theme.moss)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.bottom, 6)
                ForEach(page.displayItems ?? []) { person in
                    let child = person.id == "son"
                    DisclosureGroup(isExpanded: Binding(
                        get: { expanded == person.id },
                        set: { expanded = $0 ? person.id : nil }
                    )) {
                        Text(person.detail)
                            .font(.body)
                            .foregroundStyle(Theme.inkSoft)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.bottom, 12)
                    } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(role(person.id)).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.moss)
                            Text(person.title).font(.system(.title3, design: .serif)).foregroundStyle(Theme.ink).multilineTextAlignment(.leading)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                        .padding(.vertical, 8)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("\(person.title), \(role(person.id))")
                    }
                    .tint(Theme.moss)
                    .padding(.leading, child ? 42 : 22)
                    .overlay(alignment: .topLeading) {
                        Path { path in
                            path.move(to: CGPoint(x: child ? 25 : 5, y: 0))
                            path.addLine(to: CGPoint(x: child ? 25 : 5, y: 18))
                            path.addLine(to: CGPoint(x: child ? 36 : 16, y: 18))
                        }
                        .stroke(Theme.moss, lineWidth: 1)
                        .accessibilityHidden(true)
                        .allowsHitTesting(false)
                    }
                    .background(alignment: .leading) {
                        if person.id != "brother" {
                            Rectangle().fill(Theme.moss).frame(width: 1).padding(.leading, 4.5)
                        }
                    }
                }
            }
            if let detail = page.detail { Text(detail).foregroundStyle(Theme.inkSoft) }
        }
    }
}

private struct NarrativeRoute: View {
    let items: [CountyNarrativeDisplayItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                HStack(alignment: .top, spacing: 16) {
                    VStack(spacing: 0) {
                        ZStack {
                            Circle().fill(index == 0 ? Theme.moss : Theme.sunk)
                            Image(systemName: item.symbol)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(index == 0 ? Theme.bg : Theme.moss)
                        }
                        .frame(width: 44, height: 44)
                        if index < items.count - 1 {
                            Rectangle().fill(Theme.moss.opacity(0.45)).frame(width: 1, height: 52)
                        }
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.title)
                            .font(.system(.title3, design: .serif, weight: .semibold))
                            .foregroundStyle(Theme.ink)
                        Text(item.detail)
                            .font(.body)
                            .foregroundStyle(Theme.inkSoft)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 8)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

private extension CountyNarrativePage {
    var connectedSystem: some View {
        VStack(alignment: .leading, spacing: 0) {
            heading(Theme.weatheredGold, ink: Theme.salt)
            .padding(.horizontal, EditorialLayout.pageInset)
            .padding(.top, 32)

            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 16) { systemItems }
                    .padding(.horizontal, EditorialLayout.pageInset)
                    .padding(.vertical, 28)
            } else {
                HStack(alignment: .top, spacing: 12) { systemItems }
                    .padding(.horizontal, EditorialLayout.pageInset)
                    .padding(.vertical, 32)
            }

            VStack(alignment: .leading, spacing: 24) {
                NarrativeProse(page: page, inverted: true, detailStyle: .limit)
                evidence("Inspect how the connection was bounded", inverted: true)
            }
            .padding(.horizontal, EditorialLayout.pageInset)
            .padding(.bottom, 32)
        }
        .background(Theme.atlantic)
    }

    @ViewBuilder
    private var systemItems: some View {
        ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: item.symbol)
                    .font(.title2)
                    .foregroundStyle(index == 1 ? Theme.weatheredGold : Theme.moss)
                Text(item.title)
                    .font(.headline)
                    .foregroundStyle(Theme.salt)
                Text(item.detail)
                    .font(.subheadline)
                    .foregroundStyle(Theme.salt.opacity(0.72))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
        }
    }
}

// MARK: - Language and relationships

private extension CountyNarrativePage {
    var languageField: some View {
        VStack(alignment: .leading, spacing: 32) {
            EditorialSectionHeader(context: page.context, title: page.title, accent: Theme.lichen)

            VStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    VStack(alignment: .leading, spacing: 4) {
                        SpokenWordRow(irish: item.title, meaning: item.detail)
                        if let word = pack.targetWords.first(where: {
                            $0.ga.caseInsensitiveCompare(item.title) == .orderedSame
                        }) {
                            SoundLensDisclosure(word: word)
                        }
                    }
                    .padding(.vertical, 8)
                    if index < items.count - 1 { EditorialRule() }
                }
            }
            .accessibilityElement(children: .contain)

            NarrativeProse(page: page, detailStyle: .limit)
            evidence("Inspect the relationships named in the record")
        }
        .padding(.horizontal, EditorialLayout.pageInset)
        .padding(.top, 40)
    }
}

private extension CountyNarrativePage {
    var relationshipField: some View {
        VStack(alignment: .leading, spacing: 32) {
            EditorialSectionHeader(context: page.context, title: page.title, accent: Theme.moss)

            VStack(spacing: 20) {
                Text("Authority reaches beyond one person")
                    .font(.tideSection)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)

                HStack(alignment: .top, spacing: 8) {
                    ForEach(items) { item in
                        VStack(spacing: 8) {
                            Image(systemName: item.symbol)
                                .font(.title3)
                                .foregroundStyle(Theme.moss)
                                .frame(width: 44, height: 44)
                            Text(item.title).font(.headline).foregroundStyle(Theme.ink)
                            Text(item.detail)
                                .font(.caption)
                                .foregroundStyle(Theme.inkSoft)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .padding(.vertical, 24)
            .background(Theme.sunk)
            .accessibilityElement(children: .contain)

            NarrativeProse(page: page, detailStyle: .limit)
            evidence("Open the family evidence")
        }
        .padding(.horizontal, EditorialLayout.pageInset)
        .padding(.top, 40)
    }
}

// MARK: - Record and evidence boundary

private struct GrainneManuscript: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    let page: CountyStoryPage
    let onOpenEvidence: () -> Void
    let onReveal: () -> Void
    @State private var revealed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: toggle) {
                GeometryReader { geo in
                    let width = geo.size.width
                    let height = geo.size.height
                    let pageWidth = width * (revealed ? 2.6 : 0.82)
                    Image("SP63170F201")
                        .resizable().scaledToFit()
                        .frame(width: pageWidth)
                        .fixedSize(horizontal: false, vertical: true)
                        .overlay(alignment: .topLeading) {
                            if revealed {
                                Rectangle().fill(Color.yellow.opacity(0.38)).blendMode(.multiply)
                                    .frame(width: pageWidth * 0.19, height: pageWidth * 0.063)
                                    .offset(x: pageWidth * 0.638, y: pageWidth * 0.042)
                            }
                        }
                        .rotationEffect(.degrees(revealed ? 0 : -5))
                        .shadow(color: .black.opacity(0.35), radius: 14, y: 6)
                        .offset(x: width * (revealed ? -1.6 : 0.11), y: revealed ? 0 : 26)
                        .frame(width: width, height: height, alignment: .topLeading)
                }
                .aspectRatio(revealed ? 2.35 : 1.65, contentMode: .fit)
                .background(Color(light: 0x692F2B, dark: 0x3C191B))
                .clipped()
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(revealed ? "Gráinne’s name highlighted on the July questions" : "First page of the July 1593 questions")
            .accessibilityHint(revealed ? "Show the whole heading" : "Enlarge her name")
            .accessibilityIdentifier("county-visual-\(page.id)")

            VStack(alignment: .leading, spacing: 14) {
                Text(page.visualCaption ?? "").font(.footnote).foregroundStyle(Theme.inkSoft)
                Text(page.title)
                    .font(.tideDisplay)
                    .accessibilityAddTraits(.isHeader)
                Button(revealed ? "Show the page" : "Reveal her name", action: toggle)
                    .font(.headline).foregroundStyle(Theme.rust).frame(minHeight: 44)
                if revealed {
                    Text("The clerk wrote “Grany Nimaly” here (“Grany Ne Malley” in 1890). In Irish, Gráinne Ní Mháille.")
                    OpeningSound(irish: "Gráinne Ní Mháille", english: nil, tint: Theme.rust)
                }
                NarrativeProse(page: page)
                EvidenceTextLink(title: "About the July questions", certainty: .recorded, action: onOpenEvidence)
            }
            .foregroundStyle(Theme.ink)
            .padding(EditorialLayout.pageInset)
        }
    }

    private func toggle() {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.32)) { revealed.toggle() }
        // At larger text sizes the reader may have scrolled past the image.
        if revealed {
            atlas.progress.storyFoundName = true
            atlas.markEvidenceInspected("source.sp63-170")
            onReveal()
        }
    }
}

private extension CountyNarrativePage {
    var archive: some View {
        VStack(alignment: .leading, spacing: 0) {
            Group {
                if dynamicTypeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 20) {
                        archiveImage(width: nil, height: 250)
                        archiveStatement
                    }
                } else {
                    HStack(alignment: .bottom, spacing: 16) {
                        archiveImage(width: 150, height: 220)
                        archiveStatement
                    }
                }
            }
            .padding(.horizontal, EditorialLayout.pageInset)
            .padding(.top, 24)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.atlantic)

            Text(page.visualCaption ?? "Archival source")
                .font(.caption)
                .foregroundStyle(Theme.inkSoft)
                .padding(.horizontal, EditorialLayout.pageInset)
                .padding(.vertical, 8)

            VStack(alignment: .leading, spacing: 28) {
                EditorialSectionHeader(context: page.context, title: page.title, accent: Theme.lichen)
                NarrativeProse(page: page, detailStyle: .limit)
                evidence("Open this source and its limits")
            }
            .padding(.horizontal, EditorialLayout.pageInset)
            .padding(.top, 24)
        }
    }

    private var archiveStatement: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("1593")
                .font(.system(.largeTitle, design: .serif, weight: .semibold))
                .foregroundStyle(Theme.weatheredGold)
            Text("Questions shape what the record allows us to see.")
                .font(.system(.title3, design: .serif))
                .foregroundStyle(Theme.salt)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func archiveImage(width: CGFloat?, height: CGFloat) -> some View {
        Group {
            if let visual {
                CountyVisualMedia(visual: visual)
                    .aspectRatio(contentMode: width == nil ? .fit : .fill)
            } else {
                Theme.sunk
            }
        }
        .frame(width: width, height: height)
        .frame(maxWidth: width == nil ? .infinity : nil)
        .clipped()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(page.visualCaption ?? "Archival source")
        .accessibilityIdentifier("county-visual-\(page.id)")
    }
}

extension EnvironmentValues {
    @Entry var coastNamespace: Namespace.ID? = nil
}

struct CountyVisualMedia: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    let visual: CountyVisual
    var paused = false

    var body: some View {
        switch visual {
        case .image(let name):
            StoryArtImage(name: name)
        case .video(let name, let fallbackImageName):
            ZStack {
                StoryArtImage(name: fallbackImageName)
                if !reduceMotion, let url = Self.videoURL(named: name) {
                    LoopingVideoSurface(
                        url: url,
                        isPlaying: !paused && scenePhase == .active
                    )
                }
            }
        }
    }

    private static func videoURL(named name: String) -> URL? {
        Bundle.main.url(forResource: name, withExtension: "mp4", subdirectory: "video")
            ?? Bundle.main.url(forResource: name, withExtension: "mp4")
    }
}

private struct LoopingVideoSurface: UIViewRepresentable {
    let url: URL
    let isPlaying: Bool

    func makeUIView(context: Context) -> LoopingVideoUIView {
        let view = LoopingVideoUIView()
        view.configure(url: url)
        view.setPlaying(isPlaying)
        return view
    }

    func updateUIView(_ uiView: LoopingVideoUIView, context: Context) {
        uiView.configure(url: url)
        uiView.setPlaying(isPlaying)
    }

    static func dismantleUIView(_ uiView: LoopingVideoUIView, coordinator: ()) {
        uiView.stop()
    }
}

private final class LoopingVideoUIView: UIView {
    private let playerLayer = AVPlayerLayer()
    private var player: AVQueuePlayer?
    private var looper: AVPlayerLooper?
    private var currentURL: URL?
    private var statusObservation: NSKeyValueObservation?

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        playerLayer.videoGravity = .resizeAspectFill
        layer.addSublayer(playerLayer)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        playerLayer.frame = bounds
    }

    func configure(url: URL) {
        guard currentURL != url else { return }
        stop()
        currentURL = url
        let queue = AVQueuePlayer()
        queue.isMuted = true
        queue.actionAtItemEnd = .none
        let item = AVPlayerItem(url: url)
        looper = AVPlayerLooper(player: queue, templateItem: item)
        playerLayer.isHidden = true
        statusObservation = queue.observe(\.status, options: [.initial, .new]) {
            [weak self] player, _ in
            DispatchQueue.main.async {
                self?.playerLayer.isHidden = player.status != .readyToPlay
            }
        }
        player = queue
        playerLayer.player = queue
    }

    func setPlaying(_ shouldPlay: Bool) {
        if shouldPlay {
            player?.play()
        } else {
            player?.pause()
        }
    }

    func stop() {
        player?.pause()
        player?.removeAllItems()
        playerLayer.player = nil
        playerLayer.isHidden = true
        statusObservation?.invalidate()
        statusObservation = nil
        looper = nil
        player = nil
        currentURL = nil
    }
}

private extension CountyNarrativePage {
    var evidenceBoundary: some View {
        VStack(alignment: .leading, spacing: 32) {
            heading(Theme.rust)

            NarrativeProse(page: page)

            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: 1) { boundaryItems }
            } else {
                HStack(alignment: .top, spacing: 1) { boundaryItems }
            }

            evidence("Inspect the line between evidence and inference")
        }
        .padding(.horizontal, EditorialLayout.pageInset)
        .padding(.top, 40)
    }

    @ViewBuilder
    private var boundaryItems: some View {
        ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: item.symbol)
                    .font(.title2)
                    .foregroundStyle(index == 0 ? Theme.moss : Theme.rust)
                Text(item.title).font(.headline).foregroundStyle(Theme.ink)
                Text(item.detail).font(.body).foregroundStyle(Theme.inkSoft)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .background(index == 0 ? Theme.mossTint : Theme.sunk)
            .accessibilityElement(children: .combine)
        }
    }
}

// MARK: - Pressure and consequence

private extension CountyNarrativePage {
    var pressureField: some View {
        VStack(alignment: .leading, spacing: 0) {
            heading(Theme.rust, ink: Theme.salt)
            .padding(.horizontal, EditorialLayout.pageInset)
            .padding(.top, 36)
            .padding(.bottom, 28)

            VStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    HStack(alignment: .top, spacing: 16) {
                        Text("0\(index + 1)")
                            .font(.caption.monospacedDigit().weight(.semibold))
                            .foregroundStyle(Theme.rust)
                            .frame(width: 28, alignment: .leading)
                        Image(systemName: item.symbol)
                            .font(.headline)
                            .foregroundStyle(Theme.weatheredGold)
                            .frame(width: 28)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.title).font(.headline).foregroundStyle(Theme.salt)
                            Text(item.detail).font(.body).foregroundStyle(Theme.salt.opacity(0.72))
                        }
                    }
                    .padding(.vertical, 16)
                    if index < items.count - 1 {
                        Rectangle().fill(Theme.storm).frame(height: 1)
                    }
                }
            }
            .padding(.horizontal, EditorialLayout.pageInset)

            VStack(alignment: .leading, spacing: 24) {
                NarrativeProse(page: page, inverted: true, detailStyle: .turn)
                evidence("Inspect the pressure named in the record", inverted: true)
            }
            .padding(.horizontal, EditorialLayout.pageInset)
            .padding(.top, 32)
            .padding(.bottom, 36)
        }
        .background(Theme.atlantic)
    }
}

private extension CountyNarrativePage {
    var closingQuestion: some View {
        VStack(alignment: .leading, spacing: 48) {
            heading(Theme.moss)

            Text(page.body)
                .font(.system(.title2, design: .serif))
                .foregroundStyle(Theme.ink)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)

            if let detail = page.detail {
                VStack(alignment: .leading, spacing: 16) {
                    Image(systemName: "questionmark")
                        .font(.title)
                        .foregroundStyle(Theme.weatheredGold)
                    Text(detail)
                        .font(.system(.title, design: .serif, weight: .semibold))
                        .foregroundStyle(Theme.salt)
                        .lineSpacing(6)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 32)
                .background(Theme.atlantic)
            }

            evidence("Return to the evidence behind the stakes")
        }
        .padding(.horizontal, EditorialLayout.pageInset)
        .padding(.top, 48)
    }
}

private extension CountyNarrativePage {
    var editorial: some View {
        VStack(alignment: .leading, spacing: 32) {
            EditorialScreenHeader(context: page.context, title: page.title, detail: nil, accent: Theme.moss)
            NarrativeProse(page: page)
            evidence("Inspect the supporting record")
        }
        .padding(.horizontal, EditorialLayout.pageInset)
        .padding(.top, 40)
    }
}

// MARK: - Shared reading primitives

private enum NarrativeDetailStyle {
    case quiet
    case turn
    case limit
}

private struct NarrativeProse: View {
    let page: CountyStoryPage
    var inverted = false
    var detailStyle: NarrativeDetailStyle = .quiet

    var body: some View {
        VStack(alignment: .leading, spacing: detailStyle == .quiet ? 20 : 24) {
            Text(page.body)
                .font(.system(.title3, design: .serif))
                .foregroundStyle(inverted ? Theme.salt : Theme.ink)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)

            if let detail = page.detail, !detail.isEmpty {
                detailView(detail)
            }
        }
    }

    @ViewBuilder
    private func detailView(_ detail: String) -> some View {
        switch detailStyle {
        case .quiet:
            Text(detail)
                .font(.body)
                .foregroundStyle(inverted ? Theme.salt.opacity(0.72) : Theme.inkSoft)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        case .turn:
            VStack(alignment: .leading, spacing: 12) {
                Rectangle()
                    .fill(inverted ? Theme.weatheredGold : Theme.moss)
                    .frame(width: 48, height: 2)
                    .accessibilityHidden(true)
                Text(detail)
                    .font(.system(.title3, design: .serif, weight: .semibold))
                    .foregroundStyle(inverted ? Theme.salt : Theme.ink)
                    .lineSpacing(5)
            }
        case .limit:
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "info.circle")
                    .font(.headline)
                    .foregroundStyle(inverted ? Theme.weatheredGold : Theme.lichen)
                    .frame(width: 28, height: 28)
                Text(detail)
                    .font(.body)
                    .foregroundStyle(inverted ? Theme.salt.opacity(0.78) : Theme.inkSoft)
                    .lineSpacing(4)
            }
            .accessibilityElement(children: .combine)
        }
    }
}

struct EvidenceTextLink: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let title: String
    var certainty: HistoricalCertainty? = nil
    var inverted = false
    let action: () -> Void

    private var iconName: String {
        certainty?.symbolName ?? "doc.text.magnifyingglass"
    }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 6) {
                if let certainty, certainty.requiresPersistentLabel {
                    EvidenceBoundaryTag(certainty: certainty)
                }
                HStack(spacing: 10) {
                    if !dynamicTypeSize.isAccessibilitySize {
                        Image(systemName: iconName)
                            .frame(minWidth: 28, minHeight: 28)
                            .accessibilityHidden(true)
                    }
                    Text(title)
                        .font(.headline)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                }
            }
            .foregroundStyle(inverted ? Theme.salt : Theme.moss)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityValue(certainty?.shortLabel ?? "")
        .accessibilityHint("Opens the source, claim status and evidence limit without losing this page")
    }
}
