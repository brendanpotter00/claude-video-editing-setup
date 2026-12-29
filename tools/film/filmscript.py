#!/usr/bin/env python3
"""Reads script.md, for voice.py, check.py and the film's stand-in timing. The format is in README.md.
  tools/film/filmscript.py P/script.md                            what it finds, and how long the film will be
  tools/film/filmscript.py P/script.md --standin words.json     word times guessed from the text, until the voice is there"""
import json, re, sys
from pathlib import Path

WPM = 190  # the narrator, pauses included, as recorded


def norm(s):
    return re.sub(r"[^a-z0-9]", "", s.lower().replace("’", "").replace("é", "e"))


def tokens(s):
    return [t for t in (norm(w) for w in re.split(r"[\s\-–—/]+", s)) if t]


SMALL = "zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen".split()
TENS = "twenty thirty forty fifty sixty seventy eighty ninety".split()


def number(n):
    if n < 20: return SMALL[n]
    if n < 100: return TENS[n // 10 - 2] + (" " + SMALL[n % 10] if n % 10 else "")
    if n < 1000: return SMALL[n // 100] + " hundred" + (" " + number(n % 100) if n % 100 else "")
    if n < 10 ** 6: return number(n // 1000) + " thousand" + (" " + number(n % 1000) if n % 1000 else "")
    return " ".join(SMALL[int(c)] for c in str(n))


def plain(s):
    """Words as bare letters, the way they sound: numbers in words, British and American spelling made equal. For comparing what was heard with what was written."""
    s = re.sub(r"(?<=\d),(?=\d{3})", "", s).replace("%", " percent ").replace("°C", " degrees celsius ")
    s = re.sub(r"\d+\.\d+|\d+(?![\d]*[a-z])", lambda m: " " + (number(int(m[0])) if "." not in m[0] else number(int(m[0].split(".")[0])) + " point " + " ".join(SMALL[int(c)] for c in m[0].split(".")[1])) + " ", s)
    fix = lambda t: re.sub(r"^((?:centi|kilo|milli)?met|cent|lit)re(s?)$", r"\1er\2", re.sub(r"^(col|fav|neighb|flav|behavi|harb|vap)our", r"\1or", {"grey": "gray", "ok": "okay"}.get(t, t)))
    return [fix(t) for t in tokens(s)]


def cells(row):
    return [c.strip() for c in row.strip().strip("|").split("|")]


class Script:
    """title, follow, lines [{n, text, said, pause, last_why}], labels [str]"""

    def __init__(self, path):
        text = Path(path).read_text()
        head = lambda k: (re.search(rf"^{k}:[ \t]*(.+?)[ \t]*$", text, re.M | re.I) or [None, ""])[1].strip()
        self.title, self.follow = head("Title on screen"), head("Follow line")
        self.say = {k.strip().lower(): v.strip() for k, v in re.findall(r"^Say:\s*(.+?)\s*=\s*(.+?)\s*$", text, re.M)}
        self.lines, self.labels = self._lines(text), self._labels(text)
        why = [x["n"] for x in self.lines if x["last_why"]]
        if len(why) > 1:
            sys.exit(f"[last why] stands on {len(why)} lines, it belongs on one")
        self.last_why = why[0] if why else None

    def _lines(self, text):
        runs, run = [], []
        for row in text.splitlines():
            m = re.match(r"\s{0,3}(\d+)\.\s+(.+?)\s*$", row)
            if m and int(m[1]) == len(run) + 1:
                run.append(m[2])
            elif row.strip() and not m or m:
                runs.append(run)
                run = [m[2]] if m and int(m[1]) == 1 else []
        runs.append(run)
        f = tokens(self.follow)
        # the spoken lines are the list that ends on the follow line; other numbered lists may stand in the file
        run = next((r for r in runs if r and f and tokens(re.sub(r"\[.*?\]", "", r[-1])) == f), [])
        out = []
        for i, t in enumerate(run):
            why, pause = bool(re.search(r"\[last why\]", t, re.I)), re.match(r"\[([\d.]+)\]", t)
            t = " ".join(re.sub(r"\[.*?\]|\*\*", " ", t).split())
            out.append(dict(n=i + 1, text=t, said=self.spoken(t), pause=float(pause[1]) if pause else None, last_why=why))
        return out

    def _labels(self, text):
        out, col = [], None
        for row in text.splitlines():
            if not row.lstrip().startswith("|"):
                col = None
                continue
            c = cells(row)
            if col is None:
                col = next((i for i, x in enumerate(c) if x.lower().startswith("label")), -1)
            elif col >= 0 and len(c) > col and not re.fullmatch(r":?-*:?", c[col]):
                out += [y for y in (re.sub(r"\(.*?\)|\*\*|\"|“|”", "", x).strip() for x in re.split(r" / |;|, (?=[a-z]+ [a-z])", c[col])) if norm(y) and y.lower() not in ("the title", "title", "none") and not y.lower().startswith("on the ")]
        return out

    def spoken(self, t):
        """The line as the voice must say it: words with a Say: row are replaced."""
        return " ".join(re.sub(r"""^([("'“]*)(.*?)([.,;:!?)"'”]*)$""", lambda m: m[1] + self.say.get(m[2].lower(), m[2]) + m[3], w) for w in t.split())


def standin(lines):
    t, out = 0.12, []
    for x in lines:
        for w in x["text"].split():
            d = 0.09 + 0.042 * len(w)
            out.append(dict(w=w, s=round(t, 3), e=round(t + d, 3), l=x["n"]))
            t += d + (0.28 if w[-1] in ".?:" else 0.12 if w[-1] == "," else 0)
        t += 0.2
    return out


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    s = Script(sys.argv[1])
    if not s.lines:
        sys.exit("no spoken lines found: a numbered list 1. 2. 3. whose last line says the same as 'Follow line:'")
    if "--standin" in sys.argv:
        w = standin(s.lines)
        Path(sys.argv[sys.argv.index("--standin") + 1]).write_text(json.dumps(w, indent=0))
        print(f"stand-in timing: {len(w)} words, {w[-1]['e']:.1f} s as recorded")
        return
    n = sum(len(x["said"].split()) for x in s.lines)
    print("title: ", s.title or "MISSING"); print("follow:", s.follow or "MISSING")
    for x in s.lines:
        print(f"{x['n']:3}. {x['text']}" + ("   <- last why" if x["last_why"] else ""))
    print("labels:", s.labels)
    print(f"{n} words, about {n / WPM * 60 + 2:.0f} s as recorded, {(n / WPM * 60 + 2) / 1.25:.0f} s at 1.25. A minute at 1.25 holds about 205 words.")


if __name__ == "__main__":
    main()
