#!/usr/bin/env bash
# Is .claude/skills/ still "cstack at the pinned commit + our patch"? And: move to a newer cstack.
#
#   scripts/update-cstack.sh --check              fetch the pinned commit (about 25 MB, into a temporary folder), filter, patch, compare
#   scripts/update-cstack.sh --make-patch         write patches/cstack.patch again, after you changed one of the four skills
#   scripts/update-cstack.sh --try COMMIT         the same with another commit; the result waits in a folder, nothing here changes
#   --from FOLDER                                 use a clone you already have instead of fetching
#
# How to go on after --try: docs/update-cstack.md
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
URL=https://github.com/goodnight000/cstack
PIN="$(cat "$ROOT/patches/cstack.commit")"
FOUR=(video-script animated-video video-edit asset-library)
die() { echo "error: $*" >&2; exit 1; }
usage() { sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; }

do="" commit="$PIN" from=""
while [ $# -gt 0 ]; do
  case "$1" in
    --check) do=check ;;
    --make-patch) do=make ;;
    --try) do=try; [ $# -ge 2 ] || die "--try needs a commit"; commit="$2"; shift ;;
    --from) [ $# -ge 2 ] || die "--from needs a folder"; from="$2"; shift ;;
    -h | --help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
  shift
done
[ -n "$do" ] || { usage; exit 0; }

W="$(mktemp -d "${TMPDIR:-/tmp}/cstack.XXXXXX")"
keep=""
cleanup() { [ -n "$keep" ] || rm -rf "$W"; }
trap cleanup EXIT

if [ -z "$from" ]; then git clone --quiet "$URL" "$W/clone"; from="$W/clone"; fi
git -C "$from" cat-file -e "$commit^{commit}" 2>/dev/null || die "commit $commit is not in $from"

# the four skills as the author wrote them, laid out the way this repo has them, without what we may not carry
new="$W/new"
mkdir -p "$new" "$W/raw"
git -C "$from" archive "$commit" LICENSE examples/realistic-3d "${FOUR[@]/#/skills/}" | tar -x -C "$W/raw"
for s in "${FOUR[@]}"; do cp -R "$W/raw/skills/$s" "$new/$s"; done
mkdir -p "$new/animated-video/examples"
cp -R "$W/raw/examples/realistic-3d" "$new/animated-video/examples/"
cp "$W/raw/LICENSE" "$new/cstack-LICENSE"
python3 "$ROOT/scripts/filter-cstack.py" "$new"

if [ "$do" = make ]; then
  # only files git knows, so node_modules and test output never end up in the patch
  mkdir "$W/ours"
  (cd "$ROOT/.claude/skills" && git ls-files -z "${FOUR[@]}" cstack-LICENSE | tar -c --null -T - -f -) | tar -x -C "$W/ours"
  (cd "$W" && git init -q p && cp -R new/. p/ && cd p && git add -Af && git -c user.name=x -c user.email=x@x -c commit.gpgsign=false commit -qm a &&
    find . -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} + && cp -R ../ours/. . && git add -Af && git diff --cached --no-ext-diff --no-color) >"$ROOT/patches/cstack.patch"
  echo "patches/cstack.patch: $(grep -c '^diff --git' "$ROOT/patches/cstack.patch") files changed"
  exit 0
fi

bad=0
(cd "$new" && patch -p1 -s --no-backup-if-mismatch <"$ROOT/patches/cstack.patch") || bad=1
if [ "$do" = try ]; then
  keep=1
  echo "cstack $commit with our patch: $new"
  [ "$bad" = 0 ] && echo "the patch fits" || { echo "changes that no longer fit:"; find "$new" -name '*.rej'; }
  echo "next: docs/update-cstack.md"
  exit "$bad"
fi
[ "$bad" = 0 ] || die "our patch does not fit the pinned commit"
(cd "$ROOT/.claude/skills" && git ls-files "${FOUR[@]}" cstack-LICENSE) | sort >"$W/here"
(cd "$new" && find . -type f | sed 's#^\./##') | sort >"$W/there"
diff "$W/here" "$W/there" || die "files differ: < only here, > only in cstack"
while IFS= read -r f; do cmp -s "$ROOT/.claude/skills/$f" "$new/$f" || { echo "differs: $f"; bad=1; }; done <"$W/here"
[ "$bad" = 0 ] || die "a skill was changed and the patch was not (run: scripts/update-cstack.sh --make-patch)"
echo "ok: $(wc -l <"$W/here" | tr -d ' ') files are cstack ${PIN:0:8} plus patches/cstack.patch"
