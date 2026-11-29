#!/usr/bin/env python3
"""Generates placeholder sound effects into assets/audio/. Replace freely."""
import math
import struct
import wave
from pathlib import Path

RATE = 22050
OUT = Path(__file__).resolve().parent.parent / "assets" / "audio"


def tone(freqs, dur, vol=0.4, decay=6.0):
    n = int(RATE * dur)
    out = []
    for i in range(n):
        t = i / RATE
        f = freqs[min(int(i / n * len(freqs)), len(freqs) - 1)]
        out.append(int(32767 * vol * math.exp(-decay * t / dur)
                       * math.sin(2 * math.pi * f * t)))
    return out


def save(name, samples):
    OUT.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUT / name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", s) for s in samples))


save("place.wav", tone([330], 0.08))
save("clear.wav", tone([523, 659, 784], 0.25))
save("combo.wav", tone([523, 659, 784, 1046], 0.4))
save("game_over.wav", tone([392, 330, 262, 196], 0.7, decay=3.0))
save("pickup.wav", tone([440, 523], 0.06, vol=0.3))
save("invalid.wav", tone([196, 165], 0.15, vol=0.35, decay=4.0))
save("tap.wav", tone([660], 0.04, vol=0.25))
save("best.wav", tone([523, 659, 784, 1046, 1318], 0.6, decay=3.0))


def music(seconds=8.0, bpm=90):
    """Seamless placeholder loop: soft pad plus a pentatonic arpeggio."""
    n = int(RATE * seconds)
    beat = 60.0 / bpm
    scale = [261.63, 293.66, 329.63, 392.0, 440.0, 523.25]
    out = [0.0] * n
    step = 0
    t0 = 0.0
    while t0 < seconds:
        f = scale[(step * 2 + step // 3) % len(scale)]
        length = beat * 1.5
        for i in range(int(length * RATE)):
            idx = int(t0 * RATE) + i
            if idx >= n:
                break
            t = i / RATE
            env = math.exp(-3.0 * t / length) * min(1.0, t * 80)
            out[idx] += 0.22 * env * math.sin(2 * math.pi * f * t)
        step += 1
        t0 += beat / 2
    for i in range(n):
        t = i / RATE
        pad = 0.06 * (math.sin(2 * math.pi * 130.81 * t)
                      + math.sin(2 * math.pi * 196.0 * t))
        out[i] += pad
    peak = max(abs(v) for v in out) or 1.0
    fade = int(RATE * 0.05)
    samples = []
    for i, v in enumerate(out):
        g = min(1.0, i / fade, (n - 1 - i) / fade)
        samples.append(int(32767 * 0.6 * v / peak * g))
    return samples


save("music.wav", music())
