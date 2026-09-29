#!/usr/bin/env python3
"""Inline shapes.json into src.html -> index.html (the published Glyph Lab page)."""
import json, pathlib
here = pathlib.Path(__file__).parent
shapes = json.loads((here / "shapes.json").read_text())
keep = {k: shapes[k] for k in ("mayo", "island24", "island200", "counties240", "rockfleet")}
src = (here / "src.html").read_text()
(here / "index.html").write_text(src.replace("/*SHAPES*/null", json.dumps(keep, ensure_ascii=False, separators=(",", ":"))))
