# STATUS

*Project: An Turas (working title) — an iOS app for learning Irish through the real
stories and places of Ireland. Updated 2026-12-19.*

For July–December 2026 phase logs and the full D32 harvest ledger, see
[`docs/STATUS-ARCHIVE-2026.md`](docs/STATUS-ARCHIVE-2026.md). Durable rules live in
[`PRODUCT.md`](PRODUCT.md), [`DESIGN.md`](DESIGN.md), and [`docs/DECISIONS.md`](docs/DECISIONS.md).

## Current focus

Phases A, B (advisory outreach), and C (Mayo 9-chapter contract parity, bundle slimming,
and Swift modularization) are implemented on `main`. Next priorities:

1. **Simulator & device verification** once local disk headroom clears the 20 GB build
   reserve: run the full XCTest unit suite (including `SpeechCatalogTests` against
   `BundledAudio` and `AtlasProgressTests` D39 round-trip persistence) plus
   `testScrollAuditLight`/`Dark` and inspect `MayoDossierView` and the recompressed MP4s
   on an iPhone simulator; complete physical-device spoken VoiceOver, live call/headset
   interruption, and microphone checks.
2. **Informal learner observation & outreach follow-up** — respond to replies from the 8
   advisory outreach emails sent 2026-12-19 (`docs/editorial/BOARD-RECRUITMENT.md`) and
   observe 5–8 returning learners on the Rockfleet build and one-week recall.
3. **Promote the 9-chapter Mayo pack** — resolve the remaining 10 unrecorded `modelText`
   sentence lines (or bind/adapt them cleanly) and swap `content/mayo/grainne-1593.pack.draft.json`
   into the bundled Mayo slot once simulator-verified.

## Current state (2026-12-19)

### App & opening experience

- **Opening & navigation:** Gráinne-first arrival (`D38`) with spoken name and slower replay,
  whole-island 32-county atlas (licensed Tailte Éireann CC BY 4.0 + OSNI OGL boundaries,
  credited in Collection → Sources → *Map & archival credits*), custom **Tide** display
  typography, custom vector marks in `BrandMarks.swift`, geographic dossier zoom
  transitions, and Rockfleet page-turn choreography.
- **Shared Story + Learning runtime (`D21`, `D26`, `D27`, `D39`, `D40`):** One authored page
  sequence per county drives Story mode and Learning mode (`IrishTextGrader`, inductive `F8`
  grammar discovery, `SoundLensDisclosure`, branching `C1` conversation, chapter-end word
  graduation into **Words you carry**, and 3-tier stability-adaptive `Ar Ais` recall).
- **Phase A–C engineering completed (2026-12-19):**
  - Fixed `AppState.AtlasProgress.init(from:)` so `D39` `graduatedCountyWords` persists
    across app restarts; added a `Codable` round-trip test in `AtlasProgressTests.swift`.
  - Upgraded `MayoDossierView` secondary labels to `Theme.inkSoft` and migrated `RoutePlace`
    to Dynamic Type (`.caption` / `.caption2`); scoped `AtlasFlowUITests.auditScreens`
    contrast filtering to the unobstructed viewport.
  - Sent 8 brief advisory outreach emails via Gmail (`D43`) to Connacht/TEG pedagogy,
    early-modern Irish history, and NI cross-community contacts
    (`docs/editorial/BOARD-RECRUITMENT.md`).
  - Upgraded `content/mayo/grainne-1593.pack.draft.json` (rev 9) to full authored
    `learningContract` parity (`38/38` authored, `24/24` distractors mapped).
  - Slimmed the shipping app bundle from ~560 MB to ~160 MB: added `tools/sync_app_audio.py`
    to sync only the **227 referenced clips (11.7 MB)** (+ 2 excluded manifest rows) into
    `ios/AnTuras/Resources/BundledAudio/`, excluded the full 373 MB harvest (`Resources/Audio`),
    `journey.json`, `chapter*.json`, and `.DS_Store` in `ios/project.yml`, and recompressed
    all 9 oversized MP4 loops under D28's ≤2 MB target (71.4 MB → 26.4 MB).
  - Modularized `CountyStoryPack.swift` (into `CountyStoryPack.swift`,
    `CountyStoryPackValidator.swift`, `CountyStoryPackCatalog.swift`) and
    `CountyExerciseSystem.swift` (into `CountyExerciseSystem.swift`,
    `CountyExerciseChoiceAndDialogueSurfaces.swift`,
    `CountyExerciseInteractiveSurfaces.swift`, `CountyExerciseGallery.swift`) and
    regenerated `ios/AnTuras.xcodeproj`.

### County packs & phrase families

| Pack | Scope | Story / Learning | Exercises & contracts | Notes |
| --- | --- | --- | --- | --- |
| `mayo.grainne-1593.json` (bundled) | `representativeChapter` (1 ch) | 14.9 / 26.8 min | 13 / 13 authored, 6/6 distractors mapped | 2/20 words staged; active proof |
| `content/mayo/grainne-1593.pack.draft.json` | `completeCounty` (9 ch, 100 pages) | 86.2 / 104.1 min | **38 / 38 authored**, **24/24** distractors mapped | 20/20 words staged; 10 non-listening `modelText` sentences lack clips; rev 9 |
| `offaly.cross-of-the-scriptures.json` (bundled) | `completeCounty` (6 ch) | 48.0 / 67.4 min | 30 / 30 authored, 24/24 distractors mapped | 20/20 words staged |
| `dublin.sihtric-penny.json` (bundled) | `completeCounty` (6 ch) | 47.8 / 67.1 min | 30 / 30 authored, 24/24 distractors mapped | 20/20 words staged |
| `meath.trim-de-lacy.json` (bundled) | `completeCounty` (6 ch) | 48.5 / 67.8 min | 30 / 30 authored, 24/24 distractors mapped | 20/20 words staged |

- `PhraseFamilyCatalog` decodes both `.v1.json` and `.v2.json` schemas with county isolation;
  `ios/project.yml` bundles Mayo's v1 families plus the three v2 families referenced by
  Offaly (`cros`), Dublin (`ainm`), and Meath (`baile`).
- `tools/audit_chapter_binding.py check` passes with **0 blocking findings**.

### Irish audio, pedagogy & Personal Atlas

- **Shipping audio (`BundledAudio/`):** **227** referenced MP3 clips (**11.7 MB**) plus the
  2 retired Corca Dhuibhne manifest exclusions, synced reproducibly by
  `tools/sync_app_audio.py`.
- **Full harvest archive (`Resources/Audio/`, excluded from `.app`):** **6,624**
  checksum-verified MP3 clips across all 32 counties (714 phrase families, 7,060 authored v2
  members, 6,269 unique normalized texts) retained intact for authoring and reconciliation
  tools.
- **ElevenLabs balance (`D43`):** Prepaid credits are **used up** (0 remaining). Generated
  video remains excluded as an Irish speech path (`D34`).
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
- **Phase A–C checks (2026-12-19):**
  - All 5 county packs pass `tools/validate_county_pack.py`; `validate_pedagogy_corpus.py check`,
    `audit_chapter_binding.py check` (0 blocking errors), and Python validator unit tests pass.
  - `AnTuras` and `AnTurasUITests` type-check cleanly after modularization and `xcodegen generate`.
  - Full `xcodebuild test` + simulator visual inspection of Phase A & C edits remains queued
    until local disk headroom clears the 20 GB build reserve.
- **Still unverified on physical hardware:** spoken VoiceOver walkthrough, live incoming-call
  interruption, Bluetooth/wired headset disconnection, on-device microphone record-and-compare,
  and observed returning-learner sessions.

## Active risks & technical debt

1. **Remaining ~160 MB bundle size:** `Assets.xcassets` (64 MB) and
   `personal-atlas-foundation.sqlite` (54 MB) are now the largest bundled assets (down from
   ~560 MB after audio pruning and video recompression).
2. **Mayo 9-chapter promotion:** 10 non-listening `modelText` sentences in the 9-chapter
   draft have no matching clip in the frozen harvest (`D43`, 0 ElevenLabs credits left);
   decide whether to keep them silent/rebind to existing clips before promoting the full
   9-chapter pack into the bundled Mayo slot.
3. **Runtime QA flag unused:** `Speech.swift` supports `requiresApprovedQA`, currently unused
   at call sites; keep provenance truthful in metadata as advisory expert feedback arrives.
