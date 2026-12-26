"""Second half of the wordless sound: more beds, distant things with no source, her, and him. No drums, no voices."""
import numpy as np
from island_audio import write, bed, loop, R, t, env, lowpass, highpass, reverb, add, pluck, hz, rng


def fade(x, a=.01, r=.4): return x * env(len(x), a, r)


def slide(f0, f1, sec, shape=1.0):
    s = t(sec); f = f0 + (f1 - f0) * (s / sec) ** shape
    return np.sin(2 * np.pi * np.cumsum(f) / R)


def main():
    write("bed_boat", bed([36.7, 55, 73.6, 110.2], air=.5), .55, True)
    write("bed_alley", bed([61.7, 65.4, 123.5, 185], air=.12, shine=.02), .5, True)
    write("bed_shore", bed([73.4, 146.8, 220, 293.7], air=.35, shine=.03), .5, True)
    # Garden: running water, a high open chord, small birds a long way off.
    g = bed([110, 164.8, 220, 277.2], air=.05) * .5
    s = t(24); w = highpass(lowpass(rng.normal(size=len(s)), 2600), 500); g += w * .32 * (1 + .3 * np.sin(2 * np.pi * 5 * s / 24))
    for k in range(13):
        at = 1 + k * 1.72 + rng.random(); f = 2100 + rng.random() * 1500
        for j in range(rng.integers(2, 5)): add(g, fade(slide(f, f * (1.12 if j % 2 else .9), .09), .01, .05) * .09, at + j * .13)
    write("bed_garden", g, .5, True)
    # Washing: a dry hum and cloth snapping in a light wind. Nothing that comes and goes like waves.
    w = bed([87.3, 130.8, 174.2, 261.6], air=.02, shine=.015); 
    for k in range(17):
        n = int(.22 * R); flap = highpass(lowpass(rng.normal(size=n), 900, 2), 120) * np.exp(-np.linspace(0, 7, n)); m = .4 + 1.4 * k + rng.random() * .5
        for j in range(rng.integers(1, 4)): add(w, fade(flap, .008, .1) * (1.5 - j * .4), m + j * .11)
    write("bed_washing", w, .5, True)
    # Her: a glass edge, slightly out of tune with itself.
    s = t(3.4); x = sum(np.sin(2 * np.pi * f * s) * np.exp(-s * d) for f, d in ((1174.7, .9), (1181, 1.0), (1760, 1.5), (2637, 2.4), (880, .8)))
    write("her", reverb(fade(x, .25, 1.2), 3, .5), .5)
    # Him: something enormous asking, from under the water. A horn, not a throat.
    s = t(3.0); f = 82 - 16 * (s / 3) ** 2 + 1.4 * np.sin(2 * np.pi * 3.1 * s); ph = 2 * np.pi * np.cumsum(f) / R
    x = np.tanh(1.8 * (np.sin(ph) + .5 * np.sin(2 * ph + .3) + .25 * np.sin(3 * ph)))
    write("call", reverb(fade(lowpass(x, 420, 2), .5, 1.1), 3.2, .55, 900), .7)
    # Far off: a door, a mooring rope, one bell-like stroke of metal, a long exhale of wind.
    d = np.zeros(int(4 * R))
    for at, f in ((.1, 92), (.42, 74)): add(d, fade(np.sin(2 * np.pi * f * t(.4)) * np.exp(-t(.4) * 13) + lowpass(rng.normal(size=int(.4 * R)), 500) * np.exp(-t(.4) * 30) * .5), at)
    write("far_0", reverb(d, 3.5, .8, 900), .45)
    write("far_1", reverb(fade(lowpass(slide(210, 148, 1.6) * (rng.random(int(1.6 * R)) * .4 + .6), 800), .2, .8), 3.5, .8, 1200), .4)
    s = t(4); write("far_2", reverb(sum(np.sin(2 * np.pi * f * s) * np.exp(-s * k) for f, k in ((311, 1.1), (743, 1.8), (1290, 3))), 4, .8, 2000), .35)
    write("far_3", reverb(fade(lowpass(rng.normal(size=int(3.5 * R)), 360, 2), 1.4, 1.8), 3, .6, 700), .45)
    # The last melody in five pieces, left about.
    parts = [[(0, 1), (0, 1), (0, 2)], [(2, 1), (4, 2)], [(3, 1), (2, 1), (3, 1)], [(5, 1), (4, 1.5), (2, .5), (1, 2)], [(4, 1), (4, 1), (2, 1), (1, 1), (0, 3)]]
    for i, part in enumerate(parts):
        x = np.zeros(int((sum(b for _, b in part) * 1.05 + 5) * R)); at = .05
        for deg, beats in part: add(x, pluck(hz(deg), 3.5, .3), at, .8); at += beats * 1.05
        write(f"frag_{i}", reverb(x, 3.5, .6), .5)
    for i in range(3):
        n = int(.34 * R); x = lowpass(rng.normal(size=n), 1100 + i * 250, 2) * np.exp(-np.linspace(0, 6, n)); x += slide(330 + 50 * i, 620, .34) * np.exp(-np.linspace(0, 9, n)) * .25
        write("water" + (f"_{i}" if i else ""), fade(x, .006, .1), .5)


if __name__ == "__main__":
    main()
