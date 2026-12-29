#!/usr/bin/env python3
"""Checks a film: draft, finished film or phone copy. One line a check, exit code 1 when one says FAIL.

  tools/film/check.py VIDEO        script.md and the word times are found by themselves beside renders/ (or --script, --words)
  --speed 1.25    the final speed, when it is not found by itself        --only captions    only checks with this word in their name

About 45 seconds for a minute of film. What each line means: README.md. "skip" = not checked, and why: reading the words in the picture
needs a Mac with Xcode's command line tools, listening needs ./setup.sh hearing. What was skipped you check by looking."""
import os, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
PY = ROOT / "tools/voice/.venv/bin/python"
if Path(sys.prefix) != PY.parents[1]:  # numpy lives there
    os.execv(PY, [str(PY), str(Path(__file__).resolve()), *sys.argv[1:]])
import argparse, collections, concurrent.futures, difflib, json, platform, re, shutil, statistics, subprocess
import numpy as np
sys.path[:0] = [str(ROOT / d) for d in ("tools/film", "tools/voice", "scripts")]
from filmscript import Script, plain
from lane import turn

FPS = 30
AREA = dict(left=70, right=890, low_right=780, low_from=840, top=290, bottom=1250)  # .claude/skills/tiktok-safe-area/SKILL.md
CAPTION = dict(left=70, right=780, top=1182, bottom=1250)
SX, SY = 8, 14  # how far the text reader's boxes may be off, in pixels
PHONE_MAX = 28e6
FULL, TITLE_STEP, BAND_STEP = 15, 3, 3  # a whole frame every half second, the caption line ten times a second
BAND = (0, 1120, 1080, 180)
rows = []


def say(name, good, text):
    rows.append(good)
    print(f"{'skip' if good is None else 'ok  ' if good else 'FAIL'}  {name}: {text}", flush=True)


def at(f): return f"{int(f / FPS // 60)}:{f / FPS % 60:04.1f}"


def spans(frames, step):
    """[3, 4, 5, 9] -> '0:00.1 to 0:00.2, 0:00.3'"""
    out = []
    for f in frames:
        if out and f - out[-1][1] <= step * 1.5: out[-1][1] = f
        else: out.append([f, f])
    return ", ".join(at(a) if a == b else f"{at(a)} to {at(b)}" for a, b in out[:6]) + (f" and {len(out) - 6} more" if len(out) > 6 else "")


def run(*a, **k): return subprocess.run([str(x) for x in a], capture_output=True, **k)


# ---------- gathering ----------

def probe(v):
    r = run("ffprobe", "-v", "error", "-show_streams", "-show_format", "-of", "json", v, text=True)
    if r.returncode: sys.exit(f"cannot read {v}: {r.stderr.strip()}")
    j = json.loads(r.stdout)
    k = {s["codec_type"]: s for s in j["streams"]}
    return k.get("video") or sys.exit("no picture in this file"), k.get("audio"), j["format"]


def small(v):
    W, H = 135, 240
    raw = run("ffmpeg", "-v", "error", "-i", v, "-vf", f"scale={W}:{H}:flags=area", "-pix_fmt", "gray", "-f", "rawvideo", "-").stdout
    return np.frombuffer(raw, np.uint8).reshape(-1, H, W).astype(np.float32)


def band(v):
    x, y, w, h = BAND
    raw = run("ffmpeg", "-v", "error", "-i", v, "-vf", f"select=not(mod(n\\,{BAND_STEP})),scale=1080:1920,crop={w}:{h}:{x}:{y}", "-fps_mode", "passthrough", "-pix_fmt", "gray", "-f", "rawvideo", "-").stdout
    return np.frombuffer(raw, np.uint8).reshape(-1, h, w)


def loud(v):
    e = run("ffmpeg", "-hide_banner", "-nostats", "-i", v, "-vn", "-af", "ebur128=peak=true", "-f", "null", "-", text=True).stderr
    e = e[e.rfind("Summary:"):]
    return float(re.search(r"I:\s+(-?[\d.]+|-inf)", e)[1]), float(re.search(r"Peak:\s+(-?[\d.]+|-inf)", e)[1])


def read(v, n):
    """The words in the picture, or None where this computer has no text reader"""
    if platform.system() != "Darwin" or not shutil.which("swiftc") or run("xcrun", "--find", "swiftc").returncode: return None
    here = Path(__file__).resolve().parent
    exe, src = here / ".work/readtext", here / "readtext.swift"
    if not exe.exists() or exe.stat().st_mtime < src.stat().st_mtime:
        exe.parent.mkdir(exist_ok=True)
        tmp = exe.with_name(f"readtext.{os.getpid()}")
        r = run("swiftc", "-O", src, "-o", tmp, text=True)
        if r.returncode: sys.exit("cannot build the text reader: " + r.stderr[-600:])
        tmp.rename(exe)
    ask = {(f, 0, 0, 1080, 1920) for f in range(0, n, FULL)} | {(f, *BAND) for f in range(0, n, BAND_STEP)} | {(f, 0, 150, 1080, 550) for f in range(85, min(n, 175), TITLE_STEP)}
    r = run(exe, v, input="".join(" ".join(map(str, a)) + "\n" for a in sorted(ask)), text=True)
    if r.returncode: sys.exit("the text reader failed: " + r.stderr[-600:])
    out = {"full": {}, "band": {}, "title": {}}
    for l in r.stdout.splitlines():
        j = json.loads(l)
        kind = "full" if j["crop"][3] == 1920 else "band" if j["crop"][1] == BAND[1] else "title"
        out[kind][j["f"]] = [dict(s=x["s"], c=x["c"], b=[min(w["b"][0] for w in x["words"]), min(w["b"][1] for w in x["words"]), max(w["b"][2] for w in x["words"]), max(w["b"][3] for w in x["words"])]) for x in j["lines"] if x["words"]]
    if len(out["full"]) < len(range(0, n, FULL)): sys.exit("the text reader skipped frames, run again")
    return out


def listen(v):
    """[[word, start, end]], or None without speech recognition"""
    import hearing
    if hearing.ready(): return None
    with turn("voice"): return [[x["w"], x["s"], x["e"]] for x in hearing.hear([v])[str(v)]]


def guess(W, H, dur):
    """The final speed: how much faster the heard words follow each other than in words.json; without sound from the length."""
    A, B = [(t, w["s"]) for w in W for t in plain(w["w"])], [(t, h[1]) for h in H for t in plain(h[0])]
    P = [(A[m.a + i][1], B[m.b + i][1]) for m in difflib.SequenceMatcher(None, [x[0] for x in A], [x[0] for x in B], autojunk=False).get_matching_blocks() for i in range(m.size)]
    s = (W[-1]["e"] + 1.55) / dur
    if len(P) >= 8:
        x, y = np.array(P).T; far = [(x[j] - x[i]) / (y[j] - y[i]) for i in range(len(P)) for j in range(i + len(P) // 2, len(P)) if y[j] - y[i] > .5]
        if far: s = float(np.median(far))
    return round(s * 20) / 20


# ---------- checks ----------

def c_file(v, a, fmt, n, draft):
    size = (v["width"], v["height"])
    say("size", size in ((1080, 1920), (540, 960)), f"{size[0]} x {size[1]}" + (", a draft" if draft else ""))
    say("frame rate", v["r_frame_rate"] == "30/1" and v["avg_frame_rate"] == "30/1", f"{v['r_frame_rate']}, on average {v['avg_frame_rate']}")
    say("codecs", v["codec_name"] == "h264" and v["pix_fmt"] == "yuv420p" and bool(a) and a["codec_name"] == "aac" and a["sample_rate"] == "48000", f"{v['codec_name']} {v['pix_fmt']}, " + (f"{a['codec_name']} {a['sample_rate']}" if a else "NO SOUND"))
    c = [v.get(k, "not set") for k in ("color_space", "color_primaries", "color_transfer", "color_range")]
    say("colour", c == ["bt709"] * 3 + ["tv"], " ".join(c))
    d = float(v["duration"]); da = float(a["duration"]) if a else 0
    say("frame count", abs(n - d * FPS) <= 1 and (not a or abs(d - da) < 0.12), f"{n} frames, picture {d:.2f} s, sound {da:.2f} s")


def c_picture(f):
    n = len(f); m = f.mean((1, 2)); d = np.abs(np.diff(f, axis=0)).mean((1, 2))
    lit = np.delete(f, np.s_[140:163], axis=1)  # without the caption line; thin lines on black are a picture too
    dark = [i for i in range(n) if m[i] < 6 and (lit[i] > 40).mean() < .0015]
    say("black frames", not dark, spans(dark, 1) if dark else f"none, darkest {m.min():.0f} of 255 at {at(m.argmin())}")
    hold, s = [], None
    for i, q in enumerate(list(d < .05) + [False]):
        if q and s is None: s = i
        if not q and s is not None:
            if i - s >= 6: hold.append((s, i))
            s = None
    say("frozen picture", not hold, ", ".join(f"{at(x)} to {at(y)}" for x, y in hold[:6]) if hold else "none (the same frame 6 times or more)")
    # up and back down, or down and back up, within 6 frames
    fl = [i for i in range(3, n - 3) if (m[i] - m[i - 3]) * (m[i + 3] - m[i]) < 0 and min(abs(m[i] - m[i - 3]), abs(m[i + 3] - m[i])) > 14]
    say("flashes", not fl, spans(fl, 2) if fl else "none")
    a, b, c = d[:-1], d[1:], np.abs(f[2:] - f[:-2]).mean((1, 2)); r = np.minimum(a, b) / (c + 1)
    odd = [int(i) + 1 for i in np.flatnonzero((np.minimum(a, b) > 4) & (r > 1.6))]
    tile = [i for i in range(n) if m[i] >= 6 and min(np.abs(f[i][k:] - f[i][:-k]).mean() for k in range(30, 121)) / (np.abs(f[i] - f[i].mean()).mean() + 1e-3) < .4]
    say("scrambled frames", not odd and not tile, "; ".join(([f"do not belong between their neighbours: {spans(odd, 1)}"] if odd else []) + ([f"repeat themselves in tiles: {spans(tile, 1)}"] if tile else [])) or "none")
    loop = float(np.abs(f[-1] - f[0]).mean())
    say("loop", loop < 5, f"last frame against first {loop:.1f}, under 5 leads back")


def share(text, want):
    """How much of the wanted words is there, in order."""
    a, b = "".join(plain(want)), "".join(plain(text))
    return sum(x.size for x in difflib.SequenceMatcher(None, a, b, autojunk=False).get_matching_blocks() if x.size > 1) / max(1, len(a))


def c_title(T, txt, n):
    if not T: return say("title", False, "script.md has no 'Title on screen:'")
    zone = lambda L: [x for x in L if x["b"][3] < 700 and share(T, x["s"]) > .8 and len("".join(plain(x["s"]))) > 1]
    seen = {f: share(" ".join(x["s"] for x in zone(L)), T) for k in ("title", "full") for f, L in txt[k].items()}
    first = seen.get(0, 0)
    say("title on frame 1", first > .85, f"{first * 100:.0f} percent of \"{T}\" read" + ("" if first > .85 else f": {[x['s'] for x in txt['full'][0]]}"))
    miss = [f for f in sorted(seen) if f <= 3.3 * FPS and seen[f] < .6]
    gone = next((f for f in sorted(seen) if f > 3.3 * FPS and seen[f] < .3), None)
    back = [f for f in sorted(seen) if gone and gone < f < n - 1.2 * FPS and seen[f] > .85]
    say("title gone at about 4 s", not miss and gone is not None and gone <= 5.2 * FPS and not back, (f"missing at {spans(miss, FULL)}, " if miss else "") + (f"gone by {gone / FPS:.1f} s" if gone else "it never leaves") + (f", back at {spans(back, FULL)}" if back else ""))
    out = [(f, x) for f in sorted(txt["full"]) if f <= 3.3 * FPS for x in zone(txt["full"][f]) if x["b"][0] < AREA["left"] - SX or x["b"][2] > AREA["right"] + SX or x["b"][1] < AREA["top"] - SY or x["b"][3] > 600 + SY]
    say("title in its place", not out and first > 0, "; ".join(f"\"{x['s']}\" x {x['b'][0]:.0f} to {x['b'][2]:.0f}, y {x['b'][1]:.0f} to {x['b'][3]:.0f}" for _, x in out[:2]) if out else "x 70 to 890, y 290 to 600")


def c_captions(txt, W, speed, px, scale, n):
    toks = [(t, w["s"] / speed, w["e"] / speed) for w in W for t in plain(w["w"])]
    talk = []  # stretches of speech, without the pauses
    for _, a, b in toks:
        if talk and a - talk[-1][1] < .25: talk[-1][1] = b
        else: talk.append([a, b])
    cap, lost = {}, []
    for f in sorted(txt["band"]):
        t = f / FPS; near = "".join(k for k, a, b in toks if a - 1.6 < t < b + 1.6); best = None
        for x in txt["band"][f]:
            # by letters, not by words: the reader joins and splits words now and then
            p = "".join(plain(x["s"])); hit = difflib.SequenceMatcher(None, p, near, autojunk=False).find_longest_match().size
            if p and hit >= .6 * len(p) and x["b"][1] > 1150 and (best is None or hit > best[0]): best = (hit, x)
        if best: cap[f] = best[1]
        elif any(a + .12 <= t < b - .1 for a, b in talk): lost.append(f)
    runs, r = [], []
    for f in lost:
        if r and (f - r[-1] > 4 * BAND_STEP or any(g in cap for g in range(r[-1], f, BAND_STEP))): runs.append(r); r = []
        r.append(f)
    runs = [r for r in runs + [r] if len(r) >= 5]
    if not cap: return say("captions", False, "no spoken word is written between y 1182 and 1250")
    say("captions there", not runs, "missing from their line while words are said: " + ", ".join(f"{at(r[0])} to {at(r[-1])}" for r in runs[:6]) if runs else f"in {len(cap)} of the {len(cap) + len(lost)} looks at spoken words")
    out = [f for f, x in cap.items() if x["b"][0] < CAPTION["left"] - SX or x["b"][2] > CAPTION["right"] + SX or x["b"][1] < CAPTION["top"] - SY or x["b"][3] > CAPTION["bottom"] + SY]
    say("captions in the area", not out, f"outside x 70 to 780, y 1182 to 1250: {spans(out, BAND_STEP)}" if out else f"x {min(x['b'][0] for x in cap.values()):.0f} to {max(x['b'][2] for x in cap.values()):.0f}, inside 70 to 780")
    # the line the letters stand on, from the pixels: the sharpest fall in white from one row to the next
    base = {}
    for f, x in cap.items():
        a, b = max(0, int(x["b"][0])), min(1080, int(x["b"][2])); g = px[f // BAND_STEP][int(max(0, x["b"][1] - BAND[1] - 4)):int(x["b"][3] - BAND[1] + 8), a:b]
        c = (g > 125).mean(1); top = int(max(0, x["b"][1] - BAND[1] - 4)); q = len(c) // 2
        s = [c[i - 3:i].mean() - c[i + 1:i + 4].mean() for i in range(max(3, q), len(c) - 4)]
        if s: base[f] = BAND[1] + top + max(3, q) + int(np.argmax(s))
    # cues: runs of looks at the same words
    cues, run_ = [], []
    for f in sorted(cap):
        if run_ and (f - run_[-1] > BAND_STEP or "".join(plain(cap[f]["s"])) != "".join(plain(cap[run_[-1]]["s"]))): cues.append(run_); run_ = []
        run_.append(f)
    cues.append(run_)
    mid = statistics.median(base.values()); cx = {f: (x["b"][0] + x["b"][2]) / 2 for f, x in cap.items()}; cm = statistics.median(cx.values())
    tol = 4 if scale == 1 else 6
    # one look can be fooled by something white behind the letters, two in a row at the same wrong height cannot
    wrong_y = {f for f, y in base.items() if abs(y - mid) > tol}
    up = [f for f in sorted(wrong_y) if f - BAND_STEP in wrong_y or f + BAND_STEP in wrong_y]
    # the reader's boxes jump by some pixels, so a cue counts as beside its place when every look at it says so
    side = [c[0] for c in cues if len(c) > 1 and min(abs(cx[f] - cm) for f in c) > 14]
    # inside a cue the letters themselves are laid over each other: does one look fit the one before better when it is shifted?
    slide = []
    for c in cues:
        x0, x1 = int(max(24, min(cap[f]["b"][0] for f in c) - 4)), int(min(1056, max(cap[f]["b"][2] for f in c) + 4)); xm = (x0 + x1) // 2
        for f, g in zip(c, c[1:]):
            P, Q = ((px[k // BAND_STEP] > 105).astype(np.float32) for k in (f, g)); y0, y1 = int(mid - BAND[1] - 38), int(mid - BAND[1] + 12)
            for l, r in ((x0, xm), (xm, x1)):
                cost = {(dx, dy): np.abs(P[y0:y1, l:r] - Q[y0 + dy:y1 + dy, l + dx:r + dx]).mean() for dx in range(-22, 23, 2) for dy in range(-10, 11, 2)}
                k = min(cost, key=cost.get)
                if max(map(abs, k)) >= 4 and cost[k] < .6 * cost[0, 0]: slide.append(g); break
    bad = [s for s in (up and f"up or down at {spans(up, BAND_STEP)}", side and f"beside their place at {spans(side, BAND_STEP)}", slide and f"sliding or growing at {spans(slide, BAND_STEP)}") if s]
    say("captions never move", not bad, "; ".join(bad) if bad else f"letters stand on y {mid:.0f}, middle x {cm:.0f}, {len(cues)} captions")


def c_labels(txt, S, W, n):
    title, known = set(plain(S.title)), set(plain(S.title)) | {t for l in S.labels for t in plain(l)} | {t for w in W for t in plain(w["w"])} | {"follow"}
    seen, other = collections.defaultdict(dict), collections.Counter()
    for f, L in txt["full"].items():
        for x in L:
            p, b = plain(x["s"]), x["b"]
            if not any(len(t) >= 3 and t.isalpha() for t in p) or x["c"] < .4 or b[1] > 1150 and b[3] < 1270: continue
            if b[3] < 700 and (f <= 5.2 * FPS or f >= n - 1.2 * FPS) and all(t in title for t in p): continue
            if b[3] < AREA["top"] and f <= 5.2 * FPS: continue  # the title on its way out
            if all(t in known for t in p): seen[" ".join(p)][f] = b
            else: other[x["s"]] += 1
    bad, coming = [], []
    for s, F in seen.items():
        # half a name at the edge ("hair" of "a hair") belongs to the same label
        kin = {f: b for t, G in seen.items() if set(t.split()) & set(s.split()) for f, b in G.items()} | F
        def out(b): return [k for k, q in (("left", AREA["left"] - SX - b[0]), ("right", b[2] - (AREA["low_right"] if b[3] > AREA["low_from"] + SY else AREA["right"]) - SX), ("top", AREA["top"] - SY - b[1]), ("bottom", b[3] - AREA["bottom"] - SY)) if q > 0]
        for f, b in sorted(F.items()):
            if not out(b): continue
            # on its way in or out: this look is the first or the last, and beside it the label stands inside somewhere else
            nb = [kin[g] for g in (f - FULL, f + FULL) if g in kin]
            if len(nb) == 1 and not out(nb[0]) and max(abs(nb[0][i] - b[i]) for i in range(4)) > 20: coming.append(f'"{s}" {at(f)}'); continue
            bad.append(f"\"{s}\" {' and '.join(out(b))} at {at(f)} (x {b[0]:.0f} to {b[2]:.0f}, y {b[1]:.0f} to {b[3]:.0f})")
    say("labels in the area", not bad, "; ".join(bad[:5]) + (f" and {len(bad) - 5} more" if len(bad) > 5 else "") if bad else f"{len(seen)} read and inside: {', '.join(list(seen)[:12])}" + (f" .. (letters of the picture, not judged: {', '.join(k for k, _ in other.most_common(5))})" if other else "") + (f"; still outside on their way in or out: {', '.join(coming)}" if coming else ""))
    if S.labels:
        got = [" ".join(plain(x["s"])) for L in txt["full"].values() for x in L]
        miss = [l for l in dict.fromkeys(S.labels) if not any(share(g, l) > .8 for g in got) and share(" ".join(got), l) < .9 or not any(set(plain(l)) & set(g.split()) for g in got)]
        say("labels of script.md seen", not miss, f"not read anywhere: {', '.join(miss)}" if miss else f"all {len(set(S.labels))}")


def c_end(S, W, speed, n, txt):
    last = [w for w in W if w["l"] == W[-1]["l"]]; t = " ".join(w["w"] for w in last); same = "".join(plain(t)) == "".join(plain(S.follow))
    say("last line said", same, f"last words said: \"{t}\"" + ("" if same else f", script.md says \"{S.follow}\""))
    tail = n / FPS - last[-1]["e"] / speed
    say("end", 0.3 < tail < 3, f"{tail:.1f} s after the last word")
    if S.last_why:
        e = max(w["e"] for w in W if w["l"] == S.last_why) / speed
        say("end after the last why", n / FPS - e <= 15, f"{n / FPS - e:.1f} s, at most 15 (line {S.last_why} ends at {at(e * FPS)})")
    else: say("end after the last why", None, "no line of script.md is marked [last why]")


def c_words(S, W, H, speed, voice):
    if S.lines:
        a, b = [t for l in S.lines for t in plain(l["text"])], [t for w in W for t in plain(w["w"])]
        d = [(a[i:j], b[k:l]) for o, i, j, k, l in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes() if o != "equal"]
        say("script.md is what was recorded" if voice else "script.md is what the captions say", not d, "; ".join(f"script {' '.join(x) or '-'}, words.json {' '.join(y) or '-'}" for x, y in d[:4]) if d else f"{len(S.lines)} lines")
    if not voice or H is None: return say("transcript against script", None, "captions only, no voice" if not voice else "needs ./setup.sh hearing")
    A = [(t, w["s"] / speed) for w in W for t in plain(S.spoken(w["w"]))]; B = [(t, h[1]) for h in H for t in plain(h[0])]
    # the recogniser likes to make up words over the closing sound
    end = W[-1]["e"] / speed + .3
    while B and B[-1][1] > end: B.pop()
    sm = difflib.SequenceMatcher(None, [x[0] for x in A], [x[0] for x in B], autojunk=False)
    diff = [(A[i:j], B[k:l]) for o, i, j, k, l in sm.get_opcodes() if o != "equal"]
    diff = [(x, y) for x, y in diff if "".join(t for t, _ in x) != "".join(t for t, _ in y)]
    wrong = sum(max(len(x), len(y)) for x, y in diff); most = max(1, round(.015 * len(A)))
    say("transcript against script", wrong <= most, f"{len(A) - wrong} of {len(A)} words heard" + ("; " + "; ".join(f"{at((x or y)[0][1] * FPS)} script {' '.join(t for t, _ in x) or '-'}, heard {' '.join(t for t, _ in y) or '-'}" for x, y in diff[:5]) if diff else ""))
    off = sorted(abs(A[m.a + i][1] - B[m.b + i][1]) for m in sm.get_matching_blocks() for i in range(m.size))
    if off: say("captions in step with the voice", off[int(len(off) * .9)] < .2, f"9 in 10 words within {off[int(len(off) * .9)]:.2f} s")


def c_phone(video, draft):
    if draft: return say("phone copy", None, "a draft needs none")
    p = video if video.stem.endswith("-phone") else video.with_name(video.stem + "-phone.mp4")
    if not p.exists(): return say("phone copy", False, f"{p.name} is not there, run phone.sh")
    s = p.stat().st_size; same = True
    if p != video: a, b = probe(video)[0], probe(p)[0]; same = (a["width"], a["nb_frames"]) == (b["width"], b["nb_frames"])
    say("phone copy", s < PHONE_MAX and same, f"{s / 1e6:.1f} MB, under 28" + ("" if same else ", BUT NOT THE SAME FILM: other size or length") + ("" if p == video else ", the same size and length as the film" if same else ""))


def main():
    q = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    q.add_argument("video", type=Path); q.add_argument("--script", type=Path); q.add_argument("--words", type=Path); q.add_argument("--speed", type=float); q.add_argument("--only", default="")
    o = q.parse_args(); video = o.video.resolve(); home = video.parent.parent
    script, words = o.script or home / "script.md", o.words or home / "voice/words.json"
    voice = words.exists()
    if not voice: words = home / "film/src/words.json"  # captions only: the times guessed from the script
    for f in (video, script, words):
        if not f.exists(): sys.exit(f"{f} is not there")
    S, W = Script(script), json.loads(words.read_text())
    v, a, fmt = probe(video); dur = float(v["duration"]); draft = v["width"] < 1080
    if o.only:
        global say; full = say
        say = lambda name, good, text: full(name, good, text) if o.only in name else None
    with concurrent.futures.ThreadPoolExecutor(6) as pool:
        n = int(v["nb_frames"]); jobs = {k: pool.submit(*x) for k, x in dict(f=(small, video), px=(band, video), txt=(read, video, n), H=(listen, video) if a and voice else (lambda: None,), L=(loud, video) if a else (lambda: (-99, 0),)).items()}
        H = jobs["H"].result(); speed = o.speed or guess(W, H or [], dur)
        print(f"{video.name}: {dur:.1f} s, speed {speed:g}", flush=True)
        f = jobs["f"].result(); c_file(v, a, fmt, len(f), draft)
        I, peak = jobs["L"].result()
        if not voice: say("loudness", peak < -1, f"{I:.1f} LUFS, only effects, peak {peak:.1f} dB (under -1)")
        else: say("loudness", abs(I + 14) <= 1 and peak < -1, f"{I:.1f} LUFS (-14, one either way), peak {peak:.1f} dB (under -1)")
        c_picture(f); txt = jobs["txt"].result()
        if txt is None: say("title, captions and labels in their places", None, "needs a Mac with Xcode's command line tools (xcode-select --install). Look yourself: film/tools/areas.sh draws the covered areas in red")
        else: c_title(S.title, txt, n); c_captions(txt, W, speed, jobs["px"].result(), v["width"] / 1080, n); c_labels(txt, S, W, n)
        c_end(S, W, speed, n, txt); c_words(S, W, H, speed, voice); c_phone(video, draft)
    bad, left = rows.count(False), rows.count(None); print((f"FAIL, {bad} to look at" if bad else "all ok") + (f", {left} not checked" if left else "")); sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
