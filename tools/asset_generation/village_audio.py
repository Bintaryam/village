"""Synthesize original Gulf-inspired plucks, wordless vowels and quiet contact Foley."""
from math import sin, exp, pi, tanh
from random import Random
from array import array
import wave
from pixels import ROOT

RATE = 22050
OUT = ROOT / 'assets/audio'
def write(name, samples):
    with wave.open(str(OUT / (name + '.wav')), 'wb') as out:
        out.setparams((1, 2, RATE, 0, 'NONE', 'not compressed'))
        out.writeframes(array('h', (int(tanh(x)*32767) for x in samples)).tobytes())

def theme():
    samples = [0.] * (25 * RATE)
    # Original phrases on D, an E half-flat, F, G, A and B-flat. Silence separates phrases.
    phrases = [(0,[0,1.5,3,5,3,1.5,0]),(8,[5,7,10,7,5,3]),(16,[3,5,3,1.5,0])]
    for start, notes in phrases:
        for index, note in enumerate(notes):
            offset = start + index * .64 + (.24 if index >= 4 else 0)
            frequency = 146.83 * 2 ** (note/12)
            for i in range(int(RATE*1.6)):
                t=i/RATE
                phase = 2*pi*frequency*t
                pluck = sum(sin(phase*k+.2*k)*exp(-t*(2.4+k*.45))/k**1.15 for k in range(1,8))
                at=int(offset*RATE)+i
                samples[at] += .24 * pluck * min(1,t*280)
    for start in [0,8,16]:
        for i in range(RATE):
            t=i/RATE
            samples[int(start*RATE)+i] += .10*sin(2*pi*73.4*t)*exp(-3*t)*min(1,t*65)
    write('theme', samples)

def voice():
    for variant, (pitch, formant) in enumerate([(146,720),(174,920),(195,580)]):
        values=[]
        for i in range(int(RATE*.083)):
            t=i/RATE
            root=2*pi*pitch*(t - t*t*.9)
            harmonics = sum(sin(root*k)*exp(-((k*pitch-formant)/310)**2)/k**.65 for k in range(1,10))
            values.append(.32*harmonics*sin(pi*i/(RATE*.083))**1.5)
        write('voice_%d'%variant,values)

def footsteps():
    for index,(name,tone,rough) in enumerate([('sand',95,.65),('stone',165,.38),('wood_step',122,.36),('rug',67,.47),('dig',80,.83)]):
        rng=Random(83+index)
        values=[]; low=0.
        duration=.24 if name=='dig' else .083
        for i in range(int(RATE*duration)):
            t=i/RATE
            noise = rng.uniform(-1,1)
            low += (noise-low)*.15
            envelope = min(t*370,1)*exp(-t/(duration*.27))
            values.append(envelope*(low*rough*.45 + sin(2*pi*tone*t)*.10 + noise*rough*.065))
        write(name,values)

if __name__ == '__main__':
    theme()
    voice()
    footsteps()
