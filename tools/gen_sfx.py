"""Cartoon sound effects + two music loops for SKY SQUAD, synthesized from scratch.

    python tools/gen_sfx.py          -> writes assets/audio/*.wav

No samples, no licences to worry about: every sound is math.
"""
import os
import wave

import numpy as np
from scipy.signal import butter, lfilter

SR = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")
rng = np.random.default_rng(7)


def t_(dur):
    return np.arange(int(SR * dur)) / SR


def env(n, a=0.005, r=0.2, shape=1.0):
    e = np.ones(n)
    na = max(1, int(a * SR))
    nr = max(1, int(r * SR))
    e[:na] = np.linspace(0, 1, na)
    if nr < n:
        e[-nr:] *= np.linspace(1, 0, nr) ** shape
    return e


def lp(x, fc, order=2):
    b, a = butter(order, min(fc / (SR / 2), 0.99), "low")
    return lfilter(b, a, x)


def hp(x, fc, order=2):
    b, a = butter(order, min(fc / (SR / 2), 0.99), "high")
    return lfilter(b, a, x)


def bp(x, lo, hi, order=2):
    b, a = butter(order, [lo / (SR / 2), min(hi / (SR / 2), 0.99)], "band")
    return lfilter(b, a, x)


def sweep(f0, f1, dur, curve=1.0):
    t = t_(dur)
    f = f0 + (f1 - f0) * (t / dur) ** curve
    return 2 * np.pi * np.cumsum(f) / SR


def saw(ph):
    return 2 * ((ph / (2 * np.pi)) % 1.0) - 1


def sq(ph, duty=0.5):
    return np.where(((ph / (2 * np.pi)) % 1.0) < duty, 1.0, -1.0)


def tri(ph):
    return 2 * np.abs(saw(ph)) - 1


def note(n):  # MIDI -> Hz
    return 440.0 * 2 ** ((n - 69) / 12)


def norm(x, peak=0.85):
    m = np.max(np.abs(x)) or 1
    return x / m * peak


def save(name, x, peak=0.85):
    x = norm(np.asarray(x, dtype=np.float64), peak)
    data = (x * 32767).astype("<i2").tobytes()
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data)
    print(f"{name:10s} {len(x) / SR:5.2f}s")


# ------------------------------------------------------------------ sfx ----

def click():
    t = t_(0.06)
    return np.sin(sweep(1400, 700, 0.06)) * env(len(t), 0.001, 0.05, 2)


def coin():
    a = np.sin(2 * np.pi * note(83) * t_(0.07)) * env(int(SR * 0.07), 0.001, 0.02)
    b = np.sin(2 * np.pi * note(88) * t_(0.22)) * env(int(SR * 0.22), 0.001, 0.2, 2)
    b += 0.3 * np.sin(2 * np.pi * note(100) * t_(0.22)) * env(int(SR * 0.22), 0.001, 0.15, 3)
    return np.concatenate([a, b])


def pie():
    n = int(SR * 0.12)
    x = bp(rng.standard_normal(n), 900, 3500) * env(n, 0.01, 0.1, 2)
    return x


def splat():
    n = int(SR * 0.28)
    nz = lp(rng.standard_normal(n), 1800) * env(n, 0.001, 0.25, 3)
    blop = np.sin(sweep(420, 90, 0.28, 0.5)) * env(n, 0.001, 0.26, 2)
    return 0.7 * nz + blop


def coo():
    d = 0.55
    t = t_(d)
    f = 320 + 40 * np.sin(2 * np.pi * 7 * t)
    ph = 2 * np.pi * np.cumsum(f) / SR
    x = np.sin(ph) + 0.4 * np.sin(2 * ph) + 0.15 * np.sin(3 * ph)
    am = np.clip(np.sin(np.pi * t / 0.22), 0, 1) + 0.9 * np.clip(np.sin(np.pi * (t - 0.26) / 0.28), 0, 1) * (t > 0.26)
    return lp(x * am, 1200)


def gate_good():
    out = []
    for i, n in enumerate([72, 76, 79, 84]):
        d = 0.07 if i < 3 else 0.28
        t = t_(d)
        ph = 2 * np.pi * note(n) * t
        out.append((0.6 * sq(ph, 0.25) + 0.5 * np.sin(ph)) * env(len(t), 0.002, d * 0.7, 2))
    return lp(np.concatenate(out), 5000)


def gate_bad():
    d = 0.6
    n = int(SR * d)
    ph = sweep(330, 140, d, 0.7)
    x = saw(ph) + 0.6 * saw(ph * 1.01)
    cut = np.linspace(2500, 300, n)
    y = np.zeros(n)
    for i in range(0, n, 256):
        y[i:i + 256] = lp(x[i:i + 256], cut[i])
    return y * env(n, 0.01, 0.3)


def pop():
    n = int(SR * 0.12)
    x = rng.standard_normal(n) * env(n, 0.0005, 0.08, 4)
    tone = np.sin(sweep(900, 300, 0.12)) * env(n, 0.001, 0.1, 3)
    return hp(x, 600) + 0.6 * tone


def moo():
    d = 1.15
    t = t_(d)
    f = 118 - 22 * (t / d) + 6 * np.sin(2 * np.pi * 5 * t) * (t > 0.3)
    ph = 2 * np.pi * np.cumsum(f) / SR
    src = saw(ph) + 0.5 * saw(2 * ph)
    # "mmm" -> "ooo": formant opens up then closes
    y = np.zeros_like(src)
    blk = 512
    for i in range(0, len(src), blk):
        k = i / len(src)
        fc = 300 + 900 * np.sin(np.pi * min(1, k * 1.4)) ** 2
        y[i:i + blk] = lp(src[i:i + blk], fc)
    return y * env(len(t), 0.12, 0.35)


def thwack():
    n = int(SR * 0.25)
    slap = bp(rng.standard_normal(n), 1500, 6000) * env(n, 0.0005, 0.08, 4)
    thump = np.sin(sweep(180, 60, 0.25, 0.4)) * env(n, 0.001, 0.22, 2)
    return 1.2 * slap + thump


def boing():
    d = 0.6
    t = t_(d)
    f = 180 + 260 * (t / d) + 90 * np.sin(2 * np.pi * 11 * t) * np.exp(-3.5 * t)
    ph = 2 * np.pi * np.cumsum(f) / SR
    return (np.sin(ph) + 0.3 * np.sin(2 * ph)) * env(len(t), 0.003, 0.3)


def zap():
    d = 0.35
    n = int(SR * d)
    nz = bp(rng.standard_normal(n), 2000, 8000) * env(n, 0.001, 0.3, 2)
    buzz = sq(sweep(900, 120, d), 0.3) * env(n, 0.001, 0.32, 2)
    return 0.8 * nz + 0.6 * lp(buzz, 3000)


def whistle(up=True):
    d = 0.75
    ph = sweep(700, 1900, d, 1.3) if up else sweep(1900, 500, d, 0.8)
    t = t_(d)
    vib = 1 + 0.01 * np.sin(2 * np.pi * 9 * t)
    return np.sin(ph * vib) * env(len(t), 0.03, 0.15)


def boss():
    d = 0.7
    t = t_(d)
    mod = np.sin(2 * np.pi * 37 * t) * 6
    ph = sweep(900, 600, d) + mod
    x = saw(ph) * (0.6 + 0.4 * np.sin(2 * np.pi * 11 * t))
    return lp(x, 3000) * env(len(t), 0.01, 0.25)


def kazoo(n_midi, d, vib=6.0):
    t = t_(d)
    f = note(n_midi) * (1 + 0.012 * np.sin(2 * np.pi * vib * t))
    ph = 2 * np.pi * np.cumsum(f) / SR
    buzz = saw(ph) + 0.5 * sq(ph * 2, 0.3)
    return bp(buzz, 400, 3500) * env(len(t), 0.015, min(0.12, d * 0.4))


def win():
    seq = [(72, 0.12), (76, 0.12), (79, 0.12), (84, 0.5)]
    out = [kazoo(n, d) for n, d in seq]
    bell = np.sin(2 * np.pi * note(96) * t_(0.6)) * env(int(SR * 0.6), 0.001, 0.55, 3) * 0.3
    x = np.concatenate(out)
    x[-len(bell):] += bell
    return x


def lose():
    # wah-wah-wah-waaah (sad trombone)
    seq = [(58, 0.32), (57, 0.32), (56, 0.32), (55, 1.0)]
    out = []
    for i, (n, d) in enumerate(seq):
        t = t_(d)
        f = note(n) * (1 + (0.03 * np.sin(2 * np.pi * 6 * t) if i == 3 else 0))
        ph = 2 * np.pi * np.cumsum(f) / SR
        src = saw(ph)
        y = np.zeros_like(src)
        for j in range(0, len(src), 256):
            k = j / len(src)
            y[j:j + 256] = lp(src[j:j + 256], 400 + 1400 * np.sin(np.pi * min(1, k * 1.2)))
        out.append(y * env(len(t), 0.02, 0.08 if i < 3 else 0.5))
    return np.concatenate(out)


def land():
    t = t_(0.35)
    x = np.sin(2 * np.pi * note(88) * t) + 0.4 * np.sin(2 * np.pi * note(95) * t)
    return x * env(len(t), 0.001, 0.33, 2.5)


def upgrade():
    out = []
    for n in [72, 76, 79, 83, 86, 91]:
        t = t_(0.06)
        out.append(np.sin(2 * np.pi * note(n) * t) * env(len(t), 0.002, 0.05))
    tail = np.sin(2 * np.pi * note(91) * t_(0.4)) * env(int(SR * 0.4), 0.001, 0.38, 3)
    return np.concatenate(out + [tail])


# ---------------------------------------------------------------- music ----

def music(bpm, prog, melody, bass_style, length_bars=8, swing=0.0):
    beat = 60 / bpm
    total = int(SR * beat * 4 * length_bars)
    out = np.zeros(total)

    def put(x, at):
        i = int(at * SR)
        j = min(total, i + len(x))
        out[i:j] += x[: j - i]

    for bar in range(length_bars):
        root, quality = prog[bar % len(prog)]
        third = 3 if quality == "m" else 4
        chord = [root, root + third, root + 7]
        t0 = bar * 4 * beat
        # drums
        for b in range(4):
            kick_t = t0 + b * beat
            k = np.sin(sweep(150, 45, 0.18, 0.5)) * env(int(SR * 0.18), 0.001, 0.16, 2)
            if b % 2 == 0:
                put(k * 0.9, kick_t)
            else:
                nz = bp(rng.standard_normal(int(SR * 0.12)), 1200, 7000) * env(int(SR * 0.12), 0.001, 0.1, 3)
                put(nz * 0.45, kick_t)
            for h in range(2):
                ht = kick_t + h * beat / 2 + (swing * beat if h else 0)
                hh = hp(rng.standard_normal(int(SR * 0.03)), 7000) * env(int(SR * 0.03), 0.0005, 0.025)
                put(hh * 0.18, ht)
        # bass
        for b in range(8):
            n = root - 24 + (12 if (bass_style == "oct" and b % 2) else 0)
            d = beat / 2
            ph = 2 * np.pi * note(n) * t_(d)
            put(lp(sq(ph, 0.5), 900) * env(len(ph), 0.003, d * 0.5) * 0.35, t0 + b * d)
        # chord stabs (offbeats)
        for b in range(4):
            d = beat * 0.35
            x = sum(tri(2 * np.pi * note(c) * t_(d)) for c in chord)
            put(lp(x, 2500) * env(len(x), 0.003, d * 0.6) * 0.12, t0 + b * beat + beat / 2)
        # melody
        for (step, n, length) in melody[bar % len(melody)]:
            d = length * beat / 2
            ph = 2 * np.pi * note(n) * t_(d)
            put((sq(ph, 0.25) * 0.5 + np.sin(ph) * 0.5) * env(len(ph), 0.004, d * 0.5) * 0.22,
                t0 + step * beat / 2)
    return lp(out, 7000)


def main():
    os.makedirs(OUT, exist_ok=True)
    save("click", click(), 0.6)
    save("coin", coin(), 0.6)
    save("pie", pie(), 0.5)
    save("splat", splat())
    save("coo", coo(), 0.7)
    save("gate_good", gate_good())
    save("gate_bad", gate_bad())
    save("pop", pop())
    save("moo", moo())
    save("thwack", thwack())
    save("whistle", whistle(True), 0.6)
    save("boss", boss())
    save("win", win())
    save("lose", lose())
    save("land", land(), 0.7)
    save("upgrade", upgrade(), 0.7)
    save("boing", boing(), 0.7)
    save("zap", zap(), 0.75)

    C, D, E, F, G, A = 60, 62, 64, 65, 67, 69
    game_prog = [(C, ""), (A - 12, "m"), (F - 12, ""), (G - 12, "")]
    game_mel = [
        [(0, 72, 1), (1, 76, 1), (2, 79, 2), (4, 76, 1), (5, 79, 1), (6, 81, 2)],
        [(0, 81, 1), (1, 79, 1), (2, 76, 2), (4, 72, 2), (6, 74, 2)],
        [(0, 77, 1), (1, 76, 1), (2, 74, 2), (4, 72, 1), (5, 74, 1), (6, 77, 2)],
        [(0, 79, 2), (2, 77, 1), (3, 76, 1), (4, 74, 4)],
    ]
    save("music_game", music(132, game_prog, game_mel, "oct"), 0.7)
    menu_prog = [(F - 12, ""), (C, ""), (G - 12, ""), (C, "")]
    menu_mel = [
        [(0, 77, 2), (3, 76, 1), (4, 74, 2), (6, 72, 2)],
        [(0, 76, 1), (1, 79, 1), (2, 84, 3), (6, 79, 2)],
        [(0, 74, 2), (2, 76, 1), (3, 77, 1), (4, 79, 4)],
        [(0, 84, 1), (1, 79, 1), (2, 76, 1), (3, 72, 1), (4, 72, 4)],
    ]
    save("music_menu", music(108, menu_prog, menu_mel, "root", swing=0.12), 0.65)


if __name__ == "__main__":
    main()
