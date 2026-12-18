from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))

import audit_chapter_binding as binding  # noqa: E402


def build_tree(
    root: Path,
    *,
    exercise: dict,
    members: list[dict],
    manifest_texts: list[str],
    bundle: bool = True,
    family_extra: dict | None = None,
) -> Path:
    county = "mayo"
    families = root / "content" / county / "phrase-families"
    families.mkdir(parents=True)
    family = {
        "schema_version": 1,
        "id": "mayo.phrase-family.test",
        "lexeme_id": "lex.test",
        "status": "densify_draft",
        "members": members,
    }
    family.update(family_extra or {})
    (families / "test.v1.json").write_text(json.dumps(family), encoding="utf-8")

    if bundle:
        bundled = root / "ios" / "AnTuras" / "Resources" / "PhraseFamilies" / county
        bundled.mkdir(parents=True)
        (bundled / "test.v1.json").write_text(json.dumps(family), encoding="utf-8")

    audio = root / "ios" / "AnTuras" / "Resources" / "Audio"
    audio.mkdir(parents=True)
    (audio / "manifest.json").write_text(
        json.dumps(
            {
                "lines": [
                    {"slug": f"s{index}", "text": text, "sha256": "abc", "file": "x.mp3"}
                    for index, text in enumerate(manifest_texts)
                ]
            }
        ),
        encoding="utf-8",
    )

    pack_path = root / "pack.json"
    pack_path.write_text(
        json.dumps(
            {
                "pack": {
                    "id": "mayo.test",
                    "chapters": [
                        {
                            "id": "mayo.chapter",
                            "pages": [{"id": "mayo.chapter.page", "exercise": exercise}],
                        }
                    ],
                }
            }
        ),
        encoding="utf-8",
    )
    return pack_path


class BindingAuditTest(unittest.TestCase):
    def audit(self, **kwargs):
        self.tmp = tempfile.TemporaryDirectory()
        root = Path(self.tmp.name)
        pack_path = build_tree(root, **kwargs)
        return binding.audit(root, county="mayo", pack_path=pack_path)

    def codes(self, report) -> set[str]:
        return {item["code"] for item in report["findings"]}

    def test_clean_binding_has_no_blocking_findings(self):
        report = self.audit(
            exercise={
                "family": "freeTyping",
                "answer": "Tá an fharraige anseo.",
                "lexemeIDs": ["lex.test"],
                "phraseFamilyMemberIDs": ["m1"],
            },
            members=[
                {"id": "m1", "text": "Tá an fharraige anseo.", "qa_state": "qa_passed"}
            ],
            manifest_texts=["Tá an fharraige anseo."],
        )
        self.assertEqual(report["summary"]["blocking"], 0)
        self.assertEqual(self.codes(report), set())
        self.assertTrue(report["chapters"][0]["review_ready"])

    def test_unresolved_member_blocks(self):
        report = self.audit(
            exercise={
                "family": "freeTyping",
                "answer": "Tá an fharraige anseo.",
                "lexemeIDs": ["lex.test"],
                "phraseFamilyMemberIDs": ["missing"],
            },
            members=[
                {"id": "m1", "text": "Tá an fharraige anseo.", "qa_state": "qa_passed"}
            ],
            manifest_texts=["Tá an fharraige anseo."],
        )
        self.assertIn("unresolved_member", self.codes(report))
        self.assertEqual(report["summary"]["blocking"], 1)

    def test_bind_rule_mismatch_blocks(self):
        report = self.audit(
            exercise={
                "family": "freeTyping",
                "answer": "A different sentence.",
                "lexemeIDs": ["lex.test"],
                "phraseFamilyMemberIDs": ["m1"],
            },
            members=[
                {"id": "m1", "text": "Tá an fharraige anseo.", "qa_state": "qa_passed"}
            ],
            manifest_texts=["Tá an fharraige anseo."],
        )
        self.assertIn("bind_rule_mismatch", self.codes(report))
        self.assertEqual(report["summary"]["blocking"], 1)

    def test_bind_rule_folds_fadas_and_case(self):
        report = self.audit(
            exercise={
                "family": "freeTyping",
                "answer": "TA AN FHARRAIGE ANSEO.",
                "lexemeIDs": ["lex.test"],
                "phraseFamilyMemberIDs": ["m1"],
            },
            members=[
                {"id": "m1", "text": "Tá an fharraige anseo.", "qa_state": "qa_passed"}
            ],
            manifest_texts=["Tá an fharraige anseo."],
        )
        self.assertNotIn("bind_rule_mismatch", self.codes(report))

    def test_binds_against_audio_and_model_text(self):
        for field in ("audioText", "modelText"):
            report = self.audit(
                exercise={
                    "family": "listenChoose",
                    "answer": "sea",
                    field: "farraige",
                    "lexemeIDs": ["lex.test"],
                    "phraseFamilyMemberIDs": ["m1"],
                },
                members=[{"id": "m1", "text": "farraige", "qa_state": "qa_passed"}],
                manifest_texts=["farraige"],
            )
            self.assertNotIn("bind_rule_mismatch", self.codes(report), field)

    def test_missing_clip_is_advisory(self):
        report = self.audit(
            exercise={
                "family": "freeTyping",
                "answer": "Tá an fharraige anseo.",
                "lexemeIDs": ["lex.test"],
                "phraseFamilyMemberIDs": ["m1"],
            },
            members=[
                {"id": "m1", "text": "Tá an fharraige anseo.", "qa_state": "qa_passed"}
            ],
            manifest_texts=[],
        )
        self.assertIn("member_without_clip", self.codes(report))
        self.assertEqual(report["summary"]["blocking"], 0)

    def test_unreviewed_member_is_reported(self):
        report = self.audit(
            exercise={
                "family": "freeTyping",
                "answer": "Tá an fharraige anseo.",
                "lexemeIDs": ["lex.test"],
                "phraseFamilyMemberIDs": ["m1"],
            },
            members=[
                {
                    "id": "m1",
                    "text": "Tá an fharraige anseo.",
                    "qa_state": "spot_flagged",
                }
            ],
            manifest_texts=["Tá an fharraige anseo."],
        )
        self.assertIn("member_not_reviewed", self.codes(report))
        self.assertFalse(report["chapters"][0]["review_ready"])

    def test_comprehension_exercise_is_not_an_unbound_gap(self):
        report = self.audit(
            exercise={"family": "readRespond", "lexemeIDs": [], "answer": "x"},
            members=[{"id": "m1", "text": "x", "qa_state": "qa_passed"}],
            manifest_texts=["x"],
        )
        self.assertIn("unbound_comprehension_exercise", self.codes(report))
        self.assertNotIn("unbound_exercise", self.codes(report))

    def test_matching_pair_with_an_existing_member_is_bindable_now(self):
        report = self.audit(
            exercise={
                "family": "matching",
                "lexemeIDs": ["lex.test"],
                "answer": "all pairs",
                "pairs": [{"id": "p", "left": "farraige", "right": "sea"}],
            },
            members=[{"id": "m1", "text": "farraige", "qa_state": "qa_passed"}],
            manifest_texts=["farraige"],
        )
        self.assertIn("bindable_now", self.codes(report))

    def test_target_without_irish_is_unbindable_by_rule(self):
        report = self.audit(
            exercise={
                "family": "grammarDiscovery",
                "lexemeIDs": ["lex.test"],
                "answer": "The verb changes the action.",
            },
            members=[{"id": "m1", "text": "farraige", "qa_state": "qa_passed"}],
            manifest_texts=["farraige"],
        )
        self.assertIn("unbindable_by_rule", self.codes(report))

    def test_pair_left_satisfies_the_bind_rule(self):
        report = self.audit(
            exercise={
                "family": "matching",
                "lexemeIDs": ["lex.test"],
                "answer": "all pairs",
                "pairs": [{"id": "p", "left": "farraige", "right": "sea"}],
                "phraseFamilyMemberIDs": ["m1"],
            },
            members=[{"id": "m1", "text": "farraige", "qa_state": "qa_passed"}],
            manifest_texts=["farraige"],
        )
        self.assertNotIn("bind_rule_mismatch", self.codes(report))
        self.assertEqual(report["summary"]["blocking"], 0)

    def test_member_matching_no_pair_still_mismatches(self):
        report = self.audit(
            exercise={
                "family": "matching",
                "lexemeIDs": ["lex.test"],
                "answer": "all pairs",
                "pairs": [{"id": "p", "left": "farraige", "right": "sea"}],
                "phraseFamilyMemberIDs": ["m1"],
            },
            members=[{"id": "m1", "text": "caisleán", "qa_state": "qa_passed"}],
            manifest_texts=["farraige", "caisleán"],
        )
        self.assertIn("bind_rule_mismatch", self.codes(report))

    def test_matching_pairs_propose_candidate_members(self):
        report = self.audit(
            exercise={
                "family": "matching",
                "lexemeIDs": ["lex.test"],
                "answer": "all pairs",
                "pairs": [
                    {"id": "p", "left": "farraige", "right": "sea"},
                    {"id": "q", "left": "gan-bhall", "right": "none"},
                ],
            },
            members=[{"id": "m1", "text": "farraige", "qa_state": "qa_passed"}],
            manifest_texts=["farraige"],
        )
        finding = next(
            item for item in report["findings"] if item["code"] == "bindable_now"
        )
        candidates = {row["pair_id"]: row["member_id"] for row in finding["candidates"]}
        self.assertEqual(candidates["p"], "m1")
        self.assertIsNone(candidates["q"])

    def test_irish_target_without_a_member_is_bindable(self):
        report = self.audit(
            exercise={
                "family": "sentenceConstruction",
                "lexemeIDs": ["lex.test"],
                "answer": "Tá muid go léir.",
            },
            members=[{"id": "m1", "text": "farraige", "qa_state": "qa_passed"}],
            manifest_texts=["Tá muid go léir.", "farraige"],
        )
        self.assertIn("bindable_needs_member", self.codes(report))
        self.assertNotIn("unbindable_by_rule", self.codes(report))

    def test_missing_bundle_copy_blocks(self):
        report = self.audit(
            exercise={
                "family": "freeTyping",
                "answer": "Tá an fharraige anseo.",
                "lexemeIDs": ["lex.test"],
                "phraseFamilyMemberIDs": ["m1"],
            },
            members=[
                {"id": "m1", "text": "Tá an fharraige anseo.", "qa_state": "qa_passed"}
            ],
            manifest_texts=["Tá an fharraige anseo."],
            bundle=False,
        )
        self.assertIn("bundle_missing", self.codes(report))
        self.assertGreater(report["summary"]["blocking"], 0)


class RealRepositoryTest(unittest.TestCase):
    """All shipped and launch-draft county packs must keep loading cleanly in the app."""

    def test_mayo_pack_has_no_blocking_binding_findings(self):
        report = binding.audit(
            ROOT, county="mayo", pack_path=ROOT / binding.DEFAULT_PACK
        )
        blocking = [
            item for item in report["findings"] if item["code"] in binding.BLOCKING
        ]
        self.assertEqual(blocking, [], f"blocking binding findings: {blocking}")

    def test_peer_launch_county_packs_have_no_blocking_binding_findings(self):
        cases = [
            ("offaly", "content/offaly/cross-of-the-scriptures.pack.draft.json"),
            ("dublin", "content/dublin/sihtric-penny.pack.draft.json"),
            ("meath", "content/meath/trim-de-lacy.pack.draft.json"),
        ]
        for county, rel_pack in cases:
            with self.subTest(county=county):
                report = binding.audit(ROOT, county=county, pack_path=ROOT / rel_pack)
                blocking = [
                    item for item in report["findings"] if item["code"] in binding.BLOCKING
                ]
                self.assertEqual(blocking, [], f"{county} blocking binding findings: {blocking}")


if __name__ == "__main__":
    unittest.main()
