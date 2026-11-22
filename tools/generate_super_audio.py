#!/usr/bin/env python3
"""Generate original mono PCM super-release sound cues with the Python stdlib.
No external audio files or paid libraries. Deterministic build artifacts.
"""
from math import pi, sin, exp, tanh
from pathlib import Path
import random
import struct
import wave

RATE=22050
OUT=Path(__file__).resolve().parent.parent/"audio"/"supers"
OUT.mkdir(parents=True, exist_ok=True)
# form: (name, startHz, sweepHz, duration, harmonic, noise, pulsation)
PRESETS={
 1:("wolf",220,580,.30,.58,.18,11),
 2:("golem",105,55,.39,.27,.35,8),
 3:("phoenix",340,1020,.42,.48,.12,17),
 4:("parasite",155,480,.38,.65,.28,24),
 5:("windup",520,240,.29,.60,.08,31),
 6:("leviathan",170,95,.47,.32,.24,7),
 7:("spore",260,360,.39,.45,.34,13),
 8:("gravity",85,165,.46,.65,.13,5),
 9:("ink",270,140,.36,.35,.22,19),
10:("chrono",440,660,.40,.54,.08,23),
11:("mirror",620,1040,.35,.48,.06,29),
12:("glutton",145,75,.34,.77,.32,9),
13:("bone",390,185,.29,.44,.30,14),
14:("molten",120,65,.46,.69,.37,8),
15:("chimera",285,850,.48,.71,.19,17)
}
for number,(name,f0,f1,duration,harmonic,noise,pulse) in PRESETS.items():
    rng=random.Random(0xF1E5 + number*251)
    length=int(duration*RATE)
    phase=0.0
    vals=[]
    for n in range(length):
        t=n/RATE
        x=n/max(1,length-1)
        # curved rise/fall and occasional mechanical pitches give each cue identity
        frequency=f0+(f1-f0)*x*x
        if number in (5,10,11):
            frequency*=1+0.045*sin(2*pi*pulse*t)
        phase+=2*pi*frequency/RATE
        envelope=(1-exp(-t*95))*exp(-x*(5.5 if number in (1,5,13) else 4.0))
        wobble=.78+.22*sin(2*pi*pulse*t)
        body=sin(phase)+harmonic*.45*sin(phase*2.03)+harmonic*.20*sin(phase*3.11)
        crackle=(rng.random()*2-1)*noise*(1-x)
        sample=tanh((body*wobble+crackle)*.9)*envelope*.52
        vals.append(max(-32768,min(32767,round(sample*32767))))
    path=OUT/f"super_{number:02d}_{name}.wav"
    with wave.open(str(path),"wb") as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(struct.pack("<"+"h"*len(vals),*vals))
    print(path.name, len(vals), "samples")
