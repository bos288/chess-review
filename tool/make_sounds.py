"""Synthesises the app's move sounds (our own, no samples): a short wooden
knock for a move, a sharper double knock for a capture.

    python tool/make_sounds.py   ->  assets/sounds/move.wav, capture.wav
"""
import math
import random
import struct
import wave

RATE = 44100


def knock(t, pitch, decay, click):
    """One hit: two damped resonances (body of a wooden piece on a board)
    plus a filtered noise click for the contact."""
    body = (math.sin(2 * math.pi * pitch * t) * 0.7
            + math.sin(2 * math.pi * pitch * 2.76 * t) * 0.3)
    return body * math.exp(-t / decay) + click * math.exp(-t / 0.0025)


def render(hits, length):
    random.seed(7)  # same file every run
    n = int(RATE * length)
    out = [0.0] * n
    for start, gain, pitch, decay in hits:
        noise = 0.0
        for i in range(int(RATE * start), n):
            t = i / RATE - start
            noise = 0.6 * noise + 0.4 * random.uniform(-1, 1)  # low-passed
            out[i] += gain * knock(t, pitch, decay, noise)
    peak = max(abs(x) for x in out)
    return [x / peak * 0.8 for x in out]


def write(path, samples):
    fade = int(RATE * 0.005)
    for i in range(fade):  # no click at the end
        samples[-1 - i] *= i / fade
    with wave.open(path, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b''.join(struct.pack('<h', int(x * 32767)) for x in samples))


write('assets/sounds/move.wav', render([(0.0, 1.0, 410, 0.018)], 0.12))
write('assets/sounds/capture.wav',
      render([(0.0, 1.0, 380, 0.016), (0.045, 0.8, 520, 0.02)], 0.16))
