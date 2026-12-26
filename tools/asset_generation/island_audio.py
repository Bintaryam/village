"""Wordless sound for The Red Island: wind, television static, one low bed for each place and one
melody heard only at the end. No drums, no voices, no samples or recordings."""
import numpy as np
from score import R, OUT, t, env, lowpass, highpass, reverb, add, pluck, hz, rng, subprocess, tempfile, wave, Path


def write(name, x, peak=.8, ogg=False):
    x = x / (np.max(np.abs(x)) + 1e-9) * peak
    pcm = (x * 32767).astype("<i2").tobytes()
    target = OUT / (name + ".wav")
    if ogg:
        target = Path(tempfile.gettempdir()) / (name + ".wav")
    with wave.open(str(target), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes(pcm)
    if ogg:
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(target), "-q:a", "3", str(OUT / (name + ".ogg"))], check=True)


def loop(x, fade=1.5):
    """Folds the tail into the head so the seam cannot be heard."""
    n = int(fade * R); ramp = np.linspace(0, 1, n)
    head = x[:n] * ramp + x[-n:] * (1 - ramp)
    return np.concatenate([head, x[n:-n]])


def bed(freqs, sec=24.0, air=.15, shine=0.0, beat=.07):
    s = t(sec); x = np.zeros(len(s))
    for i, f in enumerate(freqs):
        # Whole cycles per loop keep every tone seamless.
        f = round(f * sec) / sec
        swell = .55 + .45 * np.sin(2 * np.pi * (i + 1) * s / sec + i * 1.7)
        x += np.sin(2 * np.pi * f * s + 0.6 * np.sin(2 * np.pi * round(beat * sec) / sec * s)) * swell / (i + 1)
    x += lowpass(rng.normal(size=len(s)), 420, 2) * air * (1 + np.sin(2 * np.pi * 2 * s / sec))
    if shine:
        f = round(1244 * sec) / sec
        x += np.sin(2 * np.pi * f * s) * shine * (.5 + .5 * np.sin(2 * np.pi * 3 * s / sec))
    return x


def main():
    s = t(14)
    gust = lowpass(rng.normal(size=len(s)), 700, 2) * (.55 + .45 * np.sin(2 * np.pi * s / 7) * np.sin(2 * np.pi * s / 3.5))
    write("wind", loop(gust), .5)
    hiss = highpass(rng.normal(size=len(t(6))), 1200)
    crackle = (rng.random(len(hiss)) > .9993) * rng.normal(size=len(hiss)) * 7
    write("static", loop((hiss + crackle) * (.85 + .15 * np.sin(2 * np.pi * 50 * t(6))), .3), .6)
    beds = {
        "sea": ([55, 82.4, 110.3, 164.6], .3, 0),
        "white": ([220, 221.4, 440.7], .02, .08),
        "majlis": ([49, 50.1, 98.6], .08, 0),
        "desert": ([65.4, 98, 130.4], .45, 0),
        "noon": ([146.8, 155.6, 311], .05, .12),
        "washing": ([87.3, 130.8, 174.2], .03, 0),
        "sky": ([73.4, 110, 220.6, 329.3], .1, .04),
        "stairs": ([41.2, 61.7, 123], .25, 0),
    }
    for name, (freqs, air, shine) in beds.items():
        write("bed_" + name, bed(freqs, air=air, shine=shine), .55, True)
    tune = np.zeros(int(34 * R)); at = 1.0
    phrase = [(0, 1), (0, 1), (0, 2), (2, 1), (4, 2), (3, 1), (2, 1), (3, 1), (5, 1), (4, 1.5), (2, .5), (1, 2), (4, 1), (4, 1), (2, 1), (1, 1), (0, 5)]
    for degree, beats in phrase:
        add(tune, pluck(hz(degree), 3.5, .35), at, .8)
        add(tune, pluck(hz(degree, -1), 4.0, .2), at + .02, .35)
        at += beats * 1.05
    write("home_tune", reverb(tune, 3.0, .4), .7, True)


if __name__ == "__main__":
    main()
