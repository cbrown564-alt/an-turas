import SwiftUI

// MARK: - Mayo editorial dossier

struct MayoDossierView: View {
    @Environment(\.journeyNamespace) private var journey
    let onMeetGrainne: () -> Void
    let onBegin: () -> Void
    let onFieldNote: () -> Void
    let onOpenEvidence: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                MayoDossierHero()

                Label("Clew Bay · Generated illustration", systemImage: "photo")
                    .font(.caption)
                    .foregroundStyle(Theme.inkFaint)
                    .padding(.horizontal, EditorialLayout.pageInset)
                    .padding(.top, 10)

                VStack(alignment: .leading, spacing: 24) {
                    Label("A Mayo leader · a family in danger · a case carried to London", systemImage: "doc.text")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Theme.inkFaint)

                    Button(action: onMeetGrainne) {
                        HStack(alignment: .center, spacing: 16) {
                            headlinePersonText
                            Spacer(minLength: 0)
                            Image(systemName: "chevron.right")
                                .foregroundStyle(Theme.atlasGreen)
                                .frame(minWidth: 44, minHeight: 44)
                        }
                        .padding(.vertical, 18)
                        .contentShape(Rectangle())
                        .overlay(alignment: .top) { EditorialRule() }
                        .overlay(alignment: .bottom) { EditorialRule() }
                    }
                    .buttonStyle(CarvePress())
                    .atlasSource(.person, in: journey)

                    EditorialSectionHeader(
                        context: "July 1593",
                        title: "What did Gráinne actually ask for?",
                        detail: "Gráinne asked the queen for enough to live on. At Rockfleet, her livelihood depended on land and sea."
                    )

                    SourceFooter(
                        source: "The National Archives · SP 63/170, f. 204 · Petition, July 1593",
                        onOpen: onOpenEvidence
                    )

                    EditorialRule()
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Irish at Rockfleet")
                            .font(.tideSection)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        SpokenWordRow(irish: "caisleán", meaning: "castle")
                        SpokenWordRow(irish: "teaghlach", meaning: "family / household")
                    }

                    PrimaryButton(title: "Open the Rockfleet chapter", fullWidth: true, action: onBegin)
                        .atlasSource(.chapter(RockfleetMemory.packID), in: journey)
                    routeSection

                    AtlasRule()

                    VStack(alignment: .leading, spacing: 12) {
                        EditorialContextLabel(text: "Another Mayo encounter")
                        Button(action: onFieldNote) {
                            HStack(spacing: 13) {
                                Image(systemName: "line.3.horizontal.decrease")
                                    .font(.system(size: 24, weight: .light))
                                    .foregroundStyle(Theme.inkFaint)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("Breastagh · a damaged name")
                                        .font(.system(.headline, design: .serif))
                                        .foregroundStyle(Theme.ink)
                                    Text("A short field note. Reconstruction is entered through a visible boundary and earns no county completion.")
                                        .font(.caption)
                                        .foregroundStyle(Theme.ink)
                                        .lineSpacing(3)
                                }
                                Spacer()
                                CertaintyPill(certainty: .reconstruction)
                            }
                        }
                        .buttonStyle(CarvePress())
                    }
                }
                .padding(.horizontal, EditorialLayout.pageInset)
                .padding(.top, 22)
                .padding(.bottom, 36)
            }
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("Mayo dossier")
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(Theme.bg, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var headlinePersonText: some View {
        EditorialSectionHeader(
            context: "Her story",
            title: "Gráinne Ní Mháille",
            detail: "A Mayo leader whose family, livelihood and authority were under pressure in 1593.",
            accent: Theme.atlasGreen
        )
    }

    private var routeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Eyebrow(text: "Places in Gráinne’s story")
            HStack(spacing: 0) {
                RoutePlace(name: "Oileán Chliara", en: "Clare Island", first: true)
                RouteLine()
                RoutePlace(name: "Cill Damhnait", en: "Kildavnet")
                RouteLine()
                RoutePlace(name: "Carraig an Chabhlaigh", en: "Rockfleet")
            }
            Text("These places feature in Gráinne’s story. Her exact route is unknown.")
                .font(.caption)
                .foregroundStyle(Theme.inkFaint)
                .lineSpacing(3)
        }
        .padding(15)
        .background(Theme.sunk)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Places in Gráinne’s story: Oileán Chliara, Clare Island; Cill Damhnait, Kildavnet; Carraig an Chabhlaigh, Rockfleet. Her exact route is unknown.")
    }
}

private struct MayoDossierHero: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// The image opening stays a light composition in both appearances. Using
    /// Theme.ink here made the text turn pale in Dark Mode over a pale cloud.
    private let imageInk = Color(light: 0x172019, dark: 0x172019)

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 0) {
                    coast(height: 230)
                    copy
                        .padding(.horizontal, EditorialLayout.pageInset)
                        .padding(.vertical, 20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.atlantic)
                }
            } else {
                ZStack(alignment: .topLeading) {
                    coast(height: 330)
                    LinearGradient(
                        colors: [Theme.salt.opacity(0.92), Theme.salt.opacity(0.48), .clear],
                        startPoint: .top,
                        endPoint: .center
                    )
                    copy
                        .padding(.horizontal, 24)
                        .padding(.top, 24)
                }
                .frame(height: 330)
            }
        }
        .clipped()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Mayo in Connacht. Maigh Eo means plain of the yew trees.")
    }

    private func coast(height: CGFloat) -> some View {
        GeometryReader { geometry in
            StoryArtImage(name: "grainne-clew-bay")
                .scaledToFill()
                .frame(width: geometry.size.width, height: height)
                .clipped()
        }
        .frame(height: height)
        .modifier(AtlasReveal(opening: .county("Mayo")))
    }

    private var copy: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("Connacht")
                .font(.caption.weight(.semibold))
                .kerning(1.05)
            Text("Mayo")
                .font(.tideDisplay)
            Text("Maigh Eo · ‘plain of the yew trees’")
                .font(.body)
        }
        .foregroundStyle(dynamicTypeSize.isAccessibilitySize ? Theme.salt : imageInk)
    }
}

private struct RoutePlace: View {
    let name: String
    let en: String
    var first = false
    var body: some View {
        VStack(spacing: 5) {
            Circle().fill(first ? Theme.atlasGreen : Theme.atlasGold).frame(width: 9, height: 9)
            Text(name).font(.system(size: 10.5, weight: .semibold, design: .serif)).foregroundStyle(Theme.ink).lineLimit(1).minimumScaleFactor(0.7)
            Text(en).font(.system(size: 8.5)).foregroundStyle(Theme.inkFaint)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct RouteLine: View {
    var body: some View {
        Rectangle().fill(Theme.atlasGold.opacity(0.6)).frame(width: 24, height: 1).offset(y: -18)
    }
}

// MARK: - Person layer

struct GrainnePersonView: View {
    @Environment(\.journeyNamespace) private var journey
    let onBegin: () -> Void
    let onOpenEvidence: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                GrainnePersonHero()

                Text("Imagined portrait · Generated editorial illustration; no portrait from life is known")
                    .font(.caption)
                    .foregroundStyle(Theme.inkFaint)
                    .padding(.horizontal, 20)
                    .padding(.top, 10)

                VStack(alignment: .leading, spacing: 32) {
                    AtlasAudioLine(ga: "Gráinne Ní Mháille", en: "A Connacht Irish name form", sound: "grawn-ya nee wawl-ya")

                    recordSection
                    placesSection
                    afterlifeSection

                    SourceFooter(source: "The National Archives · SP 63/170 · July 1593", onOpen: onOpenEvidence)
                    PrimaryButton(title: "Enter the 1593 story", fullWidth: true, action: onBegin)
                        .atlasSource(.biography, in: journey)
                }
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, 36)
            }
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("Gráinne Ní Mháille")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var recordSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            PersonSectionHeading(context: "The 1593 record", title: "What survives", color: Theme.atlasGreen)
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: "doc.text")
                    .font(.title3)
                    .foregroundStyle(Theme.atlasGreen)
                    .frame(width: 28)
                Text("Her boats, followers, lands and family formed one source of power. In 1593, the papers show what was at stake when that whole household came under pressure.")
                    .font(.system(.body, design: .serif))
                    .foregroundStyle(Theme.ink)
                    .lineSpacing(4)
            }
        }
        .padding(.vertical, 18)
        .overlay(alignment: .top) { Divider().overlay(Theme.line) }
        .overlay(alignment: .bottom) { Divider().overlay(Theme.line) }
    }

    private var placesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            PersonSectionHeading(context: "Mayo and the state", title: "Places and consequences", color: Theme.moss)
            VStack(alignment: .leading, spacing: 14) {
                PersonLink(icon: "water.waves", title: "Clew Bay and Clare Island", detail: "The geography that makes the story a Mayo story.")
                PersonLink(icon: "person.2", title: "Her family", detail: "The 1593 record concerns more than one individual and makes family power part of the question.")
                PersonLink(icon: "building.columns", title: "The English state", detail: "The record survives because her demands entered an administrative system.")
            }
        }
    }

    private var afterlifeSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            PersonSectionHeading(context: "Evidence and memory", title: "Record and afterlife", color: Theme.rust)
            ClaimBoundary(
                certainty: .recorded,
                text: "The 1593 record names Gráinne and members of her family."
            )
            ClaimBoundary(
                certainty: .afterlife,
                text: "Later stories remember a refusal to bow to Elizabeth I."
            )
            ClaimBoundary(
                certainty: .unknown,
                text: "The meeting language and the hair-cutting origin story are not established by this record."
            )
            Text("The source guide keeps those different kinds of claim apart.")
                .font(.caption)
                .foregroundStyle(Theme.inkSoft)
            Button(action: onOpenEvidence) {
                Label("Open the 1593 source guide", systemImage: "building.columns")
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(Theme.rust)
                    .frame(minHeight: 44)
            }
            .buttonStyle(CarvePress())
        }
        .padding(18)
        .background(Theme.rustTint)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

private struct GrainnePersonHero: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 0) {
                    portrait(height: 250)
                    identity
                        .padding(.horizontal, 20)
                        .padding(.vertical, 20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.atlantic)
                }
            } else {
                ZStack(alignment: .topTrailing) {
                    portrait(height: 340)
                    LinearGradient(
                        colors: [.clear, Theme.atlantic.opacity(0.55), Theme.atlantic.opacity(0.94)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    identity
                        .frame(maxWidth: 205, alignment: .leading)
                        .padding(.horizontal, 22)
                        .padding(.top, 26)
                }
                .frame(height: 340)
            }
        }
        .clipped()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Gráinne Ní Mháille, also known as Grace O’Malley, circa 1530 to circa 1603. Interpretive generated portrait; no historical portrait from life is known.")
    }

    private func portrait(height: CGFloat) -> some View {
        GeometryReader { geometry in
            StoryArtImage(name: "grainne-crossing")
                .scaledToFill()
                .frame(width: geometry.size.width, height: height)
                .clipped()
        }
        .frame(height: height)
    }

    private var identity: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("PERSON · MAYO · 16TH CENTURY")
                .font(.caption.weight(.semibold))
                .kerning(1.15)
                .foregroundStyle(Theme.salt)
            Text("Gráinne Ní Mháille")
                .font(.tideDisplay)
                .foregroundStyle(Theme.salt)
                .fixedSize(horizontal: false, vertical: true)
            Text("Grace O’Malley")
                .font(.system(.body, design: .serif))
                .foregroundStyle(Theme.salt)
            Text("c. 1530 – c. 1603")
                .font(.caption.monospaced().weight(.medium))
                .foregroundStyle(Theme.salt)
        }
    }
}

private struct PersonSectionHeading: View {
    let context: String
    let title: String
    let color: Color

    var body: some View {
        EditorialSectionHeader(context: context, title: title, accent: color)
    }
}

private struct PersonLink: View {
    let icon: String
    let title: String
    let detail: String
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon).foregroundStyle(Theme.moss).frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(.headline, design: .serif)).foregroundStyle(Theme.ink)
                Text(detail).font(.subheadline).foregroundStyle(Theme.inkSoft).lineSpacing(3)
            }
        }
        .frame(minHeight: 44, alignment: .top)
    }
}

private struct ClaimBoundary: View {
    let certainty: HistoricalCertainty
    let text: String
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if certainty.requiresPersistentLabel {
                EvidenceBoundaryTag(certainty: certainty)
            }
            HStack(alignment: .top, spacing: 8) {
                if !certainty.requiresPersistentLabel {
                    Image(systemName: certainty.symbolName)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(certainty.tintColor)
                        .padding(.top, 3)
                        .accessibilityHidden(true)
                }
                Text(text)
                    .font(.system(.body, design: .serif))
                    .foregroundStyle(Theme.ink)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

private struct OutcomeRow: View {
    let icon: String
    let title: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Theme.moss)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 3) {
                Text(title.uppercased())
                    .font(.caption2.weight(.bold))
                    .kerning(1.1)
                    .foregroundStyle(Theme.inkFaint)
                Text(text)
                    .font(.system(.callout, design: .serif))
                    .foregroundStyle(Theme.ink)
                    .lineSpacing(3)
            }
        }
    }
}

struct PetitionEvidenceView: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    @State private var highlightName = true
    @State private var inspecting = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("The July 1593 questions and answers")
                    .font(.tideTitle)
                    .accessibilityAddTraits(.isHeader)
                Text("Gráinne’s name appears at the top of this page. Lord Burghley sent eighteen written questions: articles 1 to 16 fill this first sheet (f. 201), articles 17 and 18 continue overleaf, and her three-page answer set survives separately with Burghley’s marginal notes (f. 202+).")
                    .lineSpacing(3)
                Button { inspecting = true } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        TNAInterrogatoryFolio(highlightName: highlightName)
                        Label("Enlarge the manuscript", systemImage: "plus.magnifyingglass")
                            .font(.headline).foregroundStyle(Theme.moss)
                            .frame(minHeight: 44)
                    }
                    .multilineTextAlignment(.leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Enlarge the manuscript")
                .accessibilityHint("Opens the first page of the July questions for closer reading.")
                Toggle("Highlight Gráinne’s name", isOn: $highlightName)
                    .frame(minHeight: 44)
                    .tint(Theme.moss)
                Text("On the manuscript leaf itself, the clerk wrote the compact heading “To be answered by Grany Nimaly”. The 1890 printed calendar of state papers renders her name as “Grany Ne Malley” (and “Grany Ne Maelly” above her answers). In Irish, she is Gráinne Ní Mháille.")
                    .lineSpacing(3)
                EditorialRule()
                Text("What do her answers tell us?")
                    .font(.tideSection)
                    .accessibilityAddTraits(.isHeader)
                Text("Gráinne names her father Dubhdara of Upper Umhaill, her marriages to Dónal an Chogaidh Ó Flaithbheartaigh (‘Donall Ichoggy’) and Risdeárd an Iarainn Bourke, her sons, and how she dwelt at Carrigahowley (Rockfleet) after giving over her former ‘trade of maintenance by sea and land’. We can trace political kinship and pressure, not an unrecorded private evening inside Rockfleet.")
                    .lineSpacing(3)
                DisclosureGroup {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("• SP 63/170, f. 204 (July 1593 petition): asks Elizabeth I for reasonable maintenance, offers land surrender-and-regrant, and seeks leave to fight the Queen’s enemies ‘with sword and fire’.")
                        Text("• SP 63/170, f. 201 & f. 202+ (July 1593 interrogatory & answers): the eighteen questions shown here and her three-page reply annotated by Burghley.")
                        Text("• Cecil Papers / NLI MS_UR_010761 (6 September 1593 draft to Bingham): orders her imprisoned son Tibbott Burk and brother Donell O’Piper (Donal na Píopa) dismissed on bonds, notes Sir Murrough O’Flaherty was free, and directs maintenance from her sons’ estates.")
                    }
                    .font(.subheadline)
                    .foregroundStyle(Theme.ink)
                    .padding(.vertical, 8)
                } label: {
                    Text("The three 1593 records").font(.headline)
                        .frame(minHeight: 44, alignment: .leading)
                }
                .tint(Theme.moss)
                DisclosureGroup {
                    Text("The nickname “pirate queen” comes from modern popular reception, not sixteenth-century Irish or Tudor titles. Period English officials called her a ‘most famous feminine sea captain’ (Sidney, 1582/3 memoir) or, in hostile letters, ‘nurse to all rebellions’ (Bingham, 1593).")
                        .foregroundStyle(Theme.ink)
                        .padding(.vertical, 8)
                } label: {
                    Text("Why “pirate queen”?").font(.headline)
                        .frame(minHeight: 44, alignment: .leading)
                }
                .tint(Theme.moss)
                EditorialRule()
                Text("The National Archives, Kew\nSP 63/170, f. 201 (questions 1–16 of 18), f. 202+ (answers with Burghley’s notes), and f. 204 (July petition)\nImage of f. 201 · Crown copyright · Educational use only")
                    .font(.subheadline).foregroundStyle(Theme.inkSoft)
                    .lineSpacing(3)
            }
            .foregroundStyle(Theme.ink)
            .padding(EditorialLayout.pageInset)
            .frame(maxWidth: EditorialLayout.readingWidth)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("Source guide")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $inspecting) {
            PetitionInspectionPanel(highlightName: highlightName)
        }
        .onAppear {
            atlas.progress.evidenceInspected = true
            atlas.markEvidenceInspected("source.sp63-170")
        }
    }
}

private struct PetitionInspectionPanel: View {
    let highlightName: Bool
    @Environment(\.dismiss) private var dismiss
    @State private var zoom = 1.5
    @State private var pinchBase: Double? = nil

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                ScrollView([.horizontal, .vertical]) {
                    TNAInterrogatoryFolio(highlightName: highlightName)
                        .frame(width: geo.size.width * zoom)
                }
                .defaultScrollAnchor(highlightName ? UnitPoint(x: 0.74, y: 0) : .topLeading)
                .simultaneousGesture(
                    MagnifyGesture()
                        .onChanged { value in
                            let start = pinchBase ?? zoom
                            pinchBase = start
                            zoom = min(3.0, max(1.0, (start * value.magnification * 4).rounded() / 4))
                        }
                        .onEnded { _ in pinchBase = nil }
                )
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 4) {
                    HStack(spacing: 12) {
                        Button { zoom = max(1, zoom - 0.25) } label: {
                            Image(systemName: "minus.magnifyingglass")
                                .frame(width: 48, height: 48).contentShape(Rectangle())
                        }
                        .accessibilityLabel("Zoom out")
                        .disabled(zoom <= 1)
                        Text(zoom.formatted(.percent))
                            .font(.headline.monospacedDigit())
                            .accessibilityLabel("Manuscript zoom")
                            .accessibilityValue(zoom.formatted(.percent))
                        Button { zoom = min(3, zoom + 0.25) } label: {
                            Image(systemName: "plus.magnifyingglass")
                                .frame(width: 48, height: 48).contentShape(Rectangle())
                        }
                        .accessibilityLabel("Zoom in")
                        .disabled(zoom >= 3)
                    }
                    Text("The National Archives, Kew · SP 63/170, f. 201 · Crown copyright · Educational use")
                        .font(.caption2)
                        .foregroundStyle(Theme.inkSoft)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .padding(.horizontal, EditorialLayout.pageInset)
                .background(Theme.bg)
                .tint(Theme.moss)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("July 1593")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Done") { dismiss() } }
        }
    }
}

// MARK: - Breastagh field note and reconstruction boundary

struct BreastaghFieldNoteView: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    @State private var stage = 0
    @State private var traced = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if stage == 0 { fieldNoteEntry }
                else if stage == 1 { evidenceStage }
                else if stage == 2 { reconstructionStage }
                else { fieldNoteExit }
            }
            .padding(20)
            .padding(.bottom, 36)
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .background(stage == 2 ? Theme.sunk.ignoresSafeArea() : Theme.bg.ignoresSafeArea())
        .navigationTitle("Breastagh field note")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var fieldNoteEntry: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                EvidenceBoundaryTag(certainty: .reconstruction)
                Spacer()
                Text("FIELD NOTE · 4 MIN")
                    .font(.caption2.weight(.bold))
                    .kerning(1.1)
                    .foregroundStyle(Theme.inkFaint)
            }
            AtlasScreenHeader("BREASTAGH · MAYO", "A name survives. A life does not.", detail: "This short encounter is about the limit itself: how much can one damaged Ogham inscription (CIIC 010) tell us?")
            StoneInscriptionView(progress: 1).frame(height: 330)
            AtlasCard(accent: Theme.inkFaint) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Before you enter")
                        .font(.system(.title3, design: .serif, weight: .semibold))
                    Text("Clocha Oghaim Bhréisteach (National Monument 415, RMP MA015-018001-) and its damaged scholarly transliteration belong to the evidence register. Any carving gesture, voice, or motive belongs to reconstruction.")
                        .font(.system(.callout, design: .serif))
                        .foregroundStyle(Theme.inkSoft)
                        .lineSpacing(4)
                    Text("This field note does not complete Mayo and contains no assessed invented facts.")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.rust)
                }
            }
            PrimaryButton(title: "Show me the evidence first", fullWidth: true) { withAnimation(Motion.settle) { stage = 1 } }
        }
    }

    private var evidenceStage: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text("EVIDENCE REGISTER · CIIC 010")
                    .font(.caption2.weight(.bold))
                    .kerning(1.1)
                    .foregroundStyle(Theme.lichen)
                Spacer()
            }
            AtlasScreenHeader("WHAT THE STONE CAN SAY", "Marks, damage, place.", detail: "Trace from the base upward — the direction in which Ogham is read along the stone arris.")
            StoneInscriptionView(progress: traced ? 1 : 0.35)
                .frame(height: 390)
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 8).onChanged { value in
                    if value.translation.height < -80, !traced { traced = true; Haptics.tick() }
                })
            HStack {
                Text(traced ? "The groove is under your hand. Weathered gaps remain bracketed; missing notches are not silently repaired." : "Drag upward along the stemline, or use the trace button.")
                    .font(.system(.subheadline, design: .serif).weight(.semibold))
                    .foregroundStyle(traced ? Theme.moss : Theme.inkSoft)
                Spacer(minLength: 8)
                if !traced {
                    Button("Trace the stemline") {
                        traced = true
                        Haptics.tick()
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.moss)
                    .frame(minHeight: 44)
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("Conventional incomplete transliteration (TITUS Ogamica 010)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.lichen)
                Text("[…MAQ?]I CORRBRI MAQI AMMLLO[NG]ITT")
                    .font(.system(.footnote, design: .monospaced).weight(.semibold))
                    .foregroundStyle(Theme.ink)
                Text("Formulaic Primitive Irish kinship naming (‘…son of Corrbri, son of Ammllongitt’); weathered characters remain uncertain and do not date the carving or identify known biographies.")
                    .font(.caption)
                    .foregroundStyle(Theme.inkSoft)
            }
            .padding(12)
            .background(Theme.sunk)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 9) {
                EvidenceFact(certainty: .recorded, text: "Breastagh is recorded in state guardianship as National Monument 415 in Co. Mayo (Logainm: Clocha Oghaim Bhréisteach).")
                EvidenceFact(certainty: .supportedInterpretation, text: "Surviving notches preserve parts of a MAQI (‘son of’) naming formula, with weathered loss on damaged edges.")
                EvidenceFact(certainty: .unknown, text: "The date of carving, whether it marked a burial or boundary, and the lives of those named remain unknown.")
            }
            PrimaryButton(title: "Enter one possible reconstruction", fullWidth: true) { withAnimation(Motion.settle) { stage = 2 } }
        }
    }

    private var reconstructionStage: some View {
        VStack(alignment: .leading, spacing: 20) {
            ReconstructionGate(label: "ENTERING RECONSTRUCTION")
            AtlasScreenHeader("ONE POSSIBLE HAND", "Imagine the making, not a recovered scene.", detail: "A tool meets stone. Repetition, resistance and sound can be explored without inventing a named carver or a recorded conversation.")
            ZStack {
                StoneInscriptionView(progress: traced ? 1 : 0.55)
                VStack {
                    Spacer()
                    Button {
                        Haptics.chisel()
                    } label: {
                        Text("tap · pause · strike")
                            .font(.system(.callout, design: .serif).weight(.semibold))
                            .foregroundStyle(Theme.bg)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .frame(minHeight: 44)
                            .background(Theme.ink.opacity(0.84))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, 24)
                }
            }
            .frame(height: 360)
            .onTapGesture { Haptics.chisel() }
            Text("No person here is presented as historical. No reason for the inscription is supplied. The reconstruction is tactile, bounded and optional.")
                .font(.system(.subheadline, design: .serif))
                .foregroundStyle(Theme.inkSoft)
                .lineSpacing(4)
            ReconstructionGate(label: "LEAVING RECONSTRUCTION")
            PrimaryButton(title: "Return to what is known", fullWidth: true) {
                atlas.progress.fieldNoteVisited = true
                withAnimation(Motion.settle) { stage = 3 }
            }
        }
    }

    private var fieldNoteExit: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                EvidenceBoundaryTag(certainty: .reconstruction)
                Spacer()
                Text("FIELD NOTE COMPLETE · NO COUNTY PROGRESS")
                    .font(.caption2.weight(.bold))
                    .kerning(0.8)
                    .foregroundStyle(Theme.inkFaint)
            }
            AtlasScreenHeader("BACK IN THE FIELD", "The uncertainty is part of the object.", detail: "You handled a reconstruction of carving after first seeing the evidence boundary. Nothing imagined was promoted into the historical account.")
            StoneInscriptionView(progress: 1).frame(height: 330)
            VStack(alignment: .leading, spacing: 12) {
                OutcomeRow(icon: "doc.text", title: "Known", text: "National Monument 415 at Breastagh and damaged CIIC 010 Ogham notches.")
                OutcomeRow(icon: "questionmark.circle", title: "Unknown", text: "Carving date, exact monument function, or any recoverable biography.")
                OutcomeRow(icon: "hand.draw", title: "Reconstructed", text: "The feel and rhythm of a possible carving action.")
            }
            SourceFooter(source: "National Monuments Service · Monument 415 (RMP MA015-018001-), Breastagh · TITUS Ogamica, CIIC 010 · Logainm 114052.")
        }
    }
}

private struct ReconstructionGate: View {
    let label: String
    var body: some View {
        HStack(spacing: 10) {
            Rectangle().fill(Theme.inkFaint).frame(height: 1)
            Text(label)
                .font(.caption2.weight(.bold))
                .kerning(1.2)
                .foregroundStyle(Theme.inkFaint)
                .fixedSize()
            Rectangle().fill(Theme.inkFaint).frame(height: 1)
        }
        .padding(.vertical, 8)
    }
}

private struct EvidenceFact: View {
    let certainty: HistoricalCertainty
    let text: String
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if certainty.requiresPersistentLabel {
                EvidenceBoundaryTag(certainty: certainty)
            }
            HStack(alignment: .top, spacing: 10) {
                if !certainty.requiresPersistentLabel {
                    Image(systemName: certainty.symbolName)
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(certainty.tintColor)
                        .padding(.top, 2)
                        .accessibilityHidden(true)
                }
                Text(text)
                    .font(.system(.subheadline, design: .serif))
                    .foregroundStyle(Theme.ink)
                    .lineSpacing(3)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Explanatory arris diagram of CIIC 010 (`[...MAQ?]I CORRBRI`) using the Ogham
/// stroke grammar from `Ogham.swift`, leaving weathered lower notches visibly
/// broken/faded rather than repaired.
private struct StoneInscriptionView: View {
    let progress: CGFloat

    private static let sequence: [(char: Character, weathered: Bool)] = [
        ("m", true), ("a", true), ("q", true),
        ("i", false), ("c", false), ("o", false), ("r", false), ("b", false), ("r", false), ("i", false),
    ]

    var body: some View {
        Canvas { ctx, size in
            let stoneRect = CGRect(x: size.width * 0.23, y: size.height * 0.04, width: size.width * 0.54, height: size.height * 0.92)
            let stone = Path(roundedRect: stoneRect, cornerRadius: 18)
            ctx.fill(
                stone,
                with: .linearGradient(
                    Gradient(colors: [Theme.stone.opacity(0.82), Theme.inkSoft.opacity(0.55)]),
                    startPoint: stoneRect.origin,
                    endPoint: CGPoint(x: stoneRect.maxX, y: stoneRect.maxY)
                )
            )
            ctx.stroke(stone, with: .color(Theme.ink.opacity(0.25)), lineWidth: 1)

            let x = stoneRect.midX
            let bottom = stoneRect.maxY - 26
            let usableHeight = stoneRect.height - 64
            let top = bottom - usableHeight * progress
            var stem = Path()
            stem.move(to: CGPoint(x: x, y: bottom))
            stem.addLine(to: CGPoint(x: x, y: top))
            ctx.stroke(stem, with: .color(Theme.bg.opacity(0.75)), style: StrokeStyle(lineWidth: 2, lineCap: .round))

            let total = Self.sequence.count
            let visibleCount = max(1, Int((CGFloat(total) * progress).rounded(.up)))
            let step = usableHeight / CGFloat(total)

            for idx in 0..<min(visibleCount, total) {
                let entry = Self.sequence[idx]
                guard let glyph = Ogham.alphabet[entry.char] else { continue }
                let centerY = bottom - (CGFloat(idx) + 0.5) * step
                let strokeGap: CGFloat = 3.6
                let startY = centerY + CGFloat(glyph.strokes - 1) * strokeGap * 0.5
                let alpha: Double = entry.weathered ? 0.24 : 0.82

                for s in 0..<glyph.strokes {
                    let y = startY - CGFloat(s) * strokeGap
                    var mark = Path()
                    switch glyph.group {
                    case .right:
                        mark.move(to: CGPoint(x: x, y: y))
                        mark.addLine(to: CGPoint(x: x + 22, y: y))
                    case .left:
                        mark.move(to: CGPoint(x: x - 22, y: y))
                        mark.addLine(to: CGPoint(x: x, y: y))
                    case .across:
                        mark.move(to: CGPoint(x: x - 18, y: y + 5))
                        mark.addLine(to: CGPoint(x: x + 18, y: y - 5))
                    case .vowel:
                        mark.addEllipse(in: CGRect(x: x - 3.2, y: y - 1.5, width: 6.4, height: 3.0))
                    case .peith:
                        mark.move(to: CGPoint(x: x - 10, y: y - 4))
                        mark.addLine(to: CGPoint(x: x + 10, y: y + 4))
                    }
                    ctx.stroke(
                        mark,
                        with: .color(Theme.bg.opacity(alpha)),
                        style: StrokeStyle(
                            lineWidth: glyph.group == .vowel ? 2.4 : 1.9,
                            lineCap: .round,
                            dash: entry.weathered ? [3, 3] : []
                        )
                    )
                }
            }
        }
        .background(Theme.sunk)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(alignment: .topLeading) {
            Text("BREASTAGH · CIIC 010 EXPLANATORY DIAGRAM")
                .font(.caption2.weight(.bold))
                .kerning(1.0)
                .foregroundStyle(Theme.inkFaint)
                .padding(12)
        }
        .accessibilityLabel("Explanatory diagram of Breastagh Ogham inscription CIIC 010 showing weathered lower notches and surviving strokes read upward along the stemline.")
    }
}
