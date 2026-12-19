---
name: An Turas
description: A living historical atlas for learning Irish through the real stories of Ireland.
colors:
  limestone: "#ECEDE7"
  limestone-raised: "#F7F7F2"
  limestone-sunk: "#E2E4DB"
  shore-night: "#131714"
  shore-raised: "#1C211C"
  shore-sunk: "#0E120F"
  ink: "#23281F"
  ink-dark-mode: "#D9DCD1"
  ink-soft: "#5A6153"
  ink-soft-dark-mode: "#9AA294"
  ink-faint: "#8B917F"
  boundary: "#CBCEC1"
  stone: "#AEB4A6"
  moss: "#4C6647"
  moss-dark-mode: "#95B28B"
  lichen: "#8F7414"
  rust: "#A34D3B"
  atlas-green: "#16803A"
  atlas-gold: "#B8860B"
  atlas-white: "#FFFDF6"
  atlantic: "#111C22"
  storm: "#33464C"
  weathered-gold: "#9A7618"
  salt: "#F2F3EC"
typography:
  display:
    fontFamily: "Tide, New York, Georgia, serif"
    fontSize: "34pt"
    fontWeight: 400
    lineHeight: 1.12
    letterSpacing: "normal"
  headline:
    fontFamily: "Tide, New York, Georgia, serif"
    fontSize: "28pt"
    fontWeight: 400
    lineHeight: 1.18
    letterSpacing: "normal"
  title:
    fontFamily: "Tide, New York, Georgia, serif"
    fontSize: "22pt"
    fontWeight: 400
    lineHeight: 1.25
    letterSpacing: "normal"
  body:
    fontFamily: "SF Pro, -apple-system, sans-serif"
    fontSize: "17pt"
    fontWeight: 400
    lineHeight: 1.35
    letterSpacing: "normal"
  label:
    fontFamily: "SF Pro, -apple-system, sans-serif"
    fontSize: "12pt"
    fontWeight: 600
    lineHeight: 1.2
    letterSpacing: "1.6pt"
rounded:
  none: "0pt"
  control: "4pt"
  compact: "7pt"
  container: "10pt"
  sheet: "20pt"
spacing:
  xxs: "4pt"
  xs: "8pt"
  sm: "12pt"
  md: "16pt"
  lg: "22pt"
  xl: "28pt"
  xxl: "48pt"
components:
  button-primary:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.limestone}"
    typography: "{typography.body}"
    rounded: "{rounded.control}"
    padding: "13pt 22pt"
    height: "44pt"
  evidence-container:
    backgroundColor: "{colors.limestone-raised}"
    textColor: "{colors.ink}"
    rounded: "{rounded.container}"
    padding: "16pt"
  selected-chip:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.limestone}"
    typography: "{typography.label}"
    rounded: "{rounded.compact}"
    padding: "9pt 13pt"
  editorial-opening:
    backgroundColor: "{colors.limestone}"
    textColor: "{colors.ink}"
    typography: "{typography.display}"
    rounded: "{rounded.none}"
    padding: "8pt 20pt 28pt"
  editorial-image-hero:
    backgroundColor: "{colors.atlantic}"
    textColor: "{colors.salt}"
    typography: "{typography.display}"
    rounded: "{rounded.none}"
    padding: "24pt"
---

# Design System: An Turas

## Overview

**Creative North Star: “The Living Field Journal”**

An Turas should feel like opening a field journal beside an artifact: intimate, tactile, and precise, with the whole island just beyond the page. “Limestone day” and “night on the shore” provide quiet, mineral surfaces; moss, lichen, rust, and the atlas flag colors act as evidence marks rather than decoration. Storytelling can be cinematic, but the controls remain unmistakably native iOS.

The interface alternates registers—map, person, place, evidence, source, language, practice, and collection—so depth comes from changing the learner's mode of attention rather than adding card stacks or exposition. Calm negative space and a narrow reading measure let words and objects carry the screen. Dark Mode is a true shore-at-night counterpart, never a neon reskin.

Every surface has one authored anchor. It can be a real person, landscape, object, map, phrase, document, or a typographic proposition. Image-led and text-led surfaces share the same editorial grammar: an intentional opening, a clear reading sequence, restrained supporting detail, and one evident next action. The approved Gráinne person page is the reference composition for image-led identity surfaces: wide atmospheric image, live text composed into available space, and a full-width editorial reflow at accessibility sizes.

This system rejects generic language-app gamification, “plastic shamrock” Irishness, solemn digital-museum distance, fictional-history role-play, and interface novelty that breaks trusted iOS behavior.

**Key Characteristics:**

- Mineral, adaptive surfaces with high-contrast botanical accents.
- Serif-led editorial moments inside a system-native interaction shell.
- Evidence, uncertainty, and provenance made visible without production jargon.
- Tactile feedback that is brief, physical, and optional under Reduce Motion.
- Spacious reading views balanced by compact atlas and practice controls.
- One dominant anchor with copy composed around it, never attached as an afterthought.

## Colors

The palette is drawn from limestone, vegetation, oxidized metal, and the shoreline at night; it is restrained everywhere except where atlas progress must read instantly.

### Primary

- **Moss:** The principal interactive tint for links, pronunciation, current language focus, selected evidence, and positive learning state. Its rarity makes it meaningful.
- **Limestone / Shore Night:** The adaptive canvas. Use limestone in light appearance and the deep green-black shore surface in dark appearance.

### Secondary

- **Lichen:** Marks language lenses, archival notes, and moments that need an ochre distinction without implying completion.
- **Rust:** Reserved for correction, friction, destructive actions, or historically material emphasis. It is not a general decorative accent.

### Tertiary

- **Atlas Green, Atlas Gold, and Atlas White:** A deliberately higher-contrast progress vocabulary: green is the county in play, gold is a story carried, and white is waiting. Always pair these colors with shape, label, or state text.

### Neutral

- **Ink:** Primary text and the filled primary-action surface.
- **Ink Soft:** Supporting prose and explanatory labels that must remain comfortably readable.
- **Ink Faint:** Metadata only; never use it for essential instructions or long body copy.
- **Raised, Sunk, Boundary, and Stone:** Establish surface hierarchy, separators, disabled state, and cartographic structure without relying on shadows.
- **Atlantic and Storm:** Deep blue-green narrative fields for exposed coast, crossing, pressure, and later-story cinematic passages. These are authored story surfaces, not a second generic dark theme.
- **Weathered Gold and Salt:** Warm, legible partners for archival detail and primary text over Atlantic or Storm imagery. Salt is preferred to stark white in narrative heroes.

### Named Rules

**The Evidence-Mark Rule.** Evidence state is a quiet, inspectable primitive—not a badge system. In the main reading flow, place one small, familiar SF Symbol beside a material claim; give it a 44 pt hit target, a complete accessibility label, and a tap path to the claim's status, sources, competing readings, and review history. Do not print “recorded,” “supported interpretation,” or similar taxonomy repeatedly beside ordinary prose. Persistent text labels are reserved for disputed, traditional, reconstructed, unknown, or otherwise consequential boundaries. Accent color may reinforce the mark but never carries its meaning alone.

**Evidence-mark symbols (provisional; lock after usability and expert review):** `doc.text` for a recorded source, `info.circle` for an interpretation, `questionmark.circle` for a possibility or unknown, `quote.bubble` for tradition, and `arrow.triangle.branch` for competing or disputed readings. These are implementation candidates, not yet immutable brand assets; test recognition, VoiceOver language, and cross-cultural meaning before freezing them.

**The Flag-without-a-Flag Rule.** Atlas green, gold, and white communicate progress, not nationalism; never spread the trio across unrelated controls or ornamental backgrounds.

**The Adaptive Pair Rule.** Every custom color must ship as a tested light/dark pair and remain distinguishable with Increased Contrast and without color alone.

**The Pressure-Follows-Story Rule.** Darker, tighter, and more cinematic treatments appear only when the historical account gains pressure. Early encounters remain open and observational; later Gráinne episodes may move through Atlantic into Storm as the 1593 journey closes around her. Never use dramatic color merely to make an ordinary utility screen feel important.

## Typography

**Display font.** Use Tide Regular for the An Turas wordmark, screen and story headings, featured names and places, and short Irish lines to hear or repeat. Its fadas and rounded capitals are clearest when the words have room. Keep New York for reading passages, dense source material and answer choices. Use SF Pro for navigation, controls, instructions and metadata.

Preserve Tide’s own spacing and scale it with Dynamic Type. The wordmark starts at 30 pt and the opening headings at 44 pt. The Maigh Eo and Clew Bay labels scale from 21 to 28 pt beside their markers. Island story names start at 19 pt on the map and 22 pt in the stacked layout.

**Body Font:** SF Pro through SwiftUI system text styles  
**Label/Mono Font:** SF Pro for labels; SF Mono only for dates, inscriptions, coordinates, and source-like strings

**Character:** Editorial serif type gives stories, Irish phrases, names, and artifacts a human cadence. San Francisco carries navigation, instructions, controls, metadata, and dense learning UI so the app stays legible and native.

### Hierarchy

- **Display** (Tide Regular, 34 pt, 1.12) for screen and story titles, featured names and completed exercises.
- **Headline** (Tide Regular, 28 pt, 1.18) for secondary titles such as the July petition.
- **Title** (Tide Regular, 22 pt, 1.25) for section headings and short Irish phrases.
- **Body** (regular, 17 pt reference, 1.35): Exposition and instructions, normally limited to roughly 65–70 characters per line.
- **Label** (semibold, 12 pt reference, 1.6 pt tracking): Sparse contextual markers such as place, date, or register. Sentence case is the default; uppercase is reserved for short archival or cartographic labels.

### Named Rules

**The Two-Voice Rule.** Serif speaks for story, names, quoted language, and evidence; sans serif speaks for the interface. Never use display serif for buttons, tabs, settings, or dense metadata.

**The Living Type Rule.** The point sizes above describe the current hierarchy, not fixed geometry. Production components must migrate to Dynamic Type styles and survive accessibility sizes without clipping.

**The Sparse Label Rule.** Do not place a tracked uppercase eyebrow above every heading. Use a contextual label only when it conveys real place, time, evidence, or language-register information.

**The Open-Space Rule.** Text belongs in an image only when the composition provides a calm, legible field for it. Place live text in sky, sea, wall, paper, shadow, or other low-detail negative space; preserve the face, object, handwriting, coastline, and other evidence-bearing detail. If no viable field exists, move the copy into a full-width editorial band rather than squeezing it beside the image.

## Elevation

An Turas is flat by default. Depth comes from tonal layering—limestone, raised, and sunk surfaces—plus separators, scale, and controlled overlap. Shadows are structural exceptions for map labels or transient elements that must separate from complex cartography; sheets use native system presentation and material behavior.

### Shadow Vocabulary

- **Map Label Lift** (`0 2pt 4pt rgba(35, 40, 31, 0.08)`): The only routine custom shadow, used to keep a small label legible over map detail. Never combine it with a heavy border or apply it to ordinary cards.

### Named Rules

**The Flat-Field Rule.** Surfaces sit in the same physical world until hierarchy or interaction requires separation. If every container casts a shadow, the journal metaphor has collapsed into a card dashboard.

## Components

Components should feel carved, placed, or revealed—never glossy. Standard iOS navigation and controls remain standard; custom styling belongs to the content and evidence layer.

### Buttons

- **Shape:** Compact, nearly square corners (4 pt) with a minimum 44 pt touch target.
- **Primary:** Ink fill, limestone text, semibold SF Pro, and 13 × 22 pt internal padding. One dominant primary action per screen.
- **Pressed / Focus:** A brief scale to 0.965 and opacity to 0.82 may provide tactile give, paired with light haptics. VoiceOver and keyboard focus retain clear native feedback. Reduce Motion removes scale.
- **Secondary / Ghost:** Use native plain or bordered button treatments with moss tint. Do not invent decorative button families.

### Chips

- **Style:** Compact 7 pt corners, short labels, and 9 × 13 pt padding. Unselected chips use a raised neutral surface; selected chips invert to ink and limestone.
- **State:** Use for bounded view filters or evidence categories, never as a substitute for navigation. Each state needs text and selection semantics.

### Cards / Containers

- **Corner Style:** Quietly curved (8–12 pt), never pill-shaped. Exercise response tiles are the exception at 14 pt (see Full-screen exercises).
- **Background:** Raised for discrete evidence or exercises; sunk for inset explanation and reflection.
- **Shadow Strategy:** None at rest. Use a one-point boundary only when adjacent tonal layers do not separate clearly.
- **Internal Padding:** 16 pt default, 20–22 pt for dossier-scale containers.
- **Structure:** Prefer editorial sections, lists, maps, and full-bleed evidence over grids of identical cards.

### Editorial Openings

- Every screen begins with one visual proposition: an image-led hero, a text-led editorial opening, or a functional instrument such as the island map. Do not stack a generic title block above a second competing hero.
- A text-led opening uses a meaningful contextual label when available, one serif title, and no more than one short orientation paragraph. Give the group tight internal spacing (8–12 pt), then 24–32 pt before the next section.
- Keep explanatory prose to a comfortable reading measure while allowing the opening itself to use the full available width. The empty space is part of the composition.
- On compact screens use roughly 20–22 pt horizontal page insets. Use a consistent centered reading column on wide layouts rather than letting prose stretch edge to edge.

### Image-led Heroes

- Generated and commissioned image assets are entirely text-free. Names, translations, dates, evidence status, portrait interpretation, routes, and calls to action are live SwiftUI text and controls.
- The hero spans the complete content width. Prefer a purposeful wide or full-bleed crop with one clear subject and usable negative space; never present a portrait as a small rounded sticker beside a title.
- Compose text into the open field of the image with tested contrast and a restrained scrim only where necessary. Do not draw decorative leader lines from an image to adjacent copy.
- Faces, artifacts, documents, inscriptions, and mapped coastlines must not be covered by copy. Treat them as evidence-bearing detail, even when the image is interpretive.
- At accessibility text sizes, recompose instead of shrinking: keep the image wide and move all copy into a full-width editorial band directly below or over a safe tonal field. Preserve reading order and meaning.
- Portraiture must be identified as interpretive in accessible and nearby editorial context, but that qualification must not be burned into the image or repeated as a decorative badge.

### Text-led Equivalence

- A surface does not need an image to feel authored. Let a decisive phrase, person name, question, place, or record excerpt become the anchor through serif scale, asymmetry, a deliberate reading measure, and open space.
- Do not invent decorative illustration to fill a gap. Use imagery only when it adds place, person, object, evidence, atmosphere, or a necessary abstract/literary idea.
- Text-led surfaces use rules, lists, tonal changes, or semantic spacing to establish sequence. They do not compensate with nested cards, oversized icons, or repeated eyebrow labels.

### Inputs / Fields

- **Style:** Use native SwiftUI fields, text editors, toggles, pickers, and segmented controls with moss tint and semantic backgrounds.
- **Focus:** Preserve system focus behavior and add no ornamental glow.
- **Error / Disabled:** Error uses rust plus an icon and plain-language explanation. Disabled state reduces emphasis but must remain readable.

### Navigation

- Use `NavigationStack` for hierarchy, native back behavior, sheets for self-contained tasks, and a tab bar only if the product stabilizes around two to five true top-level destinations.
- Preserve edge-swipe back, safe areas, large-title conventions where appropriate, and native sheet dismissal. Full-screen covers are reserved for genuinely immersive story encounters.
- Open on Gráinne’s labelled imagined portrait. Offer her spoken name and “Follow Gráinne”. Show the whole island next, then move into Clew Bay when the learner selects Mayo. Keep name and place search in the header. At the July questions, let the reader enlarge the handwriting, hear the Irish name again and open the source guide.
- On reading pages, let a person, a place or a question lead. Give a diagram a scale only when the source supports it. Clear the previous page before fading in new text. With Reduce Motion, replace the page immediately.
- Keep Rockfleet in view when the learner first hears *caisleán*. Keep corrections beside the choice and bring the meaning into view after success, including at accessibility text sizes.
- Let the learner replay matched words on completion across any matching exercise, and replay spoken answers after construction or typing whenever bundled audio exists. In typed recall and production, ignore trailing sentence punctuation, pinpoint missing fadas or word-order inversions in plain language while leaving the answer editable, and offer model audio during hints or recovery.
- Expose brief, inspectable sound-to-spelling cues alongside slow replay where Irish orthography (broad/slender consonants, lenited digraphs, fada vowel length) diverges from English habits.
- Show the same Rockfleet memory at the chapter ending and in An Cnuasach. Lead with the labelled coastal illustration, offer each encountered word as a replay button and let readers reopen the source notes they saw. On the Words shelf, label preview words separately and exclude them from county totals.
- Offer “Try the Irish” after Story mode and “Return to the island” after Learning mode. The Story tab offers the saved page or a clearly labelled revisit.
- Choose Story or Learning mode at the county opening. Allow changes from the chapter menu rather than adding a persistent segmented control to every page. Switching mode preserves shared progress and continues at the next incomplete visible page.

### Full-screen exercises

- Every exercise occupies its own page between story pages. Do not embed a sequence of answer buttons inside a narrative card and call it a learning flow.
- Use one stable activity anatomy: native close or back action and quiet progress;
  optional short context; one large prompt; one dominant response area; one primary
  action above the safe area; diagnostic feedback in the same screen; then one
  continue action. Do not vary this hierarchy merely to make activity families look
  more different.
- At standard text sizes, aim to keep the complete task and primary action within one
  viewport. At accessibility sizes, allow the page to scroll as one coherent
  composition without hiding the task, current response, verdict, or action.
- Use a shared state sequence: unanswered → response formed → checked → diagnostic
  feedback or complete → retry or continue. Feedback appears beside the response area,
  names what did or did not fit in plain language, and never relies on color, shake,
  sound, or haptics alone.
- Response tiles share one anatomy across families: 14 pt corners, a hairline boundary
  at rest, the 3 pt tactile lip, and 64 pt minimum height (72 pt matching tiles, 48 pt
  bank chips). Every tappable element on an exercise page uses this anatomy, so the
  page never leaves the learner guessing what is pressable.
- Committed states are filled, not merely outlined: pale moss fill for the selected
  response, deeper moss for the confirmed-correct one, pale rust for the incorrect
  one — each paired with its icon and plain-language text so no state rides on color
  alone. An unmarked selected state is a defect, not subtlety.
- The page composes as a stage: the prompt pins to the top, the response surface holds
  the flexible middle, banks and option lists settle into the lower half, and the
  primary action stays above the safe area. Content must not huddle at the top leaving
  a dead middle.
- An empty answer area still reads as a destination: ruled lines in the construction
  tray, dashed underscores in cloze gaps. The learner should see where the work lands
  before they place it.
- One hero per screen. When a prompt carries both audio and reading material, one
  leads and the other demotes to a small accessory or disclosure; never stack two
  competing prompt surfaces.
- Rate and replay utilities (slow playback, rehear) are caption-scale accessories
  beside the primary audio control, never peer capsules competing with it.
- Single-choice families—listen and choose, picture or map selection, and single-answer
  fill-in-the-blank—check on selection, so the primary action carries Continue rather
  than Check. Multi-part families keep an explicit Check and stay editable until it is
  pressed. A wrong selection shows its diagnostic immediately and stays repairable: the
  next touch changes the answer in place rather than restarting the task.
- Keep instructions, controls, verdicts, and progress in SF Pro. The story serif may
  carry Irish, a quotation, or a source excerpt inside the working area, but it does
  not turn routine interface copy into an editorial display.
- The response family supplies the working area, not a new page composition: picture or
  map choice; sentence tiles; native text input; cloze; audio choice or dictation;
  record and compare; matching; comprehension; or progressive reveal. A container—
  conversation, radio, mistake review, word practice, or completion—arranges families
  across turns or segments; it does not invent a new page composition either.
- For every listen-and-choose task, enable answers and hints once playback starts at either speed. If playback fails, offer another attempt or a skip without credit. Reveal the Irish and its meaning together after a correct answer.
- Write plausible alternatives that test the same distinction. Check whether length alone gives away the correct answer across the pack.
- Count the same visible pages in the chapter and its menu. Label optional pages in the selected mode and keep completion requirements separate.
- Listening may begin with a word, but phrase and sentence work becomes the default
  after introduction. Recognition formats provide entry and diagnosis; the county
  sequence must later require retrieval or production.
- Picture choice uses a historically, geographically, or linguistically meaningful
  image, map region, object, or document detail. Do not introduce generic clip art or
  a decorative image merely because the response family has picture-shaped slots.
- Sentence tiles may provide the first supported construction, but a later screen
  removes the tiles. Multiword units stay intact when syntax rather than spelling is
  the target.
- Matching is brief and purposeful: establish distinctions, then leave the matching
  surface. It is not a mastery screen and does not earn clean-recall credit by itself.
- Conversation uses authored, reviewed turns. Branches may respond differently to the
  learner's choice, but no runtime model invents Irish or historical participation. A
  historical-bounded conversation never casts the learner as an undocumented actor; a
  present-day one lets them speak as themselves. Turns alternate alignment—partner
  leading, learner trailing—so speaker identity reads spatially; settled history dims
  while the active turn stays full strength.
- Grammar discovery reveals worked cases in the authored order and withholds the rule
  until the learner has produced it. The reveal is the response area, not decoration
  around one.
- Radio-style activities keep audio primary, provide segment replay and a visible
  transcript or meaning route, and interrupt only when a response improves attention
  or comprehension.
- Mistake review returns to the original story, sound, sentence, or misconception.
  **Words you carry** practice preserves each word's first place, audio, sound cue, example, and
  later uses, graduating lifecycle-complete words chapter by chapter (`N of 20` on the ring) while county gold awaits all twenty. Scheduled return in **Ar Ais** scales from contextual recognition/cloze to sentence construction to typed recall as stability grows. Neither surface presents overdue counts or accumulated debt.
- Completion states summarise capabilities and carried material, not points,
  accuracy theatre, rewards, or emotional pressure.
- Word tiles, match targets, audio buttons, fada keys, record controls, and answer rows have 44 pt minimum targets. Drag interactions always have a tap or selection alternative.
- Speaking presents the model, record, playback, and compare actions without a score. If microphone permission is denied, explain the limitation and offer a non-recording continuation.
- Correctness is restrained: a checkmark, concise verdict, and optional light haptic are sufficient. Do not add hearts, XP, streaks, confetti, mascot reactions, or artificial delays.

### Atlas and Evidence

- Keep four destinations. Explore in An tOileán, resume the saved chapter in An Scéal, revisit saved material in An Cnuasach and return to a familiar word or the calendar in Ar Ais.
- Give the island room. Keep one search entry, a story filter and a county list beside the map. Put story labels clear of the coast and connect them to their sites. A learner can select a story directly or explore a county by its boundary or name.
- Above the Extra Large text size, move the four story labels into full-width rows below the island. Keep the sites tappable and put the stories before the county paths in VoiceOver order. Each story should have one accessible label.
- Keep notes and credits outside the manuscript. Let the learner enlarge the page, move around it and change the zoom with labelled controls. Show the same percentage visually and in the accessibility value. Closing the image returns to the same source.
- Offer only periods and themes represented by the available stories. Keep the county geography visible when filtering.
- Lead a name or place result with the short answer and any limits on family claims. Let the reader open the history and records when ready.
- Carry the chapter illustration and its preview label into the saved memory and return visit. At accessibility sizes, put the caption below the image. Let the learner recall a word or completed sentence before revealing it. Offer replay when the exact clip exists. End the round after the last item and let the learner choose whether to repeat it.
- Evidence views lead with the surviving object or source, then expose provenance, interpretation, and language earned from it. The full evidence taxonomy belongs in the opened detail, not repeated through the story surface. Reconstruction and consequential dispute still require visibly different entry and exit treatment.

### Brand Marks

- **Main navigation.** Keep the native tab bar and its Irish labels. An tOileán closes the ring around Ireland. An Scéal turns one page. An Cnuasach fans out bookmarked cards. Ar Ais turns a return arrow around the listening wave. Keep each drawing centred above its label as it moves. Animate once on selection, never while waiting. Reduce Motion shows the settled drawing immediately.
- **App icon — Éire sa bhfáinne.** The island in salt inside a weathered-gold ring on Atlantic ground. It carries no letters. `tools/render_app_icon.swift` draws it from the same outline as `IrelandShape.swift` and writes the default, dark, and tinted appearances.
- **Wordmark — ogham underline.** "An Turas" is set in the story serif. TURAS is cut in ogham on a stemline beneath the second word, following the same stroke grammar as `Ogham.swift`. It appears once, at the first-run opening, where it replaces the name in the screen's context label. It carves in left to right on first appearance; Reduce Motion shows it already carved. Its accessible name is "An Turas", and the ogham is not read out separately.
- **Fada tick.** A correct verdict uses a tick whose long stroke is a síneadh fada: thin at the foot, flared toward a rounded head. It draws once, short stroke first. It replaces `checkmark` and `checkmark.circle.fill` in exercise verdicts, completion capabilities, conversation learner rows and review results. It is decorative, so the verdict text carries the meaning.
- **Ring of twenty.** A county's twenty words appear as notches cut into a hairline ring. Carried notches are longer and in atlas gold, so the count does not rely on colour. The notches fill in order on first appearance. The accessible name is "N of 20 words carried". On the Words shelf the ring replaces the plain "20" numerals.
- **Listening.** A play triangle with two sound arcs invites a first listen. An open return arrow around the triangle means replay. A long swell beneath it means slower playback. Keep **Slower** or **Slow** beside the swell. The disc and caption form one button. Only the active speed moves. Normal playback shows five moving strokes, with ripples in the lesson disc. Slow playback traces the swell. These motions indicate playback, never loudness or pronunciation quality. Reduce Motion holds the active shape still.
- **Reading.** An open book carries lines for Story and a play triangle on the facing page for Learning. Use the bound contents page for the chapter menu and the island outline inside its ring for the return to Ireland.
- **County objects.** The ringed cross, penny and keep above water identify the type of object. Omit the finer cuts at list size. These signs must never stand in for an image of the surviving object or supply imagined evidence such as inscriptions.
- **Review at actual size.** Use the Glyph Lab preview in `BrandMarks.swift` to compare small and large marks in both appearances and try the playback states. The enclosing control owns the accessible name. Check the full control in its screen, including large text and a cancelled press.
- **Story labels.** The ship, high cross, penny and keep tie each story to its site. Pressing a label emphasises the corresponding county and pin. The ring marks the current site. A tick inside the pin means the county is complete. Keep the county list available independently of the filter.
- **Rockfleet.** The ship, shoreline and tower share a waterline. In the first listening task show all three drawings beside the English choices, with equal emphasis. The drawings give context without revealing the Irish.
- **Sources.** Use papers and a standing stone to identify source types on the shelf. Keep evidence status symbols in the text. The drawings carry no invented writing.
- **Roth na bliana and the quarter days.** The calendar shows the year as a ring: twelve month notches, with Imbolc, Bealtaine, Lúnasa and Samhain cut deeper and named beside their horizon glyphs (a first shoot, a high sun, three stalks, a crescent). A gold mark travels round from the turn of the year to today; Reduce Motion places it directly. The wheel names the next quarter day but shows no countdown. VoiceOver reads it as one element: today, the next quarter day, and all four dates.
- Further marks come from the Glyph Lab (`art/exploration/glyph-lab/`) one batch at a time. They live in `BrandMarks.swift`. A mark replaces an SF Symbol only when it says something the symbol cannot, and it keeps the symbol's accessible name and hit area.

### Motion and Haptics

- When a learner presses a story label, light up the county and pin together. Open the dossier from the tapped label or site. Let the landscape show through the surveyed county outline before it fills the picture. Keep the type and controls in place.
- At Rockfleet, open the illustration along the waterline. Clear the mode choices before the first lines rise into view. Back returns to the control the learner used, preserving the reading position. Use the standard navigation transition when there is no visible source. Reduce Motion skips both the zoom and the picture reveals.
- Inside a chapter, bring the next page in from the right and the previous page from the left. Keep the footer in place. The point on the progress line fills for an exercise and opens again for reading.
- When the first listening prompt uses the opening view of Rockfleet, pause the water and narrow the picture around the tower. Let other exercises rise into view and the story settle back down after an answer. Replace controls immediately and skip the movement with Reduce Motion.
- `settle` is the standard state transition; `rise` is reserved for story beats; `pop` is limited to small marks such as carving strokes and locks.
- Choice and matching tiles move down by the depth of their lower edge on press. A matching word has a filled point, available meanings have open points, and a correct pair joins with a line. Keep the other tiles responsive as the line draws. Reduce Motion leaves the tile in place and shows the line immediately.
- In the Rockfleet word list, hiding meanings keeps Irish playback available. Hide the English from VoiceOver too. The learner can uncover one meaning or all of them without changing progress.
- Motion communicates arrival, state, spatial continuity, or physical response. It must never delay the learner's task.
- Reduce Motion replaces staggered movement, springs, shakes, and map travel with immediate changes or short crossfades. Haptics reinforce consequential touch but never become required feedback.

## Do's and Don'ts

### Do:

- **Do** make the real person, place, object, document, or surviving trace the visual center of each encounter.
- **Do** make every image asset text-free and compose live, accessible text into its negative space or a full-width editorial band.
- **Do** give screens without imagery an equally deliberate text-led opening and one typographic anchor.
- **Do** reserve cards for discrete interaction, evidence, or objects that need a true boundary; use spacing and rules for narrative sequence.
- **Do** use limestone/shore tonal layering before adding borders or shadows.
- **Do** preserve native iOS navigation, controls, safe areas, 44 pt touch targets, VoiceOver order, Dynamic Type, Dark Mode, Increased Contrast, and Reduce Motion.
- **Do** distinguish documented fact, inference, uncertainty, and reconstruction with restrained symbols, accessible semantics, and complete on-demand detail. Use persistent text when misunderstanding would materially change the account.
- **Do** let Irish appear early, audibly, and in context; pronunciation controls and glosses must be easy to find without interrupting reading.
- **Do** give every language exercise a full-screen task, diagnostic recovery, and later reuse of what it teaches.
- **Do** keep mode switching out of the reading surface while preserving exact progress when the learner changes mode.
- **Do** separate “What survives,” “What you made,” and “Words you carry” in the collection.

### Don't:

- **Don't** use generic language-app gamification: streak anxiety, XP, leagues, confetti, cartoon reward economies, or overdue-card debt.
- **Don't** use “plastic shamrock” Irishness: novelty Celtic decoration, tourist-green saturation, romantic nationalism, or history reduced to costume and folklore.
- **Don't** make the experience resemble a textbook, flashcard inventory, spreadsheet-like curriculum, trophy room, or solemn digital museum.
- **Don't** cast the learner as a fictional guide, witness, or assistant in undocumented history.
- **Don't** break trusted iOS navigation, controls, accessibility, or reading behavior for interface novelty.
- **Don't** use decorative card grids, side-stripe accents, gradient text, glassmorphism, oversized corner radii, or border-plus-wide-shadow ghost cards.
- **Don't** use thumbnail portraits, sticker-like crops, decorative leader lines, or copy crammed into a narrow column beside an image.
- **Don't** burn names, captions, provenance, or interface labels into generated art.
- **Don't** place text over faces, artifacts, inscriptions, or visually busy evidence-bearing detail.
- **Don't** communicate county progress, certainty, correctness, or error by color alone.
- **Don't** place several unrelated mini-exercises in one narrative card or repeat listen-and-pick as the default learning interaction.
- **Don't** grade pronunciation until Irish speech assessment has been proven trustworthy; record-and-compare remains ungraded.
- **Don't** turn evidence status into repeated pills, uppercase labels, or prose that restates the claim. One claim gets one primary reading and one quiet path to its evidence.
- **Don't** hard-code type in production components where Dynamic Type can express the intended hierarchy.
