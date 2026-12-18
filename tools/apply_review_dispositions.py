#!/usr/bin/env python3
"""Sync verified D24 public review dispositions from a content-review export log into county packs.

Per docs/DECISIONS.md D24:
- Public county pack JSON stores ONLY public provenance on `reviewGates[].disposition`:
  `reviewedRevision`, `scopeSummary`, `completedAt` (YYYY-MM-DD), `namingConsent`,
  and either `publicReviewerName` (when `namingConsent` is true) or
  `qualifiedRoleLabel` (when `namingConsent` is false).
- Internal fields captured in the review log (`qualificationNote`, `requestedChanges`,
  payment, contact, or conflict notes) are deliberately stripped and NEVER written
  into bundled or draft county pack JSON.
"""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_MANIFEST = ROOT / "tools/content-review/manifest.json"
DATE_RE = re.compile(r"^\d{4}-\d{2}-\d{2}$")


class DispositionSyncError(ValueError):
    """Raised when an exported review disposition violates D24 rules."""


def sanitize_public_disposition(raw: dict[str, Any], *, pack_revision: int, gate_id: str) -> dict[str, Any]:
    """Validate and project a review-log gate disposition into D24 public provenance."""
    rev = raw.get("reviewedRevision")
    if not isinstance(rev, int) or isinstance(rev, bool) or rev <= 0 or rev > pack_revision:
        raise DispositionSyncError(
            f"{gate_id}: reviewedRevision {rev!r} must be an integer in 1..{pack_revision}"
        )
    scope = str(raw.get("scopeSummary") or "").strip()
    if not scope:
        raise DispositionSyncError(f"{gate_id}: scopeSummary is required")
    completed_at = str(raw.get("completedAt") or "").strip()
    if not DATE_RE.match(completed_at):
        raise DispositionSyncError(f"{gate_id}: completedAt {completed_at!r} must be YYYY-MM-DD")
    consent = raw.get("namingConsent")
    if not isinstance(consent, bool):
        raise DispositionSyncError(f"{gate_id}: namingConsent must be a boolean")

    result: dict[str, Any] = {
        "reviewedRevision": rev,
        "scopeSummary": scope,
        "completedAt": completed_at,
        "namingConsent": consent,
    }
    if consent:
        name = str(raw.get("publicReviewerName") or "").strip()
        if not name:
            raise DispositionSyncError(f"{gate_id}: publicReviewerName required when namingConsent is true")
        result["publicReviewerName"] = name
    else:
        role = str(raw.get("qualifiedRoleLabel") or "").strip()
        if not role:
            raise DispositionSyncError(f"{gate_id}: qualifiedRoleLabel required when namingConsent is false")
        result["qualifiedRoleLabel"] = role
    return result


def apply_dispositions_to_pack(pack_data: dict[str, Any], story_review: dict[str, Any]) -> int:
    """Update `pack_data['pack']['reviewGates']` in place; return count of updated gates."""
    pack = pack_data.get("pack") or {}
    pack_rev = int(pack.get("revision") or 1)
    gate_dispositions = story_review.get("gateDispositions") or {}
    updated = 0

    for gate in pack.get("reviewGates") or []:
        gid = gate.get("id")
        if gid not in gate_dispositions:
            continue
        raw = gate_dispositions[gid]
        if not isinstance(raw, dict):
            continue
        status = str(raw.get("status") or gate.get("status") or "open").strip()
        if status == "complete":
            public_disp = sanitize_public_disposition(raw, pack_revision=pack_rev, gate_id=gid)
            gate["status"] = "complete"
            gate["disposition"] = public_disp
            updated += 1
        elif status in ("open", "in_review", "changes_requested"):
            gate["status"] = "open" if status == "open" else status
            gate.pop("disposition", None)
            updated += 1
    return updated


def sync_review_log(
    review_log_path: Path,
    *,
    manifest_path: Path = DEFAULT_MANIFEST,
    root: Path = ROOT,
    include_bundled: bool = False,
    dry_run: bool = False,
) -> dict[str, int]:
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    export = json.loads(review_log_path.read_text(encoding="utf-8"))
    reviews = export.get("reviews") or {}
    counts: dict[str, int] = {}

    for story in manifest.get("stories") or []:
        sid = story.get("id")
        story_review = reviews.get(f"story:{sid}")
        if not isinstance(story_review, dict):
            continue
        targets = [story.get("packPath")]
        if include_bundled and story.get("bundledPackPath"):
            targets.append(story.get("bundledPackPath"))
        for rel in targets:
            if not rel:
                continue
            target_path = root / rel
            if not target_path.is_file():
                continue
            envelope = json.loads(target_path.read_text(encoding="utf-8"))
            changed = apply_dispositions_to_pack(envelope, story_review)
            if changed and not dry_run:
                target_path.write_text(
                    json.dumps(envelope, ensure_ascii=False, indent=2) + "\n",
                    encoding="utf-8",
                )
            counts[rel] = changed
    return counts


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("review_log", type=Path, help="Exported anturas-review-log.json path")
    parser.add_argument("--manifest", type=Path, default=DEFAULT_MANIFEST)
    parser.add_argument("--include-bundled", action="store_true", help="Also sync bundled iOS CountyStories JSON")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args(argv)

    counts = sync_review_log(
        args.review_log,
        manifest_path=args.manifest,
        include_bundled=args.include_bundled,
        dry_run=args.dry_run,
    )
    for rel, num in counts.items():
        mode = "would update" if args.dry_run else "updated"
        print(f"{mode} {num} gate(s) in {rel}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
