"""Original score and foley for The Red Island, synthesised with NumPy. No samples or recordings.

Everything grows from one figure: three low notes, the same as three tugs on a rope. It opens the
title before anybody knows what it means. The last phrase answers it, and is withheld until somebody
comes up. There are no sung melodies: reed, plucked strings and hand drum only.
"""
import subprocess, tempfile, wave
from pathlib import Path
import numpy as np
from pixels import ROOT

R = 22050
OUT = ROOT / "assets/audio"
rng = np.random.default_rng(410271)
D3 = 146.83
CENTS = {-3: -500, -2: -400, -1: -200, 0: 0, 1: 200, 2: 300, 3: 500, 4: 700, 5: 800, 6: 1000, 7: 1200, 8: 1400, 9: 1500}

TUGS = [(0, 1), (0, 1), (0, 2)]
A = [(0, 1), (0, 1), (0, 1), (2, 1), (4, 2), (3, 1), (2, 1)]
B = [(3, 1), (3, 1), (3, 1), (5, 1), (4, 1.5), (2, .5), (1, 2)]
END = [(4, 1), (4, 1), (4, 1), (2, 1), (1, 1), (0, 5)]


def hz(degree, octave=0):
    return D3 * 2 ** (CENTS[degree] / 1200 + octave)


def t(sec): return np.arange(int(R * sec)) / R


def env(n, a, r):
    e = np.ones(n); a, r = min(int(a * R), n // 2), min(int(r * R), n // 2)
    e[:a] = np.sin(np.linspace(0, np.pi / 2, a)) ** 2; e[n - r:] = np.cos(np.linspace(0, np.pi / 2, r)) ** 2
    return e


def lowpass(x, fc, poles=1):
    f = np.fft.rfftfreq(len(x), 1 / R)
    return np.fft.irfft(np.fft.rfft(x) / np.sqrt(1 + (f / fc) ** (2 * poles)), len(x))


def highpass(x, fc):
    f = np.fft.rfftfreq(len(x), 1 / R)
    return np.fft.irfft(np.fft.rfft(x) * (f / fc) / np.sqrt(1 + (f / fc) ** 2), len(x))


def reverb(x, sec=2.0, wet=.3, dark=2600):
    n = int(R * sec); ir = rng.normal(size=n) * np.exp(-np.linspace(0, 6.5, n)); ir[: int(.012 * R)] = 0
    ir = lowpass(ir, dark); ir /= np.sqrt(np.sum(ir ** 2))
    size = len(x) + n
    y = np.fft.irfft(np.fft.rfft(x, size) * np.fft.rfft(ir, size), size)
    y[: len(x)] = y[: len(x)] * wet + x * (1 - wet * .5)
    return y


def add(buf, x, at, gain=1.0):
    i = int(at * R)
    if i >= len(buf): return
    n = min(len(x), len(buf) - i); buf[i:i + n] += x[:n] * gain


def pluck(f, sec=2.2, bright=.5):
    """Karplus-Strong double course, struck near the bridge like an oud."""
    n = int(R * sec); out = np.zeros(n)
    for detune, delay in ((1, 0), (1.0032, .009)):
        p = R / (f * detune); size = int(p)
        line = lowpass(rng.uniform(-1, 1, size), 900 + 3400 * bright); line -= line.mean()
        y = np.zeros(n); y[:size] = line
        frac = p - size
        # Work a period at a time; interpolation keeps quarter-tones in tune.
        for s in range(size, n, size):
            e = min(n, s + size); idx = np.arange(s, e) - size
            a = y[idx]; b = y[np.maximum(idx - 1, 0)]; c = y[np.maximum(idx - 2, 0)]
            m = .5 + frac * .5
            y[s:e] = .9965 * (a * (1 - m) + b * m * .72 + c * m * .28)
        d = int(delay * R); out[d:] += y[: n - d]
    out *= np.exp(-t(sec) * 1.1); out *= env(n, .002, .2)
    return out / (np.max(np.abs(out)) + 1e-9)


VOWEL = {"u": ((320, 90, 1.), (800, 110, .28), (2300, 200, .04)), "a": ((650, 110, 1.), (1080, 130, .55), (2500, 220, .10)), "i": ((300, 80, 1.), (2150, 180, .22), (2900, 240, .09))}


def sing(notes, beat, octave=0, vowel="u", breath=.02, vib=.011, size=1.0):
    """A closed-mouth voice: one gliding glottal source shaped by vowel resonances."""
    total = sum(b for _, b in notes) * beat; n = int(total * R)
    pitch, amp, i = np.zeros(n), np.zeros(n), 0
    for d, b in notes:
        m = min(int(b * beat * R), n - i); pitch[i:i + m] = np.log2(hz(d, octave)); e = env(m, .07, .12)
        amp[i:i + m] = .35 + .65 * e if b < 1 else .25 + .75 * e; i += m
    pitch[i:] = pitch[i - 1]; amp[i:] = 0
    k = int(.085 * R); pitch = np.convolve(np.pad(pitch, (k, k), "edge"), np.hanning(k) / np.hanning(k).sum(), "same")[k:-k]
    x = np.arange(n) / R
    drift = lowpass(rng.normal(size=n), 3); drift /= np.max(np.abs(drift)) + 1e-9
    f = 2 ** pitch * (1 + vib * np.sin(2 * np.pi * (5.1 * x + .3 * np.sin(x))) * np.clip(x * .9, 0, 1) + .006 * drift)
    ph = 2 * np.pi * np.cumsum(f) / R
    y = np.zeros(n); formants = VOWEL[vowel]
    for h in range(1, 26):
        fh = f * h; g = sum(a / (1 + ((fh - c * size) / w) ** 2) for c, w, a in formants) + .015
        y += np.sin(ph * h) * g / h ** .75 * (fh < R * .45)
    air = lowpass(highpass(rng.normal(size=n), 500), 2600) * breath
    y = (y + air) * amp * env(n, .05, .3)
    return y / (np.max(np.abs(y)) + 1e-9)


def reed(notes, beat, octave=1, air=.10):
    """An end-blown reed: a round tone with breath in it, leaning into each note."""
    total = sum(b for _, b in notes) * beat; n = int(total * R); x = np.arange(n) / R
    p = np.concatenate([np.full(int(b * beat * R), np.log2(hz(d, octave))) for d, b in notes]); p = np.pad(p, (0, max(0, n - len(p))), "edge")[:n]
    k = int(.045 * R); p = np.convolve(np.pad(p, (k, k), "edge"), np.hanning(k) / np.hanning(k).sum(), "same")[k:-k]
    a = np.concatenate([.15 + .85 * env(int(b * beat * R), .09, .16) for _, b in notes]); a = np.pad(a, (0, max(0, n - len(a))))[:n]
    bend = -.012 * np.exp(-np.mod(x, beat) * 14); f = 2 ** (p + bend) * (1 + .006 * np.sin(2 * np.pi * 4.6 * x) * np.clip(x - .4, 0, 1))
    ph = 2 * np.pi * np.cumsum(f) / R; y = np.sin(ph) + .34 * np.sin(2 * ph + .4) + .10 * np.sin(3 * ph) + .04 * np.sin(4 * ph)
    y += highpass(lowpass(rng.normal(size=n), 3600), 700) * air * 3
    y = y * a * env(n, .05, .3); return y / (np.max(np.abs(y)) + 1e-9)


def drone(sec, octave=-1, voices=6):
    """Low strings held so long that they start to beat against each other."""
    x = t(sec); y = np.zeros(len(x))
    for v in range(voices):
        f = hz(0 if v % 3 else 4, octave - (v % 3 == 1)) * (1 + .0016 * (v - voices / 2))
        y += sum(np.sin(2 * np.pi * f * h * x + v * h) / h ** 1.7 for h in range(1, 7)) * (.6 + .4 * np.sin(2 * np.pi * (.05 + .013 * v) * x + v)) / voices
    return y * env(len(x), 2, 2)


def drum(low=78, sec=.7, snap=.2):
    x = t(sec); f = low * (1 + .9 * np.exp(-x * 38))
    return (np.sin(2 * np.pi * np.cumsum(f) / R) * np.exp(-x * 8) + lowpass(rng.normal(size=len(x)), 1800) * np.exp(-x * 60) * snap)


def clap():
    x = t(.16); n = highpass(rng.normal(size=len(x)), 900) * np.exp(-x * 48); return lowpass(n, 4200) * .5


def line_of(buf, notes, beat, at, fn, gain):
    for d, b in notes:
        add(buf, fn(d, b), at, gain * rng.uniform(.82, 1)); at += b * beat
    return at


def sea(sec, bright=700, rate=.11):
    x = t(sec); n = rng.normal(size=len(x)); a = lowpass(n, bright); swell = (.5 + .5 * np.sin(2 * np.pi * rate * x)) ** 2 * .8 + .2
    return a / np.std(a) * .1 * swell


def loudness(x, db, peak=.88):
    x = x - np.mean(x); r = np.sqrt(np.mean(x ** 2)) + 1e-9; x = x * (10 ** (db / 20) / r); m = np.max(np.abs(x))
    if m > peak: x = np.tanh(x / m * 1.4) / np.tanh(1.4) * peak
    return x


def save(name, x, db, ogg=False):
    if WANT and name not in WANT: return
    x = loudness(x, db); pcm = (np.clip(x, -1, 1) * 32767).astype("<i2").tobytes()
    path = OUT / f"{name}.wav"
    target = Path(tempfile.mkdtemp()) / "a.wav" if ogg else path
    with wave.open(str(target), "wb") as f: f.setparams((1, 2, R, 0, "NONE", "")); f.writeframes(pcm)
    if ogg: subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(target), "-c:a", "libvorbis", "-q:a", "3", "-fflags", "+bitexact", "-flags:a", "+bitexact", str(OUT / f"{name}.ogg")], check=True)
    print(f"{name:12} {len(x) / R:5.1f}s rms {20 * np.log10(np.sqrt(np.mean(x ** 2))):6.1f} peak {np.max(np.abs(x)):.2f}")


WANT = set()


def low(d, n): return pluck(hz(d, -1), 4, .22)


def music():
    beat = .62; p = lambda d, n: pluck(hz(d), max(1.6, n * beat + 1.2), .42)
    # Land: one plucked string with long rests, so the sea is most of it.
    b = np.zeros(int(66 * R)); at = 1.5
    for phrase, gap in ((A, 5.5), ([(4, 1), (3, 1), (2, 1), (1, 3)], 6), (B, 6.5), ([(-1, 1), (0, 1), (2, 1), (0, 4)], 0)):
        at = line_of(b, phrase, beat * 1.15, at, p, .8) + gap
    for s in (1.5, 13.4, 24, 38, 50): add(b, low(0, 1), s, .5)
    save("land", reverb(b, 2.2, .32), -23, True)
    # Night: the three notes far down, and a reed a long way off that never gets past the first phrase.
    b = np.zeros(int(56 * R)); line_of(b, TUGS, 1.1, 2, low, .9); line_of(b, [(0, 1), (0, 1), (-1, 3)], 1.1, 17, low, .8); line_of(b, TUGS, 1.1, 40, low, .7)
    add(b, reed(A[:5], .9, 1, .2) * .13, 26); b += drone(56, -1, 4)[: len(b)] * .10
    save("nightfall", reverb(b, 3, .45, 1700), -26, True)
    # The deep: no strings, no drum. The same tune at a quarter of its speed.
    b = drone(60, -1, 6) * .6; add(b, reed(A, 2.1, 0, .12) * .30, 9); add(b, reed(B, 2.1, 0, .12) * .24, 34)
    b += sea(60, 220, .05)[: len(b)] * .5
    save("deep", reverb(b, 4.5, .6, 1200), -23, True)
    # Dreams: the day tune played on glass, upside down, with one beat missing from every bar.
    b = np.zeros(int(64 * R)); bell = lambda d, n: sum(np.sin(2 * np.pi * hz(d, 1) * k * t(3.4)) * np.exp(-t(3.4) * (1.1 + k * .7)) * g for k, g in ((1, 1), (2.76, .34), (5.4, .10))) * env(int(3.4 * R), .012, .4)
    flip = lambda ph: [(max(-1, 4 - d), n * (.75 if i % 3 == 2 else 1)) for i, (d, n) in enumerate(ph)]
    at = 2
    for ph, gap in ((flip(A), 5), (flip(B), 7), (flip(A[:4]), 6), (flip(B[2:]), 0)): at = line_of(b, ph, .86, at, bell, .34) + gap
    for s in (.5, 9, 21, 33, 45, 55): add(b, low(int(rng.integers(0, 5)), 1), s, .34)
    b += drone(64, -1, 5)[: len(b)] * .16 * (1 + .25 * np.sin(2 * np.pi * .21 * t(64)))
    save("dream", reverb(b, 4.2, .55, 2400), -24, True)
    # Dread: two low strings a quarter-tone apart, closing.
    x = t(24); b = drone(24, -1, 4); b += np.sin(2 * np.pi * np.cumsum(np.linspace(hz(0, -1) * 1.03, hz(0, -1) * 1.004, len(x))) / R) * .4 * np.linspace(.2, 1, len(x)); save("dread", reverb(b * env(len(b), 3, 4), 3, .4, 900), -24, True)
    # Title: open sea. Three low notes. A very long wait. Then the tune, once, unfinished.
    b = sea(52, 900, .09) * .62
    line_of(b, TUGS, .95, 3, low, .8); line_of(b, TUGS, .95, 14, low, .55); add(b, reed(A, .95, 1, .16) * .30, 20); line_of(b, B, .95, 30, p, .42); line_of(b, TUGS, .95, 42, low, .7)
    save("title", reverb(b, 3, .38, 2200), -22, True)
    # The ending: three notes, answered, and the last phrase at last.
    b = np.zeros(int(58 * R)); at = 1.5; q = .78
    for k, ph in enumerate((A, B, A, B, END)):
        line_of(b, ph, q, at, lambda d, n: pluck(hz(d), 2.6, .4), .45); line_of(b, [(d, n) for d, n in ph if n >= 1], q, at, lambda d, n: pluck(hz(d, -1), 3, .2), .25)
        if k: add(b, reed(ph, q, 1, .12) * (.16 + .06 * k), at)
        if k > 1: add(b, reed(ph, q, 0, .10) * .16, at)
        at += sum(n for _, n in ph) * q + .35
    add(b, drone(40, -1, 6), 12, .22)
    for s in np.arange(15, 37, q * 2): add(b, drum(74), s, .3); add(b, clap(), s + q, .14)
    b *= env(len(b), .5, 6); save("homeward", reverb(b, 3.2, .36, 2600), -20, True)
    # A held breath: hand drum and string for thirty seconds, slowing down and going dark.
    b = np.zeros(int(30 * R)); at = .3; k = 0
    while at < 28.5:
        gap = .56 + .012 * max(0, at - 14); add(b, drum(80 if k % 2 else 66, .5), at, .5 if k % 4 == 0 else .26); add(b, clap(), at + gap / 2, .10 if k % 2 else .04)
        if at < 21: add(b, pluck(hz((0, 0, 0, 2, 4, 3, 2, 3, 3, 3, 5, 4, 2, 1)[k % 14]), 1.4, .4), at, .5)
        at += gap; k += 1
    b = lowpass(b, 1700) * np.concatenate([np.ones(int(20 * R)), np.linspace(1, .45, int(10 * R))]); save("breath", reverb(b, 1.6, .3, 900), -21, True)


def foley():
    # Juma's own version of the tune, on whatever he has: breath through his teeth.
    save("tune_a", reverb(reed(A, .5, 1, .5), 1.2, .25), -22); save("tune_b", reverb(reed(B, .5, 1, .5), 1.2, .25), -22)
    save("tune_end", reverb(reed(END, .56, 1, .4), 1.8, .3), -22); save("whistle", reverb(reed(A, .7, 2, .12), 2.8, .55, 2000), -25)
    b = np.zeros(int(4 * R)); line_of(b, TUGS, .8, 0, low, 1); save("three", reverb(b, 2, .3), -19)
    b = np.zeros(int(.8 * R)); add(b, drum(70, .7, .35), 0); add(b, clap(), 0, .3); save("haul_drum", reverb(b, .8, .2), -17)
    # Someone calling the end of a name across a great deal of water.
    call = np.zeros(int(6 * R)); add(call, sing([(3, .9), (4, .5)], 1, 0, "a", .1, .02), .3); add(call, sing([(4, .3), (3, 1.5)], 1, 0, "i", .12, .025), 1.7); add(call, sing([(2, 1.6)], 1, 0, "a", .12, .02), 4, .4)
    save("calling", reverb(highpass(lowpass(call, 1100), 260), 4, .72, 1100), -25)
    x = t(.42); thud = np.sin(2 * np.pi * np.cumsum(62 * (1 + np.exp(-x * 30))) / R) * np.exp(-x * 13); fibre = highpass(rng.normal(size=len(x)), 1400) * np.exp(-x * 22) * (.5 + .5 * np.sin(2 * np.pi * 46 * x)); save("tug", thud + fibre * .28, -17)
    x = t(.9); f = 190 + 60 * np.sin(2 * np.pi * 1.3 * x) + 30 * lowpass(rng.normal(size=len(x)), 9) * 9; gate = (np.sin(2 * np.pi * np.cumsum(f * .18) / R) > .72) * 1.; save("creak", lowpass(gate * np.sin(2 * np.pi * np.cumsum(f * 3) / R), 1500) * env(len(x), .1, .35), -26)
    x = t(1.1); save("splash", (lowpass(rng.normal(size=len(x)), 2600) * np.exp(-x * 4.5) + lowpass(rng.normal(size=len(x)), 420) * np.exp(-x * 3) * 1.6) * env(len(x), .008, .3), -19)
    b = np.zeros(int(1.0 * R))
    for s in np.sort(rng.uniform(0, .75, 9)): y = t(.09); add(b, np.sin(2 * np.pi * np.cumsum(rng.uniform(300, 700) * (1 + y * 9)) / R) * np.sin(np.pi * y / .09), s, rng.uniform(.3, 1))
    save("bubbles", lowpass(b, 1600), -25)
    x = t(.3); save("prise", (highpass(rng.normal(size=len(x)), 700) * np.exp(-x * 34) + np.sin(2 * np.pi * 240 * x) * np.exp(-x * 26) * .7), -20)
    b = np.zeros(int(2.8 * R))
    for d, s in ((7, 0), (9, .14), (11 - 7, .3)): b[: len(t(2.4))] += 0; add(b, np.sin(2 * np.pi * hz(min(d, 9), 2) * t(2.4)) * np.exp(-t(2.4) * 2.1) + .3 * np.sin(2 * np.pi * hz(min(d, 9), 3) * 1.003 * t(2.4)) * np.exp(-t(2.4) * 4), s, .5)
    save("pearl", reverb(b, 2.5, .5, 4200), -24)
    b = np.zeros(int(1.0 * R)); add(b, drum(52, .4, 0), 0); add(b, drum(47, .4, 0), .24, .7); save("heart", lowpass(b, 160), -19)
    x = t(.5); save("crack", highpass(rng.normal(size=len(x)), 500) * np.exp(-x * 30) + np.sin(2 * np.pi * 130 * x) * np.exp(-x * 19), -18)
    x = t(3.2); save("slack", lowpass(rng.normal(size=len(x)), 300) * np.exp(-x * 1.3) * .5 + np.sin(2 * np.pi * np.cumsum(98 * np.exp(-x * .5)) / R) * np.exp(-x * 1.5), -20)
    b = np.zeros(int(2.4 * R)); [add(b, drum(150, .25, .6), s, 1) for s in (.1, .42, .7)]; save("knock", lowpass(b, 900), -22)
    for surface, n, low_cut, high_cut, thump, f0 in (("sand", .20, 350, 2300, .10, 0), ("rug", .16, 90, 620, .5, 74), ("stone", .11, 420, 2100, .35, 128), ("wood_step", .17, 150, 900, .9, 104)):
        for i in range(3):
            # Heel, then the ball of the foot: two soft contacts, never one click.
            x = t(n); grain = highpass(lowpass(rng.normal(size=len(x)), high_cut, 2), low_cut); grain /= np.std(grain)
            shape = np.exp(-((x - .022) / .014) ** 2) + .7 * np.exp(-((x - rng.uniform(.075, .10) * n / .2) / .026) ** 2)
            foot = grain * shape * .5 + (np.sin(2 * np.pi * f0 * rng.uniform(.94, 1.06) * x) * np.exp(-x * 34) * thump if f0 else 0)
            if surface == "sand": foot *= .6 + .4 * np.abs(lowpass(rng.normal(size=len(x)), 90) * 8).clip(0, 1)
            save(surface + (f"_{i}" if i else ""), foot * env(len(x), .006, .05), -27)
    for i, (vowel, a, b, n) in enumerate((("u", 1, -1, .13), ("a", 0, -2, .12), ("i", 2, 0, .10), ("a", 1, 1, .11), ("u", 0, 2, .14), ("a", 2, -1, .12))):
        x = t(n); f = 128 * 2 ** ((a + (b - a) * x / n) / 12) * (1 + .012 * lowpass(rng.normal(size=len(x)), 14) * 14); ph = 2 * np.pi * np.cumsum(f) / R
        opening = np.sin(np.pi * np.clip(x / n, 0, 1)) ** .8; y = np.zeros(len(x))
        for h in range(1, 22):
            fh = 128 * h; y += np.sin(ph * h + h * .3) * (sum(g / (1 + ((fh - c) / w) ** 2) for c, w, g in VOWEL[vowel]) + .01) / h ** .55
        y += highpass(lowpass(rng.normal(size=len(x)), 3200), 900) * .05
        save(f"voice_{i}", lowpass(y, 2400) * opening * env(len(x), .012, .04), -20)
    save("under", reverb(sea(16, 180, .1) + drone(16, -1, 3)[: int(16 * R)] * .05, 1, .2, 500), -24, True)


if __name__ == "__main__":
    import sys
    WANT.update(sys.argv[1:]); music(); foley()
