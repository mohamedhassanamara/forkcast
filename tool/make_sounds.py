#!/usr/bin/env python3
"""Writes Forkcast's sounds. Every one is synthesised here from sine partials
and filtered noise, so the app ships no recorded or licensed audio.

Kitchen sounds: ceramic is a few inharmonic partials with a fast decay, wood
is a short low thump, glass is high and long.
"""
import math, random, struct, sys, wave
from pathlib import Path

SR = 32000
OUT = Path(__file__).resolve().parent.parent / 'ios' / 'Runner' / 'Sounds'


class Mix:
    def __init__(self, seconds):
        self.b = [0.0] * int(SR * seconds)

    def ping(self, at, freq, amp, decay, partials=((1, 1),), attack=.002, bend=0.0):
        """Struck tone. partials: (ratio, level); high ones die sooner."""
        s = int(at * SR)
        n = min(len(self.b) - s, int(decay * 6 * SR))
        for ratio, level in partials:
            d = decay / (1 + .35 * (ratio - 1))
            w = 2 * math.pi * freq * ratio / SR
            ph = 0.0
            for i in range(max(0, n)):
                t = i / SR
                e = math.exp(-t / d)
                if e < 1e-4:
                    break
                ph += w * (1 + bend * math.exp(-t / .03))
                self.b[s + i] += amp * level * min(1, t / attack) * e * math.sin(ph)
        return self

    def noise(self, at, length, amp, lo, hi, shape='decay', seed=1):
        """Noise through a one-pole low-pass (hi) and high-pass (lo)."""
        r = random.Random(seed)
        s = int(at * SR)
        n = min(len(self.b) - s, int(length * SR))
        a = 1 - math.exp(-2 * math.pi * hi / SR)
        b = 1 - math.exp(-2 * math.pi * lo / SR)
        y = z = 0.0
        for i in range(max(0, n)):
            t = i / n
            y += a * (r.uniform(-1, 1) - y)
            z += b * (y - z)
            e = math.exp(-5 * t) if shape == 'decay' else math.sin(math.pi * t) ** 2
            self.b[s + i] += amp * e * (y - z)
        return self

    def write(self, name, peak):
        m = max(abs(x) for x in self.b) or 1
        fade = int(.01 * SR)
        n = len(self.b)
        frames = bytearray()
        for i, x in enumerate(self.b):
            k = min(1, (n - i) / fade)
            frames += struct.pack('<h', int(max(-1, min(1, x / m * peak * k)) * 32000))
        with wave.open(str(OUT / f'{name}.wav'), 'wb') as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(bytes(frames))


CERAMIC = ((1, 1), (2.32, .5), (3.85, .28), (5.9, .12))
BELL = ((1, 1), (2, .45), (3.01, .2), (4.2, .1))
WOOD = ((1, 1), (2.7, .25))
C5, D5, E5, G5, A5, C6, D6, E6, G6 = 523.25, 587.33, 659.25, 783.99, 880, 1046.5, 1174.66, 1318.5, 1567.98


def chord(m, at, notes, amp, decay, spread=.0, partials=BELL):
    for i, f in enumerate(notes):
        m.ping(at + i * spread, f, amp, decay, partials)
    return m


def build():
    OUT.mkdir(parents=True, exist_ok=True)
    # Food lands on the plate.
    Mix(.45).ping(0, 1240, .6, .05, CERAMIC).ping(0, 190, .9, .035, WOOD, bend=.5).write('plate', .5)
    # A dial notch.
    Mix(.06).ping(0, 2100, 1, .006, WOOD).write('tick', .22)
    # Something finished: two warm notes.
    chord(Mix(.9), 0, (G5, C6), .6, .2, .07).write('chime', .4)
    # The dome shivers.
    m = Mix(.3)
    for i in range(6):
        m.ping(i * .036, 1730 + 90 * (i % 2), .5 - .05 * i, .022, CERAMIC)
    m.write('rattle', .32)
    # The dome goes up: air, and a rising glint.
    m = Mix(.8).noise(0, .5, 1, 500, 3600, 'swell', 3)
    m.ping(.12, 1400, .12, .25, BELL, attack=.1, bend=-.2).write('lift', .34)
    # Win, draw, and a quiet close for everything else.
    m = chord(Mix(1.9), 0, (C5, E5, G5, C6), .5, .4, .075)
    chord(m, .34, (E6, G6), .22, .45, .06).ping(0, 131, .7, .16, WOOD).write('win', .55)
    chord(Mix(1.1), 0, (D5, A5), .5, .3, .1).write('draw', .4)
    Mix(1.0).ping(0, 392, .6, .3, BELL, attack=.02).ping(.14, 330, .5, .32, BELL, attack=.02).write('soft', .3)
    # A new rank: a short call and its answer.
    m = Mix(2.6)
    for at, f in ((0, G5), (.13, G5), (.26, C6)):
        m.ping(at, f, .55, .16, BELL)
    chord(m, .52, (C5, E5, G5, C6, E6), .42, .55, .012)
    chord(m, .95, (G6, E6 * 2), .12, .5, .09).ping(.52, 98, .9, .22, WOOD).noise(.52, .5, .16, 2500, 9000, seed=5).write('fanfare', .6)
    # A lid turns shut on a jar.
    Mix(.7).noise(0, .16, .5, 900, 4200, 'swell', 7).ping(.17, 2350, .6, .13, CERAMIC).ping(.17, 240, .8, .03, WOOD).write('lid', .45)
    # The plateau cracks and settles.
    m = Mix(1.7).ping(0, 74, 1, .2, WOOD, bend=1.2).noise(0, .2, 1.4, 300, 5000, seed=11)
    for i, t in enumerate((.13, .21, .33, .4, .54, .71)):
        m.noise(t, .1, .5 - .05 * i, 200, 2600, seed=20 + i).ping(t, 150 - 9 * i, .35, .05, WOOD)
    chord(m, .75, (C5, G5, C6), .3, .35, .06).write('crack', .6)
    # Coins.
    Mix(.8).ping(0, 1976, .5, .07, BELL).ping(.075, 2637, .6, .17, BELL).write('coin', .34)


if __name__ == '__main__':
    build()
    for f in sorted(OUT.glob('*.wav')):
        print(f.name, f.stat().st_size // 1024, 'KB')
