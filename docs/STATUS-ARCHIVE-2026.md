# STATUS Archive (July–December 2026)

*Archived verbatim from `STATUS.md` on 2026-12-19 to keep `STATUS.md` concise and contradiction-free. For current state and active work, see [`../STATUS.md`](../STATUS.md).*

---

# STATUS

*Project: An Turas (working title) — an iOS app for learning Irish through the real
stories and places of Ireland. Updated 2026-12-18.*

## Current priority: the opening experience

Refine the first five minutes, from Gráinne’s name to Mayo on the island
and the first Rockfleet interaction. Judge the work in the running app. Content production and corpus
selection are deferred while this bounded experience receives attention.

### Inside Rockfleet — 2026-12-18

The first listening exercise holds the last frame of the opening film while
the picture narrows. The progress point travels with the reader and fills
for exercises. A chapter menu jump or a resumed exercise uses its own art.

On the iPhone 18 Pro simulator, a focused build passed the forward and
backward reading test in dark mode and the learning path in light mode,
including a wrong answer, correction, return to the completed task and
entry into matching. The listening screen passed contrast, clipping and
hit region checks in both appearances after the page turn. At the largest
text size, scroll to Listen before choosing an answer. That sequence passed
with the usual motion and with the reduced-motion branch forced in a
separate test build.

The comparison clips, test logs and selected results from `tmp/page-turns/`
are in `tmp/brand-marks/page-turns/` under the same names. Open
`story.mp4` for both paths or `shore.gif` for the first turn.

### Island to Rockfleet — 2026-12-18

On iOS 18 and later, the dossier opens from a map label or site.
Back returns to that source. The county outline opens onto the landscape.
The Rockfleet chapter opens along the waterline. iOS 17 uses the standard
push with the illustration reveals. Reduce Motion skips the custom motion.

The iPhone 17 simulator comparison used a focused build with the app’s
artwork and story files. The island round trip through Gráinne’s portrait
and the first Rockfleet page passed, along with map filters and the light
and dark accessibility audit. A separate run forced the reduced-motion
branch through the chooser and back at maximum text size. The direct
zoom and county outline studies are
in `tmp/brand-marks/journey/`, along with the test logs and reduced-motion
recording copied from `tmp/atlas-journey/` under the same names.

### Main navigation — 2026-12-18

The four tab drawings in `BrandMarks.swift` replace `map`, `book.pages`,
`square.grid.2x2` and `arrow.uturn.backward`. The fanned cards distinguish
saved material from an inbox. The wave inside Ar Ais echoes replay and
keeps the return action distinct from the back button.

On the iPhone 17 simulator, `testAtlasTabSelection` passed in light mode
and in dark mode at maximum text size. It checks tab names, selection
and 44 pt targets. The focused test bundle omitted unrelated media.
The test build also ran with the glyphs’ Reduce Motion branch forced on.
The recordings and test results moved from `tmp/navigation-check/` to
`tmp/brand-marks/navigation/` under the same names.
Spoken VoiceOver and recognition by learners remain unchecked.

### Phase 16 · Complete experience checks — 2026-12-18

Audio session changes and player startup run on a serial queue. Listening
activities count playback after the player starts. Replacing a clip or
leaving a lesson cancels pending playback. The Rockfleet memory sheet hides
the underlying Words shelf from accessibility while open.

On iPhone Air Simulator with Reduce Motion, 178 unit tests and four UI tests
passed together. The UI run covered all Rockfleet Learning pages in light
appearance through Collection and Return, the full dark Story path, replay
after backgrounding and partial memory at the largest text size. A separate
opening check passed in both appearances. Three debug launches averaged
3.39 seconds to the first responsive frame on this simulator. The final
walkthrough logs showed no main-thread audio activation warning. Tests
injected interruption, route loss and media reset notifications.

On an iPhone 15 Pro Max running iOS 27.2.1, the island and first listening
task passed automated contrast, hit region and text clipping checks in both
appearances. The largest text opening through the first answer, replay after
backgrounding and the full dark Story path also passed. The island audit
and background replay needed a rerun after a foreground interruption.
Three debug launches reached a responsive first frame in 0.89, 1.16 and
0.87 seconds (mean 0.98 seconds). This small sample is a baseline for this
device. The run used temporary progress and predates the new tab artwork.

The [one-week follow-up guide](docs/GRAINNE-PROTOTYPE-REPORT.md#phase-16-follow-up--returning-learners--18-december-2026)
separates independent recall from responses after a cue. No returning
learner sessions have been observed for this build. Spoken VoiceOver, live
calls, headset disconnection and microphone capture still need direct checks.

### Phase 15 · Exploration and navigation — 2026-12-18

The island filter limits shading, story markers and selectable counties
together. The 32-county list stays available. The portrait offers name
and place search. Each result brings its short answer and available
pronunciation guides together before the records.

Collection opens on saved names and places when available, then prefers
encountered Irish, inspected sources or projects. The chapter menu and
An Scéal show other stories with their opening question or saved page.
Opening a new county’s mode chooser leaves the previous story active
until the learner chooses a mode.

The iPhone Air simulator passed 177 unit tests and 11 distinct UI checks
across focused runs. These covered filter reset, both map appearances,
largest-text map navigation, search recovery, Trim, surname bookmarks,
Collection, Rockfleet recall, Mayo and Offaly resume, and switching from
Offaly learning to Dublin reading and back. Physical-device VoiceOver
and observed learner sessions remain open.

### Phase 14 · County introductions — 2026-12-18

Dublin opens with Sihtric’s penny and the question of how it reached
Glendalough. Offaly opens with the carved prayer at Clonmacnoise and
Meath with Trim Castle beside the Boyne. Each illustration is labelled.
The Irish object name comes from the pack, the question follows the reader
into mode choice, and the evidence record remains one tap away.

The iPhone Air simulator passed 177 unit tests and four UI tests, including
each introduction through Evidence, back to mode choice and into the first
story page. Checks covered light and dark appearances, illustration labels,
Reduce Motion and the largest Dynamic Type size. Physical VoiceOver use
and editorial review of these draft introductions remain open.

### Phase 13 · Collection and Return — 2026-12-18

An Cnuasach keeps the words encountered at Rockfleet, including farraige,
and the questions and replies from the learner’s own conversation. Ar Ais
uses the coast, Gráinne’s name and practised sentences for recall. It can
start with a word the learner struggled with and resumes after the last
answer revealed. This preview leaves county awards and scheduled reviews
unchanged.

On iPhone 17e with Reduce Motion enabled, the isolated build of 3dcdcf3
passed 174 unit tests and the full light Learning and dark Story journeys.
The opening-only return check passed separately. The working copy also
passed the largest-text partial memory, word-covering and sentence replay
checks. Xcode warned about audio activation on the main thread and an
invalid frame when the typing keyboard opened. Spoken VoiceOver, physical
audio and retention over time still need checking.

### Phase 12 · Gráinne’s family and the royal response — 2026-12-18

Rockfleet retains ten Story pages. The family diagram distinguishes the two
husbands, Tibbott and Donal. The pressure page pairs Gráinne’s petition
with Bingham’s response. Both modes offer a dated account of the September
draft, the later release and the quartering of troops in 1594. The expanded
chronology awaits historian review. See the [Mayo source brief](content/mayo/grainne-1593-source-brief.md).

The iPhone 17e simulator passed 175 unit tests and the complete dark Story
and light Learning journeys with Reduce Motion enabled. Largest-text family
and closing pages passed. The pronunciation disclosure check passed on
rerun after scrolling the control clear of the bottom bar. Spoken VoiceOver
and physical-device checks remain open.

### Phase 11 · Rockfleet Learning — 2026-12-18

The landing activity illustrates each event as the learner places it.
After building the household sentence, learners can compare it with the
castle sentence and open the grammar explanation. The gap and final recall
activities show the complete Irish sentence with the place.

On iPhone 17e with Reduce Motion enabled, all 174 unit tests passed, as did
the full light Learning and dark Story journeys. The Learning run included
Collection, manuscript access and Return. The largest-text ordering test
passed on rerun after scrolling the event clear of the action bar before
tapping it. The full run with motion enabled stalled waiting for an XCTest
animation notification. Physical-device audio and spoken VoiceOver remain open.

### Simulator accessibility checks beyond the island — 2026-12-18

The iPhone 17 and 18 Pro simulators covered 43 screen and interaction states
in both appearances, including search, evidence, practice, Collection and
the calendar. Follow-up checks included an iPhone 17e. The
[simulator comparison](art/exploration/type/native-contrast.jpg) shows
the Clew Bay label, Trim phase dates, Gráinne’s profile and speaking task.

The focused reruns cleared clipping in search and Trim, and the target-size
findings for Skip and the county progress indicator. Search can wrap to
three lines. The progress count is visible and has a spoken value. The iPhone
18 Pro [scrolling checks](art/exploration/type/native-scroll-audit.jpg)
still report contrast issues in Collection’s voyage chart and the Mayo
dossier. The final run found six in dark mode and four in light mode,
including one near miss. Several flagged lines were partly or wholly
outside the visible area. Both tests still fail. Spoken VoiceOver and
exhaustive page coverage remain open.

### Tide across the atlas — 2026-12-18

Tide now carries screen and story headings, featured names, and short Irish
lines. See the simulator captures for [the island and stories](art/exploration/type/native-atlas.jpg),
[search, places, collection and calendar](art/exploration/type/native-personal.jpg)
and [the largest text size](art/exploration/type/native-atlas-large.jpg).

The unit suite and seven selected UI flows passed, including search recovery
and large-text navigation. Moving the shadow from each island story card to
its rounded background cleared the four dark-mode contrast findings. On
the iPhone 18 Pro simulator, both appearances passed contrast, clipping
and hit-region audits. Map filters and largest-text navigation also passed.
Spoken VoiceOver
and physical-device checks remain open.

### Tide in the opening — 2026-12-18

The native app now uses Tide for the opening wordmark, headings, map labels
and completed exercise titles. The iPhone 18 Pro simulator passed the three
opening UI tests, including both appearances, retrying the first Irish
answer and the largest Dynamic Type setting. The iPhone 17e passed the
unit suite and opening replay test with Reduce Motion enabled. Spoken
VoiceOver and physical-device checks remain open.

See the native captures in [light](art/exploration/type/native-light.jpg)
and [dark](art/exploration/type/native-dark.jpg) appearances and at the
[largest text size](art/exploration/type/native-large.jpg).

### Reading at larger text sizes — 2026-12-18

Above Extra Large, the island moves story labels into rows below the map.
The four stories come before county paths in accessibility order. The July
source guide keeps the writing clear of annotations. Its enlarged page
opens on Gráinne’s name when highlighted, with labelled zoom buttons and
a percentage. Opening the guide also makes it available from Ar Ais.

On the iPhone 17 simulator, focused UI tests passed for county search and
manuscript inspection at the largest text size and for a four-item recall
round at standard size. The incremental build used the relevant illustrations
and recordings. Spoken VoiceOver and physical-device testing remain open.

### Learning interaction and teaching model pass — 2026-12-17

- **Canonical decisions (`docs/DECISIONS.md`, `PRODUCT.md`, `DESIGN.md`, `docs/COUNTY-ATLAS.md`, `docs/DRILL.md`):**
  Recorded `D39` (chapter-end graduation of lifecycle-complete words from cleared chapters into **Words you carry** as `N of 20 carried` and stability-adaptive `Ar Ais` review, while reserving county gold and the county artifact for full 20-word completion) and `D40` (English-only historical ordering and source-comprehension tasks carry `lexemeIDs: []` so they emit zero Irish lexical memory events).
- **Mayo audio bindings and QA policy (`tools/validate_county_pack.py`, `Speech.swift`, `grainne-1593.pack.draft.json`, `mayo.clew-bay-freeze.json`):**
  Aligned Python `_validate_phrase_family_members` with Swift matching-pair binding (`pairs[].left`), wired all four Mayo matching exercises to phrase-family members, reconciled `ainm.grainne-named` release state in `ainm.name-noun.v2.json` (`audit_chapter_binding.py check`: 0 blocking findings), and added `requiresApprovedQA` gating in `Speech.swift` while honoring `D35` (zero new ElevenLabs TTS generation).
- **Declarative shell and `IrishTextGrader` (`CountyExerciseSystem.swift`, `IrishTextGrader.swift`, `CountyStoryPack.swift`):**
  Removed hardcoded Rockfleet page-ID branches from `CountyExerciseView`, driving visual anchors, playback-gated audio builds, completion headlines, comparison scaffolds and post-completion `SpokenWordRow` replay declaratively from `CountyExercise`. Replaced per-page string checks with `IrishTextGrader`, pinpointing single- and multi-word fada near-misses, initial mutations (*séimhiú* and *urú*), VSO word-order errors and authored misconception triggers while tolerating trailing sentence punctuation.
- **Inductive grammar discovery, sound lenses, `C1` conversation and contracts (`mayo.grainne-1593.json`, `CountyNarrativePacing.swift`):**
  Upgraded `F8` `CountyGrammarDiscoverySurface` to progressive worked-case reveal followed by an active tile-construction produce step that withholds `ruleSummary` and `scopeGuard` until production succeeds. Added `SoundLensDisclosure` (`soundNote` + `0.7×` slow replay) on non-obvious Mayo spellings across narrative `languageField` rows, single-word exercises, **Words** and `Ar Ais`. Promoted `mayo.rockfleet.dialogue` to a 2-turn branching `C1` `CountyConversationGraph` using inventory-verified bundled audio and authored full `CountyLearningContract`s across all 13 Rockfleet exercises (`13 authored, 0 adapted`, `6/6` distractors mapped).
- **Chapter word carry and 3-tier `Ar Ais` (`AtlasPrototype.swift`, `AtlasCollectionViews.swift`, `AppState.swift`):**
  Implemented `graduateClearedChapters(in:)` under `D39` and upgraded `Ar Ais` from static hash-seeded recognition choices into a 3-tier stability-adaptive return card: Tier 1 context recognition with freshly shuffled distractors (`reps == 0` or `stability < 1.5`), Tier 2 phrase-frame tile reconstruction (`1.5 <= stability < 4.0`), and Tier 3 `IrishTextGrader`-backed typed Irish recall (`stability >= 4.0`).
- **Verification:** All five county packs (`mayo.grainne-1593` representative + 9-chapter draft, Offaly, Dublin, Meath) passed `validate_county_pack.py`; all 77 Python validator/binding tests and `validate_pedagogy_corpus.py check` (21 lessons, 203 lines) passed. All 169 unit tests in `AnTurasTests` (including `IrishTextGraderTests`, `D39`, `D40` and `F8` contract tests) and 6 simulator UI and accessibility suites in `AnTurasUITests` passed on iPhone 18 Pro across Light and Dark appearances, `AX5` Dynamic Type, Reduce Motion and 44 pt touch targets. Spoken VoiceOver on physical hardware and open `D24` specialist/native-speaker gates remain open.

### Storytelling, prose and tone pass — 2026-12-17

- **Shipping Mayo proof (`MayoStoryPrototype.swift`, `mayo.grainne-1593.json`):**
  Standardised Rockfleet’s Irish place-name to *Carraig an Chabhlaigh* across
  the dossier route, chapter header and VoiceOver labels, with an explicit note
  in the place source record and Personal Atlas connecting *Carraig an
  Chabhlaigh* (‘rock of the fleet’) to Logainm’s official *Caisleán Charraig an
  Logha*. Bridged *farraige* from the Clew Bay opening into Rockfleet arrival,
  wove *farraige*, *caisleán* and *teaghlach* through the landing sequence and
  source-comprehension feedback, and standardised phonetic guides (*as* → `oss`,
  *mac* → `mahk`, *cósta* → `koh-stuh`).
- **Nine-chapter Mayo draft (`content/mayo/grainne-1593.pack.draft.json`):**
  Removed leaked QA/gate notes, fourth-wall references, bureaucratic jargon and
  English–Irish verb splices (`had to téigh`, `had to tar`) across 49 narrative
  pages while keeping `C01–C18` historical boundaries and open `D24` review
  gates intact. Replaced `"Tá muid go léir."` on the Chapter 3 listening build
  and speaking exercises with bundled inventory lines (*Tá an fharraige anseo.*
  and *Féach ar an gcaisleán.*) with zero new TTS spend (`D35`).
- **Peer counties, Personal Atlas and `An Féilire`:**
  Cleaned raw claim codes, URLs, repo paths and fourth-wall authoring directives
  from `LaunchCountyStories.swift` and `tools/build_phase5_county_drafts.py`,
  regenerating Offaly, Dublin and Meath. Deepened Mayo and showcase entries in
  `personal-atlas-subjects.json`, wired all 80 subjects’ `Carry a little Irish`
  cards to already-bundled `D32` sentence recordings in
  `PersonalSubjectResultView.swift`, and expanded `AtlasCalendarView.swift` to
  twelve distinct monthly *seanfhocail*.
- **Verification:** All five county packs (`mayo.grainne-1593` representative +
  complete draft, Offaly, Dublin, Meath) passed `validate_county_pack.py`. All
  157 unit tests in `AnTurasTests` and 12 simulator UI and accessibility tests
  in `AnTurasUITests` passed across Light and Dark appearances and `AX5` Dynamic
  Type on iPhone 17 / iPhone 17e simulators. Spoken VoiceOver on physical
  hardware and open specialist/native-speaker `D24` gates remain open.

### Map, collection and Rockfleet interactions — 2026-12-17

The island mark replaces `list.bullet` beside 32 counties. The source
shelf uses drawings of papers and stone in place of `doc.text`,
`line.diagonal` and `hand.draw`. Evidence labels keep their existing symbols.
Rockfleet learners can cover English meanings while replaying Irish.
Correct matches stay connected while the next pair is available.

Simulator review covered the map in light and dark appearances and at
maximum text size, the source shelf, replay and successive matches.
The app and flow tests type-checked. The disk reserve blocked a fresh
UI test run for reveal, choice drawings, final pair contrast and
accessibility changes. Local screenshots moved from `tmp/atlas-craft/`
to `tmp/brand-marks/atlas-interactions/` with the same filenames.

### Listening and reading marks — 2026-12-17

The Glyph Lab preview in `BrandMarks.swift` shows the marks at three sizes.
Tap Listen, Replay or Slow to see the active state. The preview simulates
playback. In the app the recording controls the animation.

- In the opening and lesson controls, the new marks replace `speaker.wave.2`,
  `speaker.wave.2.fill`, `play.fill`, `waveform` and `tortoise.fill`.
  The lesson disc and its caption now respond as one button.
- In the mode picker and chapter menu, the book, contents and island marks
  replace `book.pages`, `text.book.closed`, `list.bullet` and `map`.
- The cross, penny and castle replace the earlier diagrams. They identify
  object types and carry no new historical claims.

Five focused UI tests passed across runs on iPhone 17 with a test bundle
that omitted unrelated media. They covered replay, the chapter menu,
large text, the first listening task and wrong-answer recovery. The still
preview held the same pixels across two captures. Spoken VoiceOver and
physical-device feedback remain unchecked.

### Opening proposal — 2026-12-17

The iPhone prototype keeps the full portrait after comparing it with a
journal page and a circular portrait. The journal gave Mayo and 1593 a
clear place above the name. The circular crop lost most of the sea.
The proposal brings the date and place into the full portrait and invites
the reader to hear Gráinne’s name in Irish. After one listen, the reader
can replay the name or *farraige* at three-quarter speed. Both listens
are optional. The map moves from Ireland to Clew Bay before the choice
of Learning or Story at Rockfleet.

All 154 unit tests and three opening UI tests passed on iPhone 17.
They covered replay in both appearances, the largest text size, source
inspection and recovery after a wrong answer. Spoken VoiceOver and
physical-device behaviour remain unverified.

The next learner check is whether a newcomer can find the slower replay
and explain why the sea mattered to Gráinne before opening Rockfleet.

### Returning to Rockfleet — 2026-12-17

The Words shelf offers direct replay under “From the Rockfleet preview”.
These words stay separate from county totals. The saved memory includes
distinct sentences the learner built or typed successfully. It checks the
recorded target as well as the page because the coast recording replaced
an earlier exercise.

Ar Ais offers a short round of recall. The learner can reveal each
word or sentence and replay it when the exact recording is available.
After the last answer, the round ends and the learner can choose to start
again. This activity leaves county completion and scheduled reviews alone.

### Rockfleet sentence practice — 2026-12-17

In the representative Learning chapter, the learner hears *Tá an caisleán
ar an gcósta* before arranging the sentence. The completed line sits
beside its English meaning and a second example ending in *anseo*.
The learner then builds the household sentence, writes the castle sentence
and compares the two locations. The speaking activity uses the same
coastal recording. Its native-speaker review remains open.

The final recall asks for *Tá an teaghlach anseo* without showing the
noun on the preceding page. Both sentence fields accept an omitted final
full stop and distinguish a missing fada from a swapped noun. The next
learner check is whether someone can use *anseo* with a different noun
after a break.

### Rockfleet story — 2026-12-17

Both modes follow Gráinne from the shore at Rockfleet to her appeal to
Elizabeth in 1593. Story gives more room to the inlet, the boats and
Gráinne’s marriages. Learning asks what a landing might have looked like
and what we can learn from the family names in the papers. The family
guide distinguishes the July answers from the September draft letter.
The four additional illustrations come from the existing generated art.

This pass covers the representative chapter. The nine-chapter draft and
the other counties retain their own text. Historical review remains open.
Ask readers why Gráinne left Mayo and what the papers leave unanswered.

### Listening and chapter progress — 2026-12-17

All seven listening choices across the four bundled counties require
playback. The Irish and English appear together after a correct answer.
Unavailable audio permits a skip without credit. Of 41 three-option
questions, seven have a uniquely longest correct answer and seven a
uniquely shortest one. The revised alternatives are drafts pending
Irish-language and teaching review. Three dialogue prompts use existing
written questions in place of unrelated audio cues.

The Rockfleet chapter and menu count the same 20 Learning pages, including
two marked optional. The requirements for county credit have not changed.
The Mayo dossier previews the castle and household words and links the
question about Gráinne’s request to her July petition.

### Wider atlas — 2026-12-17

An tOileán shows all 32 counties. Its four story labels open Mayo, Offaly,
Dublin and Meath independently of the county boundaries. The filter offers
the periods and themes represented in those stories. Other counties show
their position and offer place search. An Scéal resumes the saved chapter
even when a learner starts outside Mayo.

Search puts the short answer and any family-history caveat before the
optional records. An Cnuasach brings the Rockfleet preview above Saved,
Words, Sources and Projects. Ar Ais offers recall and replay from that preview
without scheduling a review. An Féilire opens from Ar Ais.

All 154 unit tests and 12 focused UI tests passed across iPhone 17
simulator runs. These included the full Rockfleet Learning path, Mayo
and Offaly resume, search recovery, surname bookmarks and the largest
Dynamic Type setting. The island passed automated checks for contrast,
hit regions and clipped text in both appearances. Spoken VoiceOver and
physical-device behaviour remain unverified.

### Rockfleet memory — 2026-12-17

The chapter ending and An Cnuasach now share a Rockfleet preview. Leaving
early keeps what the learner encountered. Completed exercises contribute
their words, and finishing the household reading adds its four displayed
words in either mode. Opening a source guide or revealing Gráinne’s name
makes the relevant source available again. The preview uses saved chapter
progress and source identifiers. It awards no county, artwork or scheduled
vocabulary. Earlier visits cannot recover source details that were never saved.

All 154 unit tests and three focused iPhone 17 simulator tests passed.
The Learning path covered replay, the manuscript and return to Collection.
Story mode reached the memory in dark mode. A partial visit at the largest
Dynamic Type size kept only *caisleán* and no unopened sources.

### Rockfleet listening and recall — 2026-12-17

Learning mode now connects the sound of *caisleán* with the tower at
Rockfleet. After the household matches, learners can replay each pair,
then write the word for “castle” from memory. The new recall page is
optional so earlier saves keep their completion status. Story mode skips
the exercises. This prototype has not been tested with learners.

The Mayo pack validator and 153 unit tests passed. Six UI checks passed
across iPhone 17 simulator runs, including the full Learning path in light
mode, missing-fada repair in dark mode, listening in both appearances and
the first answer at the largest Dynamic Type size.

### Legacy lesson retirement — 2026-12-17

The atlas is the only app entry point. The app reads existing learner names,
atlas progress and personal saves, then writes changes to `turas_atlas_progress`
so the old lesson records remain intact. The chapter JSON files remain available
to audio and pedagogy tools outside the app bundle. The Chapter 3 draft generator
and the lesson-only art preview are retired.

The atlas now uses the same progress fields for navigation and saved journeys.
Exercise memory joins the save when progress changes, so a hint or a correct
match can be recorded without rebuilding an unfinished exercise. County stories
share a return path to the island. The practice fixtures keep separate collections
and never award county completion.

### Gráinne first — 2026-12-17

The comparison is retired. A fresh start now opens on Gráinne’s portrait.
“Follow Gráinne” shows Ireland with Mayo marked. Select Mayo to reach
Clew Bay, hear *farraige* and choose Learning or Story. Saved journeys
continue at their chapter page.

Both paths now show the July 1593 questions at Rockfleet. “Reveal her name”
enlarges the heading on f. 201. Readers can hear the Irish, see how the
published calendar renders the name and inspect the source guide.

On the iPhone 17 simulator with iOS 27.3, both paths reached completion
from the portrait. Checks covered the map, audio playback, answer repair,
manuscript reveal and return, chapter resume, the recap and Collection.
At the largest text size the chapter uses a compact progress bar and
returns to the image when the reader enlarges the handwriting.
At this stage, the Rockfleet preview kept words in the recap until county clearance.

The bundled Mayo pack passes validation. Three checks in the wider Python
suite fail on unchanged Dublin and Meath drafts. Generated media references
differ from the saved drafts and the expected Meath visual count is stale.

### Frontend corrections — 2026-12-17

- The shared choice view shuffles the authored options when an activity opens.
  The order stays fixed while the learner asks for help or corrects an answer.
- Skipping the recording or continuing with permission denied advances the
  chapter without recording a speaking success. The recap uses completed
  exercises, so jumping ahead no longer credits unseen words.
- Narrative evidence opens the references attached to that page. Rockfleet,
  the family, the petition and the July questions have separate explanations.
  The manuscript viewer identifies the questions on f. 201. The Breastagh
  field note cites the monument and inscription records.
- Long answer tiles wrap in the bank and answer area. During text entry the
  keyboard shows the only Check button, and its fada keys insert at the cursor.

All 152 unit tests and 13 distinct focused UI tests passed across runs on an
iPhone 17 simulator with iOS 27.3. Checks included full Rockfleet Story and
Learning, Mayo and Offaly evidence, shuffled answer repair, keyboard entry,
largest-text layout and recovery, and recorded, skipped and denied microphone
paths. The recording test initially matched two nested permission buttons and
passed on rerun after narrowing the query. The first listening activity passed
contrast, hit-region and clipping audits in light and dark appearances.

The simulator still reported an invalid frame while presenting the keyboard,
also seen before this change, and a synchronous audio-session warning.
Typing, grading and recovery passed. The full UI suite, physical-device checks
and a spoken VoiceOver walkthrough remain outside this focused pass.

### Earlier opening work — 2026-09-29

Implemented in the September experience pass:

- The first-run island gives the story priority over name/place discovery. The map
  adapts to the available height and “Begin in Mayo” stays in the bottom safe area.
- The Story/Learning choices now follow the central question, ahead of the fuller
  introduction. Short labels, separate time estimates, and plain descriptions make
  the choices easier to compare. At accessibility text sizes, decorative icons yield
  their width to the text. Draft status and completion limits remain below.
- The first learning activity keeps its authored place/word context even when a
  narrative page comes first. Repeated incorrect choices show recovery guidance;
  completion feedback is no longer truncated to two lines.
- Chapter completion describes the experience, offers a clearly named route into
  reading or learning, and recalls up to four practised words without awarding a
  collection entry. Sample/draft completion limits remain visible.
- The Mayo Story tab uses the current pack and saved page, with Continue reading /
  Continue learning before the illustration. Revisit starts a completed chapter at
  its first page while preserving completed-page records.
- Interrupted stories now reopen the saved county rather than always Mayo. The
  chapter menu has a persistent Return to the island action; leaving suppresses
  automatic reopening while retaining the saved page. Regression checks cover
  restoration and pause/continue.
- Chapter-menu accessibility values identify current and completed pages and the
  selected mode. Narrative chapter headings wrap at accessibility text sizes; the
  completion return button’s label now owns its full touch area.
- Listening uses a familiar play symbol and plain Listen / Listen again labels.
  Slow playback has a full 44-point touch target. The dark island map now has a
  continuous base beneath the simplified county shapes.
- All 32 island counties are now licensed open-data boundaries — Tailte Éireann (CC BY
  4.0) for the Republic, OSNI (OGL) for the north — built together by
  `tools/build_county_boundaries.py`, so the NI–ROI and internal borders coincide, no
  coast is skipped, and Mayo's current-county fill is complete. Provenance and
  attribution are in `docs/COUNTY-ATLAS.md` and the JSON's `sources`.
- The calendar uses invitations to return instead of internal production language.
- Three existing county review packs now load their referenced v2 phrase families
  (Offaly, Dublin, Meath). County isolation is checked before indexing. This restores
  existing previews without expanding the corpus or changing review status.

Verification on iPhone 18 Pro / iOS 27 simulator with Xcode 27:

- The license and runtime installation blockers are resolved. The app builds and
  all **143 unit tests pass**.
- The complete Story and Learning paths, completion actions, pause/resume,
  revisit, correction, matching, Irish keyboard, recording, denied-microphone
  recovery, calendar and existing collection checks pass. Five failures in the
  initial 22-test app-flow run were corrected and rerun: date-dependent copy,
  inherited test state, a machine-specific screenshot path, an asynchronous
  assertion and microphone-permission handling. The seven-test final flow pass
  completed with zero failures.
- Screenshots were reviewed for the opening in both appearances, first listening
  activity, both completion screens and the completed chapter in the Story tab.
  Automated contrast, touch-target and text-clipping audits pass on the first
  listening activity in both appearances.
- Screenshot review exposed an ineffective handwritten Dynamic Type setting.
  Tests now use UIKit’s actual largest-size value. Opening through the first
  answer, mode choice, Offaly dossier and the exercise gallery pass at that size;
  the long Gráinne page and recovery-field checks also pass after correcting
  their scroll assumptions. Their screenshots confirm enlarged, readable text
  and reachable actions. Across these runs, all 22 app-flow cases and the
  additional largest-text recovery case pass.
- The resumed pass enabled the simulator’s Reduce Motion setting and passed three
  focused tests: opening in both appearances, in-place answer correction, and
  conversation/matching state changes. Captured conversation and matching screens
  remain readable. This checks interaction states, not a measured animation trace.
- A direct VoiceOver-enabled inspection of the first listening activity found a
  repeated Listen caption in the reading order. The caption is now hidden from
  accessibility in both audio layouts; the named audio button remains available.
  The regression assertion and contrast, touch-target, and clipping audits pass
  in both appearances after the change.
  Listening/replay and wrong-answer labels were inspected with VoiceOver enabled.
  A spoken walkthrough remains outstanding because the available tools cannot
  capture its speech. Physical-device QA and the
  broader historical fixture suites were not rerun. Earlier passes must not be
  treated as new verification of those cases.

This is prototype verification, not learning-outcome validation or public release.

### Opening continuity follow-up — 2026-09-29

The island invited the learner into Gráinne’s story, but the mode opening replaced
her with an abstract Rockfleet question. The first narrative page also lost her
stakes, and the first sound task exposed its translation before the answer.

Implemented:

- The island now offers listening as the way into Irish and names Gráinne in its
  invitation.
- The Mayo sample opening uses the existing Clew Bay illustration, Gráinne’s name,
  family and livelihood stakes, and a clear arrival at Rockfleet. Its Learning
  choice starts with one word and says that no Irish is needed. The Story choice
  describes this chapter rather than implying that the complete county is ready.
- The first narrative page connects the coast to what was at stake for Gráinne.
  The first task keeps Rockfleet as its context, offers replay, and reveals
  *caisleán* and its meaning in the successful answer. Shorter instructions keep
  room for the sound and choices. On the first correct answer, the explanation
  comes into view before continuing, including at accessibility text sizes.
- The opening offers the existing source guide. The added app-flow check follows
  the actual island route, opens evidence and returns, plays and replays the word,
  repairs an incorrect choice, and continues the story in both appearances.
- The bundled representative pack is revision 6; page identities, Irish text,
  exercise answers, saved progress, and open review gates are retained.

Verification:

- The full iOS run passed all 143 unit tests and 43 of 45 UI cases. The new
  evidence detour initially tapped a source link beneath the fixed bottom action;
  the test now scrolls it clear. A historical freeze-run assertion expected the
  previous fixture completion label; it now checks the rendered fixture boundary.
  Both cases pass on rerun, so all 45 UI cases have passed across the full run
  and focused rerun.
- After the first-success scrolling change, all 143 unit tests pass again. Four
  focused app-flow cases pass: first-task accessibility audits in both appearances,
  the opening through the first answer at the largest text size, the complete
  opening/evidence/replay/repair loop in both appearances, and the complete
  Rockfleet Learning path. The simulator’s actual Reduce Motion setting was enabled
  for these four cases and restored afterward. Screenshots confirm the meaning is
  visible above Continue at the largest size. This verifies states and navigation,
  not an animation trace or emotional response.
- The pack validator, JSON and plist checks, SQLite integrity check, and whitespace
  check pass. The full Python suite was attempted: 147 cases passed, but the run was
  stopped after more than an hour in the unchanged corpus source-record traversal
  (`records_by_id` / `walk_objects`). It is incomplete; no Python implementation or
  corpus was changed in this pass.
- Screenshot evidence is in `tmp/opening-continuity/` (ignored working artifacts).
  Physical-device QA and a spoken VoiceOver walkthrough were not repeated; the
  existing simulator audits and accessible labels are the evidence for this pass.

These changes are implemented and simulator-verified. Learner testing is still
required to establish whether the opening creates confidence and a desire to continue.

### Main integration — 2026-09-29

The opening changes are merged with the existing main-branch recording demo and
web prototype. The normal first-run route retains the verified opening; `--demo`
retains its Mayo dossier and bounded page selection. Merge conflicts retain the
later `pairs[].left` binding rule and its matching audit results.

The merged tree passes all 143 iOS unit tests, four focused UI tests (opening with
evidence/replay/repair in both appearances, largest-text first success, full Story
path in dark appearance, and full Learning path in light appearance), the 16 binding
audit tests, the Mayo pack validator, and the whitespace check. The demo's first
Story page was launched and visually inspected; its complete route was not repeated.
The earlier full-suite results and limitations above remain the broader evidence.

### Brand marks — 2026-09-29

D37 adopts the Glyph Lab (`art/exploration/glyph-lab/`) marks the owner chose.
Four batches are now in the app, each described in the Brand Marks section of
`DESIGN.md`:

- The app icon is now "Éire sa bhfáinne", with default, dark and tinted
  appearances generated from `IrelandShape.swift`. The first-run opening shows the
  ogham-underline wordmark.
- The fada tick marks correct verdicts, and the ring of twenty appears on the
  Words shelf.
- Listening rings spread from the listen control while audio plays, and the Slow
  control has a slow-wave glyph.
- The calendar shows Roth na bliana, the year as a ring with the four quarter
  days and their glyphs.

Verification: all 149 unit tests pass. Six focused UI cases pass: first-listening
accessibility audits in both appearances, the first-run start in both appearances
and at the largest text size, the opening/evidence/replay/repair loop, the
launch-road Words collection, and the calendar. The full Rockfleet Learning path
failed once when XCUITest could not resolve a hit point on an unchanged narrative
page; it passed on rerun. Each changed screen was inspected on the iPhone 18 Pro
simulator. The first run, choice verdicts and Words shelf were checked in both
appearances, the calendar in both, and the first run at the largest text size.
Reduce Motion was checked on the wordmark, which appears already carved.

Next candidates, still unimplemented: the séimhiú/urú animation in grammar
discovery needs its worked cases to mark the changed letters. The Mála/cairn
collection, chalk-then-carve drafts, and island state marks remain open. Changes
to the evidence sigla stay under the Evidence-Mark Rule.

The corpus figures and earlier verification below are the 2026-08-06 snapshot.

## Current outcome

An Turas has a verified representative Mayo Story-and-Learning loop, shared learning
runtime, four in-app county review packs, a nationwide Personal Atlas foundation, and
a controlled Irish authoring/audio pipeline.

The **D32 emergency Irish audio harvest is frozen** at the end of cycle 2 (**D35**).
Cycle 3 will not open. Payload `d32.harvest.track-b.2026-08-05` Tracks **C/D/E** are
closed: **2,744 / 2,744** approved lines succeeded, checksums verify for
**6,624 / 6,624** runtime clips, Xcode Audio resources are regenerated, reconcile is
non-blocking, and remaining resumable work is **zero**. Observed spend for the payload
is **47,495** credits (baseline **138,576** → **186,071** used), under the authorized
**90,000** limit. The remaining **50,028** credits are held as a **regeneration
reserve** for reviewed material, not as capture headroom. Capture still does not imply
linguistic approval or learner release.

The prior content phase reached **§6 — freeze, select, and prove one learner-facing slice**.
Corpus expansion remains stopped. The opening experience above is the current priority.

The product is implemented as a substantial prototype. It has not been validated for
learning outcomes or promoted for public release.

## Current evidence

### Irish corpus and audio

- **714** phrase families, **7,060** authored members (**7,058** with
  `states.authoring.status = complete`), and **6,269** unique normalized texts across
  all **32** counties after cycle-2 A2 depth expansion. The two incomplete members
  remain the deliberately retired Corca Dhuibhne lines.
- Registered batch scoreboard after cycle-2 Track C: **7,052** registered lines
  (**6,260** approved, **6,262** provider successes, **2** retired semantic
  quarantines, **11** cancelled, **0** failed / claimed).
- **6,624** bundled runtime MP3s / manifest lines. Checksums verify for all **6,624**
  runtime records and bundle files; there are no missing, mismatched, or orphan
  runtime files at the filesystem/manifest layer.
- Post-capture Track D technical anomaly audit inspected all **6,624** clips:
  **6,581** pass, **43** need targeted listening review (duration/level distribution
  outliers), and **0** require technical quarantine. Decoder was available. Two
  additional Corca Dhuibhne captures remain retained byte-for-byte for audit but are
  semantically retired, dynamically excluded, failed for learner QA, and unavailable
  through both text and named-asset runtime paths.
- Track E regenerated `ios/AnTuras.xcodeproj` from `ios/project.yml`; all **6,624**
  MP3s are in the Xcode Audio group. Read-only reconcile is **non-blocking** (**0**
  errors; **878** warnings dominated by duplicate text/voice across harvest parts,
  chronology post-hoc markers, archive/provenance drift, and the **43** technical
  review outliers).
- The learner Personal Atlas pack remains **80** subjects (**50** names / **30** places)
  with **160** captured clips. A1 adds **318** authoring-only bulk subjects (**636**
  unique texts) without promoting them into the Swift pilot pack.
- A8 expands `STORY_SLATE_SUBJECTS` **9 → 47** (**76** incremental unique texts), kept
  id-disjoint from A1 (`story.place.*` / `historical.name.*`).
- The extension tranche (pre-merge base) added historical name/place lines, story
  transitions, Sean/fada contrast lines, and pedagogy examples; **16** lines were
  registered, drained, and reconciled in payload `d32.harvest.extension.2026-08-03`.
- The prior story-linked authoring tranche adds **9** name/place subjects and **18**
  lines across eight resumable manifests. Sixteen lines remain pending human QA; the two
  Corca Dhuibhne lines are the retired captures above.
- **20** pre-D31 worktree captures are checksum-verified in a quarantine archive;
  they are excluded from the runtime and v2 ledger pending explicit migration, and one
  conflicts with an existing canonical slug.
- All v2 captures remain `generated_unreviewed`. The high-risk audit reports **17**
  capture blockers, **141** review-before-release items, and **0** learner-release-
  eligible lines.

Canonical records:

- [`content/audio/authoring/phrase-family-store-v2.json`](content/audio/authoring/phrase-family-store-v2.json)
- [`ios/AnTuras/Resources/Audio/manifest.json`](ios/AnTuras/Resources/Audio/manifest.json)
- [`content/audio/authoring/d32-cycle2-track-d-post-capture-report.json`](content/audio/authoring/d32-cycle2-track-d-post-capture-report.json)
- [`content/audio/authoring/d32-cycle2-track-e-reconcile-report.json`](content/audio/authoring/d32-cycle2-track-e-reconcile-report.json)
- [`content/audio/authoring/d32-track-d-post-capture-report.json`](content/audio/authoring/d32-track-d-post-capture-report.json) (cycle 1)
- [`content/audio/authoring/d32-track-e-reconcile-report.json`](content/audio/authoring/d32-track-e-reconcile-report.json) (cycle 1)
- [`content/audio/README.md`](content/audio/README.md)

### Mechanistic review

- Deterministic disjoint sampling now selects **86** clips across **11** risk strata
  (**8** per stratum quota; `launch_lines` remains short at **6**). The
  2026-08-05 sample supersedes the 2026-08-04 sample for post-cycle-2 review planning.
- The offline ABAIR comparator records provenance and checksums and compares duration,
  level, spectral shape, zero-crossing rate, and coarse envelopes against locally
  supplied reference clips.
- No ABAIR reference corpus has been supplied or compared yet. The comparator does not
  scrape ABAIR, decide pronunciation correctness, or close a release gate.

Canonical records:

- [`content/audio/authoring/sampling/d32-risk-stratification-2026-08-05.json`](content/audio/authoring/sampling/d32-risk-stratification-2026-08-05.json)
- [`content/audio/authoring/sampling/d32-risk-stratification-2026-08-04.json`](content/audio/authoring/sampling/d32-risk-stratification-2026-08-04.json) (superseded sample)
- [`content/audio/authoring/sampling/d32-risk-stratification-2026-08-02.json`](content/audio/authoring/sampling/d32-risk-stratification-2026-08-02.json) (superseded sample)
- [`docs/ABAIR.md`](docs/ABAIR.md)
- [`tools/abair_reference_compare.py`](tools/abair_reference_compare.py)

### Pedagogy

- The authoring-only pedagogy sidecar contains **21** lessons and **203**
  English-framed lines around **148** unique exact repository Irish examples
  (A4 yield band 50–200).
- Source references, invented pedagogical framing, risk flags, and separate pedagogy,
  Irish-language, pronunciation, and learner-release states are recorded.
- All review gates remain open. The sidecar is implemented and mechanically verified,
  but not validated as teaching material and not connected to the learner runtime.

Canonical records:

- [`content/pedagogy/irish-explanations-v1.json`](content/pedagogy/irish-explanations-v1.json)
- [`content/pedagogy/README.md`](content/pedagogy/README.md)
- [`docs/DECISIONS.md`](docs/DECISIONS.md) D33

### Slice selection

- `tools/rank_slice_candidates.py` ranks the frozen corpus for review planning and
  selects a bounded slice under coverage constraints. First run over Mayo: **236**
  members examined, **236** eligible after gates, **60** selected across **34**
  families; **4** of the selected lines are already fully approved.
- **2 of 236** Mayo members bind to a real page in the nine-chapter production pack.
  The other **234** declare exercise consumers whose record ids do not exist in
  `grainne-1593.pack.draft.json` (**237** distinct consumer ids against **100** pack
  pages). Approving those lines would not connect them to a chapter.
- The cause is **two parallel phrase-family stores**. The pack is bound — **42** member
  references across **25** exercises — to the **v1** store
  (`content/mayo/phrase-families/*.v1.json`, **79** members), which is also where the
  D30 `farraige` QA pass lives. The harvest wrote **236** members into the **v2**
  authoring store instead. `PhraseFamilyCatalog` filters bundle resources to
  `.v1.json`, so **the harvested v2 corpus is unreachable by the running app**; native
  review alone cannot put it in front of a learner. Scope and options:
  [`docs/CHAPTER-BINDING.md`](docs/CHAPTER-BINDING.md).
- **3 of 236** members carry either D30 consuming pattern, and all three predate the
  harvest. The **2,744**-line cycle-2 expansion added **zero** pattern-carrying lines;
  it widened vocabulary coverage, not pattern coverage. Their clips are bundled but
  arrived through the pre-v2 inventory path.
- Three of the five ranking criteria — story relevance, reuse, pedagogical purpose,
  carrying weights 5/4/4 — are **effectively constant** across the pool (**99.2%**,
  **98.3%**, **97.9%** at their modal value). Ranking is therefore driven by risk and
  clip duration. The tool reports this per criterion rather than implying the
  criteria contributed.
- Ranking is review planning only. It approves nothing, changes no state, and a high
  score never means the Irish is correct.

- `tools/audit_chapter_binding.py` applies the runtime's own bind rule offline. Every
  binding in the Mayo pack is valid: all **42** references resolve, satisfy the bind
  rule, and match their bundled copies — **0** blocking findings. What is missing is
  review and audio, not wiring. **No chapter is review-ready**: **39** bound members are
  unreviewed, **17** have no bundled clip, and **9** lexeme-carrying exercises name no
  member. `mayo.clew-bay` is the cheapest first chapter (**1** unreviewed member, **1**
  unbound exercise, no missing audio).
- The bind rule now reads `pairs[].left` as well as `answer`/`audioText`/`modelText`
  (`CountyStoryPack.validatePhraseFamilyMembers`). A `matching` exercise answers
  `"all pairs"` and carries its Irish in the pair sides, so before this change matching
  exercises could not name a phrase-family member at all. A member matching no pair
  still throws; the Python audit mirrors the same targets.
- With the rule widened, the **9** lexeme-carrying unbound exercises resolve three ways:
  **4** `bindable_now` (all **15** matching pairs resolve to existing citation members
  with bundled audio — pure wiring), **2** `bindable_needs_member` (both `mayo.rockfleet`
  exercises bind against *"Tá muid go léir."*, which has a clip but no member in either
  store), and **3** `unbindable_by_rule` (sequencing and `grammarDiscovery` exercises
  that teach through English framing and were never content gaps).
- The Swift change type-checks and two XCTest cases are written, but **this host has no
  CoreSimulator runtime, so the iOS suite has not been run**. Wiring the four exercises
  should follow a real test run.
- The two stores disagree on one member: `ainm.grainne-named` records every v2 review
  approved while the v1 member the app loads is `generated_unreviewed`, and its own v2
  release reasons still claim those reviews are pending. It is the only such
  contradiction in **7,060** members, but it is one of the **4** lines the ranker marks
  "already approved"; treat that mark as provisional.

Canonical records:

- [`docs/SLICE-SELECTION.md`](docs/SLICE-SELECTION.md)
- [`docs/CHAPTER-BINDING.md`](docs/CHAPTER-BINDING.md)
- [`content/audio/authoring/slice-selection/mayo-chapter-binding-2026-08-06.json`](content/audio/authoring/slice-selection/mayo-chapter-binding-2026-08-06.json)
- [`content/audio/authoring/slice-selection/d35-mayo-slice-2026-08-06.json`](content/audio/authoring/slice-selection/d35-mayo-slice-2026-08-06.json)
- [`content/audio/authoring/slice-selection/d35-mayo-slice-packet-2026-08-06.md`](content/audio/authoring/slice-selection/d35-mayo-slice-packet-2026-08-06.md)

### Generated video exploration

- A day-one Gemini Omni Flash pass produced **14** clips in two batches (**9** concepts;
  five 9:16 retakes after Batch A returned 16:9), each with a prompt sidecar in
  `art/video/`. Scores, kill decisions, and the download→file map are in
  `art/video/CONTACT.md`.
- **Omni cannot speak Irish.** The V1 probe spent two of the ten free daily clips on
  that question and returned unintelligible Irish: English-biased auto-ASR (no Irish
  model available) heard *tá tú ar ais* as "Tattoo her eyes," and V1b's séimhiú and
  fada flattened into English-shaped tokens. Recorded as **D34**; generated video is an
  exploration and marketing surface only and is not an Irish-audio path. V7 (grant
  reel) and V8 (seanfhocal series) are held for spoken production.
- Kept on visual merit: **V6** (crossing as physics), **V4** (gouache survives motion),
  **V2** (mutation-as-action, probe only), **V3** (placename plate), **V9** (with
  notes). Killed: **V1a**, **V1b**, **V5b**; **V5a** weak. **V10** is the deliberately
  clichéd anti-reference and is calibration-only — it never enters the asset pipeline.
- Every output is `generated_unreviewed`. No clip is release-eligible, none is bundled
  into the app, and SynthID marks all of them as generated.

Canonical records:

- [`docs/OMNI-EXPLORATION.md`](docs/OMNI-EXPLORATION.md)
- [`art/video/CONTACT.md`](art/video/CONTACT.md)
- [`docs/DECISIONS.md`](docs/DECISIONS.md) D34

### Product runtime

- Shipped stills and evidence images live only in
  `ios/AnTuras/Assets.xcassets/`. Working art, direction refs, and archives live under
  repo-root `art/` ([`art/README.md`](art/README.md)); `tmp/` is gitignored.
- The representative Rockfleet chapter has complete Story and Learning paths on the
  shared county runtime.
- The shared activity shell, response state engine, recovery, memory handoff, review
  seeding, and phrase-family references are implemented.
- Mayo has a nine-chapter production draft. Offaly, Dublin, and Meath are bundled as
  review drafts and cannot award county completion while their gates remain open.
- The nationwide Personal Atlas foundation contains **126,712** place records;
  **100,738** have Irish forms. Only a small prioritized subset has authored teaching
  context and audio.

The latest full app and device verification predates the D32 content/audio additions.
Those additions now include runtime speech-catalog safeguards as well as resources.
The host currently reports no installed simulator runtime and CoreSimulator is
unavailable, so a fresh simulator and physical-device run is still required before
promotion.

### Verification at the current revision

- Track E (2026-08-05): `xcodegen generate` synced Audio resources; reconcile
  **blocking=false**; authoring `check` valid; scoreboard remaining resumable work
  **0**; credit ledger **138,576 → 186,071** used (**47,495** spend / **90,000**
  limit). Report:
  [`content/audio/authoring/d32-cycle2-track-e-reconcile-report.json`](content/audio/authoring/d32-cycle2-track-e-reconcile-report.json).
- Track D (2026-08-05): risk sample regenerated (**86** clips);
  `reconcile --json` inspected **6,624** clips (**6,581** pass / **43** review /
  **0** quarantine); review-queue audit still reports **17** capture blockers /
  **141** review-before-release / **0** learner-release-eligible. Report:
  [`content/audio/authoring/d32-cycle2-track-d-post-capture-report.json`](content/audio/authoring/d32-cycle2-track-d-post-capture-report.json).
- Track C drained payload `d32.harvest.track-b.2026-08-05` (**2,744** successes).
- Track B cycle-2 `prepare-harvest`: **2,744** new draft lines / **391** batches /
  **3,525** skipped as already registered / **244** duplicate-text merges /
  **2** blocked (Corca Dhuibhne); partition collisions remapped to free `.part-0N`
  ids. Summary:
  [`content/audio/authoring/d32-cycle2-track-b-prepare-harvest-summary.json`](content/audio/authoring/d32-cycle2-track-b-prepare-harvest-summary.json).
- Runtime filesystem/manifest checksums: **6,624/6,624**. Xcode Audio group regenerated
  via `xcodegen`; `xcode_audio_resource_missing` cleared.
- Thirteen Antrim cycle-2 manifests carry explicit `post_hoc_unverified` chronology
  dispositions for claim/capture timestamp ordering; bytes and checksums remain
  auditable.
- A generic-device Xcode build reached Swift compilation but could not complete asset
  catalog compilation because this host has no CoreSimulator runtime. iOS XCTest,
  playback, accessibility, appearance, and physical-device checks were therefore not
  rerun; this is an open verification gate, not a passing result.
- The complete nine-step Clew Bay UI walk and focused screenshot-capture test pass on
  an iPhone 17 Pro simulator after the recovered context/transition change. Direct
  inspection confirms the first task shows its *Farraige · sea* arrival cue without
  displacing its listening control or choices.
- Reconciliation of the original D32 worktrees is complete. Ten formerly dirty states
  are retained under `worktree-archive/*` tags; superseded, retired, and temporary
  material was not promoted into active source. Luna implementation tasks completed the
  pedagogy, name/place authoring, capture, anomaly-audit, ledger, runtime, and provenance
  work. A Sol review found no remaining actionable P1/P2 issue at revision `4ca6cca`.

### Completed in the latest coordinated cycle

- Harvest frozen at cycle 2 (**D35**); remaining **50,028** credits reclassified as a
  regeneration reserve; `STATUS.md` §6 promoted to the active sequence.
- Day-one Omni video exploration: **14** clips with prompt sidecars, contact sheet, and
  review; V1 answered negatively and recorded as **D34**.
- Art consolidated into a repo-rooted `art/` layout with asset catalogs.
- Track E reconcile (cycle 2): regenerated Xcode Audio resources; reconcile
  **non-blocking**; checksums **6,624/6,624**; remaining resumable work **0**;
  credit ledger **138,576 → 186,071** used (**47,495** spend / **90,000** limit).
  Report: `d32-cycle2-track-e-reconcile-report.json`.
- Track D post-capture (cycle 2): regenerated
  `sampling/d32-risk-stratification-2026-08-05.json` (**86** sample clips); ran full
  technical anomaly reconcile across **6,624** clips (**43** review-required
  duration/level outliers, **0** quarantine); re-ran mechanical review-queue audit;
  added chronology dispositions on **13** Antrim manifests. Report:
  `d32-cycle2-track-d-post-capture-report.json`.
- Track C drained payload `d32.harvest.track-b.2026-08-05` (**2,744** successes).
- Track B cycle-2 `prepare-harvest` registered **391** draft manifests (**2,744**
  lines; **~86,010** estimated credits); remapped partition collisions to free
  `.part-0N` ids. Reports: `d32-cycle2-track-b-prepare-harvest-summary.json` /
  `d32-cycle2-track-b-prepare-harvest-report.json`.
- Track A cycle-2 A2 story-dialogue depth expansion (`--lean-words 14
  --deepen-words 14` all counties; contrast hosts excluded): **2,744** net-new
  unique texts.

## Deferred content implementation sequence

**Content work resumes at §6 — rank the captured corpus and select one learner-facing slice.**
The harvest is frozen (**D35**); cycle 3 is not opening and the remaining **50,028**
credits are a regeneration reserve. Cycle 2 Track E report:
[`d32-cycle2-track-e-reconcile-report.json`](content/audio/authoring/d32-cycle2-track-e-reconcile-report.json).
Approval identity `user.d32.track-c.2026-08-05`; claim owner
`codex.track-c.d32-cycle2-drain` (closed payload — do not reuse).

Tracks A–E below are retained as the operating record of how the corpus was produced
and as live tooling for reserve work. They are **not** an instruction to start another
capture cycle; a new provider payload requires an explicit user decision (D35).

**Resume / re-drain tooling (committed):** portable `pwsh` at
`~/.local/powershell/pwsh`. Detached launcher:

```powershell
~/.local/powershell/pwsh -NoProfile -File tools/start-track-c-drain-detached.ps1
```

Worker: [`tools/run-track-c-drain.ps1`](tools/run-track-c-drain.ps1). Python loop:
[`tools/run_track_c_batch_loop.py`](tools/run_track_c_batch_loop.py) (retries 429 /
connection resets; requires `ANTURAS_CANONICAL_ALLOW_NON_MAIN=1` on this branch).
Approval report:
[`d32-track-c-approve-prepared-report.json`](content/audio/authoring/d32-track-c-approve-prepared-report.json).
Runtime logs (ephemeral): `/tmp/track-c-drain/`.

### 1. Bulk Track A — parallel authoring targets (merged)

Avenues A1–A8 landed on `track-a/bulk-integration`. Count remains **net-new unique
normalized text**. Merge rules applied: union by member/exercise id, keep deduped
story records, sorted store family index, one `check` on the merged slice.

| # | Avenue | Merged result (unique-text order of magnitude) | Branch |
| --- | --- | --- | --- |
| A1 | Personal Atlas names and places | **636** (318 bulk subjects × 2) | `bulk-a1-personal-atlas` |
| A2 | Story dialogue and exercise roles | **904** | `track-a/a2-story-dialogue` |
| A3 | Mutation, fada, and minimal-pair contrasts | **148** | `bulk-a3-mutation-fada-contrasts` |
| A4 | Pedagogy-bound Irish examples | **148** unique examples (21 lessons) | `track-a/a4-pedagogy-examples` |
| A5 | Evidence-led county expansion | **520** | `track-a/a5-evidence-led-next` |
| A6 | Source-packet county expansion | **560** | `track-a/a6-source-packet` |
| A7 | Sensitive county expansion | **0** (review route only) | `track-a/a7-sensitive-review-first` |
| A8 | Historical and story-slate proper names | **76** | `track-a/a8-story-slate-names` |

**Not bulk Track A (quick maintenance only):** re-approve **7** cancelled batch lines
(~300 estimated credits); retire or replace **2** Corca Dhuibhne quarantine members.
D35 permits both against the reserve — they close existing ledger state rather than
expand the corpus.

**Track C gate:** closed for cycle-2 payload — **2,744** lines captured (**2,818**
in cycle 1).
**Track D gate:** closed for mechanical sampling/anomaly screen on cycle 2
(**6,624** inspected; **43** listening-review outliers; **0** technical quarantine).
**Track E gate:** closed — Xcode Audio regenerated, reconcile non-blocking, checksums
complete, resumable work zero, credit ledger recorded.

Canonical queue partition: [`content/audio/authoring/d32-county-authoring-queue.md`](content/audio/authoring/d32-county-authoring-queue.md).

### 2. Normalize, deduplicate, and build resumable manifests

Track B canonicalizes NFC text, detects exact reuse and intent conflicts, assigns
stable line identities, and partitions work by county, story, sense, and risk. Each
tranche must pass authoring validation and a credit preflight before provider calls.

### 3. Drain manifests continuously with explicit credit checkpoints

Track C uses the locked Irish Cultural Guide voice and model from D31. Run capture in
bounded payloads, checkpoint provider usage between payloads, preserve a regeneration
reserve, and stop at the agreed credit floor or subscription expiry. A successful
payload must end with registered results, bundle checksums, and zero unresolved claims.

The D31 **3,000–5,000 utterance** range remains a planning reference, not a D32 cap.
Available credits, metadata quality, and plausible future use determine the emergency
harvest ceiling.

### 4. Replace exhaustive listening with anomaly detection and quarantine

After each tranche, Track D regenerates the deterministic sample and runs technical
checks across the entire inventory. It should quarantine:

- missing, corrupt, clipped, unusually short/long, silent, or level-outlier audio;
- conflicting meanings for identical Irish text;
- names, places, mutations, fadas, and launch lines selected by the risk sampler;
- material that diverges materially from a lawfully supplied reference set.

Mechanical agreement is evidence for prioritization, not linguistic correctness.
Reference comparisons remain disabled until a lawful local ABAIR reference corpus and
its provenance are available.

### 5. Reconcile every tranche before starting the next

Track E updates inventory, checksums, batch state, recovery state, Atlas/pedagogy
coverage, and the credit ledger. Do not start a new provider payload while the previous
one has unresolved claims, missing checksums, or unregistered files.

### 6. Freeze the harvest, select, and prove one learner-facing slice — deferred

The freeze is taken (**D35**): corpus expansion has stopped. Ranking is implemented and
run (`tools/rank_slice_candidates.py`; **60** Mayo lines selected). Step 1 is therefore
closed, but its findings block a clean start on step 2: the harvested v2 corpus is
unreachable by the running app, which reads the v1 phrase-family store the pack is bound
to. **Reconciling the two stores — not authoring bindings from nothing — is the
prerequisite step 2 assumes is already done.** The scoped first chapter is
`mayo.clew-bay`, which is two-thirds bound and blocked on review of roughly **8–12**
lines. See [`docs/SLICE-SELECTION.md`](docs/SLICE-SELECTION.md) §8 and
[`docs/CHAPTER-BINDING.md`](docs/CHAPTER-BINDING.md). Then:

1. correct and gate the selected subset;
2. connect one production Mayo Learning slice to reviewed phrase-family and narrative
   pedagogy material;
3. verify Story and Learning modes, progress preservation, memory events, collection
   handoff, accessibility, audio playback, and offline behavior;
4. inspect the complete slice on simulator and physical device;
5. spread the pattern only if the representative slice passes without private
   family-specific exceptions.

## Open gates and unblock conditions

| Gate | Current state | Unblock condition |
| --- | --- | --- |
| Irish authoring | Provisional at scale | Selected records corrected and approved for their stated intent |
| Audio QA | Mechanically checked, human gate open | Qualified Irish speaker approves the selected learner-facing subset and recorded scope |
| Pedagogy | 21-lesson draft / 148 unique texts; review open | Pedagogue and Irish-language review the exact sidecar revision |
| ABAIR comparison | Adapter implemented, no references loaded | Lawful local references with permission, provenance, and checksums |
| Mayo production | Nine-chapter draft, representative runtime proof | History, pedagogy, language, audio, rights, accessibility, and device gates close |
| Offaly | Review draft | Medieval history and art/inscription review plus shared launch gates |
| Dublin | Review draft | Numismatic object/transcription review plus shared launch gates |
| Meath | Review draft | Grant source, castle phasing, and conquest-sensitivity review plus shared launch gates |
| External learner round | Blocked | All four counties pass the internal tester-readiness gate |
| Public release | Blocked | Product, specialist, rights, accessibility, device, operational, and commercial gates close |

## Known risks

- Generating faster than the corpus can be attributed, deduplicated, and assigned a
  plausible use would convert prepaid credits into unusable inventory. This risk is
  what the D35 freeze answers: **6,624** clips exist and **0** are learner-release-
  eligible, so the binding constraint is review throughput, not capture capacity.
- The prepaid subscription window still expires. Held reserve credits are lost if the
  selected slice is not reviewed and regenerated before expiry — the freeze buys review
  time, it does not extend the window.
- The harvested corpus is broad but structurally undifferentiated: nearly every member
  carries the same consumer shape, placement count, and teaching role, and almost none
  binds to the production pack. Volume was achieved; connection to a learning use was
  not, which is the risk above arriving in a different form.
- Generated video cannot carry Irish speech (**D34**). Any video surface that appears
  to speak Irish must compose D31 clips over the footage; treating an Omni audio track
  as usable would put unintelligible Irish in front of learners or funders.
- Acoustic similarity can catch anomalies but cannot establish grammatical,
  dialectal, semantic, or pedagogical correctness.
- Names and places are unusually sensitive to dialect, local convention, historical
  form, and anglicized/Irish-form ambiguity.
- Nine capture manifests have explicit post-hoc chronology warnings. Their bytes and
  checksums are auditable, but ledger sequence cannot be treated as contemporaneous
  provider evidence until reviewed.
- The Personal Atlas foundation is broad, but authored context and audio coverage are
  still shallow relative to its 126,712 place records.
- Bespoke reviewed story and pedagogy production—not TTS generation—is the long-term
  cost and scheduling constraint.
- County boundaries are generalised reference outlines (Tailte Éireann 20 m generalised,
  simplified again to 400 m), not survey-accurate. A public release must show the CC BY
  4.0 and OGL attributions recorded in `county-boundaries.json`; no in-app credits
  surface carries them yet. See `docs/COUNTY-ATLAS.md`.

## Historical context

- **Phase 1:** built and tested the first Gráinne vertical slice; narrative pull was
  promising, but the evidence record is incomplete.
- **Phase 2:** established the story, evidence, Atlas, collection, offline, progress,
  and review foundations.
- **Phase 3:** replaced thin county previews with separate Story and Learning modes,
  rebuilt the shared activity system, proved the Rockfleet representative loop, and
  produced substantial review drafts for Mayo, Offaly, Dublin, and Meath.
- **D30–D31:** proved phrase-family learning patterns, added controlled authoring and
  resumable audio generation, and locked the initial Irish voice/model contract.
- **D32–D33:** expanded provisional authoring and audio across all 32 counties, added
  mechanistic risk sampling and offline reference comparison, began Personal Atlas
  name/place audio, and created the first reviewable narrative-pedagogy sidecar.
- **D34–D35:** probed generated video and ruled it out as an Irish-audio path, then
  froze the harvest at cycle 2 and turned the project from capture to review.

Durable product rules and decisions remain in [`PRODUCT.md`](PRODUCT.md) and
[`docs/DECISIONS.md`](docs/DECISIONS.md). Launch strategy and unresolved strategic
questions remain in [`docs/STRATEGY.md`](docs/STRATEGY.md).
