"""Original score and foley for The Red Island, synthesised with NumPy. No samples or recordings.

The melody is an invented hauling tune in a Bayati-like mode (its second degree sits between
E flat and E). Its last phrase is withheld until somebody comes up.
"""
import subprocess, tempfile, wave
from pathlib import Path
import numpy as np
from pixels import ROOT

R = 22050
OUT = ROOT / "assets/audio"
rng = np.random.default_rng(410271)
D3 = 146.83
CENTS = {-3: -500, -2: -400, -1: -200, 0: 0, 1: 150, 2: 300, 3: 500, 4: 700, 5: 800, 6: 1000, 7: 1200, 8: 1350, 9: 1500}

A = [(0, 1.5), (2, .5), (3, 1), (4, 2), (3, .5), (4, .5), (5, 1), (4, 3)]
B = [(6, 1), (5, .5), (4, .5), (3, 1), (4, 1), (3, .5), (2, .5), (1, 1), (2, 3)]
END = [(3, 1), (2, .75), (1, .75), (2, .5), (1, 1), (0, 5)]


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


def whistle(notes, beat, octave=2):
    total = sum(b for _, b in notes) * beat; n = int(total * R); p = np.concatenate([np.full(int(b * beat * R), np.log2(hz(d, octave))) for d, b in notes]); p = np.pad(p, (0, max(0, n - len(p))), "edge")[:n]
    k = int(.05 * R); p = np.convolve(np.pad(p, (k, k), "edge"), np.ones(k) / k, "same")[k:-k]
    a = np.concatenate([.3 + .7 * env(int(b * beat * R), .05, .09) for _, b in notes]); a = np.pad(a, (0, max(0, n - len(a))))[:n]
    x = np.arange(n) / R; f = 2 ** p * (1 + .008 * np.sin(2 * np.pi * 5.6 * x))
    return (np.sin(2 * np.pi * np.cumsum(f) / R) + lowpass(rng.normal(size=n), 3000) * .05) * a * env(n, .03, .2)


def drone(sec, octave=-1, voices=6):
    """The deep bass hum (al-nahma) that carries under a crew's song."""
    y = np.zeros(int(sec * R))
    for v in range(voices):
        s = sing([(0, sec)], 1.0, octave, "u", .03, .006, .92 + .03 * v); s *= .7 + .3 * np.sin(2 * np.pi * (.06 + .017 * v) * t(sec)[: len(s)] + v)
        add(y, s, 0, 1 / voices)
    return y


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


def music():
    beat = .62
    # Land: a lone oud wandering round the tune, never reaching its last phrase.
    b = np.zeros(int(58 * R)); p = lambda d, n: pluck(hz(d), max(1.6, n * beat + 1.2), .42)
    at = 1.0
    for phrase, gap in ((A[:4], 3.2), (B, 3.6), ([(-3, 1), (0, 1), (2, 1), (1, 3)], 2.8), (A, 3.2), ([(3, 1), (2, 1), (1, 1), (2, 4)], 0)):
        at = line_of(b, phrase, beat * 1.1, at, p, .8) + gap
    for s in np.arange(1, 50, 6.82): add(b, pluck(hz(0, -1), 4, .2), s, .55)
    save("land", reverb(b, 2.2, .32), -22, True)
    # Night: low strings, a distant whistle.
    b = np.zeros(int(52 * R)); at = 2.0; low = lambda d, n: pluck(hz(d, -1), 4, .25)
    for phrase, gap in (([(0, 2), (1, 2), (0, 4)], 4), ([(-1, 2), (0, 2), (2, 2), (1, 5)], 4), ([(0, 2), (3, 2), (2, 4)], 0)): at = line_of(b, phrase, beat * 1.3, at, low, .9) + gap
    add(b, whistle(A, .8, 1) * .16, 27, 1); b += drone(52, -1, 4)[: len(b)] * .16
    save("nightfall", reverb(b, 3, .45, 1700), -25, True)
    # The deep: the crew's drone with no oud, no drum, and the tune very slow above it.
    b = drone(60, -1, 7) * .8; add(b, sing(A, 1.5, 0, "u", .06) * .30, 8); add(b, sing(B, 1.5, 0, "u", .06) * .26, 31)
    b += sea(60, 220, .05)[: len(b)] * .5
    save("deep", reverb(b, 4.5, .6, 1300), -22, True)
    # Dread: two drones a quarter-tone apart.
    b = drone(24, -1, 5); y = sing([(1, 24)], 1, -1, "u", .05, .004); b[: len(y)] += y * .5 * np.linspace(0, 1, len(y)); save("dread", reverb(b * env(len(b), 3, 4), 3, .4, 900), -23, True)
    # Title: open sea, then one voice.
    b = sea(46, 900, .09) * .55; add(b, sing(A, .82, 0, "u", .04) * .6, 5); add(b, sing(B, .82, 0, "u", .04) * .55, 15.5); add(b, drone(38, -1, 5), 6, .22)
    for s, d in ((5, 0), (9.1, 4), (15.5, 2), (20, 1), (27, 0), (30.2, 2), (33.4, 1)): add(b, pluck(hz(d, -1), 4, .3), s, .22)
    save("title", reverb(b, 3, .38, 2200), -22, True)
    # The ending: the whole tune, finished, by everyone.
    b = np.zeros(int(50 * R)); at = 1.5; q = .74
    for k, ph in enumerate((A, B, A, END)):
        for v in range(1 + k * 2): add(b, sing(ph, q, -1 if v % 3 == 2 else 0, "a" if k > 1 and v % 2 else "u", .03, .012, 1 + .02 * v) * (.55 / (1 + .32 * k)), at + v * .02)
        line_of(b, ph, q, at, lambda d, n: pluck(hz(d), 2.4, .4), .28); at += sum(n for _, n in ph) * q + .5
    add(b, drone(38, -1, 7), 10, .4); b *= env(len(b), 1, 5)
    for s in np.arange(18, 40, q * 2): add(b, drum(74), s, .35); add(b, clap(), s + q, .22)
    save("homeward", reverb(b, 3.2, .36, 2600), -20, True)
    # The hauling song is also the breath: 30 seconds, thinning as it runs out.
    b = np.zeros(int(30 * R)); q = .56
    at = .4
    for ph in (A, B, A, B): add(b, sing(ph, q, 0, "a", .02, .012) * .6, at); at += sum(n for _, n in ph) * q + .1
    for i, s in enumerate(np.arange(.4, 29, q)): add(b, drum(80 if i % 2 else 66, .5), s, .42 if i % 4 == 0 else .22); add(b, clap(), s + q / 2, .13 if i % 2 else .05)
    b = lowpass(b, 1500) * np.concatenate([np.ones(int(20 * R)), np.linspace(1, .45, int(10 * R))]); save("breath", reverb(b, 1.6, .3, 900), -20, True)


def foley():
    save("tune_a", reverb(sing(A, .6, 0, "u", .03), 1.2, .25), -20); save("tune_b", reverb(sing(B, .6, 0, "u", .03), 1.2, .25), -20)
    save("tune_end", reverb(sing(END, .66, 0, "u", .03), 1.8, .3), -20); save("whistle", reverb(whistle(A, .62), 2.4, .5, 2000), -23)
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
    save("under", reverb(sea(16, 180, .1) + drone(16, -1, 3)[: int(16 * R)] * .05, 1, .2, 500), -24, True)


if __name__ == "__main__":
    import sys
    WANT.update(sys.argv[1:]); music(); foley()
