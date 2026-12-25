"""Original mono score, water, voice and contact sounds for Red Island."""
from pathlib import Path
import wave

import numpy as np
from scipy.signal import butter, sosfilt

RATE = 22050
OUT = Path(__file__).resolve().parents[2] / "assets" / "audio"
TAU = np.pi * 2
RNG = np.random.default_rng(1307)


def time(seconds):
    return np.arange(round(seconds * RATE)) / RATE


def envelope(t, attack, release):
    return np.minimum(t / attack, 1) * np.minimum((t[-1] - t) / release, 1)


def noise(t, low, high):
    filt = butter(2, [low, high], btype="bandpass", fs=RATE, output="sos")
    signal = sosfilt(filt, RNG.standard_normal(t.size))
    return signal / np.std(signal)


def layer(track, start, source):
    offset = round(start * RATE)
    portion = track[offset:offset + source.size]
    portion += source[:portion.size]


def write(name, track, peak):
    track = track * peak / np.max(np.abs(track))
    assert np.all(np.isfinite(track)) and peak < 1
    with wave.open(str(OUT / (name + ".wav")), "wb") as output:
        output.setparams((1, 2, RATE, 0, "NONE", "mono"))
        output.writeframes(np.round(track * 32767).astype("<i2").tobytes())
    print(f"{name:14s} {track.size / RATE:6.2f}s {20 * np.log10(np.std(track)):6.1f} dB RMS")


def string(note, bloom):
    # Two slightly detuned strings, the second sounding a little behind the first.
    t = time(3.4 if bloom else 2.0)
    phase = TAU * (146.832 * 2 ** (note / 12)) * t
    tone = np.sin(phase) + .49 * np.sin(phase * 1.004 - .34)
    tone += (.25 * np.sin(phase * 2.001) + .1 * np.sin(phase * 3.002)) * np.exp(-3 * t)
    return tone * np.exp(-t * (1.15 if bloom else 2.7)) * envelope(t, .32 if bloom else .007, .4)


def score(name, tempo, phrases, drones):
    music = np.zeros_like(time(32 * tempo))
    for bar, bass in enumerate(drones):
        t = time(tempo * 7.75)
        phase = TAU * 146.832 * 2 ** (bass / 12) * t
        bed = .13 * np.sin(phase) + .08 * np.sin(phase * 1.5008)
        layer(music, (bar * 8 + .1) * tempo, bed * envelope(t, 1.4, 2.7))
        for beat, note in phrases[bar]:
            at = (bar * 8 + beat) * tempo
            texture = name == "undertow" or (name == "night" and beat < 1)
            size = RNG.uniform(.56, .79) * (1.35 if texture else 1)
            layer(music, at, size * string(note, texture))
    # Reflections across the courtyard. Leave a gap after the last phrase.
    dry = music.copy()
    for delay, level in [(.114, .15), (.293, .10), (.63, .07)]:
        layer(music, delay, dry * level)
    write(name, music * envelope(time(32 * tempo), .03, 1.3), .65)


def music():
    # A rising fifth and two-note answer, returning at night in a lower register.
    score("theme", .75, [
        [(0, 0), (.5, 7), (1.5, 12), (2, 10), (3.5, 7), (4, 5), (5.5, 7)],
        [(.5, 3), (1.75, 5), (2, 7), (3.5, 1.5), (4, 0), (6, -5)],
        [(0, 5), (.5, 12), (1.5, 17), (2, 15), (3.5, 12), (4.5, 10), (5, 12)],
        [(.5, 7), (1.5, 5), (2, 3), (3, 1.5), (4.5, 0)]], [-12, -9, -7, -12])
    score("night", .89, [
        [(0, -5), (1, 7), (2.5, 12), (4, 10), (6, 7)],
        [(0, 0), (2, 5), (3.5, 3), (4, 1.5), (5, 0)],
        [(.5, 5), (3, 12), (4.5, 15), (6, 10)],
        [(0, 7), (1, 5), (2.5, 1.5), (4, 0)]], [-12, -9, -7, -12])
    score("undertow", .72, [
        [(0, 12), (2.5, 7), (5, 1.5)],
        [(1, 0), (3, 10), (4.5, 7)],
        [(0, 5), (2, 12), (5, 15)],
        [(0, 7), (3, 1.5)]], [-12, -5, -7, -10.5])


def steps():
    for surface, pitch, high, body in [
            ("sand", 125, 2200, .15), ("rug", 95, 800, .18),
            ("stone", 215, 1450, .35), ("wood_step", 153, 1050, .54)]:
        for i in range(3):
            t = time(RNG.uniform(.089, .128))
            phase = TAU * pitch * RNG.uniform(.95, 1.05) * t
            landing = body * np.sin(phase) * np.exp(-40 * t)
            scuff = noise(t, 145, high) * (.06 + .1 * np.exp(-((t - .049) / .02) ** 2))
            foot = (landing + scuff) * np.exp(-17 * t) * envelope(t, .011, .04)
            write(surface + (f"_{i}" if i else ""), foot, .24)


def voices():
    for i, vowel in enumerate([410, 580, 690, 490, 790, 620]):
        t = time([.092, .108, .085, .102, .115, .09][i])
        arc = np.maximum(0, np.sin(np.pi * t / t[-1]))
        pitch = 177 + 8 * (i % 3) + (16 if i % 2 else -11) * arc
        phase = TAU * np.cumsum(pitch) / RATE
        # A quiet nasal onset opening into an oo, oh or ah vowel.
        mouth = arc ** 2
        hum = .65 * np.sin(phase) + .24 * np.sin(phase * 2)
        for h in range(2, 7):
            hum += .37 * mouth * np.sin(h * phase) * np.exp(-((h * pitch - vowel) / 204) ** 2)
        write(f"voice_{i}", hum * arc ** 1.4, .39)


def sea():
    t = time(1.43)
    phase = TAU * np.cumsum(338 + 43 * np.sin(t * 4.1) + 3 * np.sin(t * 27)) / RATE
    cry = (np.sin(phase) + .34 * np.sin(2 * phase) + .08 * noise(t, 440, 1370))
    cry *= envelope(t, .34, .93)
    write("cry", cry, .49)
    t = time(2.45)
    collapse = noise(t, 65, 540) * np.exp(-((t - .72) / .54) ** 2)
    for start, pitch in [(0, 125), (.16, 174), (.23, 101), (.56, 78)]:
        u = time(.54)
        timber = 3 * np.sin(TAU * pitch * u) + noise(u, 235, 1850)
        layer(collapse, start, timber * envelope(u, .009, .24) * np.exp(-10 * u))
    write("collapse", collapse * envelope(t, .01, .7), .78)
    t = time(26)
    water = .2 * noise(t, 68, 152) * (.63 + .28 * np.sin(t * 1.17))
    for start in [.18, 1.47, 3.4, 6.1, 8.3, 10.4, 14, 18.7, 19.9, 21.65]:
        u = time(RNG.uniform(1.15, 2.45))
        layer(water, start, noise(u, 130, 560) * .34 * envelope(u, .71, 1))
    for start in [2.1, 6.7, 12.6, 18.7, 22.6]:
        u = time(RNG.uniform(.76, 1.34))
        layer(water, start, .23 * noise(u, 640, 1680) * envelope(u, .44, .52))
    layer(water, 9, .20 * cry)
    layer(water, 16, .14 * cry[::-1])
    write("deep_water", water * envelope(t, .68, 3.8), .68)


if __name__ == "__main__":
    music()
    steps()
    voices()
    sea()
