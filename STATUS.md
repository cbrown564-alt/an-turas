# STATUS

*Project: An Turas (working title) — an iOS app for learning Irish through the real
stories and places of Ireland. Updated 2026-12-19.*

For July–December 2026 phase logs and the full D32 harvest ledger, see
[`docs/STATUS-ARCHIVE-2026.md`](docs/STATUS-ARCHIVE-2026.md). Durable rules live in
[`PRODUCT.md`](PRODUCT.md), [`DESIGN.md`](DESIGN.md), and [`docs/DECISIONS.md`](docs/DECISIONS.md).

## Current focus

Phase A stabilization is implemented in code and merged to `main`; simulator test rerun
is queued behind freeing local disk headroom above the 20 GB build reserve (19.79 GB
available on 2026-12-19). Next priorities:

1. **Simulator & device verification** of Phase A edits once disk headroom clears 20 GB
   (full unit suite, `testScrollAuditLight`/`Dark`, Rockfleet walkthrough, physical-device
   spoken VoiceOver, live audio interruptions, and microphone capture).
2. **Advisory expert outreach & informal learner sessions** — outreach to Irish-language
   pedagogues, historians, and NI/cross-community readers is authorised (`D43`) to improve
   accuracy without acting as a hard gate blocking progress. Observe 5–8 returning learners
   on the Rockfleet opening and one-week follow-up.
3. **Mayo 9-chapter parity & bundle slimming** — bring
   [`content/mayo/grainne-1593.pack.draft.json`](content/mayo/grainne-1593.pack.draft.json)
   to authored learning-contract parity (`0/38 → 38/38`), resolve its remaining audio/store
   mismatches, and trim the ~560 MB app bundle footprint.

## Current state (2026-12-19)

### App & opening experience

- **Opening & navigation:** Gráinne-first arrival (`D38`) with spoken name and slower replay,
  whole-island 32-county atlas (licensed Tailte Éireann CC BY 4.0 + OSNI OGL boundaries,
  credited in Collection → Sources → *Map & archival credits*), custom **Tide** display
  typography, custom vector marks in `BrandMarks.swift` (icon, ogham wordmark, fada tick,
  ring of twenty, four animated tab glyphs, *Roth na bliana* calendar), geographic dossier
  zoom transitions, and Rockfleet page-turn choreography.
- **Shared Story + Learning runtime (`D21`, `D26`, `D27`, `D39`, `D40`):** One authored page
  sequence per county drives Story mode (no language gates) and Learning mode (one-screen
  activity shell across 9+ families, `IrishTextGrader` for fada/mutation/VSO diagnostics,
  inductive `F8` grammar discovery, `SoundLensDisclosure`, branching `C1` conversation,
  chapter-end word graduation into **Words you carry**, and 3-tier stability-adaptive
  `Ar Ais` recall).
- **Phase A fixes (2026-12-19):**
  - Fixed `AppState.AtlasProgress.init(from:)` so `D39` `graduatedCountyWords` persists
    across app restarts; added a `Codable` round-trip test in `AtlasProgressTests.swift`.
  - Upgraded `MayoDossierView` secondary labels from `Theme.inkFaint` to `Theme.inkSoft`
    and migrated `RoutePlace` to Dynamic Type (`.caption` / `.caption2`).
  - Updated `AtlasFlowUITests.auditScreens` so `.contrast` checks exclude elements scrolled
    outside the unobstructed viewport (behind system navigation/tab bars or offscreen) while
    continuing to fail on any visible contrast, clipping, or hit-region defect.
  - Archived pre-December logs to `docs/STATUS-ARCHIVE-2026.md` and recorded `D43`.

### County packs & phrase families

| Pack | Scope | Story / Learning | Exercises & contracts | Notes |
| --- | --- | --- | --- | --- |
| `mayo.grainne-1593.json` (bundled) | `representativeChapter` (1 ch) | 14.9 / 26.8 min | 13 / 13 authored, 6/6 distractors mapped | 2/20 words staged; active proof |
| `content/mayo/grainne-1593.pack.draft.json` | `completeCounty` (9 ch, 100 pages) | 86.2 / 104.1 min | **0 / 38 authored** (38 adapted), **0/24** distractors mapped | 20/20 words staged; 20 unbundled audio refs; `ainm.grainne-named` v1/v2 conflict |
| `offaly.cross-of-the-scriptures.json` (bundled) | `completeCounty` (6 ch) | 48.0 / 67.4 min | 30 / 30 authored, 24/24 distractors mapped | Review draft; 20/20 words staged |
| `dublin.sihtric-penny.json` (bundled) | `completeCounty` (6 ch) | 47.8 / 67.1 min | 30 / 30 authored, 24/24 distractors mapped | Review draft; 20/20 words staged |
| `meath.trim-de-lacy.json` (bundled) | `completeCounty` (6 ch) | 48.5 / 67.8 min | 30 / 30 authored, 24/24 distractors mapped | Review draft; 20/20 words staged |

- `PhraseFamilyCatalog` decodes both `.v1.json` and `.v2.json` schemas with county isolation;
  `ios/project.yml` bundles Mayo's v1 families plus the three v2 families referenced by
  Offaly (`cros`), Dublin (`ainm`), and Meath (`baile`).
- `tools/audit_chapter_binding.py check` passes with **0 blocking findings** (advisories:
  missing clips in the 9-chapter Mayo draft and the `ainm.grainne-named` store state conflict).

### Irish audio, pedagogy & Personal Atlas

- **Audio corpus:** **6,624** checksum-verified bundled MP3 clips across all 32 counties
  (714 phrase families, 7,060 authored v2 members, 6,269 unique normalized texts). Technical
  anomaly audit: 6,581 pass / 43 listening-review outliers / 0 quarantine; 2 Corca Dhuibhne
  clips semantically retired and excluded at runtime.
- **ElevenLabs balance (`D43`):** Prepaid ElevenLabs credits are **used up** (0 remaining).
  Generated video remains excluded as an Irish speech path (`D34`).
- **Pedagogy sidecar (`D33`):** `content/pedagogy/irish-explanations-v1.json` passes
  `validate_pedagogy_corpus.py check` (21 lessons, 203 lines, 148 unique Irish examples);
  authoring-only, not yet wired to the learner runtime.
- **Personal Atlas:** `personal-atlas-foundation.sqlite` holds **126,712** place records
  (**100,738** with Irish forms); **80** curated subjects (50 names / 30 places) carry
  authored context and bundled audio.

## Verification status

- **Baseline (through `18fa829` + Rockfleet page turns, 2026-12-18):**
  - **178 unit tests** and targeted UI suites passed on iPhone Air / 17 / 18 Pro simulators
    across light/dark appearances, `AX5` Dynamic Type, Reduce Motion, and off-main audio
    session serialization.
  - **iPhone 15 Pro Max (iOS 27.2.1):** opening, first listening task, background replay,
    largest-text flow, and dark Story path passed; mean debug launch to first responsive
    frame **0.98 s** (3 launches).
- **Phase A checks (2026-12-19):**
  - All 5 county packs pass `tools/validate_county_pack.py`; `validate_pedagogy_corpus.py check`
    and `audit_chapter_binding.py check` pass with 0 blocking errors.
  - Swift targets type-checked against the iOS Simulator SDK; full `xcodebuild test` +
    simulator visual inspection of the Phase A edits was **deferred** because free disk space
    (19.79 GB) sits below the 20 GB local-storage reserve.
- **Still unverified on physical hardware:** spoken VoiceOver walkthrough, live incoming-call
  interruption, Bluetooth/wired headset disconnection, on-device microphone record-and-compare,
  and observed returning-learner sessions.

## Active risks & technical debt

1. **Bundle footprint (~560 MB):** `ios/project.yml` currently bundles 373 MB of 32-county
   audio, 68 MB of video (9 of 19 MP4s exceed D28's ≤2 MB target, up to 8.4 MB), 64 MB in
   `Assets.xcassets`, 54 MB SQLite, plus test `Fixtures/` and legacy `journey.json`.
2. **Mayo 9-chapter draft lag:** `content/mayo/grainne-1593.pack.draft.json` needs authored
   learning contracts (`0/38`), distractor mappings (`0/24`), and resolution of 20 unbundled
   audio references before replacing the 1-chapter Rockfleet pack.
3. **Runtime QA flag unused:** `Speech.swift` supports `requiresApprovedQA`, but no call site
   currently enforces it; keep provenance honest in UI/metadata as expert feedback arrives.
4. **Monolithic Swift files:** `CountyExerciseSystem.swift` (3,270 LOC) and
   `CountyStoryPack.swift` (1,883 LOC) should be split by responsibility before scaling
   content further.
5. **Advisory expert outreach (`D43`):** Historian, Irish pedagogue, native-speaker audio, and
   NI cross-community outreach (`docs/editorial/BOARD-RECRUITMENT.md`) has not yet been sent.
   It no longer blocks progress, but early feedback remains high-leverage for accuracy and
   cultural legitimacy.
