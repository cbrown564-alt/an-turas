# The Historical Spine

*The behind-the-scenes language and time sequence for the county journey. The learner
travels through 32 counties; this spine makes sure each county story introduces Irish
in an intentional order. The legacy 13-chapter outline remains a useful production and
grammar rail, not the app's primary map. See `COUNTY-ATLAS.md`, `STORY-RESET.md`, and
D13. Drafted 2026-07-04; county-reframed 2026-07-10; first stories reset 2026-07-11 —
needs historian and Irish-language-pedagogue review before production.*

## How this relates to the county journey

A **county story** is the learner-facing unit: one county, one named real anchor, one
significant reading/encounter, and 20 useful words. A **spine chapter** is a
behind-the-scenes sequencing group: it says which era, grammar, artifact pattern, and
review needs a county story can draw on. It is valid for a county to receive a second
story in a later era. Story-mode completion records that the account was read;
Learning-mode completion owns the 20-word promise and turns the county gold. A later
optional story never silently revokes either state.

The first three existing production chapters no longer map cleanly to the approved
editorial targets. D13 preserves their JSON, interactions, and progress as migration
inputs while replacing their story centres: Gráinne in Mayo; the Cross of the
Scriptures in Offaly; Sihtric's penny in Dublin. See `STORY-RESET.md`. Where an outline
below still uses a generic learner-facing character, treat it as an obsolete drafting
device rather than production copy.

## Design rules

1. **The county story needs the words.** Every grammar concept enters because a real
   place and its anchor demand it, never as an abstract unit. The era is chosen to
   *fit the grammar*, not decorated onto it; a generic historical stand-in cannot be
   the headline hook.
2. **Meaning, then practice.** Learning mode uses full-screen exercises only after the
   story has made their language necessary. Grammar explanation appears when it
   enables the next action or clarifies a contrast already encountered; it never
   becomes a fixed note quota or a Story-mode gate.
3. **Artifacts, not points.** Each county's Learning path ends with one learner-made
   artifact, personalised where possible (your name, your county, your surname). It
   remains separate from historical evidence and is awarded with Learning completion,
   not merely for reading Story mode. The final artifact of the course is the Fáinne.
4. **Past meets present.** Every county story's closing beat connects its era to something
   the learner can see or do today (a real stone in a Mayo field, a placename on a
   road sign, a Belfast mural).
5. **Dialect-variable items are tagged** in content from day one (D2): Connacht
   forms ship first; Ulster/Munster variants slot in later without rewriting.
6. **Review wears the county's clothes.** SRS runs underneath everything, but
   returning material is framed as revisiting places and people, never as card debt.
7. **One sequence serves two modes.** Story mode carries the complete account without
   language assessment. Learning mode keeps the causal account and inserts varied
   exercises in the same authored sequence. Shared pages and progress never fork into
   contradictory content.

## Overview

| # | Chapter (GA / EN) | Era | Language payload (headline) | TEG target |
|---|---|---|---|---|
| 1 | Gráinne Ní Mháille / The Petition | 1593 cold open | Copula identity (*Is mise*), greetings, names, origin | A1 |
| 2 | Crois na Scrioptúr / The Cross of the Scriptures | c. 900 | *Tá* + present tense VSO, daily activity, time, numbers, colours, likes (*is maith liom*) | A1 |
| 3 | Pingin Shihtric / Sihtric's Penny | c. 997 | Past tense, movement & directions, trade/money, Norse loanwords | A1 |
| 4 | Na Normannaigh / The Normans | 1169–1350 | Possession (*tá … ag*), descriptions & adjective agreement, surnames | A1/A2 |
| 5 | Scoil na bhFilí / The Bardic World | 1350–1600 | Copula classification (*Is file é*), comparatives, opinion, seanfhocail | A2 |
| 6 | Imeacht na nIarlaí / The Flight of the Earls | 1550–1650 | Past habitual (*bhíodh*), emotion, leaving & journeys, the caoineadh | A2 |
| 7 | Na Scoileanna Scairte / The Hedge Schools | 1690–1780 | Modals (*caithfidh*, *is féidir*), negation & questions across tenses, learning vocab | A2 |
| 8 | An Gorta Mór / The Great Famine | 1845–1852 | Letters home, family in depth, grief & hope, past-tense consolidation | A2 |
| 9 | An Athbheochan / The Revival | 1880–1916 | Future tense, meetings & organising, persuasion | A2/B1 |
| 10 | Saoirse agus Scoilt / Freedom and Partition | 1916–1949 | Conditional (*dá…*), civic vocabulary, North & South | B1 |
| 11 | An Ghaeltacht | 1900–today | The three dialects as explicit content; weather, sea, music; registers | B1 |
| 12 | Athbheochan Bhéal Feirste / The Belfast Revival | 1969–today | Contemporary conversation, community vocab, blessing/wish set phrases | B1 |
| 13 | Do Thurasa / Your Journey | today | Consolidation; making plans; meeting speakers; pathways onward | B1 |

Cumulative pace: ~6 months of daily use to B1-level *exposure* (mastery takes
longer; TEG exam prep is a post-course track).

## Alignment with the 32-county journey (D42)

Under `D12` and `D42`, every spine chapter maps onto concrete county stops—either as a
first-round county anchor in `docs/COUNTY-STORY-SLATE.md` or as a designated second-era
county arc (preserving first-story completion and county gold while ensuring modern and
Northern Ireland turning points are never skipped):

| Spine chapter | Era | County homes on the 32-county map |
| --- | --- | --- |
| 1 · The Petition | 1593 cold open | **Mayo** (*Gráinne Ní Mháille*, 1593 papers + Breastagh `CIIC 010` field note) |
| 2 · Cross of the Scriptures | c. 909 | **Offaly** (*Clonmacnoise, Flann Sinna & Abbot Colmán*); paired early medieval anchors in Armagh, Kildare, Carlow, Down, Westmeath, Wicklow, Longford |
| 3 · Sihtric's Penny | c. 995–997 | **Dublin** (*NMI E4431:1115:112* & Wood Quay); paired with **Waterford** (Reginald's Tower) and **Clare** (Brian Boru at Kincora) |
| 4 · The Normans | 1169–1350 | **Meath** (*1172 grant & Trim Castle*); paired with **Laois** (Dunamase), **Tipperary** (Cormac's Chapel transition), **Cavan**, **Kilkenny** (1324 trial, solemn/sensitive) |
| 5 · The Bardic World | 1350–1650 | **Kerry** (*Piaras Feiritéar*); paired literary/mythic landscapes in **Louth** & **Roscommon** (*Táin*) and **Antrim** (*Clochán an Aifir*) |
| 6 · Flight & Plantation | 1580–1690 | **Tyrone** (Hugh O'Neill at Dungannon) → **Donegal** (1607 Rathmullan departure) → **Fermanagh** (Enniskillen Maguire-to-garrison shift) → **Derry** (1613 charter & 1688–89 walls/siege) + **Leitrim** (Brian na Múrtha O'Rourke) |
| 7 · Penal Era, Schools & 1798 | 1691–1800 | **Limerick** (1691 Treaty), **Cork** (Nano Nagle's lantern schools), **Wexford** (1798 multi-community accounts), plus Belfast/Down 1790s Presbyterian Gaelic scholarship bridge |
| 8 · *An Gorta Mór* | 1845–1852 | **Designated solemn second-era county arcs (`narrativeRegister: "solemn"` under D41):** **Roscommon / Cork / Mayo** emigrant-letter and parish relief records (Strokestown, Skibbereen, Clew Bay) |
| 9 · The Revival | 1880–1916 | **Dublin second-era arc** (1893 founding of *Conradh na Gaeilge*, Douglas Hyde, 1916 bilingual print) alongside **Sligo** (Yeats & Literary Revival landscape) |
| 10 · Freedom & Partition | 1916–1949 | **Monaghan / Armagh / Derry** borderland and civic voices across two jurisdictions (D41 multi-voice rule) |
| 11 · *An Ghaeltacht* | 1900–today | **Galway** (Joe Heaney & Carna *sean-nós*), connecting Connacht, Donegal (Ulster), and Corca Dhuibhne (Munster) dialect voices |
| 12 · The Belfast Revival | 1969–today | **Béal Feirste (Antrim / Down urban capstone):** 1830s MacAdam circle → 1969 Shaw's Road (*Bóthar Seoighe*) families → *Glór na Móna* → Linda Ervine's East Belfast *Turas* (gated on D2 Ulster audio & D41 cross-community review) |
| 13 · *Do Thuras* | today | Island-wide culmination & *An Fáinne* |

## The chapters

### 1. Gráinne Ní Mháille — The Petition (Mayo; 1593 cold open)

- **Anchor and reading:** Gráinne Ní Mháille's 1593 petition and the state
  correspondence concerning her family, set across Clare Island, Kildavnet, Clew Bay,
  and Rockfleet. Separate the documentary record from later “pirate queen” legend.
- **Hook:** A maritime leader from Mayo goes to Elizabeth I's court to demand action.
  Before the learner can follow what she asks, the app asks the learner to name
  themselves and where they come from.
- **Language:** *Dia dhuit*, *Is mise…*, *Cé thusa?*, *Cé as thú?*
  [dialect-tagged], Mayo and other origins, names, family, sea and place, asking and
  answering.
- **Grammar notes:** the two “to be”s (identity *is* versus state *tá*) previewed
  through real introductions; name forms and the fada; no unattested dialogue is put
  into Gráinne's mouth.
- **Artifact direction:** a personal introduction or petition page carrying the
  learner's name and place; final form awaits the source and interface prototype.
- **Afterlife:** Gráinne's Mayo monuments and 1593 records survive alongside a much
  larger popular legend. The learner can distinguish the two.
- **Field note:** Breastagh later preserves the Ogham reading and name-carving
  interaction as a short, explicitly reconstructed evidence encounter.

### 2. Crois na Scrioptúr — The Cross of the Scriptures (Offaly; c. 900)

- **Anchor and reading:** the Cross of the Scriptures, its royal patron Flann Sinna,
  and the large settlement at Clonmacnoise; Ciarán's sixth-century foundation is the
  first historical layer rather than the dramatic present.
- **Hook:** A cross at Ireland's river-and-road crossroads asks for a prayer for a
  king. Its carving opens the work, movement, learning, worship, trade, and daily life
  of the town around it.
- **Language:** *tá* + VSO present tense, daily activity, time, numbers 1–10,
  materials and colours, food, and *is maith liom / ní maith liom*.
- **Grammar notes:** VSO — why the verb comes first; the difference between *tá mé*
  and *is mise* now made explicit.
- **Artifact direction:** a learner-made decorated initial or carved panel can survive
  if the evidence story earns it; it is displayed separately from the real cross.
- **Afterlife:** the site, high crosses, graveslabs, archaeology, and route geography
  make Clonmacnoise legible without claiming that an imagined gospel became the Book
  of Kells.

### 3. Pingin Shihtric — Sihtric's Penny (Dublin; c. 997)

- **Anchor and reading:** a silver penny reading SITRIC REX DUBLIN, supported by an
  object-led account of Sihtric's mint, market, port, and Norse-Gaelic city.
- **Hook:** The first coins struck in Ireland carry the name of Dublin's king. One
  small object reveals a city connected to goods, silver, models, words, and people
  arriving from far beyond the black pool.
- **Language:** past tense (regular + *chuaigh, tháinig, rinne, chonaic*), directions
  and movement, market vocabulary, money and numbers 11–20, Norse loanwords in Irish
  (*margadh*, *pingin*, *bróg*…).
- **Grammar notes:** séimhiú as a past-tense marker—the first mutation taught as a
  system rather than an exception.
- **Artifact:** a learner-made silver arm-ring can remain, explicitly separate from
  the real penny in the evidence collection.
- **Afterlife:** Dublin, Waterford, Wexford, and Limerick retain Viking histories and
  words; the 795 raids remain bounded context, not the enacted headline scene.

### 4. Na Normannaigh — The Normans (Meath; 1169–1350)

- **Anchor and reading:** Hugh de Lacy and Trim Castle. Read a charter or chronicle
  excerpt alongside a plan of the castle at the ford.
- **Hook:** A castle rises over the ford at Trim. Its new lord and the people around
  him show how quickly conquest, settlement, and language become entangled.
- **Language:** possession (*tá capall agam* + the prepositional pronouns *agam/agat/
  aige/aici…*), describing people and places, adjective agreement and lenition after
  feminine nouns, Norman surnames (Fitz-, de Búrca, Buitléir).
- **Grammar notes:** Irish "has" no verb *to have* — and why *tá … agam* is the
  pattern behind half of Irish idiom (*tá ocras orm* teased for ch. 6).
- **Artifact:** your surname's origin card (Gaelic, Norse, Norman, or English — all
  are Irish stories).
- **Sensitivity:** first conquest chapter; frame through assimilation and mixing,
  which is the true story of the period.

### 5. Scoil na bhFilí — The Bardic World (1350–1600)

- **Hook:** Night in a bardic school: students compose in total darkness, verses held
  in memory. A chieftain pays richly for praise — and fears satire more than swords.
- **Language:** copula classification (*Is file é*, *Is bean láidir í*), comparatives
  and superlatives (*níos fearr, is fearr*), giving opinions, the seanfhocal
  tradition itself as content, terms for poetry and music.
- **Grammar notes:** the copula completes — identity, classification, and why *Is
  maith liom* is literally "it is good with me".
- **Artifact:** a two-line praise poem with your name woven in.
- **Present-day beat:** rap battles, slagging, and the enduring Irish belief that
  words are weapons — the bards never left.

### 6. Imeacht na nIarlaí — The Flight of the Earls (1550–1650)

- **Hook:** Rathmullan pier, September 1607. A ship waits. The old Gaelic order is
  leaving Ireland, and everyone on the shore knows something is ending.
- **Language:** past habitual (*bhíodh* — "things used to be"), feelings with *ar*
  (*tá brón orm, tá áthas orm*), leaving/journey vocabulary, the caoineadh (keen) as
  cultural form.
- **Grammar notes:** the emotion idiom — feelings sit *on* you in Irish, and what
  that says about how the language sees the self.
- **Artifact:** a sealed departure letter.
- **Sensitivity:** plantation follows this chapter's events. Tell it through named
  human beings on all sides; primary sources; no cartoon villains. Editorial
  principles (STRATEGY.md U7) apply from here through ch. 10.

### 7. Na Scoileanna Scairte — The Hedge Schools (1690–1780)

- **Hook:** A ditch-side classroom under penal law. The master teaches Latin, Greek,
  and sums — in Irish, for pennies, illegally. Learning as an act of defiance.
- **Language:** modals (*caithfidh mé*, *is féidir liom*, *ní mór dom*), forming
  negatives and questions across every tense learned so far, school and learning
  vocabulary.
- **Meta-resonance:** this is the chapter that speaks directly to re-learners — a
  people who risked everything to learn, mirrored against "I did 13 years and can't
  speak it". Handle school-system critique with warmth, not contempt.
- **Artifact:** a hedge-school hornbook.

### 8. An Gorta Mór — The Great Famine (1845–1852)

- **Hook:** Told through letters. A family in Conamara writes to a son in Boston;
  the letters get shorter; then they come from a different hand. The chapter the
  diaspora carries in its bones — and the wound that broke the language's spine.
- **Language:** reading and writing simple letters, family relations in depth, grief
  and hope, consolidation of all past-tense forms, emigration vocabulary
  (*imirce*, *long*, *slán*).
- **Artifact:** the learner writes their own short letter home in Irish — the first
  free composition in the course.
- **Sensitivity:** the heaviest chapter. No exercises gamified against suffering;
  review sessions in this chapter drop all playfulness. Historical framing
  (causes, responsibility) presented through sources and multiple historians'
  voices. This chapter is also *why* many users are here; treat it as sacred ground.

### 9. An Athbheochan — The Revival (1880–1916)

- **Hook:** A crowded Dublin hall, 1893. Douglas Hyde is founding Conradh na
  Gaeilge; a shop girl and a civil servant argue about whether a dying language can
  be willed back to life. Spoiler: you, the learner, are the answer.
- **Language:** future tense (*beidh, déanfaidh*), meetings and organising,
  persuading and promising, the vocabulary of hope; reading a line of the 1916
  Proclamation in Irish.
- **Artifact:** a period-style Conradh membership card with the learner's name.
- **Present-day beat:** Conradh na Gaeilge still exists; here's a branch near you.

### 10. Saoirse agus Scoilt — Freedom and Partition (1916–1949)

- **Hook:** Three voices across three decades — a rebel, a Belfast mill worker, a
  Free State schoolteacher — each answering: what did the new border mean for the
  language?
- **Language:** conditional (*dá mbeadh… / bheadh*  — "what might have been", the
  mood the era demands), civic vocabulary (saoránach, poblacht, teorainn), talking
  about North and South.
- **Sensitivity:** the most contested ground in the course. Multi-voice structure is
  mandatory, unionist perspective included honestly; the language belongs to nobody's
  flag (Presbyterian revivalists of the 1830s and Turas get foreshadowed here).
- **Artifact:** a 1937 constitution excerpt card — *Ós í an Ghaeilge an teanga
  náisiúnta…*

### 11. An Ghaeltacht (1900–today)

- **Hook:** A summer in Conamara — the learner's avatar finally *goes to the
  Gaeltacht*. Céilí nights, weather talk as social glue, sean-nós singing, and the
  discovery that real speech has accents.
- **Language:** the three dialects taught explicitly (how *Cén chaoi a bhfuil tú?*,
  *Conas atá tú?*, *Cad é mar atá tú?* map to one question), weather and sea
  vocabulary, music terms, informal registers, keeping a conversation going
  (*ab ea?*, *muise*, discourse noise).
- **Dialect note:** this is where the app's Connacht-first policy becomes visible
  content, and where Ulster/Munster audio (D2) pays off.
- **Artifact:** a verse of a sean-nós song, learned by ear.

### 12. Athbheochan Bhéal Feirste — The Belfast Revival (1969–today)

- **Hook:** From the Shaw's Road families who raised children in Irish with no state
  support, through the "jailtacht" learners of Long Kesh, to Linda Ervine's Turas in
  East Belfast — the most improbable revival story in Europe, still unfolding.
- **Language:** fast contemporary conversation, community and organising vocabulary,
  blessing/wish formulas (*go n-éirí leat*, *fad saoil agat*), Ulster forms
  introduced receptively [requires Ulster audio — gate on D2].
- **Sensitivity:** the north-star chapter (D1). Cross-community voices are the
  spine of it, not a sidebar. Build relationships with Turas/Glór na Móna before
  writing it; pay consultants from those communities.
- **Artifact:** a mural panel for the learner's museum.

### 13. Do Thurasa — Your Journey (today)

- **Hook:** The frame breaks: the final chapter is set in the learner's own life.
  Finding a ciorcal comhrá or Pop-Up Gaeltacht, surviving your first real
  conversation, choosing your next step (TEG A2/B1 exam, Oideas Gael week, weekly
  meetup). The last scene: in a museum, the learner stands before the stone they
  carved in Chapter 1.
- **Language:** full consolidation in conversational use; making plans; introducing
  yourself for real (the Chapter 1 payload, now fluent and unscripted).
- **Artifact:** An Fáinne — the ring worn to say *I speak Irish; speak it to me.*

## Open creative questions

- **Frame device:** what carries the learner between eras? Candidates: an unbroken
  thread motif; objects recurring across chapters (the ch. 1 stone reappearing in
  ch. 13 is already designed in); a bradán feasa (salmon of knowledge) guide
  character. Decide before ch. 2 production.
- **Chapter length tuning:** 13 chapters × 10 sessions is the planning number;
  the vertical slice (ch. 1, 5 sessions) exists to test whether sessions should be
  shorter/longer.
- **What we deliberately skipped:** pre-Ogham mythology (Táin, Fianna) — folded into
  chapters as told-stories (a monk copying the Táin in ch. 2, a bard reciting Fianna
  lore in ch. 5) rather than presented as history; Christianity's arrival is
  backdrop to ch. 1–2 rather than its own chapter. Revisit if learners ask for myth.
