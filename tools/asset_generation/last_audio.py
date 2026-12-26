"""Version 1.0 beds: palms at night, a wedding with nobody at it, a city, one room. No drums, no voices."""
import numpy as np
from score import R, t, add, pluck, hz, rng, lowpass, highpass, reverb
from island_audio import bed, write, loop

if __name__ == "__main__":
    g = bed([43.7, 65.4, 87.3, 92.5], air=.22)
    for i in range(18):  # insects, one patch at a time
        n = int(.5 * R); s = np.arange(n) / R; add(g, np.sin(2 * np.pi * (3100 + 90 * (i % 4)) * s) * (np.sin(2 * np.pi * 23 * s) > .2) * np.hanning(n), .5 + i * 1.28, .05)
    write("bed_grove", g, .5, True)
    w = bed([98, 98.6, 146.8], air=.04)
    for i in range(26): add(w, pluck(hz([0, 2, 4, 3, 1, 2, 0][i % 7], -1 if i % 5 == 0 else 0), 3.0, .25) * .5, .6 + i * .86, .5)
    write("bed_wedding", lowpass(reverb(w, 3.5, .6), 900, 2)[:int(24 * R)], .5, True)  # a tune from another room
    c = bed([50, 100, 150, 61.7], air=.5); c += lowpass(rng.normal(size=len(c)), 160, 2) * .8 * (.5 + .5 * np.sin(2 * np.pi * np.arange(len(c)) / len(c) * 3))
    write("bed_city", c, .5, True)
    write("bed_flat", bed([50, 100.2, 200, 55], air=.12, shine=.03), .4, True)
