from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))

import apply_review_dispositions as sync_tool  # noqa: E402


class ApplyReviewDispositionsTests(unittest.TestCase):
    def test_public_disposition_strips_internal_notes_and_enforces_consent(self):
        named = sync_tool.sanitize_public_disposition(
            {
                "reviewedRevision": 9,
                "scopeSummary": "Chapters 1–9 historical claims and L2/L3 citations",
                "completedAt": "2026-12-18",
                "namingConsent": True,
                "publicReviewerName": "Dr Aoife Ní Chléirigh",
                "qualifiedRoleLabel": "Ignored when consent is true",
                "qualificationNote": "Internal CV link & fee note",
                "requestedChanges": "Resolved folio note",
            },
            pack_revision=9,
            gate_id="history.expanded",
        )
        self.assertEqual(
            named,
            {
                "reviewedRevision": 9,
                "scopeSummary": "Chapters 1–9 historical claims and L2/L3 citations",
                "completedAt": "2026-12-18",
                "namingConsent": True,
                "publicReviewerName": "Dr Aoife Ní Chléirigh",
            },
        )
        self.assertNotIn("qualificationNote", named)
        self.assertNotIn("requestedChanges", named)
        self.assertNotIn("qualifiedRoleLabel", named)

        unnamed = sync_tool.sanitize_public_disposition(
            {
                "reviewedRevision": 9,
                "scopeSummary": "Connacht pronunciation and prosody pass",
                "completedAt": "2026-12-18",
                "namingConsent": False,
                "publicReviewerName": "Must not leak when consent is false",
                "qualifiedRoleLabel": "Native Connacht Irish speaker & audio reviewer",
                "qualificationNote": "Internal speaker contract",
            },
            pack_revision=9,
            gate_id="audio.native",
        )
        self.assertNotIn("publicReviewerName", unnamed)
        self.assertEqual(
            unnamed["qualifiedRoleLabel"],
            "Native Connacht Irish speaker & audio reviewer",
        )

    def test_rejects_future_revision_or_missing_identity(self):
        with self.assertRaises(sync_tool.DispositionSyncError):
            sync_tool.sanitize_public_disposition(
                {
                    "reviewedRevision": 10,
                    "scopeSummary": "Future revision",
                    "completedAt": "2026-12-18",
                    "namingConsent": True,
                    "publicReviewerName": "Reviewer",
                },
                pack_revision=9,
                gate_id="history.expanded",
            )
        with self.assertRaises(sync_tool.DispositionSyncError):
            sync_tool.sanitize_public_disposition(
                {
                    "reviewedRevision": 9,
                    "scopeSummary": "Missing name with consent true",
                    "completedAt": "2026-12-18",
                    "namingConsent": True,
                    "publicReviewerName": "",
                },
                pack_revision=9,
                gate_id="history.expanded",
            )

    def test_sync_review_log_updates_pack_file(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "content/mayo").mkdir(parents=True)
            pack_path = root / "content/mayo/test.pack.json"
            pack_path.write_text(
                json.dumps(
                    {
                        "schemaVersion": 2,
                        "pack": {
                            "id": "mayo.grainne-1593",
                            "revision": 9,
                            "reviewGates": [
                                {"id": "history.expanded", "title": "History", "status": "open", "detail": "Open"}
                            ],
                        },
                    }
                ),
                encoding="utf-8",
            )
            manifest_path = root / "manifest.json"
            manifest_path.write_text(
                json.dumps(
                    {
                        "stories": [
                            {
                                "id": "mayo.grainne-1593",
                                "packPath": "content/mayo/test.pack.json",
                            }
                        ]
                    }
                ),
                encoding="utf-8",
            )
            log_path = root / "log.json"
            log_path.write_text(
                json.dumps(
                    {
                        "reviews": {
                            "story:mayo.grainne-1593": {
                                "gateDispositions": {
                                    "history.expanded": {
                                        "status": "complete",
                                        "reviewedRevision": 9,
                                        "scopeSummary": "9-chapter expanded claims",
                                        "completedAt": "2026-12-18",
                                        "namingConsent": False,
                                        "qualifiedRoleLabel": "Early-modern Irish historian",
                                        "qualificationNote": "Private dossier",
                                    }
                                }
                            }
                        }
                    }
                ),
                encoding="utf-8",
            )
            counts = sync_tool.sync_review_log(log_path, manifest_path=manifest_path, root=root)
            self.assertEqual(counts["content/mayo/test.pack.json"], 1)
            updated = json.loads(pack_path.read_text(encoding="utf-8"))
            gate = updated["pack"]["reviewGates"][0]
            self.assertEqual(gate["status"], "complete")
            self.assertEqual(gate["disposition"]["qualifiedRoleLabel"], "Early-modern Irish historian")
            self.assertNotIn("qualificationNote", gate["disposition"])


if __name__ == "__main__":
    unittest.main()
