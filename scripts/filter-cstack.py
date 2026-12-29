#!/usr/bin/env python3
"""Takes everything out of a fresh copy of cstack that this repo may not or need not carry.

  python3 scripts/filter-cstack.py FOLDER     FOLDER holds video-script/ animated-video/ video-edit/ asset-library/

Sounds stay only when the pack's own catalog says CC0 1.0 with a source page, and they are not in GONE.
The pack's notes on its sounds are replaced by patches/sfx-README.md, and two lines that name sounds we lack are made general.
update-cstack.sh runs this before the patch."""
import json, re, shutil, sys
from pathlib import Path

GONE = {"sfx-34"}  # its page at Freesound was deleted, so nobody can confirm the licence any more (checked 2026-12-29)

root = Path(sys.argv[1]) if len(sys.argv) == 2 and not sys.argv[1].startswith("-") else sys.exit(__doc__)
sfx = root / "video-edit/assets/sfx"
catalog = sfx / "catalog.json"
rows = json.loads(catalog.read_text())
keep = [r for r in rows if r.get("license") == "CC0 1.0" and r.get("source_url") and r["id"] not in GONE]
catalog.write_text(json.dumps(keep, indent=2, ensure_ascii=False) + "\n")
names = {r["file"] for r in keep} | {"catalog.json", "README.md"}
out = [f for f in sfx.iterdir() if f.name not in names]
for f in out:
    f.unlink()
missing = [r["file"] for r in keep if not (sfx / r["file"]).exists()]
if missing:
    sys.exit(f"in the catalog but not there: {missing}")
shutil.copyfile(Path(__file__).resolve().parents[1] / "patches/sfx-README.md", sfx / "README.md")
for name, old, new in [("talking-head", r"Meme sounds \([^)]*\)", "Meme sounds"), ("skit", r"- \w+ boom: a snap", "- A deep boom: a snap")]:
    f = root / "video-edit/styles" / name / "README.md"
    f.write_text(re.sub(old, new, f.read_text()))
shutil.rmtree(root / "animated-video/evals", ignore_errors=True)  # test cases for the pack's author
print(f"{len(keep)} sounds kept, {len(out)} left out")
