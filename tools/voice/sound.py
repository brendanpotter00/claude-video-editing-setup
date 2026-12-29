"""Small helpers for speech as a numpy array at 48 kHz: measuring, trimming, loudness, comparing words. No model in here."""
import re, subprocess, sys, tempfile
import numpy as np
import soundfile as sf
from scipy.signal import butter, resample_poly, sosfilt, sosfiltfilt

SR = 48000
LOUDNESS, CEILING = -16.0, -2.0  # LUFS and dBFS of a finished line


def words(s):
    return re.sub(r"[^a-z0-9' ]", " ", s.lower().replace("\u2019", "'")).split()


def wrong(want, got):
    """How many words differ."""
    a, b = words(want), words(got)
    d = list(range(len(b) + 1))
    for i, x in enumerate(a, 1):
        p, d = d, [i]
        for j, z in enumerate(b, 1):
            d.append(min(p[j] + 1, d[-1] + 1, p[j - 1] + (x != z)))
    return d[-1]


def levels(y, ms=10):
    n = SR * ms // 1000
    return 10 * np.log10((y[:len(y) // n * n].reshape(-1, n) ** 2).mean(1) + 1e-12)


def talking(y):
    """Start and end of the speech in seconds, and how long is spent talking (pauses of 0.25 s and up left out)."""
    r = levels(y)
    on = np.flatnonzero(r > np.percentile(r, 95) - 32)
    if not len(on):
        sys.exit("there is no speech in this sound")
    holes = np.diff(on) - 1
    return on[0] / 100, (on[-1] + 1) / 100, (on[-1] + 1 - on[0] - holes[holes >= 25].sum()) / 100


def speech_level(y):
    r = 10 ** (levels(y, 20) / 10)
    return 10 * np.log10(r[r > r.max() * 10 ** -2.5].mean())


def low_cut(y, hz=70):
    return sosfilt(butter(4, hz, "highpass", fs=SR, output="sos"), y)


def fade(y, start=0.01, end=0.01):
    a, b = int(start * SR), int(end * SR)
    y[:a] *= np.linspace(0, 1, a)
    y[-b:] *= np.linspace(1, 0, b)
    return y


def clean(y, lead=0.03, tail=0.12):
    """Low cut and trimmed ends, nothing else. Leaves room before the first sound and after the last."""
    y = low_cut(y)
    a, b, _ = talking(y)
    return fade(y[max(0, int((a - lead) * SR)):int((b + tail) * SR)].copy())


def loudness(y):
    with tempfile.NamedTemporaryFile(suffix=".wav") as f:
        sf.write(f.name, y, SR, subtype="FLOAT")
        p = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", f.name, "-af", "ebur128", "-f", "null", "-"], capture_output=True, text=True, check=True)
    return float(re.findall(r"I:\s+(-?[\d.]+) LUFS", p.stderr)[-1])


def limit(y, ceiling):
    """The gain falls over 5 ms before a peak and recovers over about 60 ms."""
    need = np.minimum(1, ceiling / np.maximum(np.abs(y), 1e-9))
    la = SR // 200
    held = np.lib.stride_tricks.sliding_window_view(np.pad(need, la, constant_values=1), 2 * la + 1).min(1)
    rel, g, out = np.exp(-1 / (0.06 * SR)), 1.0, np.empty_like(held)
    for i, h in enumerate(held):
        g = min(h, 1 - (1 - g) * rel)
        out[i] = g
    smooth = np.convolve(np.pad(out, la // 2, mode="edge"), np.ones(la) / la, "same")[la // 2:-(la // 2)][:len(y)]
    return y * np.minimum(smooth, need)


def finish(y):
    """One line, ready to use: trimmed with a little room, at LOUDNESS, peaks under CEILING."""
    y = clean(y, 0.15, 0.3)
    for _ in range(3):
        y = limit(y * 10 ** ((LOUDNESS - loudness(y)) / 20), 10 ** (CEILING / 20))
    return fade(y, 0.005, 0.005)


def pitch(y):
    """Pitch in Hz every 10 ms, voiced parts only."""
    y = resample_poly(y, 1, 3)  # 16 kHz
    y = sosfiltfilt(butter(4, 900, fs=16000, output="sos"), y)
    n, k0, k1, loud, out = 640, 16000 // 350, 16000 // 60, np.sqrt(np.mean(y ** 2)), []
    for i in range(0, len(y) - n - k1, 160):
        a = y[i:i + n]
        if np.sqrt(np.mean(a ** 2)) < loud * 0.35:
            continue
        s = y[i:i + n + k1]
        r = np.correlate(s, a, "valid")[k0:k1] / (np.sqrt(np.convolve(s ** 2, np.ones(n), "valid")[k0:k1] * (a ** 2).sum()) + 1e-12)
        top = r.max()
        if top < 0.8:
            continue
        j = next((g for g in range(1, len(r) - 1) if r[g] > top - 0.06 and r[g] >= r[g - 1] and r[g] >= r[g + 1]), int(r.argmax()))
        out.append(16000 / (k0 + j))
    f = np.array(out) if out else np.array([1.0])
    m = np.median(f)
    return np.where(f > 1.7 * m, f / 2, np.where(f < m / 1.7, f * 2, f))


def tone(y):
    """Average loudness in 16 bands from 150 Hz to 10 kHz, in dB around their mean: the colour of the voice."""
    n = 2048
    f = np.lib.stride_tricks.sliding_window_view(y, n)[::n // 2] * np.hanning(n)
    e = (f ** 2).sum(1)
    p = (np.abs(np.fft.rfft(f[e > e.max() * 0.01])) ** 2).mean(0)
    hz, edge = np.fft.rfftfreq(n, 1 / SR), np.geomspace(150, 10000, 17)
    b = np.array([10 * np.log10(p[(hz >= lo) & (hz < hi)].mean() + 1e-15) for lo, hi in zip(edge, edge[1:])])
    return b - b.mean()


def facts(y, text):
    """pitch in Hz, words a minute, words a second while talking, length."""
    a, b, talk = talking(y)
    n = len(words(text))
    return dict(pitch=float(np.median(pitch(y))), wpm=n / (b - a) * 60, pace=n / talk, secs=float(b - a))
