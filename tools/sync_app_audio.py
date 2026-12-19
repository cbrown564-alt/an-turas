#!/usr/bin/env python3
"""Sync only referenced Irish audio clips into ios/AnTuras/Resources/BundledAudio/.

The full 6,624-clip D32 harvest remains intact in ios/AnTuras/Resources/Audio/
for authoring, reconciliation, and slice-selection tools. XcodeGen excludes
Resources/Audio from the AnTuras app target and bundles Resources/BundledAudio
instead so the shipping .app carries only the clips needed by bundled county
packs, the nine-chapter Mayo draft, Personal Atlas, fixtures, and Swift tests.
"""
from __future__ import annotations

import json
import re
import shutil
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
HARVEST_DIR = REPO_ROOT / "ios/AnTuras/Resources/Audio"
HARVEST_MANIFEST = HARVEST_DIR / "manifest.json"
BUNDLED_DIR = REPO_ROOT / "ios/AnTuras/Resources/BundledAudio"

FADAS = {"á": "aa", "é": "ee", "í": "ii", "ó": "oo", "ú": "uu"}


def slug_for(text: str) -> str:
    flat = []
    for ch in text.lower():
        if ch in FADAS:
            flat.append(FADAS[ch])
        elif ch.isascii() and ch.isalpha():
            flat.append(ch)
        else:
            flat.append(" ")
    return "-".join("".join(flat).split())


def main() -> None:
    manifest = json.loads(HARVEST_MANIFEST.read_text(encoding="utf-8"))
    by_text = {line["text"]: line for line in manifest["lines"]}
    by_slug = {line["slug"]: line for line in manifest["lines"]}
    by_file = {line["file"]: line for line in manifest["lines"]}

    needed_slugs: set[str] = set()

    def collect_json(obj: object) -> None:
        if isinstance(obj, dict):
            for val in obj.values():
                if isinstance(val, str):
                    if val in by_text:
                        needed_slugs.add(by_text[val]["slug"])
                    if val in by_file:
                        needed_slugs.add(by_file[val]["slug"])
                    s = slug_for(val)
                    if s in by_slug and by_slug[s]["text"] == val:
                        needed_slugs.add(s)
                else:
                    collect_json(val)
        elif isinstance(obj, list):
            for item in obj:
                collect_json(item)

    json_sources = (
        sorted((REPO_ROOT / "ios/AnTuras/Resources/CountyStories").glob("*.json"))
        + sorted((REPO_ROOT / "ios/AnTuras/Resources/Fixtures").glob("*.json"))
        + sorted((REPO_ROOT / "ios/AnTuras/Resources/PhraseFamilies/mayo").glob("*.json"))
        + [
            REPO_ROOT / "content/mayo/grainne-1593.pack.draft.json",
            REPO_ROOT / "ios/AnTuras/Resources/personal-atlas-subjects.json",
            REPO_ROOT / "content/offaly/phrase-families/authoring-v2/cros.cross-noun.v2.json",
            REPO_ROOT / "content/dublin/phrase-families/authoring-v2/ainm.name-noun.v2.json",
            REPO_ROOT / "content/meath/phrase-families/authoring-v2/baile.town-noun.v2.json",
        ]
    )
    for src in json_sources:
        if src.exists():
            collect_json(json.loads(src.read_text(encoding="utf-8")))

    swift_sources = (
        sorted((REPO_ROOT / "ios/AnTuras").glob("*.swift"))
        + sorted((REPO_ROOT / "ios/AnTurasTests").glob("*.swift"))
    )
    for sw in swift_sources:
        txt = sw.read_text(encoding="utf-8", errors="ignore")
        for match in re.findall(r'"([^"\n]{1,120})"', txt):
            if match in by_text:
                needed_slugs.add(by_text[match]["slug"])
            if match in by_file:
                needed_slugs.add(by_file[match]["slug"])

    exclusions = manifest.get("dynamic_exclusions", [])
    excluded_slugs = {e["slug"] for e in exclusions}
    needed_slugs |= excluded_slugs

    selected_lines = [line for line in manifest["lines"] if line["slug"] in needed_slugs]
    selected_files = {
        line["file"]
        for line in selected_lines
        if line["slug"] not in excluded_slugs and line.get("qa_state") != "failed"
    }

    BUNDLED_DIR.mkdir(parents=True, exist_ok=True)
    # Remove stale clips no longer needed
    for existing in BUNDLED_DIR.glob("*.mp3"):
        if existing.name not in selected_files:
            existing.unlink()

    copied_bytes = 0
    for filename in sorted(selected_files):
        src = HARVEST_DIR / filename
        dst = BUNDLED_DIR / filename
        if not src.exists():
            raise FileNotFoundError(f"Missing harvest clip: {src}")
        if not dst.exists() or dst.stat().st_size != src.stat().st_size:
            shutil.copy2(src, dst)
        copied_bytes += dst.stat().st_size

    trimmed_manifest = dict(manifest)
    trimmed_manifest["lines"] = selected_lines
    trimmed_manifest["dynamic_exclusions"] = exclusions
    (BUNDLED_DIR / "manifest.json").write_text(
        json.dumps(trimmed_manifest, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    print(
        f"Synced {len(selected_files)} clips (+ {len(excluded_slugs)} excluded manifest rows) "
        f"to {BUNDLED_DIR.relative_to(REPO_ROOT)} ({copied_bytes / 1e6:.2f} MB)"
    )


if __name__ == "__main__":
    main()
