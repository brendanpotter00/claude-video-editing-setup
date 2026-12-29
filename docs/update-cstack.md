# Update cstack

`.claude/skills/` holds four skills by someone else, [cstack](https://github.com/goodnight000/cstack): `video-script`, `animated-video`, `video-edit`, `asset-library`. They are here as three things that can always be put together again:

| Part | Where |
| --- | --- |
| the exact commit we took | [patches/cstack.commit](../patches/cstack.commit) |
| what we may not carry, and take out | [scripts/filter-cstack.py](../scripts/filter-cstack.py), [patches/sfx-README.md](../patches/sfx-README.md) |
| our changes | [patches/cstack.patch](../patches/cstack.patch) |

**Changed a skill yourself?** `scripts/update-cstack.sh --make-patch`, and commit both. `--check` says whether the three still add up.

**A newer cstack:**

1. Read what changed on GitHub since our commit, the licence first.
2. `scripts/update-cstack.sh --try COMMIT` puts the new version with our patch into a temporary folder and prints where. Changes that no longer fit are listed as `.rej` files: make them by hand there, then delete the `.rej` and `.orig` files.
3. **New sounds, pictures or textures?** The filter keeps only sounds marked CC0 with a page. Open the pages, and look at every other new media file yourself.
4. Replace the four folders and `cstack-LICENSE` in `.claude/skills/` with the ones from that folder. Leave `tiktok-safe-area` alone: it is ours.
5. Write the full new commit into `patches/cstack.commit`, `git add -A`, then `scripts/update-cstack.sh --make-patch` and `--check`.
6. Make a short film before you trust it.

Our patch is small on purpose. Your taste belongs in [preferences.md](../preferences.md) and your looks in `looks/`, not in the skills: then updates stay easy.
