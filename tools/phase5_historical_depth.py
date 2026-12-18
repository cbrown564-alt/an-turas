"""Structured L2/L3 evidence ladders and deepened historical narrative copy for Offaly, Dublin, and Meath.

Imported by `tools/build_phase5_county_drafts.py` so that both `content/<county>/*.pack.draft.json`
and `ios/AnTuras/Resources/CountyStories/<county>.json` carry complete, source-cited historical records
and substantive narrative prose while keeping page IDs, word lifecycles, and UI-test anchors stable.
"""

from __future__ import annotations

BRIEF_PATHS = {
    "offaly.cross-of-the-scriptures": "content/offaly/cross-of-the-scriptures-source-brief.md",
    "dublin.sihtric-penny": "content/dublin/sihtric-penny-source-brief.md",
    "meath.trim-de-lacy": "content/meath/trim-de-lacy-source-brief.md",
}


def _cit(repo: str, ref: str, note: str | None = None, url: str | None = None) -> dict:
    return {
        "repository": repo,
        "reference": ref,
        "editionOrCalendar": note,
        "url": url,
    }


def _reading(label: str, summary: str) -> dict:
    return {"attribution": label, "reading": summary}


EVIDENCE_RECORDS: dict[str, dict] = {
    # -------------------------------------------------------------------------
    # OFFALY — Clonmacnoise & the Cross of the Scriptures (12 records)
    # -------------------------------------------------------------------------
    "evidence.offaly.o01": {
        "claimIDs": ["O01"],
        "evidenceKind": "place",
        "certainty": "recorded",
        "dateBounds": "6th–10th century · River Shannon & Esker Riada",
        "reconstructionState": "none",
        "title": "Shannon crossing and east–west route junction",
        "summary": "Clonmacnoise occupies a dry meadow callow on the east bank of the River Shannon where Ireland's primary north–south river highway intersected the glacial gravel ridges of the Esker Riada (Slí Mhór) crossing the midland bogs.",
        "supports": [
            "Explains geographically why travellers, royal patrons, craftworkers, and burials converged on what modern road maps misread as a quiet riverside bend.",
            "Underwater archaeological recovery of the massive oak Shannon bridge at Clonmacnoise—dendrochronologically felled in AD 804—proves engineered cross-river traffic a full century before the Cross of the Scriptures."
        ],
        "leavesUncertain": [
            "Topography and bridge timbers prove traffic capacity and strategic frontier status between Mide, Connacht, and Munster, not a verbatim founding day."
        ],
        "attributionCredit": "OPW Heritage Ireland Clonmacnoise Visitor Guide; Aidan O'Sullivan & Donal Boland Shannon bridge underwater survey; Logainm 1410234 (CC BY 4.0)",
        "rightsPosture": "clearedCommercial",
        "citations": [
            _cit(
                "Office of Public Works / Heritage Ireland",
                "Clonmacnoise Monastic Site Visitor Guide (OPW 7565)",
                "Site geography, Shannon callows, and Esker Riada setting",
                "https://heritageireland.ie/places-to-visit/clonmacnoise-monastic-site/",
            ),
            _cit(
                "Logainm — Placenames Database of Ireland",
                "Cluain Mhic Nóis / Clonmacnoise (ID 116552 / monastic site)",
                "Tailte Éireann / Gaois, CC BY 4.0",
                "https://www.logainm.ie/en/116552",
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [],
    },
    "evidence.offaly.o02": {
        "claimIDs": ["O02"],
        "evidenceKind": "tradition",
        "certainty": "tradition",
        "dateBounds": "c. 544–549 traditional horizon · later medieval Lives",
        "reconstructionState": "none",
        "title": "Sixth-century foundation tradition associated with Ciarán mac an tSaeir",
        "summary": "Annalistic retrospectives and medieval hagiography attribute the founding of Clonmacnoise in the mid-540s to Ciarán mac an tSaeir (the carpenter's son) alongside Diarmait mac Cerbaill, though surviving saint's Lives were written centuries later to defend monastic rights.",
        "supports": [
            "Establishes how tenth-century Clonmacnoise understood its founding patron Ciarán and tied royal Uí Néill legitimacy to his shrine.",
            "Separates early medieval place-name continuity (Cluain Mhic Nóis, 'Meadow of the Son of Nós') from later hagiographical miracle narratives."
        ],
        "leavesUncertain": [
            "No contemporary sixth-century charter or eyewitness account of Ciarán's arrival survives; early timber phases beneath the core cemetery cannot verify individual episodes from the Latin and Irish Lives."
        ],
        "attributionCredit": "Lives of St Ciarán of Clonmacnoise (R. A. S. Macalister ed., 1921); Annals of Ulster retrospective foundation notices",
        "rightsPosture": "publicDomain",
        "citations": [
            _cit(
                "CELT — Corpus of Electronic Texts (UCC)",
                "Annals of Ulster, mid-6th-century entries on Cluain Mhic Nóis & Ciarán",
                "Retrospective annalistic horizon",
                None,
            ),
            _cit(
                "Irish Texts Society / R. A. S. Macalister (ed.)",
                "The Latin and Irish Lives of Ciaran (London, 1921)",
                "Medieval hagiographical tradition written to assert paruchia claims",
                None,
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [],
    },
    "evidence.offaly.o03": {
        "claimIDs": ["O03"],
        "evidenceKind": "archaeology",
        "certainty": "recorded",
        "dateBounds": "8th – early 10th century · monastic civitas",
        "reconstructionState": "none",
        "title": "Populated monastic settlement, craft workshops, and 700+ graveslabs by c. 900",
        "summary": "Excavations in the New Graveyard and riverfront together with Ireland's largest collection of over 700 early medieval inscribed graveslabs demonstrate that c. 900 Clonmacnoise was a densely inhabited monastic town (civitas) uniting metalworking, bone/antler craft, manuscript scholarship, hospitality, and burial.",
        "supports": [
            "Grounds mainistir, baile, obair, lá, and foghlaim in excavated workshops, domestic plots, and hundreds of named commemorative slabs ('OR DO...').",
            "Replaces anachronistic modern 'university campus' clichés and fictional scriptorium races with attested early medieval craft and liturgical life."
        ],
        "leavesUncertain": [
            "Archaeology and graveslabs reveal community structure, craft zones, and personal names, not a single ordinary worker's hour-by-hour diary."
        ],
        "attributionCredit": "Heather King Clonmacnoise excavations (1990–98); R. A. S. Macalister Memorial Slabs of Clonmacnois (1909); OPW Heritage Ireland",
        "rightsPosture": "clearedCommercial",
        "citations": [
            _cit(
                "Wordwell / Heather A. King (ed.)",
                "Clonmacnoise Studies, Vols. 1 (1998) & 2 (2003)",
                "New Graveyard domestic/craft excavations and AD 804 bridge context",
                None,
            ),
            _cit(
                "Royal Society of Antiquaries of Ireland",
                "R. A. S. Macalister, The Memorial Slabs of Clonmacnois, King's County (Dublin, 1909)",
                "Corpus of early medieval graveslabs with OR DO prayer formulas",
                None,
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [],
    },
    "evidence.offaly.o04": {
        "claimIDs": ["O04"],
        "evidenceKind": "architecture",
        "certainty": "recorded",
        "dateBounds": "Early 10th century (conventional c. 909–916)",
        "reconstructionState": "none",
        "title": "The Cross of the Scriptures: a four-metre Clareen sandstone scripture cross",
        "summary": "Carved from yellowish-brown Clareen sandstone to roughly four metres in height, the Cross of the Scriptures combines a ringed wheel head, church-house cap, deep figurative relief panels, and two-face plinth inscriptions directly west of the Cathedral.",
        "supports": [
            "Establishes material (sandstone brought along midland routes), monumental scale (mór), and intricate narrative relief (beag) in one surviving tenth-century object.",
            "Anchors the interactive face-and-plinth inspection of West Passion scenes and East Judgement/foundation panels."
        ],
        "leavesUncertain": [
            "While early-tenth-century dating enjoys broad art-historical consensus, the exact year within the c. 909–920s window depends on how the damaged plinth names are expanded."
        ],
        "attributionCredit": "OPW / National Monuments Service; UCC Text and Image record Clonmacnois19-N165; Roger Stalley (2020)",
        "rightsPosture": "permissionPending",
        "citations": [
            _cit(
                "University College Cork — Text and Image",
                "Clonmacnoise Cross of the Scriptures (Clonmacnois19-N165)",
                "Dimensions, Clareen sandstone lithology, and plinth inventory",
                "https://research.ucc.ie/doi/tandi/Clonmacnois19-N165.html",
            ),
            _cit(
                "Yale University Press / Roger Stalley",
                "Early Irish Sculpture and the Art of the High Crosses (2020)",
                "Master-mason workshop analysis of Muiredach's Cross, Durrow, and Clonmacnoise",
                None,
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [],
    },
    "evidence.offaly.o05": {
        "claimIDs": ["O05"],
        "evidenceKind": "inscription",
        "certainty": "supportedInterpretation",
        "dateBounds": "Early 10th century · West & East plinth faces",
        "reconstructionState": "partialEpigraphicExpansion",
        "title": "Damaged Old Irish plinth prayer linking Abbot Colmán and King Flann",
        "summary": "Worn insular half-uncial letters across the lower West and East plinth faces preserve the Old Irish prayer formula OR DO ('A prayer for...') naming Flann mac Máelsechnaill and Colmán who made the cross for the king, though weathered gaps leave parts of the expansion contested.",
        "supports": [
            "Directly motivates the Irish verbs léigh (read) and guí (pray) from surviving tenth-century lettering carved at ankle-to-knee height on the base.",
            "Demonstrates why diplomatic brackets must separate visible sandstone strokes from editorial restorations."
        ],
        "leavesUncertain": [
            "Severe weathering across the middle of both plinth lines prevents 100% letter-for-letter unanimity among epigraphers."
        ],
        "attributionCredit": "George Petrie (1845); R. A. S. Macalister CIIC II no. 854; Françoise Henry (1967) & Roger Stalley vs Peter Harbison (1992)",
        "rightsPosture": "citationOnlyNoImage",
        "citations": [
            _cit(
                "UCC Text and Image / CIIC",
                "Clonmacnois19-N165; R. A. S. Macalister, Corpus Inscriptionum Insularum Celticarum Vol. II (1949), no. 854",
                "Diplomatic survey of West and East plinth faces",
                "https://research.ucc.ie/doi/tandi/Clonmacnois19-N165.html",
            ),
        ],
        "transcription": "West plinth: OR DO [FLANN] M[AC] MAELSECHNAILL · East plinth: [OR DO] CHOLMAN DORRO[INDI IN CHROIS]SI AR IN RI [FLAND]",
        "translation": "Conventional expansion: “A prayer for Flann son of Máel Sechnaill” · “A prayer for Colmán who made this cross for the King Flann.”",
        "competingReadings": [
            _reading(
                "Henry (1967), Ó Murchadha (1980) & Stalley consensus",
                "Reads the plinth prayers as commemorating Abbot Colmán mac Ailella (d. 926) and Clann Cholmáin High King Flann Sinna mac Máel Sechnaill (d. 916), matching their attested AD 909 stone Cathedral partnership.",
            ),
            _reading(
                "Peter Harbison alternative hypothesis (1992)",
                "Questioned damaged strokes on the West plinth and explored a slightly different tenth-century royal/patronymic restoration, underscoring that weathered sandstone resists unbracketed certainty.",
            ),
        ],
    },
    "evidence.offaly.o06": {
        "claimIDs": ["O06", "O10"],
        "evidenceKind": "annal",
        "certainty": "recorded",
        "dateBounds": "AD 909 Cathedral · Flann Sinna d. 916 · Colmán d. 926",
        "reconstructionState": "none",
        "title": "Annalistic record of Flann Sinna and Abbot Colmán building the 909 stone Cathedral",
        "summary": "The Annals of Ulster and Chronicon Scotorum independently record that in AD 909 King Flann Sinna of Tara and Abbot Colmán mac Ailella built the stone church (daimliag) at Clonmacnoise, corroborating their joint monumental campaign.",
        "supports": [
            "Provides independent textual proof—outside the damaged cross base—of joint patronage by Flann Sinna (Clann Cholmáin king, 879–916) and Abbot Colmán after Flann's 908 victory at Belach Mugna.",
            "Corresponds to the earliest surviving brown-sandstone fabric and deep projecting antae in the north wall of Clonmacnoise Cathedral."
        ],
        "leavesUncertain": [
            "Popular guidebooks sometimes claim the Cross of the Scriptures marks Flann Sinna's grave (O10); the cross stands in liturgical alignment before the west door of the 909 Cathedral and is not a proven royal grave-marker, nor do the annals preserve a commissioning dialogue."
        ],
        "attributionCredit": "Annals of Ulster & Chronicon Scotorum s.a. 909 (CELT, UCC); OPW Clonmacnoise Cathedral architectural survey",
        "rightsPosture": "publicDomain",
        "citations": [
            _cit(
                "CELT — Corpus of Electronic Texts (UCC)",
                "Chronicon Scotorum s.a. 909 & Annals of Ulster s.a. 909 / 916 / 926",
                "Daimliag Chluana Mhic Nóis la Flann mac Maoilsechlainn ocus la Colmán Conaillech",
                "https://celt.ucc.ie/published/T100016/",
            ),
            _cit(
                "National Monuments Service / OPW",
                "Clonmacnoise Cathedral north-wall Phase 1 brown sandstone and antae",
                "Physical survival of the 909 church campaign",
                "https://heritageireland.ie/places-to-visit/clonmacnoise-monastic-site/",
            ),
        ],
        "transcription": "CS 909: Daimliag Cluana muc Nois do denam la Flann mac Maoilsechlainn ocus la Colman Conaillech.",
        "translation": "“The stone church of Clonmacnoise was built by Flann son of Máel Sechnaill and by Colmán Conaillech.”",
        "competingReadings": [],
    },
    "evidence.offaly.o07": {
        "claimIDs": ["O07"],
        "evidenceKind": "architecture",
        "certainty": "supportedInterpretation",
        "dateBounds": "Early 10th century · West, East, North & South shaft faces",
        "reconstructionState": "none",
        "title": "Scriptural and foundation relief panels on the West and East faces",
        "summary": "The West face presents a New Testament Passion sequence culminating in the Crucifixion, while the East face pairs the Last Judgement above with Old Testament musicianship (David) and a famous foundation/traditio panel showing a cleric and warrior-king clasping a staff.",
        "supports": [
            "Demonstrates how tenth-century monastic sculpture joined Passion theology, eschatological judgement, and abbot–king concord in one visual programme.",
            "Grounds close visual literacy: distinguishing well-attested iconography (Crucifixion, Soldiers at Christ's Tomb, Last Judgement) from debated middle-shaft scenes."
        ],
        "leavesUncertain": [
            "Several middle shaft panels have received competing biblical vs local-monastic identifications, and while comparative scholarship suggests high crosses may once have carried pigment, no surviving colour scheme remains on this sandstone."
        ],
        "attributionCredit": "OPW Heritage Ireland High Crosses guide; H. S. Crawford (1926, plate 146, public domain); Peter Harbison (1992) & Roger Stalley (2020)",
        "rightsPosture": "publicDomain",
        "citations": [
            _cit(
                "H. S. Crawford",
                "Handbook of Carved Ornament from Irish Monuments of the Christian Period (Dublin, 1926), Plate 146",
                "Public-domain photographic plate of the lower east-face shaft panels",
                "https://commons.wikimedia.org/wiki/File:Cross_of_the_Scriptures_detail_-_Crawford_plate_146.png",
            ),
            _cit(
                "Royal Irish Academy / Peter Harbison",
                "The High Crosses of Ireland: An Iconographical and Photographic Survey (1992)",
                "Comparative panel identifications across Clonmacnoise, Monasterboice, and Durrow",
                None,
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [
            _reading(
                "Ciarán & Diarmait / Colmán & Flann staff panel",
                "The lower East-face panel of a tonsured cleric and bearded layman planting a staff together is read simultaneously as founding saint Ciarán with King Diarmait mac Cerbaill and as a tenth-century visual mirror of Abbot Colmán and King Flann Sinna.",
            ),
            _reading(
                "Strict Old/New Testament typological readings",
                "Some iconographers test purely scriptural prototypes (such as Moses/Aaron or Joseph scenes) for adjacent shaft panels, illustrating why weathered gestures require cautious naming.",
            ),
        ],
    },
    "evidence.offaly.o08": {
        "claimIDs": ["O08"],
        "evidenceKind": "place",
        "certainty": "recorded",
        "dateBounds": "1991 conservation transfer – present",
        "reconstructionState": "none",
        "title": "1991 conservation transfer: original sandstone indoors, cast replica outdoors",
        "summary": "In 1991 the Office of Public Works moved the original Cross of the Scriptures (along with the North and South Crosses) indoors into the climate-sheltered Clonmacnoise Visitor Centre to halt acid rain, lichen, and frost erosion, placing an exact cast replica on the outdoor plinth.",
        "supports": [
            "Clarifies honestly which physical object a visitor meets in the open Shannon air versus inside the museum gallery.",
            "Explains why outdoor CC0 replica photographs document landscape alignment while only licensed views of the indoor original document tenth-century toolmarks and worn letters."
        ],
        "leavesUncertain": [
            "Indoor shelter slows further erosion of the Clareen sandstone, yet cannot recover strokes already lost over a millennium outdoors."
        ],
        "attributionCredit": "Office of Public Works / Heritage Ireland Clonmacnoise conservation record (1991)",
        "rightsPosture": "clearedCommercial",
        "citations": [
            _cit(
                "Office of Public Works / Heritage Ireland",
                "Clonmacnoise Monastic Site — High Crosses Conservation & Visitor Centre",
                "1991 transfer of the three original high crosses indoors and installation of outdoor replicas",
                "https://heritageireland.ie/visit/places-to-visit/clonmacnoise-monastic-site/highlights/",
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [],
    },
    "source.offaly.heritage-guide": {
        "claimIDs": ["O01", "O03", "O06", "O08"],
        "evidenceKind": "secondarySynthesis",
        "certainty": "recorded",
        "dateBounds": "Current OPW official site guide",
        "reconstructionState": "none",
        "title": "OPW Heritage Ireland — Clonmacnoise Visitor Guide",
        "summary": "Official Office of Public Works synthesis covering the Shannon–Esker Riada crossing, the AD 909 Cathedral built by Flann Sinna and Abbot Colmán (including its brown-sandstone north-wall antae), the 700+ graveslabs, and the 1991 indoor conservation move.",
        "supports": [
            "Anchors public monument chronology, Cathedral Phase 1 masonry bounds, and site layout.",
            "Confirms the separation between the indoor tenth-century sandstone original and the outdoor enclosure replica."
        ],
        "leavesUncertain": [
            "Visitor-guide summaries state the conventional Flann–Colmán plinth reading concisely without laying out full epigraphic bracket apparatus."
        ],
        "attributionCredit": "Office of Public Works / Heritage Ireland (Clonmacnoise Visitor Guide 7565)",
        "rightsPosture": "citationOnlyNoImage",
        "citations": [
            _cit(
                "Office of Public Works / Heritage Ireland",
                "Clonmacnoise A5 Visitor Guide (7565-OPW-Clonmacnoise)",
                "Official national monument guide",
                "https://heritageireland.ie/assets/uploads/2026/04/7565-OPW-Clonmacnoise-A5-visitor-guide_ENG_LR.pdf",
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [],
    },
    "source.offaly.highlights": {
        "claimIDs": ["O04", "O07", "O08"],
        "evidenceKind": "secondarySynthesis",
        "certainty": "recorded",
        "dateBounds": "Current OPW monument highlights",
        "reconstructionState": "none",
        "title": "Heritage Ireland — Clonmacnoise Monastic Site Highlights",
        "summary": "Official OPW curatorial notes identifying major scriptural panels on the Cross of the Scriptures—Crucifixion, Last Judgement, and Christ in the Tomb—and detailing indoor museum display versus outdoor replicas.",
        "supports": [
            "Provides baseline public panel identifications for the four-metre sandstone cross.",
            "Documents current visitor-centre conservation stewardship."
        ],
        "leavesUncertain": [
            "Does not adjudicate specialist iconographical disputes over secondary shaft panels or hypothetical early medieval paint."
        ],
        "attributionCredit": "Office of Public Works / Heritage Ireland",
        "rightsPosture": "citationOnlyNoImage",
        "citations": [
            _cit(
                "Office of Public Works / Heritage Ireland",
                "Clonmacnoise Monastic Site — Highlights",
                "Official curatorial highlights record",
                "https://heritageireland.ie/visit/places-to-visit/clonmacnoise-monastic-site/highlights/",
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [],
    },
    "source.offaly.high-crosses": {
        "claimIDs": ["O04", "O06", "O07"],
        "evidenceKind": "secondarySynthesis",
        "certainty": "recorded",
        "dateBounds": "9th–10th century Irish high-cross corpus",
        "reconstructionState": "none",
        "title": "Heritage Ireland — Early Medieval Irish High Crosses Overview",
        "summary": "Places Clonmacnoise's Cross of the Scriptures alongside Monasterboice and Durrow within Ireland's tenth-century ringed scripture-cross tradition, outlining royal patronage, liturgical territory markers, and carved biblical pedagogy.",
        "supports": [
            "Contextualises why an Uí Néill High King and major abbot invested in monumental ringed sandstone sculpture.",
            "Notes art-historical discussion of possible lost polychromy as bounded interpretation rather than visual fact."
        ],
        "leavesUncertain": [
            "General typological synthesis cannot substitute for stone-by-stone epigraphic inspection of the Clonmacnoise plinth."
        ],
        "attributionCredit": "Office of Public Works / Heritage Ireland",
        "rightsPosture": "citationOnlyNoImage",
        "citations": [
            _cit(
                "Office of Public Works / Heritage Ireland",
                "High Crosses of Ireland article",
                "Comparative tenth-century scripture-cross synthesis",
                "https://heritageireland.ie/articles/high-crosses/",
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [],
    },
    "source.offaly.cross-inscription": {
        "claimIDs": ["O05"],
        "evidenceKind": "inscription",
        "certainty": "supportedInterpretation",
        "dateBounds": "Early 10th century · scholarly editions 1845–2020",
        "reconstructionState": "partialEpigraphicExpansion",
        "title": "Epigraphic editions of the Cross of the Scriptures plinth inscription",
        "summary": "Comparative scholarly dossier joining UCC's Text and Image inventory (Clonmacnois19-N165), Macalister's CIIC II no. 854, Françoise Henry, Domhnall Ó Murchadha (1980), Roger Stalley, and Peter Harbison's alternative reading.",
        "supports": [
            "Allows reviewers and learners to inspect diplomatic brackets around worn strokes on both West and East plinths.",
            "Keeps the scholarly consensus (Colmán making the cross for King Flann Sinna) paired transparently with epigraphic uncertainty."
        ],
        "leavesUncertain": [
            "Exact grammatical case endings and missing medial characters remain reconstructed across abraded sandstone pockets."
        ],
        "attributionCredit": "UCC Text and Image (Clonmacnois19-N165); Ó Murchadha (1980); Henry (1967); Harbison (1992); Stalley (2020)",
        "rightsPosture": "citationOnlyNoImage",
        "citations": [
            _cit(
                "University College Cork — Text and Image",
                "Clonmacnois19-N165 plinth inscription record",
                "Institutional inventory & bibliography",
                "https://research.ucc.ie/doi/tandi/Clonmacnois19-N165.html",
            ),
            _cit(
                "Journal of the Royal Society of Antiquaries of Ireland",
                "Domhnall Ó Murchadha, 'Rubbings taken of the inscriptions on the Cross of the Scriptures, Clonmacnois', JRSAI 110 (1980), 47–51",
                "Close physical examination of surviving strokes",
                None,
            ),
        ],
        "transcription": "West: OR DO [FLANN] M[AC] MAELSECHNAILL · East: [OR DO] CHOLMAN DORRO[INDI IN CHROIS]SI AR IN RI [FLAND]",
        "translation": "“A prayer for Flann son of Máel Sechnaill” · “A prayer for Colmán who made this cross for the King Flann.”",
        "competingReadings": [
            _reading(
                "Conventional Flann Sinna & Colmán mac Ailella reading",
                "Supported by Ó Murchadha's 1980 rubbing analysis, Françoise Henry, and Roger Stalley, aligning the cross with the AD 909 Cathedral annal entry.",
            ),
            _reading(
                "Harbison's revised royal-name reading",
                "Proposed reading damaged West-plinth strokes toward a different tenth-century patron hypothesis, illustrating the evidentiary limit of weathered stone.",
            ),
        ],
    },

    # -------------------------------------------------------------------------
    # DUBLIN — Sihtric Silkbeard's Penny c. 995–997 (10 records)
    # -------------------------------------------------------------------------
    "evidence.dublin.d01": {
        "claimIDs": ["D01"],
        "evidenceKind": "coin",
        "certainty": "recorded",
        "dateBounds": "c. 995–997 · Hiberno-Norse Phase I",
        "reconstructionState": "none",
        "title": "First locally struck coinage in Ireland under Sihtric III Silkbeard",
        "summary": "Around AD 995–997 Dublin opened Ireland's first mint under Hiberno-Norse king Sihtric III Silkbeard (Sitric mac Amlaíb), striking thin hammered silver pennies (~1.4–1.7 g, ~20 mm diameter) classified by Michael Dolley as Hiberno-Norse Phase I.",
        "supports": [
            "Proves from surviving silver specimens—including NMI E4431:1115:112 excavated at Glendalough—that Dublin transitioned from using foreign coins and weighed silver to striking royal urban currency.",
            "Explains why individual museum labels cite AD 995 for specific Crux-derived coins while numismatic surveys bracket Phase I inception at c. 995–997."
        ],
        "leavesUncertain": [
            "No written mint charter or opening-day chronicle survives; dating derives from English Æthelred II prototype chronology and hoard stratigraphy."
        ],
        "attributionCredit": "National Museum of Ireland (Airgead & NMI E4431:1115:112); Michael Dolley (SCBI Hiberno-Norse Coins, 1966); Andy Woods",
        "rightsPosture": "citationOnlyNoImage",
        "citations": [
            _cit(
                "National Museum of Ireland",
                "Silver penny of SITRIC REX DUBLIN, NMI E4431:1115:112 (Glendalough 2016 excavation)",
                "Dated c. AD 995 in NMI Glendalough exhibition catalogue",
                "https://www.museum.ie/en-IE/Collections-Research/Collection/Glendalough-Power%2C-Prayer-Pilgrimage/Artefact/Silver-penny-of-SITRIC-REX-DUBLIN/b1f12cbd-72ce-48a6-9f54-8ec41aaa42ee",
            ),
            _cit(
                "Sylloge of Coins of the British Isles (British Museum)",
                "R. H. M. Dolley, The Hiberno-Norse Coins in the British Museum (SCBI 8, London, 1966)",
                "Foundational Phase I classification (c. 995–c. 1020)",
                None,
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [],
    },
    "evidence.dublin.d02": {
        "claimIDs": ["D02"],
        "evidenceKind": "coin",
        "certainty": "recorded",
        "dateBounds": "c. 991–1003 English prototypes · Dublin Phase I",
        "reconstructionState": "none",
        "title": "Adoption of Æthelred II Crux and Long Cross penny designs",
        "summary": "Dublin's Phase I dies deliberately imitated contemporary English reform pennies of King Æthelred II—first the Crux issue (c. 991–997, with C-R-V-X in the reverse angles) and then the Long Cross issue (c. 997–1003)—adapting a trusted Irish Sea silver standard.",
        "supports": [
            "Reframes imitation as commercial and political intelligence: merchants between Dublin, Chester, Bristol, and York already trusted the weight, fineness, and look of Æthelred's pennies.",
            "Demonstrates that the obverse draped bust is an inherited royal coin convention, never a naturalistic portrait of Sihtric Silkbeard's face."
        ],
        "leavesUncertain": [
            "Whether individual Phase I dies were cut in Dublin by moneyers trained in England, captured/transferred dies, or local engravers copying English coins in hand varies across die-chains."
        ],
        "attributionCredit": "National Museum of Ireland; British Museum C.1838,0919.8; Mark Blackburn & Andy Woods",
        "rightsPosture": "citationOnlyNoImage",
        "citations": [
            _cit(
                "British Museum",
                "Hiberno-Norse Phase I silver penny of Sihtric, Registration C.1838,0919.8",
                "Comparative Phase I specimen illustrating Æthelred II Long Cross / Crux borrowing",
                "https://www.britishmuseum.org/collection/object/C_1838-0919-8",
            ),
            _cit(
                "National Museum of Ireland",
                "Airgead: A Thousand Years of Irish Coins & Currency (950–1450)",
                "Imitation of Æthelred II types in Dublin's earliest minting",
                "https://www.museum.ie/en-IE/collections-research/art-and-industry-collections/art-industry-collections-list/numismatics/airgead-a-thousand-years-of-irish-coins-currency/950-1450-vikings%2C-normans-and-medieval-mints",
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [],
    },
    "evidence.dublin.d03": {
        "claimIDs": ["D03"],
        "evidenceKind": "coin",
        "certainty": "recorded",
        "dateBounds": "c. 995–997 · Obverse & Reverse rim legends",
        "reconstructionState": "none",
        "title": "Circular obverse and reverse rim legends naming Sihtric, moneyer, and Dublin",
        "summary": "Clear Dublin-signature Phase I pennies stamp both faces around a beaded rim: the obverse names King Sihtric of Dublin (+SIHTRC REX DYFLNI / museum title SITRIC REX DUBLIN), while the reverse names the responsible moneyer and Dublin mint (+FAENEMIN MO DYFLI / FÆREMIN MO DYFLI).",
        "supports": [
            "Lets learners read both faces of a tenth-century coin: ruler + title + city on the obverse, and moneyer + MO[NETARIUS] + city on the reverse.",
            "Shows authentic Old Norse / Latin orthographic compression (SIHTRC / SITRIC; DYFLNI / DYFLI from Old Norse Dyflinn) rather than one fixed modern spelling."
        ],
        "leavesUncertain": [
            "Other Phase I dies mix Æthelred's name or English mint signatures or blundered strokes, so clear Dublin-named dies represent the explicit royal end of a varied early corpus."
        ],
        "attributionCredit": "NMI E4431:1115:112; British Museum C.1838,0919.8; Dolley SCBI 8",
        "rightsPosture": "citationOnlyNoImage",
        "citations": [
            _cit(
                "National Museum of Ireland",
                "NMI E4431:1115:112 — Silver penny of SITRIC REX DUBLIN",
                "Lead county specimen excavated at Glendalough in 2016",
                "https://www.museum.ie/en-IE/Collections-Research/Collection/Glendalough-Power%2C-Prayer-Pilgrimage/Artefact/Silver-penny-of-SITRIC-REX-DUBLIN/b1f12cbd-72ce-48a6-9f54-8ec41aaa42ee",
            ),
            _cit(
                "British Museum",
                "Registration C.1838,0919.8 (+SIHTRC REX DYFLNI / +FÆREMIN MO DYFLI)",
                "Comparative Phase I specimen preserving crisp obverse and reverse moneyer legends",
                "https://www.britishmuseum.org/collection/object/C_1838-0919-8",
            ),
        ],
        "transcription": "Obverse: +SIHTRC REX DYFLNI (var. SITRIC REX DIFLIN) · Reverse: +FAENEMIN MO DYFLI (var. +FÆREMIN MO DYFLI)",
        "translation": "Obverse: “Sihtric, King of Dublin.” · Reverse: “Faenemin / Færemin, moneyer of Dublin.”",
        "competingReadings": [],
    },
    "evidence.dublin.d04": {
        "claimIDs": ["D04"],
        "evidenceKind": "secondarySynthesis",
        "certainty": "supportedInterpretation",
        "dateBounds": "c. 995–1020 · Hiberno-Norse fiscal & political inference",
        "reconstructionState": "none",
        "title": "Inferred motives for opening the Dublin mint: market, retinue payment, and royal status",
        "summary": "Numismatists and historians infer that striking local pennies allowed Sihtric Silkbeard to profit from reminting incoming silver, pay military/naval followers in standardised units, facilitate Wood Quay trade, and project kingship alongside English and Scandinavian peers.",
        "supports": [
            "Connects market verbs (ceannaigh, díol, tabhair, tóg) honestly to how silver circulated through urban hands and royal coffers.",
            "Keeps historical causation plural rather than inventing a single royal tax proclamation or anachronistic shop price list."
        ],
        "leavesUncertain": [
            "Because no Dublin royal archive survives from the 990s, scholars debate the exact balance between commercial convenience, recoinage seigniorage, and military stipend payments."
        ],
        "attributionCredit": "Andy Woods ('Coinage and the Economy of Hiberno-Norse Ireland'); NMI Airgead synthesis",
        "rightsPosture": "clearedCommercial",
        "citations": [
            _cit(
                "Royal Irish Academy / Howard B. Clarke, Ruth Johnson &海 (eds.)",
                "Andy Woods, ' Monetary activity in Viking-Age Ireland', in The Vikings in Ireland and Beyond (Dublin, 2015)",
                "Hoard, single-find, and die-volume analysis of Phase I pennies",
                None,
            ),
            _cit(
                "National Museum of Ireland",
                "Airgead: 950–1450, Vikings, Normans and Medieval Mints",
                "Curatorial overview of early Dublin coin use",
                "https://www.museum.ie/en-IE/collections-research/art-and-industry-collections/art-industry-collections-list/numismatics/airgead-a-thousand-years-of-irish-coins-currency/950-1450-vikings%2C-normans-and-medieval-mints",
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [
            _reading(
                "Commercial & recoinage fee model",
                "Emphasises Dublin's dense Chester/Bristol trade and the fiscal advantage of requiring or encouraging merchants at port markets to use locally struck pennies.",
            ),
            _reading(
                "Royal prestige & military payment model",
                "Emphasises episodic bursts of die cutting tied to paying fleets, mercenaries, and political allies while announcing REX DYFLNI sovereignty.",
            ),
        ],
    },
    "evidence.dublin.d05": {
        "claimIDs": ["D05"],
        "evidenceKind": "annal",
        "certainty": "recorded",
        "dateBounds": "r. 989–1036 (d. 1042) · Uí Ímair & Gaelic dynasties",
        "reconstructionState": "none",
        "title": "Sihtric Silkbeard (Sitric mac Amlaíb) inside a bilingual Norse-Gaelic dynastic web",
        "summary": "Sihtric III (Old Norse Sigtryggr Silkiskegg, Irish Sitric mac Amlaíb) was the son of Uí Ímair king Amlaíb Cuarán and Leinster princess Gormlaith ingen Murchada—making him nephew to Leinster king Máel Mórda and both stepson and son-in-law to Brian Boru.",
        "supports": [
            "Dismantles simplistic 'foreign Vikings versus native Irish' binaries: late tenth-century Dublin rulers bore both Norse and Gaelic kinship, fought alongside Leinster at Glenmama (999), endowed Christ Church c. 1030, and died on pilgrimage (1042).",
            "Anchors Old Norse and Latin loanwords entering tenth-century Irish in Dublin's streets and quays: margadh (< ON markaðr), pingin (< ON penningr), and long (< Lat. navis longa)."
        ],
        "leavesUncertain": [
            "Later saga portraits (such as Njáls saga around Clontarf, 1014) dramatise Gormlaith and Sihtric retrospectively and must not be read back into 995–997 minting as verbatim biography."
        ],
        "attributionCredit": "Annals of Ulster & Annals of Tigernach (989–1042); Seán Duffy & Benjamin Hudson biographical syntheses",
        "rightsPosture": "publicDomain",
        "citations": [
            _cit(
                "CELT — Corpus of Electronic Texts (UCC)",
                "Annals of Ulster s.a. 989, 995, 999 (Glenmama), 1014, 1036 & Annals of Tigernach s.a. 1042",
                "Contemporary Gaelic annalistic record of Sitric mac Amlaíb",
                "https://celt.ucc.ie/published/T100001A/",
            ),
            _cit(
                "Dictionary of Irish Biography (Royal Irish Academy)",
                "Colmán Etchingham, 'Sitriuc (Sihtric, Sigtryggr) Silkbeard (d. 1042)'",
                "CC BY 4.0 scholarly biography of Uí Ímair and Leinster/Munster marriage politics",
                "https://www.dib.ie/biography/sitriuc-sihtric-sigtryggr-silkbeard-a8109",
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [],
    },
    "evidence.dublin.d06": {
        "claimIDs": ["D06"],
        "evidenceKind": "archaeology",
        "certainty": "recorded",
        "dateBounds": "841 longphort – late 10th-century Wood Quay / Fishamble Street",
        "reconstructionState": "none",
        "title": "Wood Quay / Fishamble Street port archaeology and the twin water names Dubhlinn & Áth Cliath",
        "summary": "National Museum excavations at Wood Quay, Fishamble Street, and Winetavern Street revealed dense tenth-century post-and-wattle plots, Ships, amber/jet/wool crafts, and imported coins around the Poddle–Liffey confluence where tidal Dubhlinn ('dark pool') met upstream Áth Cliath ('ford of hurdles').",
        "supports": [
            "Grounds baile, cathair, abhainn, long, dubh, and linn in excavated tenth-century waterfront streets and real hydrography.",
            "Proves Dublin was already an international Irish Sea emporium decades before Sihtric opened the local mint."
        ],
        "leavesUncertain": [
            "Excavated plot boundaries and trade goods establish urban density and overseas links, not a single scripted market-day conversation."
        ],
        "attributionCredit": "Patrick F. Wallace, Viking Dublin: The Wood Quay Excavations (NMI / Irish Academic Press, 2016); Logainm 1391103 / 1166865 (CC BY 4.0)",
        "rightsPosture": "clearedCommercial",
        "citations": [
            _cit(
                "National Museum of Ireland / Patrick F. Wallace",
                "Viking Dublin: The Wood Quay Excavations (Dublin, 2016)",
                "Comprehensive synthesis of tenth-century plots, quays, crafts, and trade",
                None,
            ),
            _cit(
                "Logainm — Placenames Database of Ireland",
                "Baile Átha Cliath / Dublin (ID 100010 / 1391103) & Duibhlinn",
                "Dual place-name attestation at the Liffey hurdle-ford and Poddle dark pool (CC BY 4.0)",
                "https://www.logainm.ie/en/100010",
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [],
    },
    "evidence.dublin.d09": {
        "claimIDs": ["D09"],
        "evidenceKind": "archaeology",
        "certainty": "recorded",
        "dateBounds": "Late 9th – late 10th century · Irish Sea bullion economy",
        "reconstructionState": "none",
        "title": "Pre-mint bullion economy: weighed hack-silver, ingots, arm-rings, and imported coins",
        "summary": "Before c. 995, Viking-Age hoards across Dublin and its hinterland combined stamped Hiberno-Scandinavian broad-band silver arm-rings, cut hack-silver, lead weights, folding balance scales, Anglo-Saxon pennies, and Islamic dirham fragments.",
        "supports": [
            "Explains why Irish uses one word—airgead—for both silver metal and coined money.",
            "Shows that local pennies grew out of a sophisticated metal-weighing and foreign-coin economy rather than replacing pure barter overnight."
        ],
        "leavesUncertain": [
            "Weighed bullion and imported coins continued to circulate alongside early Dublin pennies rather than vanishing the day the mint opened."
        ],
        "attributionCredit": "John Sheehan Viking-Age silver hoard surveys; National Museum of Ireland Viking Ireland gallery",
        "rightsPosture": "clearedCommercial",
        "citations": [
            _cit(
                "National Museum of Ireland",
                "Viking Ireland & Airgead collections (silver arm-rings, hack-silver, and balance weights)",
                "Material evidence for tenth-century bullion and foreign-coin exchange",
                "https://www.museum.ie/en-IE/collections-research/art-and-industry-collections/art-industry-collections-list/numismatics/airgead-a-thousand-years-of-irish-coins-currency/950-1450-vikings%2C-normans-and-medieval-mints",
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [],
    },
    "source.dublin.nmi-object": {
        "claimIDs": ["D01", "D02", "D03"],
        "evidenceKind": "coin",
        "certainty": "recorded",
        "dateBounds": "c. AD 995 · excavated Glendalough, 2016",
        "reconstructionState": "none",
        "title": "National Museum of Ireland — Silver penny of SITRIC REX DUBLIN (NMI E4431:1115:112)",
        "summary": "Lead physical specimen for the Dublin county story: a Hiberno-Norse Phase I silver penny of Sihtric Silkbeard struck in Dublin c. AD 995 and recovered during UCD School of Archaeology excavations at the Glendalough monastic complex in 2016.",
        "supports": [
            "Provides a provenance-rich archaeological find connecting Norse-Gaelic royal Dublin directly to the Gaelic monastic city of Glendalough in Co. Wicklow.",
            "Confirms the stamped ruler-and-city claim (SITRIC REX DUBLIN) on surviving tenth-century silver held in the national collection."
        ],
        "leavesUncertain": [
            "Excavation context proves where the penny entered Wicklow soil, not how many purses carried it between Wood Quay and Glendalough; high-resolution NMI photograph licensing remains an open release gate."
        ],
        "attributionCredit": "National Museum of Ireland · NMI E4431:1115:112 (Glendalough: Power, Prayer & Pilgrimage collection; excavated by UCD School of Archaeology, 2016)",
        "rightsPosture": "permissionPending",
        "citations": [
            _cit(
                "National Museum of Ireland",
                "Artefact record E4431:1115:112 — Silver penny of SITRIC REX DUBLIN",
                "Glendalough: Power, Prayer & Pilgrimage exhibition; UCD 2016 excavation",
                "https://www.museum.ie/en-IE/Collections-Research/Collection/Glendalough-Power%2C-Prayer-Pilgrimage/Artefact/Silver-penny-of-SITRIC-REX-DUBLIN/b1f12cbd-72ce-48a6-9f54-8ec41aaa42ee",
            ),
        ],
        "transcription": "Museum title expansion: SITRIC REX DUBLIN (Hiberno-Norse Phase I Æthelred II-derived silver penny)",
        "translation": "“Sihtric, King of Dublin.”",
        "competingReadings": [],
    },
    "source.dublin.nmi-overview": {
        "claimIDs": ["D01", "D04", "D06", "D09"],
        "evidenceKind": "secondarySynthesis",
        "certainty": "recorded",
        "dateBounds": "AD 950–1450 numismatic synthesis",
        "reconstructionState": "none",
        "title": "National Museum of Ireland — Airgead: Vikings, Normans and Medieval Mints (950–1450)",
        "summary": "Official National Museum numismatic synthesis situating Dublin's c. 995–997 mint inception within earlier Viking weighed-silver and imported Anglo-Saxon coin circulation and the subsequent thousand-year history of Irish currency.",
        "supports": [
            "Corroborates the shift from imported pennies and hack-silver to Sihtric Silkbeard's Phase I issues.",
            "Frames c. 995–997 honestly across individual specimen dates and series chronology."
        ],
        "leavesUncertain": [
            "Museum overview pages summarise Phase I collectively; die-level moneyer attributions rely on specialist SCBI cataloguing."
        ],
        "attributionCredit": "National Museum of Ireland — Art & Industry / Numismatics (Airgead)",
        "rightsPosture": "citationOnlyNoImage",
        "citations": [
            _cit(
                "National Museum of Ireland",
                "Airgead: A Thousand Years of Irish Coins & Currency — 950–1450: Vikings, Normans and Medieval Mints",
                "Official NMI numismatic collection guide",
                "https://www.museum.ie/en-IE/collections-research/art-and-industry-collections/art-industry-collections-list/numismatics/airgead-a-thousand-years-of-irish-coins-currency/950-1450-vikings%2C-normans-and-medieval-mints",
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [],
    },
    "source.dublin.bm-object": {
        "claimIDs": ["D02", "D03"],
        "evidenceKind": "coin",
        "certainty": "recorded",
        "dateBounds": "c. 997–1003 · Hiberno-Norse Phase I comparative witness",
        "reconstructionState": "none",
        "title": "British Museum — Hiberno-Norse Phase I silver penny of Sihtric (C.1838,0919.8)",
        "summary": "Comparative museum witness preserving a crisp two-face Hiberno-Norse Phase I strike naming Sihtric as King of Dublin on the obverse and moneyer Færemin at Dublin on the reverse.",
        "supports": [
            "Allows full diplomatic comparison of both obverse royal legend and reverse moneyer signature alongside NMI E4431:1115:112.",
            "Illustrates hammered silver weight, flan striking variation, and Long Cross / Crux typological continuity."
        ],
        "leavesUncertain": [
            "Eighteenth/nineteenth-century museum acquisition lacks modern stratigraphic excavation provenance, which is why NMI E4431:1115:112 leads the story's archaeological Chapter 6."
        ],
        "attributionCredit": "The Trustees of the British Museum · Registration C.1838,0919.8 (SCBI 8)",
        "rightsPosture": "citationOnlyNoImage",
        "citations": [
            _cit(
                "The British Museum",
                "Collection object C.1838,0919.8 — Early Hiberno-Norse silver penny of Sihtric III",
                "Comparative Phase I die and reverse moneyer witness",
                "https://www.britishmuseum.org/collection/object/C_1838-0919-8",
            ),
        ],
        "transcription": "Obverse: +SIHTRC REX DYFLNI · Reverse: +FÆREMIN MO DYFLI",
        "translation": "“Sihtric, King of Dublin” · “Færemin, moneyer of Dublin.”",
        "competingReadings": [],
    },

    # -------------------------------------------------------------------------
    # MEATH — Pre-1172 Mide, 1172 Grant, & Trim Castle (9 records)
    # -------------------------------------------------------------------------
    "evidence.meath.m01": {
        "claimIDs": ["M01"],
        "evidenceKind": "charter",
        "certainty": "recorded",
        "dateBounds": "1172 Wexford grant · 14th-century manuscript copy",
        "reconstructionState": "none",
        "title": "Henry II's 1172 charter granting Meath to Hugh de Lacy for fifty knights' service",
        "summary": "Before sailing from Wexford in spring 1172, King Henry II granted the kingdom of Meath (Mide) to Hugh de Lacy in fee for the service of fifty knights, defining the territory explicitly 'as Murchad Ua Máel Sechlainn held it' (sicut Murchardus Hu-Melachlin eam tenuit).",
        "supports": [
            "Proves both the sweeping Anglo-Norman feudal claim and its dependence on an older Gaelic royal territory—Henry had to name King Murchad Ua Máel Sechlainn (d. 1153) to define what he was giving away.",
            "Sharpens the Irish grammar of possession (Tá … agam / agat): holding a parchment grant was a claim from above, not immediate control or local consent."
        ],
        "leavesUncertain": [
            "No original 1172 wax-sealed parchment sheet survives; the Latin charter text survives through fourteenth-century administrative copies (including NLI MS_UR_038189 / BL Hargrave MS 313 and Goran/Gormanston cartulary traditions)."
        ],
        "attributionCredit": "National Library of Ireland MS_UR_038189 (14th-c. copy); Gormanston Register; CELT Annales Hiberniae s.a. 1172",
        "rightsPosture": "citationOnlyNoImage",
        "citations": [
            _cit(
                "National Library of Ireland",
                "MS_UR_038189 — Carta Henrici Regis Angliae Hugoni de Lacy, de terris in Hibernia (14th-century copy of 1172 grant)",
                "NLI microfilm n.1182, p. 1383 / British Library Hargrave MS 313",
                "https://catalogue.nli.ie/Record/MS_UR_038189",
            ),
            _cit(
                "CELT — Corpus of Electronic Texts (UCC)",
                "James Grace / Annales Hiberniae s.a. 1172 & Note 38 (charter text)",
                "Printed Latin charter text defining Meath sicut Murchardus Hu-Melachlin eam tenuit for 50 knights' service",
                "https://celt.ucc.ie/published/L100001/note038.html",
            ),
        ],
        "transcription": "“…dedisse et concessisse, et presenti charta mea confirmasse Hugoni de Lacy pro servitio suo terram de Midia cum omnibus pertinentiis suis per servitium quinquaginta militum… sicut Murchardus Hu-Melachlin melius eam tenuit…”",
        "translation": "“…I have given and granted, and by my present charter confirmed, to Hugh de Lacy for his service the land of Meath with all its appurtenances by the service of fifty knights… just as Murchad Ua Máel Sechlainn best held it…”",
        "competingReadings": [],
    },
    "evidence.meath.m02": {
        "claimIDs": ["M02"],
        "evidenceKind": "place",
        "certainty": "recorded",
        "dateBounds": "Early medieval Áth Troim – 1172 caput selection",
        "reconstructionState": "none",
        "title": "Áth Troim ('ford of the elder-tree'): Boyne crossing, St Loman's church, and lordship caput",
        "summary": "Long before 1172, Áth Troim was an established ford across the River Boyne and a venerable Gaelic ecclesiastical settlement associated with St Loman; Hugh de Lacy selected its high south-bank limestone bluff as the caput (chief administrative and military seat) of the new lordship of Meath.",
        "supports": [
            "Anchors áth, abhainn, baile, ainm, anseo, and ansiúd in real Boyne geography and place-name continuity (Baile Átha Troim / Trim).",
            "Shows why the crossing commanded inland movement from the Irish Sea port at Drogheda deep into Mide and Bréifne without confusing strategic utility with local consent."
        ],
        "leavesUncertain": [
            "Topography and church records explain why the Boyne bluff was chosen, not an eyewitness diary of Hugh de Lacy's first arrival."
        ],
        "attributionCredit": "Logainm 100028 / Baile Átha Troim (CC BY 4.0); OPW Heritage Ireland Trim Castle; Michael Potterton Medieval Trim (2005)",
        "rightsPosture": "clearedCommercial",
        "citations": [
            _cit(
                "Logainm — Placenames Database of Ireland",
                "Baile Átha Troim / Trim (ID 100028 / Áth Troim)",
                "Attested early medieval ford name ('ford of the elder-tree', trom); CC BY 4.0",
                "https://www.logainm.ie/en/100028",
            ),
            _cit(
                "Four Courts Press / Michael Potterton",
                "Medieval Trim: History and Archaeology (Dublin, 2005)",
                "Pre-Norman ecclesiastical settlement of Áth Troim and caput selection",
                None,
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [],
    },
    "evidence.meath.m03": {
        "claimIDs": ["M03"],
        "evidenceKind": "archaeology",
        "certainty": "recorded",
        "dateBounds": "1172–1174 · timber ringwork, 1174 burning & refortification",
        "reconstructionState": "none",
        "title": "1172–1174 earth-and-timber ringwork, Ruaidrí Ua Conchobair's attack, and excavated burn layer",
        "summary": "Both The Song of Dermot and the Earl and Alan Hayden's 1995–98 OPW excavations confirm that Trim Castle began not in stone, but as a ditched earth-and-timber ringwork enclosing a fortified house entrusted to Hugh Tyrrel—abandoned and burned during High King Ruaidrí Ua Conchobair's 1174 offensive before Tyrrel reoccupied and refortified it.",
        "supports": [
            "Unites Old French textual narrative with hard stratigraphic archaeology: Hayden's trenches beneath the stone keep exposed the curved ringwork ditch, post-holes, charred grain, and burned timber destruction layer from 1174.",
            "Refutes any smooth, uncontested 'castle building' story—Trim's first Norman stronghold was evacuated, burned to the ground, and rebuilt amid active Gaelic coalition resistance."
        ],
        "leavesUncertain": [
            "Exact troop counts and heroic speeches in the Song of Dermot reflect partisan Anglo-Norman verse rhetoric rather than neutral military reporting."
        ],
        "attributionCredit": "Alan R. Hayden, Trim Castle, Co. Meath: Excavations 1995–8 (OPW Archaeological Monograph, 2011); CELT Song of Dermot lines 3221–3340",
        "rightsPosture": "clearedCommercial",
        "citations": [
            _cit(
                "Department of Arts, Heritage and the Gaeltacht / Alan R. Hayden",
                "Trim Castle, Co. Meath: Excavations 1995–8 (Archaeological Monograph Series 6, Dublin, 2011)",
                "Phase 1 ringwork ditch, timber structure, charred grain, and 1174 destruction horizon cut by Phase 2 keep foundations",
                None,
            ),
            _cit(
                "CELT — Corpus of Electronic Texts (UCC)",
                "The Song of Dermot and the Earl (ed. G. H. Orpen, 1892), lines 3221–3340",
                "1172/1174 fortification under Hugh Tyrrel, Ruaidrí Ua Conchobair's advance, burning, and refortification",
                "https://celt.ucc.ie/published/T250001-001.html",
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [
            _reading(
                "Anglo-Norman verse perspective (Song of Dermot)",
                "Celebrates Hugh de Lacy and castellan Hugh Tyrrel as chivalric barons while framing Ruaidrí Ua Conchobair's coalition of Gaelic kings as destructive hostings.",
            ),
            _reading(
                "Gaelic annalistic & territorial perspective",
                "Frames the 1174 burning of the foreign strongpoint at Áth Troim as legitimate military defence by High King Ruaidrí Ua Conchobair and regional rulers against violent encroachment in Mide.",
            ),
        ],
    },
    "evidence.meath.m04": {
        "claimIDs": ["M04"],
        "evidenceKind": "architecture",
        "certainty": "recorded",
        "dateBounds": "c. 1175–1220s · Hugh de Lacy (d. 1186), Walter de Lacy & successors",
        "reconstructionState": "none",
        "title": "Three-phase masonry growth of the 20-sided cruciform keep and D-towered curtain wall",
        "summary": "Built over roughly three to four decades across two generations, Trim's surviving masonry rose in distinct phases: initial plinth/lower keep work begun under Hugh de Lacy before his 1186 killing at Durrow, major raising and internal remodelling of the 20-sided cruciform keep and Dublin Gate under his son Walter de Lacy (c. 1196–1206), and the curtain wall with innovative D-shaped flanking towers (c. 1200–1220s).",
        "supports": [
            "Lets learners read masonry joints, putlog lifts, chapel windows, and ground-plan geometry (féach, cloch, balla, mór) as historical layers rather than one single building season.",
            "Holds domestic elite administration (great hall chambers, chapel, Boyne watergate supply) together with military coercion over three enclosed acres."
        ],
        "leavesUncertain": [
            "Specialists still debate the exact height reached by the central keep before Hugh de Lacy's death in 1186 versus Walter de Lacy's c. 1196–1206 campaign (David Sweetman vs Tadhg O'Keeffe & Alan Hayden)."
        ],
        "attributionCredit": "OPW Heritage Ireland Trim Castle; Alan Hayden (2011); P. David Sweetman (1998); Tadhg O'Keeffe",
        "rightsPosture": "clearedCommercial",
        "citations": [
            _cit(
                "Office of Public Works / Heritage Ireland",
                "Trim Castle National Monument record",
                "Cruciform 20-sided keep, three-acre enclosure, Dublin Gate, and Barbican",
                "https://heritageireland.ie/places-to-visit/trim-castle/",
            ),
            _cit(
                "Proceedings of the Royal Irish Academy / P. David Sweetman",
                "'Archaeological excavations at Trim Castle, Co. Meath, 1971–74', PRIA 78C (1978), & Alan Hayden (2011)",
                "Stratigraphic and masonry phasing of keep and curtain towers",
                None,
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [
            _reading(
                "Early Hugh de Lacy keep inception (Hayden / Sweetman)",
                "Places the laying out and lower stages of the stone keep in the late 1170s–1180s under Hugh de Lacy following the 1174 burning, completed and heightened under Walter de Lacy.",
            ),
            _reading(
                "Later Walter de Lacy monumentalisation emphasis",
                "Emphasises how much of the visible upper keep, internal floor reconfiguration, and D-towered curtain defence belongs to Walter de Lacy's turn-of-the-thirteenth-century lordship.",
            ),
        ],
    },
    "evidence.meath.m05": {
        "claimIDs": ["M05"],
        "evidenceKind": "place",
        "certainty": "recorded",
        "dateBounds": "Late 12th century – present · walled borough & living town",
        "reconstructionState": "none",
        "title": "Medieval borough of Trim, town walls, religious houses, and present civic afterlife",
        "summary": "Alongside the castle grew one of medieval Ireland's major walled towns—chartered by Walter de Lacy, bridged across the Boyne, ringed by monasteries (St Mary's Abbey with the Yellow Steeple, Newtown Trim cathedral priory, friaries), and inhabited continuously into modern Baile Átha Troim.",
        "supports": [
            "Prevents monumental castle walls from swallowing the merchants, craftspeople, clergy, and modern residents who lived around the Boyne ford.",
            "Connects Meath's twelfth-century rupture to the long linguistic afterlife on the 32-county spine, where Anglo-Norman surnames themselves eventually entered Irish (de Búrca, Mac Gearailt, Buitléir) while Baile Átha Troim retained its pre-Norman ford name."
        ],
        "leavesUncertain": [
            "Surviving borough charters and religious ruins document institutional urban life more fully than the daily speech of ordinary bilingual townspeople."
        ],
        "attributionCredit": "Michael Potterton, Medieval Trim (2005); Irish Historic Towns Atlas No. 14: Trim (Anngret Simms, H. B. Clarke, Raymond Gillespie, & Michael Potterton, RIA, 2004)",
        "rightsPosture": "clearedCommercial",
        "citations": [
            _cit(
                "Royal Irish Academy — Irish Historic Towns Atlas",
                "Michael Potterton, IHTA No. 14: Trim (Dublin, 2004)",
                "Cartographic, documentary, and archaeological record of Trim's medieval streets, bridge, walls, and religious houses",
                None,
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [],
    },
    "evidence.meath.m07": {
        "claimIDs": ["M07"],
        "evidenceKind": "annal",
        "certainty": "recorded",
        "dateBounds": "1171–1186 · Kingdom of Mide, Hill of Ward (1172), Durrow (1186)",
        "reconstructionState": "none",
        "title": "Pre-1172 Gaelic Mide and the violence and dispossession of the de Lacy conquest",
        "summary": "Gaelic annals and Gerald of Wales record that turning Henry II's 1172 parchment into the Lordship of Meath entailed armed dispossession of Ua Máel Sechlainn and regional dynasties, the killing of Bréifne king Tigernán Ua Ruairc at the 1172 Hill of Ward (Tlachtga) parley, monastic plunder, and Hugh de Lacy's own assassination by a young Irishman (Gilla Gan Inathar Ua Miadaig) while building a castle on Columba's monastery at Durrow in 1186.",
        "supports": [
            "Ensures pre-1172 Mide has named rulers (Ua Máel Sechlainn, Tigernán Ua Ruairc) and real institutional weight before Henry's charter appears.",
            "Satisfies An Turas's multi-voice historical ethic: admiring Trim Castle's masonry never requires treating conquest as empty-land settlement or bloodless progress."
        ],
        "leavesUncertain": [
            "Surviving chronicles record named kings, abbots, and barons far more completely than displaced tenant families whose tenures shifted beneath new manorial grants."
        ],
        "attributionCredit": "Annals of Ulster, Annals of Loch Cé & Annals of Tigernach (1172–1186, CELT); Expugnatio Hibernica",
        "rightsPosture": "publicDomain",
        "citations": [
            _cit(
                "CELT — Corpus of Electronic Texts (UCC)",
                "Annals of Loch Cé & Annals of Ulster s.a. 1172 (killing of Tigernán Ua Ruairc at Tlachtga) & s.a. 1186 (killing of Hugh de Lacy at Durrow)",
                "Contemporary Gaelic annalistic testimony on the conquest of Mide",
                "https://celt.ucc.ie/published/T100010A/",
            ),
            _cit(
                "Royal Irish Academy / A. B. Scott & F. X. Martin (eds.)",
                "Expugnatio Hibernica: The Conquest of Ireland by Giraldus Cambrensis (Dublin, 1978)",
                "Contrasting Cambro-Norman account of the Hill of Ward parley and Meath incastellation",
                None,
            ),
        ],
        "transcription": "AU 1186: Hugo de Laci, malis Hibernie onustus, a quodam iuvene de Mide in Durmagh Coluim Cille decollatus est.",
        "translation": "“Hugh de Lacy, laden with the injuries of Ireland, was beheaded at Durrow of Colum Cille by a certain young man of Mide.”",
        "competingReadings": [
            _reading(
                "Gaelic annalistic judgment (AU / ALC 1172–1186)",
                "Portrays de Lacy as 'destroyer and profaner of sanctuaries and churches' whose seizure of secular and monastic lands in Mide provoked his 1186 killing at Durrow.",
            ),
            _reading(
                "Anglo-Norman administrative & chronicler view",
                "Presents de Lacy as the Crown's chief feudatory and organizer of manors, boroughs, and castles in Meath, blaming the 1172 Hill of Ward bloodshed on treachery during parley.",
            ),
        ],
    },
    "source.meath.trim-opw": {
        "claimIDs": ["M02", "M04", "M05"],
        "evidenceKind": "secondarySynthesis",
        "certainty": "recorded",
        "dateBounds": "Current OPW National Monument record",
        "reconstructionState": "none",
        "title": "OPW Heritage Ireland — Trim Castle National Monument Guide",
        "summary": "Official Office of Public Works monument synthesis covering Ireland's largest Anglo-Norman castle (~30,000 sq m / 3 acres), the ~30-year building span under Hugh and Walter de Lacy, the 20-sided cruciform keep, Dublin Gate, Barbican, and Boyne water defences.",
        "supports": [
            "Provides verified public architectural metrics and multi-decade phasing overview.",
            "Frames present-day conservation and visitor access inside living Trim."
        ],
        "leavesUncertain": [
            " commissioned OPW site photography requires written reuse permission unless using disclosed CC BY-SA 4.0 photography or original measured diagrams."
        ],
        "attributionCredit": "Office of Public Works / Heritage Ireland — Trim Castle",
        "rightsPosture": "citationOnlyNoImage",
        "citations": [
            _cit(
                "Office of Public Works / Heritage Ireland",
                "Trim Castle Visitor & Monument Record",
                "Official national monument guide",
                "https://heritageireland.ie/places-to-visit/trim-castle/",
            ),
        ],
        "transcription": None,
        "translation": None,
        "competingReadings": [],
    },
    "source.meath.song": {
        "claimIDs": ["M03", "M07"],
        "evidenceKind": "manuscript",
        "certainty": "recorded",
        "dateBounds": "Events of 1172–1174 · Anglo-Norman Old French verse c. 1190s–1225",
        "reconstructionState": "none",
        "title": "The Song of Dermot and the Earl (La Geste des Engleis en Yrlande), lines 3221–3340",
        "summary": "Surviving in Lambeth Palace MS Carew 596 (published on CELT from Goddard Henry Orpen's 1892 edition), the Old French rhymed chronicle narrates Hugh de Lacy fortifying a house (meisun) at Trim with trench and stockade under Hugh Tyrrel, High King Ruaidrí Ua Conchobair's 1174 advance, Tyrrel's abandonment, the burning and levelling of the fort, and its immediate refortification.",
        "supports": [
            "Supplies the earliest detailed narrative of Trim's Phase 1 fortified house, trench, stockade, evacuation, burning, and rebuilding—strikingly confirmed in the ground by Hayden's 1995–98 burn-layer excavations.",
            "Lets learners inspect source bias directly: vivid physical sequence wrapped in partisan chivalric praise."
        ],
        "leavesUncertain": [
            "Composed decades after 1174 for an Anglo-Norman audience in Ireland; troop totals and speeches cannot be treated as stenography."
        ],
        "attributionCredit": "CELT (UCC) T250001-001 · G. H. Orpen (ed.), The Song of Dermot and the Earl (Oxford, 1892), lines 3221–3340",
        "rightsPosture": "publicDomain",
        "citations": [
            _cit(
                "CELT — Corpus of Electronic Texts (UCC)",
                "The Song of Dermot and the Earl, lines 3221–3340 (Lambeth Palace Carew MS 596)",
                "Goddard Henry Orpen, 1892 public-domain edition and translation",
                "https://celt.ucc.ie/published/T250001-001.html",
            ),
        ],
        "transcription": "“Un chastel i ferma / E d'un fossé l'enviruna, / Puis l'enclost d'un heriçun… La meisun unt tut arsé / E le heriçun tut geté…” (ll. 3223–3225, 3307–3308, summary excerpt)",
        "translation": "“He fortified a castle there and surrounded it with a trench, then enclosed it with a stockade… They burned the house completely and threw down the stockade…”",
        "competingReadings": [],
    },
    "source.meath.grant-copy": {
        "claimIDs": ["M01"],
        "evidenceKind": "charter",
        "certainty": "recorded",
        "dateBounds": "1172 Wexford text · 14th-century manuscript copy (NLI MS_UR_038189)",
        "reconstructionState": "none",
        "title": "NLI MS_UR_038189 — Fourteenth-century copy of Henry II's 1172 Charter of Meath",
        "summary": "Catalogued at the National Library of Ireland as Carta Henrici Regis Angliae Hugoni de Lacy, de terris in Hibernia ('A grant of lands in Meath and Dublin in 1172, 14th century copy', NLI microfilm n.1182 p. 1383 / British Library Hargrave MS 313), preserving the Latin text of the Wexford grant.",
        "supports": [
            "Pins the 1172 grant to a specific, inspectable archival catalogue record rather than a vague textbook reference.",
            "Makes manuscript transmission honest: we read a fourteenth-century clerk's copy of a twelfth-century royal grant, never a fabricated 1172 parchment facsimile."
        ],
        "leavesUncertain": [
            "Manuscript image reproduction requires advance NLI/BL permission; An Turas cites the verified catalogue record and printed Latin text without bundling an unlicensed folio scan."
        ],
        "attributionCredit": "National Library of Ireland Catalogue · MS_UR_038189 (microfilm n.1182, p. 1383; BL Hargrave MS 313)",
        "rightsPosture": "citationOnlyNoImage",
        "citations": [
            _cit(
                "National Library of Ireland",
                "Catalogue Record MS_UR_038189 — Carta Henrici Regis Angliae Hugoni de Lacy, de terris in Hibernia",
                "14th-century copy of the 1172 grant; microfilm n.1182, p. 1383 (original in BL Hargrave MS 313)",
                "https://catalogue.nli.ie/Record/MS_UR_038189",
            ),
        ],
        "transcription": "Carta Henrici Regis Angliae Hugoni de Lacy, de terris in Hibernia (Wexford, 1172; 14th-c. copy)",
        "translation": "Charter of King Henry of England to Hugh de Lacy concerning the land of Meath in Ireland, held by the service of fifty knights as Murchad Ua Máel Sechlainn held it.",
        "competingReadings": [],
    },
}


# Deepened narrative paragraphs appended cleanly to `body` and/or replacing thin `detail`
# on specific narrative pages across Offaly, Dublin, and Meath so that every chapter
# delivers concrete primary-source texture, named historical actors, archaeological metrics,
# and linguistic insight while keeping every introduced Irish word and UI-test anchor intact.
PAGE_ENRICHMENTS: dict[str, tuple[str, str | None]] = {
    # --- OFFALY ---
    "offaly.river-road.opening": (
        "Where the slow callow meadows of the midlands narrow toward a dry limestone and gravel bank, the River Shannon (an tSionainn) carried dugouts and timber vessels between Lough Ree and Lough Derg while the glacial ridge of the Esker Riada—the ancient Slí Mhór—threaded dry ground east and west across miles of raised bog.",
        "River highway and glacial ridge explain why Clonmacnoise stood at the crossroads of early medieval Ireland rather than on a remote periphery.",
    ),
    "offaly.river-road.crossing-detail": (
        "In the 1990s underwater archaeologists discovered the oak posts of a huge early medieval bridge across the Shannon right beside Clonmacnoise, dendrochronologically felled in AD 804—a century before the Cross of the Scriptures was raised. The crossing bordered three great political worlds: Mide to the east, Connacht across the water to the west, and Munster downstream to the south.",
        "An AD 804 oak bridge proves engineered cross-Shannon traffic and frontier importance generations before Flann Sinna's reign.",
    ),
    "offaly.river-road.foundation": (
        "Medieval annals and hagiography place that beginning around AD 544–549, when Ciarán mac an tSaeir—Ciarán the carpenter's son—settled on this ridge beside the future High King Diarmait mac Cerbaill. Later Latin and Irish Lives wove miracles around their meeting to defend Clonmacnoise's monastic rights, yet the older place-name Cluain Mhic Nóis ('Meadow of the Son of Nós') preserves a pasture name that pre-dated stone churches.",
        "Hagiography records how tenth-century Clonmacnoise remembered St Ciarán, while archaeology and place-name evidence anchor the physical bank.",
    ),
    "offaly.river-road.no-empty-map": (
        "Boats brought grinding stones, Clareen sandstone blocks, antler combs, metalwork, and royal retinues to these landings; ridge roads carried cattle tribute, pilgrims, and coffins for burial beside Ciarán's shrine.",
        None,
    ),
    "offaly.river-road.evidence-limit": (
        "Even the excavated ninth-century bridge timbers and earthen enclosure banks establish capacity and connection rather than Ciarán's spoken words.",
        None,
    ),
    "offaly.river-road.consequence": (
        "On a frontier bank touched by Connacht, Munster, and the Southern Uí Néill kings of Mide, no dynasty owned the river alone—making Clonmacnoise a prized, contested neutral ground where kings sought burial and alliance.",
        None,
    ),
    "offaly.settlement.opening": (
        "Excavations in the New Graveyard at Clonmacnoise uncovered dense ninth- and tenth-century occupation: clay floors, hearths, iron-slag, bronze-working crucibles, bone and antler workshops, imported lignite bracelets, and paved trackways leading toward the river.",
        "Archaeological trenches confirm a populous monastic town (civitas) of artisans, families, and clergy rather than an isolated cloister.",
    ),
    "offaly.settlement.graveslabs": (
        "Over seven hundred early medieval inscribed graveslabs survive from Clonmacnoise—the largest such assemblage in Ireland or Britain. Incised with ringed and plain crosses and short Old Irish prayers beginning OR DO ('A prayer for…'), they name bishops, scribes, smiths, and obscure community members alike.",
        "More than 700 carved graveslabs prove that writing in stone and asking passers-by for prayer were already habits of this enclosure before the four-metre cross rose.",
    ),
    "offaly.settlement.daily-life": (
        "Kilns dried grain from surrounding church lands, smiths repaired tools and boat fittings, and scribes copied annals and vernacular tales—a learned tradition that would later produce Lebor na hUidre (the Book of the Dun Cow) at Clonmacnoise.",
        None,
    ),
    "offaly.settlement.not-university": (
        "Calling it an early medieval monastic city or civitas is truer to ninth- and tenth-century charters and annals: households, tenant farmers, hereditary ecclesiastical families, guest-houses, and Latin-and-Irish schooling bound together around Ciarán's relics.",
        None,
    ),
    "offaly.settlement.evidence-limit": (
        "Crucibles, styli, millstones, and graveslabs document real crafts without needing the inherited fictional scriptorium race that D13 retired.",
        None,
    ),
    "offaly.settlement.consequence": (
        "When Clann Cholmáin's most ambitious king looked toward the Shannon frontier in the first decade of the tenth century, Clonmacnoise already commanded the masons, quarry routes, and liturgical audience for monumental sandstone.",
        None,
    ),
    "offaly.king-and-abbot.opening": (
        "Flann Sinna mac Máel Sechnaill (r. 879–916), head of Clann Cholmáin of the Southern Uí Néill and King of Tara, spent nearly four decades campaigning across Munster, Connacht, and Osraige—including his famous AD 908 victory over King-Bishop Cormac mac Cuilennáin at Belach Mugna. Beside him at Clonmacnoise stood Abbot Colmán mac Ailella (d. 926), abbot simultaneously of Clonmacnoise and Clonard.",
        "Named tenth-century rulers—Flann Sinna (d. 916) and Abbot Colmán mac Ailella (d. 926)—anchor rí in documented midland politics.",
    ),
    "offaly.king-and-abbot.cathedral": (
        "Both the Annals of Ulster and Chronicon Scotorum record under AD 909: 'The stone church (daimliag) of Clonmacnoise was built by Flann son of Máel Sechnaill and by Colmán Conaillech.' In the standing Cathedral today, that earliest 909 fabric survives primarily in the north wall—distinguished by coursed brown sandstone, deep projecting antae at the corners, and putlog holes.",
        "Chronicon Scotorum s.a. 909 and the surviving brown-sandstone north-wall antae independently prove Flann and Colmán's joint building campaign.",
    ),
    "offaly.king-and-abbot.make-scale": (
        "Quarrying and hauling a four-metre block of yellowish-brown Clareen sandstone from south Offaly to the Shannon bank demanded oxen, barges or sledges, timber scaffolding, and master stonecutters working in deep relief.",
        None,
    ),
    "offaly.king-and-abbot.patronage-not-command": (
        "Equally important is what the cross was not: despite a persistent tourist rumour (claim O10), the Cross of the Scriptures does not mark Flann Sinna's grave. Positioned on axis before the west doorway of the 909 stone Cathedral, it functioned as a liturgical and royal threshold monument inside the living sanctuary.",
        "Standing on axis before the 909 Cathedral's west door, the cross is a public threshold monument—not a grave-marker over Flann's burial.",
    ),
    "offaly.king-and-abbot.public-prayer": (
        "Every monk, pilgrim, or rival lord walking toward the west portal of the new stone church passed beneath the ringed silhouette and past Flann's and Colmán's names at the base.",
        None,
    ),
    "offaly.king-and-abbot.evidence-limit": (
        "Keeping the clear AD 909 annal sentence side by side with the abraded plinth sandstone shows how textual and epigraphic evidence corroborate each other without merging into one neat quote.",
        None,
    ),
    "offaly.king-and-abbot.consequence": (
        "Open the evidence record on any cross page to inspect the four faces and plinth zones directly in the Cross of the Scriptures explorer.",
        None,
    ),
    "offaly.carved-cross.opening": (
        "Cut from fine-grained Clareen sandstone and crowned by a church-shaped capstone above its pierced wheel-ring, the Cross of the Scriptures rises roughly four metres high. Roger Stalley's workshop analysis links its deeply modelled human figures to the same tenth-century master-carver circle responsible for Muiredach's Cross at Monasterboice and the cross at Durrow.",
        "Four metres of carved Clareen sandstone link Clonmacnoise to Ireland's premier tenth-century scripture-cross workshop.",
    ),
    "offaly.carved-cross.original-replica": (
        "After centuries of Shannon wind, rain, frost, and lichen blurred the soft sandstone edges, the Office of Public Works moved the tenth-century original indoors into the Clonmacnoise Visitor Centre in 1991 and set an accurate cast replica on the historic plinth facing the Cathedral.",
        None,
    ),
    "offaly.carved-cross.panels": (
        "On the West face—facing outward from the Cathedral—the shaft climbs through Christ's Passion: armed Roman soldiers slumping beside Christ's Tomb at the bottom, the Arrest and Betrayal in Gethsemane, a trial or flagellation scene, and the Crucifixion filling the ringed head. Turn to the East face—facing the Cathedral door—and the head opens onto the Last Judgement (Christ with cross and flowering sceptre separating blessed and damned), above Christ in Glory, David playing the lyre, and a striking foundation panel where a tonsured abbot and bearded warrior-king clasp a single staff driven into the ground.",
        "West face Passion scenes and East face Judgement-and-foundation panels organise theology and abbot–king concord across opposite sides of the stone.",
    ),
    "offaly.carved-cross.colour": (
        "On sheltered European stone sculpture, traces of gesso, ochre, and mineral pigment sometimes survive; on Clonmacnoise's exposed Clareen sandstone, a thousand years of rain have scoured any original paint down to warm golden-grey grain.",
        None,
    ),
    "offaly.carved-cross.evidence-limit": (
        "For instance, the East-face staff-clasping panel is widely read both as St Ciarán founding Clonmacnoise with King Diarmait mac Cerbaill and as a contemporary tenth-century mirror of Abbot Colmán and King Flann Sinna—two layered meanings held inside one carved gesture.",
        None,
    ),
    "offaly.carved-cross.consequence": (
        "Drop your eyes from the Soldiers at the Tomb on the West shaft and the staff-clasping figures on the East shaft down to the flat sandstone collar of the plinth.",
        None,
    ),
    "offaly.inscription.opening": (
        "Carved in Old Irish insular half-uncial letters across the West and East plinth faces, the surviving formula uses the monastic abbreviation OR DO (oróit do, 'a prayer for'). On the West plinth, conventional editions restore OR DO [FLANN] M[AC] MAELSECHNAILL; on the East plinth, [OR DO] CHOLMAN DORRO[INDI IN CHROIS]SI AR IN RI [FLAND]—'A prayer for Colmán who made this cross for the King Flann.'",
        "Visible Old Irish OR DO letters and bracketed restorations let you read the tenth-century prayer request directly against its weathered gaps.",
    ),
    "offaly.inscription.two-faces": (
        "Because a reader must physically walk from the West side of the cross around to the Cathedral-facing East plinth to join the two lines, the prayer unfolds in space around the monument rather than sitting on a flat plaque.",
        None,
    ),
    "offaly.inscription.prayer": (
        "In early medieval Irish spirituality, speaking an oróit aloud for the named dead and living patrons bound the reader into the monastic familia's intercession—exactly the work the seven hundred smaller graveslabs performed across the cemetery around it.",
        None,
    ),
    "offaly.inscription.reading-history": (
        "Domhnall Ó Murchadha's 1980 rubbing analysis, Françoise Henry, and Roger Stalley support the Flann Sinna and Colmán mac Ailella reading aligned with the AD 909 Cathedral entry, whereas Peter Harbison (1992) questioned damaged strokes on the West face and tested an alternative royal patron—showing why bracketed letters matter.",
        None,
    ),
    "offaly.inscription.transcription-tool": (
        "Square brackets [like these] mark letters where the sandstone grain has flaked or pitted so deeply that epigraphers reconstruct from spacing, surviving ascenders, and parallel tenth-century formulas.",
        None,
    ),
    "offaly.inscription.evidence-limit": (
        "Notice too that dorroindi ('who made / caused to be made') names Colmán as institutional patron and commissioner of the monument, not necessarily the unnamed master mason who held the chisel.",
        None,
    ),
    "offaly.inscription.consequence": (
        "Preserving those last millimetres of tenth-century lettering explains why the original sandstone could no longer stay out in the Shannon weather after 1991.",
        None,
    ),
    "offaly.original-and-replica.opening": (
        "Inside the Visitor Centre, raking museum light reveals crisp tool-channels on Christ's robes, interlace bosses, and the faint half-uncial channels of OR DO CHOLMAN; outside in the graveyard, the replica holds the exact sightline between the Shannon callows and the brown-sandstone antae of the 909 Cathedral.",
        None,
    ),
    "offaly.original-and-replica.move": (
        "The North Cross fragment and the South Cross moved indoors in the same 1991 OPW conservation programme, turning Clonmacnoise into a dual encounter of sheltered original fabric and living outdoor topography.",
        None,
    ),
    "offaly.original-and-replica.whole-place": (
        "Around the outdoor replica stand the 909 Cathedral (remodelled down to the fifteenth-century north doorway), Temple Ciaran, Temple Finghin, O'Rourke's Round Tower, the Nuns' Church along the pilgrim road, and the AD 804 bridge line under the water.",
        None,
    ),
    "offaly.original-and-replica.no-finished-reading": (
        "High-resolution structured-light 3D scanning (such as UCC's Text and Image survey and 3D Icons modelling) continues to test faint plinth strokes without touching the friable stone.",
        None,
    ),
    "offaly.original-and-replica.evidence-limit": (
        "Every claim in this Offaly dossier—from the AD 804 bridge and AD 909 Cathedral annal to the bracketed plinth letters and 1991 transfer—remains inspectable in its L2/L3 evidence sheet.",
        None,
    ),
    "offaly.original-and-replica.consequence": (
        "From the Shannon crossing of Uíbh Fhailí, the journey turns east down the Slí Mhór toward a tidal pool on the Liffey where, eighty-six years after the 909 Cathedral, Ireland struck its first silver coin.",
        None,
    ),

    # --- DUBLIN ---
    "dublin.port-before-mint.opening": (
        "From the establishment of the Viking longphort in AD 841 and the refounded urban trading town after 917, tenth-century Dublin grew along timber-revetted embankments above the River Liffey. National Museum excavations at Wood Quay and Fishamble Street uncovered over two hundred post-and-wattle houses set in narrow fenced plots running down toward the ships.",
        "Wood Quay and Fishamble Street excavations prove a dense tenth-century maritime city generations before the c. 995 mint.",
    ),
    "dublin.port-before-mint.imported-silver": (
        "Hoards around Dublin and the midlands contain Anglo-Saxon pennies from Chester, London, and York, fragments of Islamic Kufic silver dirhams carried across Russian rivers to the Baltic, stamped Hiberno-Scandinavian broad-band silver arm-rings, and cut hack-silver weighed against lead weights on folding bronze balances.",
        "Imported Anglo-Saxon pennies, Kufic dirham fragments, and weighed hack-silver circulated around Dublin decades before local striking began.",
    ),
    "dublin.port-before-mint.two-names": (
        "Where the River Poddle met the Liffey behind today's Dublin Castle Gardens lay a deep, dark tidal anchorage—Dubhlinn ('black pool'), shared with an early Gaelic monastery and adopted into Old Norse as Dyflinn and English as Dublin. Slightly upstream lay the shallow wattled river-crossing on the ancient Slí Mhór: Baile Átha Cliath, 'the town of the ford of the reed hurdles', which became the city's enduring modern Irish name.",
        "Poddle–Liffey hydrography explains why Norse Dyflinn / English Dublin echoes Dubhlinn while modern Irish keeps Baile Átha Cliath.",
    ),
    "dublin.port-before-mint.connected-city": (
        "Notice how the city's maritime life entered the Irish language itself: long ('ship', from Latin navis longa), margadh ('market', from Old Norse markaðr), and pingin ('penny', from Old Norse penningr / Old English pening) preserve tenth-century Irish Sea contact inside everyday Irish words.",
        "Loanwords like margadh (Old Norse markaðr) and pingin (Old Norse penningr) record Viking-Age port exchange inside the Irish language itself.",
    ),
    "dublin.port-before-mint.evidence-limit": (
        "Waterlogged leather shoes, amber beads, silk scraps, comb-makers' offcuts, and balance pans prove what passed through Wood Quay without scripting an invented dockside melodrama.",
        None,
    ),
    "dublin.port-before-mint.consequence": (
        "By the mid-990s Dublin had silver bullion, English coin prototypes, skilled metalworkers, and a bilingual Norse-Gaelic king ready to stamp his own name and city onto the metal.",
        None,
    ),
    "dublin.named-king.opening": (
        "Sihtric III Silkbeard—Old Norse Sigtryggr Silkiskegg, called Sitric mac Amlaíb in the Irish annals—ruled Dublin from 989 (with brief interruptions) until his abdication in 1036 and death on pilgrimage in 1042. Around 995–997, early in a turbulent reign, his moneyers struck Ireland's first indigenous coins.",
        "Sitric mac Amlaíb (Sihtric Silkbeard, r. 989–1036, d. 1042) bridges Old Norse Dyflinn and Gaelic dynastic politics.",
    ),
    "dublin.named-king.dynastic-city": (
        "Sihtric's own family dissolves any neat 'foreign Viking versus native Gael' border: his father was the great Uí Ímair king Amlaíb Cuarán (who retired to monastic Iona), and his mother was Gormlaith ingen Murchada, princess of Leinster and sister of King Máel Mórda. Through Gormlaith's marriages and his own marriage to Brian Boru's daughter Sláine, Sihtric was simultaneously nephew to Leinster's king and stepson and son-in-law to Brian Boru—fighting Brian at Glenmama in 999, submitting and regaining Dublin in 1000, and watching the wider coalition war of Clontarf in 1014.",
        "Born to Amlaíb Cuarán and Leinster's Gormlaith ingen Murchada, Sihtric sat at the centre of Uí Ímair, Leinster, and Dal Cais marriage and war politics.",
    ),
    "dublin.named-king.name-on-object": (
        "Stamped around a twenty-millimetre silver flan weighing roughly 1.5 grams, the Latin title REX paired with Sihtric's name and Dyflinn placed Dublin's ruler on the same monetary register as Æthelred II in England and contemporary reform coinages in Scandinavia.",
        None,
    ),
    "dublin.named-king.authority-not-control": (
        "Indeed, only four years after the earliest c. 995 pennies, Brian Boru and Máel Sechnaill II defeated Sihtric and Máel Mórda at Glenmama (999) and briefly plundered Dublin—reminding us that minting silver announced royal claim amid fierce rivalry, not effortless supremacy.",
        None,
    ),
    "dublin.named-king.evidence-limit": (
        "Keeping our lens on the c. 995–997 mint inception avoids compressing forty-seven years of Sihtric's reign—from Glenmama to Clontarf to founding Christ Church c. 1030—into a single blurred scene.",
        None,
    ),
    "dublin.named-king.consequence": (
        "In Irish, airgead names both silver metal and money—the exact bridge we cross next inside Dublin's market.",
        None,
    ),
    "dublin.why-mint.opening": (
        "Along Fishamble Street and the Liffey quays, wool, hides, timber, wine, iron, amber, and enslaved captives (a grim reality of tenth-century Irish Sea ports recorded in the annals) changed hands against silver.",
        "Dublin's tenth-century wealth combined craft, livestock, and overseas trade with coercive Irish Sea raiding and tribute.",
    ),
    "dublin.why-mint.payments": (
        "Numismatist Andy Woods's die and hoard analysis suggests early Dublin minting surged in intensive bursts: striking uniform pennies helped a king pay naval crews and armed retinues, profit from reminting foreign silver entering the port (seigniorage), and supply counted coin for urban transactions.",
        None,
    ),
    "dublin.why-mint.hand-to-hand": (
        "Peck-marks—tiny knife nicks visible on many Viking-Age pennies found in Ireland—show traders still testing silver hardness by hand even after royal dies stamped a guaranteed face onto the metal.",
        "Knife peck-marks on surviving tenth-century coins show merchants testing silver fineness in the hand as coins circulated.",
    ),
    "dublin.why-mint.no-price-list": (
        "Unlike later thirteenth-century Anglo-Norman custom rolls, tenth-century Dublin left no parchment tariff of bread, ale, or fleece prices per silver penny.",
        None,
    ),
    "dublin.why-mint.silver-standard": (
        "Early Hiberno-Norse Phase I pennies clustered around ~1.4 to 1.7 grams of high-fineness silver—heavy enough to match contemporary English pennies across Chester and Bristol counters.",
        None,
    ),
    "dublin.why-mint.evidence-limit": (
        "Comparing single-find losses in urban soil against buried rural hoards lets archaeologists map where coins dropped in daily handling versus where wealth was hidden in crisis.",
        None,
    ),
    "dublin.why-mint.consequence": (
        "Open the evidence record on any penny page to flip between obverse and reverse and inspect the rim legend segments in the interactive Dublin Penny Reader.",
        None,
    ),
    "dublin.first-penny.opening": (
        "Classified by numismatist Michael Dolley as Hiberno-Norse Phase I (c. 995–c. 1020, with Sihtric's earliest Dublin-named issues c. 995–997), each pingin began as a thin hammered sheet cut into a circular silver blank roughly twenty millimetres wide—smaller than a modern five-cent piece.",
        "A Phase I Dublin penny measures roughly 20 mm across and ~1.4–1.7 g of hammered silver.",
    ),
    "dublin.first-penny.hammered": (
        "A lower iron die (the pile) sat spiked into a heavy timber block while the moneyer held the upper die (the trussell) over the silver blank and struck with a hammer—driving both faces into crisp relief in a fraction of a second.",
        None,
    ),
    "dublin.first-penny.borrowed-design": (
        "Specifically, Sihtric's earliest dies adopt King Æthelred II of England's Crux type (c. 991–997, showing a bare-headed draped bust with sceptre on the obverse and a short voided cross with C-R-V-X in the angles on the reverse) and his subsequent Long Cross type (c. 997–1003, extending the voided cross arms to the beaded rim so pennies could be halved or quartered cleanly).",
        "Æthelred II's Crux (c. 991–997) and Long Cross (c. 997–1003) pennies supplied the exact visual grammar Dublin adapted.",
    ),
    "dublin.first-penny.date-range": (
        "Because Æthelred's Crux issue ran until c. 997 and his Long Cross reform began around 997, a Crux-derived Dublin penny like NMI E4431:1115:112 is catalogued at c. AD 995 while Long Cross-derived Phase I pennies cluster around c. 997–1003.",
        None,
    ),
    "dublin.first-penny.evidence-limit": (
        "Off-centre strikes, double-struck letters, and hairline flan cracks confirm hand-hammered tenth-century production.",
        None,
    ),
    "dublin.first-penny.consequence": (
        "Now rotate that twenty-millimetre rim clockwise from the initial cross (+ at twelve o'clock) and read both faces.",
        None,
    ),
    "dublin.read-the-legend.opening": (
        "On National Museum specimen E4431:1115:112—titled SITRIC REX DUBLIN in the museum catalogue—and crisp comparative Phase I dies such as British Museum C.1838,0919.8 (+SIHTRC REX DYFLNI), a tiny cross pattée (+) marks where the eye begins reading clockwise around the rim.",
        "A small initial cross (+) at twelve o'clock marks the starting point of the circular Latin/Old Norse rim inscription.",
    ),
    "dublin.read-the-legend.portrait": (
        "Whether the die says ÆTHELRÆD REX ANGLOX in Winchester or +SIHTRC REX DYFLNI in Dublin, the clean-shaven profile bust follows the same late Anglo-Saxon royal emblem—ironic for a king remembered in Norse byname as 'Silkbeard'!",
        None,
    ),
    "dublin.read-the-legend.compressed-letters": (
        "Notice the spelling DYFLNI / DYFLI / DIFLIN on early Dublin dies: the engravers transliterated Old Norse Dyflinn (itself borrowed from Irish Dubhlinn) directly into Latin capital letters alongside REX ('king').",
        "Rim spellings like DYFLNI and DIFLIN preserve Old Norse Dyflinn (from Irish Dubhlinn) inside a Latin royal formula.",
    ),
    "dublin.read-the-legend.reverse": (
        "Flip the coin to its reverse and the second half of the administrative record appears around the voided cross: +FAENEMIN MO DYFLI (or on British Museum C.1838,0919.8, +FÆREMIN MO DYFLI)—naming the responsible moneyer (Faenemin / Færemin), abbreviated MO[NETARIUS] ('moneyer'), and DYFLI ('at Dublin'), guaranteeing silver weight and accountability.",
        "Reverse legends like +FAENEMIN MO DYFLI / +FÆREMIN MO DYFLI name the accountable Dublin moneyer beside the voided cross.",
    ),
    "dublin.read-the-legend.reading-zones": (
        "Where the hammer blow landed slightly off-axis, outer serifs clip against the beaded border while opposite quarters show generous silver margin.",
        None,
    ),
    "dublin.read-the-legend.evidence-limit": (
        "Holding NMI E4431:1115:112 alongside comparative Phase I dies shows how numismatists confirm clipped letters without retouching a single scratch on the original silver.",
        None,
    ),
    "dublin.read-the-legend.consequence": (
        "And unlike nineteenth-century museum coins without findspots, NMI E4431:1115:112 came out of scientifically excavated Irish soil.",
        None,
    ),
    "dublin.coin-travels.opening": (
        "In 2016 archaeologists from the UCD School of Archaeology excavating within the monastic complex at Glendalough (Gleann Dá Loch, 'Valley of the Two Lakes') in the Wicklow mountains recovered this silver penny of Sihtric Silkbeard—now accessioned as NMI E4431:1115:112 in the National Museum's Glendalough exhibition.",
        "UCD's 2016 archaeological excavation at Glendalough recovered NMI E4431:1115:112 in stratified monastic context south of Dublin.",
    ),
    "dublin.coin-travels.unknown-route": (
        "Glendalough lay roughly forty kilometres south of Wood Quay across mountain passes—a wealthy Gaelic monastic city tied to Leinster dynasties (including Sihtric's own maternal kin) and busy with pilgrims, traders, and craftsmen. Whether a merchant, pilgrim, envoy, or raider dropped the penny there remains unrecorded.",
        None,
    ),
    "dublin.coin-travels.first-coinage": (
        "Over the next century Hiberno-Norse minting continued in Dublin through later phases before Anglo-Norman kings struck royal silver in Dublin, Waterford, Limerick, and Trim.",
        None,
    ),
    "dublin.coin-travels.collection": (
        "One twenty-millimetre disc of c. 995 silver thus bridges Norse-Gaelic Wood Quay, Old English mint craft, Latin royal title, Old Norse Dyflinn, and Gaelic monastic Glendalough.",
        None,
    ),
    "dublin.coin-travels.evidence-limit": (
        "Every layer—Wood Quay plots, Uí Ímair-Leinster genealogy, obverse/reverse rim transcriptions, and the 2016 Glendalough excavation—stays inspectable in its L2/L3 evidence record.",
        None,
    ),
    "dublin.coin-travels.consequence": (
        "From tenth-century silver moving inland from Dublin Bay, the journey turns northwest up the River Boyne to an elder-tree ford in Mide where, in 1172, a parchment charter and a burned timber ringwork reshaped the island's political map.",
        None,
    ),

    # --- MEATH ---
    "meath.before-the-grant.opening": (
        "For centuries before any Anglo-Norman knight rode north of Dublin, Mide ('the Middle Kingdom') stretched across fertile midland plains from the Irish Sea toward the Shannon—ruled by the Clann Cholmáin kings of the Ua Máel Sechlainn (O'Melaghlin) dynasty, studded with royal assembly hills like Tara and Tlachtga (the Hill of Ward), and dense with monasteries, bishoprics, and cattle wealth.",
        "Pre-1172 Mide was the historic Clann Cholmáin kingdom of the Ua Máel Sechlainn dynasty, never blank ground awaiting a charter.",
    ),
    "meath.before-the-grant.mide": (
        "In the decades before 1172, Mide had been fiercely contested and partitioned among Murchad Ua Máel Sechlainn (d. 1153), his heirs, High King Ruaidrí Ua Conchobair of Connacht, Tigernán Ua Ruairc of Bréifne, and Diarmait Mac Murchada of Leinster. When Henry II drew up a feudal lordship of Meath, he poured new Norman tenure into the mould of that older Gaelic over-kingdom.",
        "Twelfth-century Mide encompassed modern Meath, Westmeath, and parts of Longford and Offaly under competing Gaelic kingships.",
    ),
    "meath.before-the-grant.names-survive": (
        "Áth Troim means 'ford of the elder-tree' (trom): an early medieval Boyne crossing and church settlement linked in seventh-century Patrician tradition in the Book of Armagh to St Loman, hosting abbots, bishops, and kings centuries before 1172.",
        "Book of Armagh traditions and annal notices attest Áth Troim as an ecclesiastical and river-crossing centre centuries before de Lacy.",
    ),
    "meath.before-the-grant.no-single-voice": (
        "Even the violent parley of 1172 at Tlachtga (the Hill of Ward near Athboy)—where Bréifne king Tigernán Ua Ruairc was slain during negotiations with Hugh de Lacy—is narrated in flatly opposite moral terms by the Gaelic Annals of Tigernán/Ulster and by Gerald of Wales.",
        None,
    ),
    "meath.before-the-grant.evidence-limit": (
        "Naming Ua Máel Sechlainn, Ua Ruairc, and St Loman's monastery at Áth Troim keeps pre-grant Mide historically concrete without inventing a fictional peasant household.",
        None,
    ),
    "meath.before-the-grant.consequence": (
        "In spring 1172, at Wexford, Henry II handed Hugh de Lacy a Latin charter claiming all of Mide.",
        None,
    ),
    "meath.grant.opening": (
        "Issued at Wexford before Henry II sailed from Ireland in April 1172, the charter granted Meath to Herefordshire baron Hugh de Lacy for the military service of fifty knights—defining its borders explicitly 'as Murchad Ua Máel Sechlainn best held it' (sicut Murchardus Hu-Melachlin melius eam tenuit). Even on Anglo-Norman parchment, Henry had to invoke a Gaelic king's tenure to measure the grant.",
        "Henry II's 1172 Wexford charter defined de Lacy's fifty-knight fief explicitly 'as Murchad Ua Máel Sechlainn held it.'",
    ),
    "meath.grant.copy-status": (
        "No original 1172 parchment with Henry II's wax Great Seal survives. Instead, historians read the Latin text through fourteenth-century administrative copies—pinned in the National Library of Ireland catalogue as MS_UR_038189 (Carta Henrici Regis Angliae Hugoni de Lacy, de terris in Hibernia, microfilm n.1182 p. 1383 / British Library Hargrave MS 313) alongside the Gormanston Register.",
        "Pinned to NLI MS_UR_038189 (14th-century copy), the charter's survival teaches real manuscript transmission rather than fake parchment graphics.",
    ),
    "meath.grant.new-claim": (
        "To enforce that fifty-knight charter across Mide, Hugh de Lacy sub-infeudated baronies to lieutenants like Adam de Feipo, Gilbert de Nugent, Richard Fleming, and Hugh Tyrrel, planting earth-and-timber mottes and ringworks at strategic river crossings.",
        None,
    ),
    "meath.grant.not-consent": (
        "Later in 1172 at the Hill of Ward (Tlachtga), negotiations between Hugh de Lacy and Tigernán Ua Ruairc ended in Ua Ruairc's decapitation and the display of his head at Dublin—underscoring that parchment grants advanced through blood and coercion.",
        None,
    ),
    "meath.grant.document-silence": (
        "Beneath the Latin clause cum omnibus pertinentiis suis ('with all its appurtenances') sat real Gaelic betaghs (biatach farming communities), church tenants, mills, weirs, and pastures.",
        None,
    ),
    "meath.grant.evidence-limit": (
        "Holding NLI MS_UR_038189's Latin grant text beside the Gaelic annals prevents royal legal grammar from masquerading as social reality on the ground.",
        None,
    ),
    "meath.grant.consequence": (
        "Above all other crossings in eastern Mide, Hugh de Lacy fixed his chief seat on the south limestone bank of the River Boyne at Áth Troim.",
        None,
    ),
    "meath.ford.opening": (
        "Here the River Boyne (An Bhóinn) cut a shallow fordable limestone shelf roughly forty-five kilometres northwest of Dublin and upstream from the sea-port of Drogheda, allowing boats, horsemen, and supply carts to link the Irish Sea coast with the midland plains.",
        "Trim's limestone bluff above the Boyne connected Irish Sea shipping at Drogheda with inland routes across Mide.",
    ),
    "meath.ford.caput": (
        "From Trim, writs, knights' summonses, manorial rents, and military hostings radiated across de Lacy's seigniorial liberty of Meath, where he exercised near-viceregal jurisdiction.",
        None,
    ),
    "meath.ford.ford-name": (
        "Even Anglo-Norman clerks writing Latin and French charters simply shortened Áth Troim's second word—Troim, genitive of trom ('elder-tree')—into 'Trim', leaving the Gaelic river-ford inside every English mention of the town.",
        "English 'Trim' derives directly from Troim ('of the elder-tree') in Irish Áth Troim.",
    ),
    "meath.ford.route-not-consent": (
        "Occupying an older ecclesiastical and royal crossing also displaced or subordinated existing religious and secular claims right beside the river.",
        None,
    ),
    "meath.ford.evidence-limit": (
        "Open the evidence record on any Trim page to compare the three excavated building phases—1172–74 timber ringwork, Hugh & Walter's 20-sided keep, and Walter's D-towered curtain wall—in the Trim Phasing Explorer.",
        None,
    ),
    "meath.ford.consequence": (
        "What Hugh de Lacy first threw up on that limestone bluff in 1172–1173 looked nothing like today's towering stone keep.",
        None,
    ),
    "meath.first-fortification.opening": (
        "In The Song of Dermot and the Earl (lines 3221–3230), Hugh de Lacy fortifies a house (la meisun) at Trim, rings it with a deep ditch (fossé), crowns the bank with a timber stockade (heriçun), and entrusts the garrison to his baron Hugh Tyrrel before departing for England.",
        "Song of Dermot lines 3221–3340 and Alan Hayden's 1995–98 excavations converge on a ditched earth-and-timber ringwork.",
    ),
    "meath.first-fortification.attack": (
        "In 1174 High King Ruaidrí Ua Conchobair assembled a wide Gaelic army from Connacht, Bréifne, Oriel, and Mide to strike the new stronghold. Outnumbered after his messengers failed to bring relief in time, Hugh Tyrrel evacuated Trim; Ruaidrí's forces burned the timber house to ash and levelled the stockade into the ditch—yet after the coalition withdrew, Tyrrel rode back and immediately refortified the scarred headland. Remarkably, Alan Hayden's 1995–98 OPW excavations beneath the present stone keep hit that exact curved ringwork ditch filled with charred grain and burned wattle timber, cut straight through by the foundation trenches of the later stone tower.",
        "Alan Hayden's 1995–98 excavations exposed the 1174 charred grain and burned timber ringwork layer directly cut by the stone keep's foundations.",
    ),
    "meath.first-fortification.lived-position": (
        "Excavated animal bones, grain stores, horseshoes, and crossbow bolts from the early levels remind us that holding the Boyne bluff meant feeding watchmen, smiths, and horses inside a precarious timber ring.",
        None,
    ),
    "meath.first-fortification.source-voice": (
        "Composed in Anglo-Norman Old French verse around the turn of the thirteenth century (preserved in Lambeth Carew MS 596), La Geste des Engleis en Yrlande cheers Tyrrel as a loyal castellan while treating Gaelic kings defending Mide as hostile raiders—making side-by-side comparison with the Annals of Ulster and Tigernán essential.",
        None,
    ),
    "meath.first-fortification.evidence-limit": (
        "Where partisan Old French couplets and scorched twelfth-century soil agree—house, ditch, burning, and rapid reoccupation—the physical sequence stands on rock-solid ground.",
        None,
    ),
    "meath.first-fortification.consequence": (
        "Burned timber taught a blunt military lesson: to hold Trim permanently against Gaelic counter-offensives—and even under the watchful eye of King Henry II—the de Lacys turned to coursed local limestone.",
        None,
    ),
    "meath.stone-castle.opening": (
        "Enclosing roughly three acres (30,000 square metres) above the Boyne, Trim became the largest Anglo-Norman castle in Ireland. Yet Hugh de Lacy never lived to see its completion: in 1186, while supervising another castle on St Columba's monastery at Durrow, he was beheaded with an axe by Gilla Gan Inathar Ua Miadaig, a young man of Mide—an act the Annals of Ulster framed as reckoning for church and land seizures.",
        "Hugh de Lacy's 1186 killing at Durrow meant Trim's stone keep and curtain defences spanned two generations under Hugh and his son Walter de Lacy.",
    ),
    "meath.stone-castle.thirty-years": (
        "Archaeological stratigraphy from P. David Sweetman's 1971–74 trenches and Alan Hayden's 1995–98 campaign resolves the masonry into three broad stages across c. 1175–1220s: Hugh de Lacy's initial stone-keep campaign cutting the 1174 burn layer, his elder son Walter de Lacy's (lord of Meath 1189/1194–1241) major raising and internal re-flooring of the keep plus the rectangular Dublin Gate (c. 1196–1206), and the sweeping south/west curtain wall studded with innovative D-shaped open-backed flanking towers and the Trim Gate barbican (c. 1200–1220s).",
        "Hayden's 1995–98 excavations trace three major masonry campaigns from the late 1170s through Walter de Lacy's c. 1220 curtain towers.",
    ),
    "meath.stone-castle.twenty-sided": (
        "Unlike a conventional four-square Norman tower, Trim's central keep thrusts a square tower outward from each of its four faces, producing a cruciform silhouette with twenty exterior corners and three-metre-thick limestone walls that eliminated blind spots while housing private chambers and an east-facing chapel.",
        None,
    ),
    "meath.stone-castle.power-and-residence": (
        "Excavations along the river curtain also revealed a great aisled hall, kitchen ranges, and a stone-lined Boyne watergate channel where boats unloaded supplies directly inside the defended precinct.",
        None,
    ),
    "meath.stone-castle.altered-keep": (
        "Blocked early doorways, inserted stone corbels, and raised crenellations prove that Walter de Lacy and later lords—including Geoffrey de Geneville and the Mortimer earls of March—kept adapting the tower's interior circulation.",
        None,
    ),
    "meath.stone-castle.evidence-limit": (
        "Even buildings archaeologists debate the exact course height reached before Hugh's death in 1186 versus Walter's turn-of-the-century campaign—a productive scholarly boundary kept visible in L2/L3.",
        None,
    ),
    "meath.stone-castle.consequence": (
        "Look outward from the Dublin Gate or the Trim Gate barbican today, and the castle sits face-to-face with the streets, bridge, and abbey ruins of a living county town.",
        None,
    ),
    "meath.town-and-afterlife.opening": (
        "Chartered as a borough by Walter de Lacy at the end of the twelfth century, medieval Trim developed market streets on both banks of the Boyne linked by a stone bridge, enclosed by its own town walls and gates (such as the surviving Sheep Gate), and ringed by major religious foundations including St Mary's Augustinian Abbey—whose soaring fourteenth-century bell-tower survives as the Yellow Steeple—and Simon Rochfort's cathedral priory downstream at Newtown Trim.",
        "Walter de Lacy's borough charter, Sheep Gate, the Boyne bridge, and the Yellow Steeple witness Trim's medieval urban life beyond the castle.",
    ),
    "meath.town-and-afterlife.town-growth": (
        "In the fourteenth and fifteenth centuries Trim hosted meetings of the Irish Parliament and served as an administrative anchor on the edge of the Pale, where English common law, Norman-French lineage, and Irish-speaking hinterland met daily at market.",
        None,
    ),
    "meath.town-and-afterlife.old-and-new": (
        "Across Ireland's wider historical spine, descendants of twelfth-century conquerors eventually adapted into Gaelic speech and surname patterns—de Burgh becoming de Búrca, FitzGerald becoming Mac Gearailt, Butler becoming Buitléir—while at Trim the river town itself never surrendered its older Irish ford-name, Baile Átha Troim.",
        "Across later centuries Norman names entered Irish (de Búrca, Mac Gearailt, Buitléir) while Baile Átha Troim kept its pre-1172 elder-ford name.",
    ),
    "meath.town-and-afterlife.conquest-afterlife": (
        "Holding architectural wonder and twelfth-century dispossession in the same frame honours both the masons who laid twenty limestone angles above the Boyne and the older world of Mide whose lands paid for them.",
        None,
    ),
    "meath.town-and-afterlife.evidence-limit": (
        "Every layer—pre-1172 Mide, NLI MS_UR_038189's copied grant, the Song of Dermot and Hayden's 1174 burn layer, Walter de Lacy's stone phases, and Trim's urban afterlife—remains inspectable in its L2/L3 evidence sheet.",
        None,
    ),
    "meath.town-and-afterlife.consequence": (
        "Across Mayo, Offaly, Dublin, and Meath, four real places—Clew Bay's tide-line tower and 1593 folio, Clonmacnoise's 909 crossroads sandstone, Dublin's c. 995 silver penny, and Trim's Boyne ford beneath a twenty-sided keep—now form one inspectable historical and linguistic road.",
        None,
    ),
}
