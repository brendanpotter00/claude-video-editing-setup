#!/usr/bin/env bash
# Looks at what is here, says what is missing and how big it is, and asks before each download.
#
#   ./setup.sh --check      only look; changes nothing
#   ./setup.sh              the film tools: enough for a film with captions only
#   ./setup.sh hearing      + speech recognition: your own recording as the voice, and it checks the narrator
#   ./setup.sh voice        + the made-up narrator (Mac with an Apple chip); includes hearing
#   --yes                   do not ask. Claude may use it only for a download you just said yes to
#
# Everything lands in this folder, except the browser for drawing, which Playwright keeps in its own
# folder and shares between projects. To remove a part, delete its folder (README.md lists them).
set -euo pipefail
cd "$(dirname "$0")"
want=base yes="" look=""
for a in "$@"; do
  case "$a" in
    --check) look=1 ;;
    --yes) yes=1 ;;
    base | hearing | voice) want="$a" ;;
    -h | --help) sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown: $a (see ./setup.sh --help)" >&2; exit 2 ;;
  esac
done

apple="" mac=""
[ "$(uname -s)" = Darwin ] && mac=1
[ -n "$mac" ] && [ "$(uname -m)" = arm64 ] && apple=1
have() { command -v "$1" >/dev/null 2>&1; }
line() { printf '  %-8s %-44s %s\n' "$1" "$2" "$3"; }
missing=0
free_gb() { df -Pk . | awk 'NR==2 {printf "%d", $4/1024/1024}'; }

# --- programs you install yourself ---------------------------------------------------------------
echo "Programs"
node_ok="" py=""
if have node && node -e 'const [a,b]=process.versions.node.split(".").map(Number); process.exit(a>22||(a===22&&b>=19)?0:1)'; then
  node_ok=1; line ok "Node.js $(node -v)" ""
else line MISSING "Node.js 22.19 or newer" "https://nodejs.org"; missing=1; fi
if have ffmpeg && have ffprobe; then line ok "ffmpeg" ""; else line MISSING "ffmpeg" "Mac: brew install ffmpeg   Linux: your package manager   https://ffmpeg.org"; missing=1; fi
if have uv; then py=uv; line ok "uv" "(brings its own Python 3.12, about 0.1 GB, if you have none)"
else
  for p in python3.12 python3.13 python3; do
    if have $p && $p -c 'import sys; sys.exit(0 if (3,12)<=sys.version_info[:2]<=(3,13) else 1)' 2>/dev/null; then py=$p; break; fi
  done
  if [ -n "$py" ]; then line ok "Python ($py)" ""; else line MISSING "Python 3.12 or 3.13, or uv" "https://docs.astral.sh/uv"; missing=1; fi
fi
if [ -n "$mac" ]; then
  if xcode-select -p >/dev/null 2>&1; then line ok "Xcode command line tools" ""; else line optional "Xcode command line tools" "xcode-select --install   for the 3D miniature look and to check words in pictures"; fi
fi
if have git; then line ok "git" ""; else line MISSING "git" "https://git-scm.com"; missing=1; fi

# --- parts this script can fetch -------------------------------------------------------------------
V=tools/voice/.venv H=tools/voice/.venv-hear
if [ -n "$apple" ]; then
  HREQ=tools/voice/requirements-hearing-mac.txt HREPO=mlx-community/whisper-large-v3-turbo HREV=a4aaeec0636e6fef84abdcbe3544cb2bf7e9f6fb HMODEL=models/whisper-large-v3-turbo HSIZE="1.1 GB" HMSIZE="1.6 GB"
else
  HREQ=tools/voice/requirements-hearing-other.txt HREPO=Systran/faster-whisper-small.en HREV=d1d751a5f8271d482d14ca55d9e2deeebbae577f HMODEL=models/faster-whisper-small.en HSIZE="0.2 GB" HMSIZE="0.5 GB"
fi
VREPO=mlx-community/VoxCPM2-bf16 VREV=a7fb80d9056983135a54ca3f71fcc5a637ccddf5 VMODEL=models/VoxCPM2-bf16

is_here() { # a download that stopped halfway leaves no .done and is picked up again
  case "$1" in
    node) [ -d node_modules/remotion ] && [ -d node_modules/playwright ] ;;
    browser) [ -d node_modules/playwright ] && node -e 'process.exit(require("fs").existsSync(require("playwright").chromium.executablePath())?0:1)' 2>/dev/null ;;
    basics) [ -f $V/.done-basics ] ;;
    hear) [ -f $H/.done ] ;;
    hear-model) [ -f "$HMODEL/.done" ] ;;
    speak) [ -f $V/.done-voice ] ;;
    speak-model) [ -f $VMODEL/.done ] ;;
  esac
}
say_of() {
  case "$1" in
    node) echo "0.4 GB|Film packages (Remotion, three.js, React)|npm, into node_modules/" ;;
    browser) echo "0.6 GB|Chrome for drawing (Playwright's own copy)|0.3 GB to download, into Playwright's folder" ;;
    basics) echo "0.1 GB|Python packages for measuring sound|PyPI, into $V/" ;;
    hear) echo "$HSIZE|Speech recognition, the code|PyPI, into $H/" ;;
    hear-model) echo "$HMSIZE|Speech recognition, the model|huggingface.co/$HREPO, into models/" ;;
    speak) echo "0.5 GB|Narrator, the code (mlx-audio)|PyPI, into $V/" ;;
    speak-model) echo "5.0 GB|Narrator, the model (VoxCPM2)|huggingface.co/$VREPO, into models/" ;;
  esac
}
base="node browser basics" hearing="hear hear-model" voice="speak speak-model"
echo; echo "Parts (size on disk)"
for part in $base $hearing $voice; do
  s="$(say_of "$part")"; size="${s%%|*}"; r="${s#*|}"
  case " $base " in *" $part "*) g=film ;; *) case " $hearing " in *" $part "*) g=hearing ;; *) g=voice ;; esac ;; esac
  if [ "$g" = voice ] && [ -z "$apple" ]; then line "no" "${r%%|*}" "only on a Mac with an Apple chip"
  elif is_here "$part"; then line ok "${r%%|*}" "$size"
  else line "not yet" "${r%%|*}" "$size   $g"; fi
done
echo; echo "Free on this disk: $(free_gb) GB"
[ -n "$apple" ] || echo "This is not a Mac with an Apple chip: films with captions only or with your own recording. The narrator does not run here."
if [ -n "$look" ]; then
  echo; echo "Nothing was changed. Next: ./setup.sh (film), ./setup.sh hearing, ./setup.sh voice"; exit 0
fi

# --- fetch what was asked for ------------------------------------------------------------------------
[ "$missing" = 0 ] || { echo; echo "Install the programs marked MISSING first, then run this again." >&2; exit 1; }
case "$want" in
  base) parts="$base" need=3 ;;
  hearing) parts="$base $hearing" need=6 ;;
  voice)
    [ -n "$apple" ] || { echo "The narrator needs a Mac with an Apple chip. Use ./setup.sh hearing and your own recording." >&2; exit 1; }
    parts="$base $hearing $voice" need=12 ;;
esac
[ "$(free_gb)" -ge "$need" ] || { echo "error: this needs about $need GB free" >&2; exit 1; }

venv() { # folder
  [ -x "$1/bin/python" ] && return
  if [ "$py" = uv ]; then uv venv --quiet --python 3.12 "$1"; else "$py" -m venv "$1"; fi
}
pips() { # folder, requirements file
  if [ "$py" = uv ]; then uv pip install --quiet --python "$1/bin/python" -r "$2"; else "$1/bin/python" -m pip install --quiet --disable-pip-version-check -r "$2"; fi
}
model() { # python folder, repo, commit, target
  HF_HUB_DISABLE_TELEMETRY=1 "$1/bin/python" - "$2" "$3" "$4" <<'PY'
import sys
from huggingface_hub import snapshot_download
snapshot_download(sys.argv[1], revision=sys.argv[2], local_dir=sys.argv[3])
PY
  touch "$4/.done"
}
fetch() {
  case "$1" in
    node) npm ci --no-audit --no-fund ;;
    browser) npx --no-install playwright install chromium ;;
    basics) venv $V && pips $V tools/voice/requirements-any.txt && touch $V/.done-basics ;;
    hear) venv $H && pips $H $HREQ && touch $H/.done ;;
    hear-model) model $H $HREPO $HREV $HMODEL ;;
    speak) venv $V && pips $V tools/voice/requirements-voice-mac.txt && touch $V/.done-voice ;;
    speak-model) model $V $VREPO $VREV $VMODEL ;;
  esac
}
echo
for part in $parts; do
  is_here "$part" && continue
  s="$(say_of "$part")"; size="${s%%|*}"; r="${s#*|}"
  if [ -z "$yes" ]; then
    [ -t 0 ] || { echo "Nobody here to ask about: ${r%%|*} ($size). Run ./setup.sh in a terminal, or add --yes once the user agreed." >&2; exit 1; }
    printf '%s, %s: %s. Fetch it? [y/N] ' "${r%%|*}" "$size" "${r#*|}"
    read -r a
    case "$a" in y | Y | yes | Yes) ;; *) echo "Stopped. Nothing else was fetched. Run ./setup.sh again whenever you like."; exit 1 ;; esac
  fi
  echo "fetching ${r%%|*} ..."
  fetch "$part"
  is_here "$part" || { echo "error: ${r%%|*} did not arrive" >&2; exit 1; }
done
echo "Ready. Open this folder in Claude Code and say what the video is about."
