#!/usr/bin/env python3
"""Generates all audio + icon assets for Sky Harbor (no external dependencies
beyond numpy / pillow). Run:  python tools/gen_assets.py

Outputs:
  assets/audio/*.wav      -> SFX + seamless music loop
  assets/icon/*.png       -> launcher / adaptive icons for Google Play
"""
import math
import os
import wave

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AUDIO_DIR = os.path.join(ROOT, "assets", "audio")
ICON_DIR = os.path.join(ROOT, "assets", "icon")
SR = 22050
rng = np.random.default_rng(20261213)


# --------------------------------------------------------------------------
# helpers
# --------------------------------------------------------------------------
def t_axis(dur, sr=SR):
    return np.arange(int(dur * sr)) / sr


def midi(m):
    return 440.0 * (2.0 ** ((m - 69) / 12.0))


def env_ad(n, attack, decay, sr=SR, power=1.0):
    """attack ramp + exponential decay"""
    t = np.arange(n) / sr
    a = np.clip(t / max(attack, 1e-4), 0.0, 1.0)
    d = np.exp(-t * decay)
    return (a ** 1.0) * (d ** power)


def lowpass(x, cutoff, sr=SR):
    """one-pole low pass, cutoff may be an array (sweep)"""
    cutoff = np.broadcast_to(np.asarray(cutoff, dtype=float), x.shape)
    a = 1.0 - np.exp(-2.0 * math.pi * cutoff / sr)
    y = np.empty_like(x)
    acc = 0.0
    for i in range(x.size):
        acc += a[i] * (x[i] - acc)
        y[i] = acc
    return y


def highpass(x, cutoff, sr=SR):
    return x - lowpass(x, cutoff, sr)


def bandpass(x, lo, hi, sr=SR):
    return lowpass(highpass(x, lo, sr), hi, sr)


def norm(x, peak=0.9):
    m = float(np.max(np.abs(x))) or 1.0
    return x * (peak / m)


def fade(x, ms_in=3.0, ms_out=12.0, sr=SR):
    n = x.size
    a = int(sr * ms_in / 1000.0)
    b = int(sr * ms_out / 1000.0)
    if a > 0:
        x[:a] *= np.linspace(0.0, 1.0, a)
    if b > 0:
        x[-b:] *= np.linspace(1.0, 0.0, b)
    return x


def write_wav(name, data, sr=SR):
    os.makedirs(AUDIO_DIR, exist_ok=True)
    data = np.clip(data, -1.0, 1.0)
    pcm = (data * 32767.0).astype("<i2")
    path = os.path.join(AUDIO_DIR, name)
    with wave.open(path, "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(sr)
        f.writeframes(pcm.tobytes())
    print("  %-16s %5.2fs  %6.1f KB" % (name, data.size / sr, os.path.getsize(path) / 1024))


# --------------------------------------------------------------------------
# SFX
# --------------------------------------------------------------------------
def sfx_coin():
    dur = 0.16
    t = t_axis(dur)
    f = 980.0 + 780.0 * (t / dur) ** 0.7
    ph = 2 * math.pi * np.cumsum(f) / SR
    s = np.sin(ph) * np.exp(-t * 16.0)
    s += 0.30 * np.sin(2.02 * ph) * np.exp(-t * 30.0)
    s += 0.12 * np.sin(3.0 * ph) * np.exp(-t * 44.0)
    return fade(norm(s, 0.75), 1.0, 25.0)


def sfx_crash():
    dur = 0.75
    t = t_axis(dur)
    noise = rng.normal(0, 1, t.size)
    rumble = np.sin(2 * math.pi * np.cumsum(150.0 * np.exp(-t * 2.6)) / SR)
    body = np.sin(2 * math.pi * 62.0 * t) * np.exp(-t * 5.0)
    s = 0.55 * rumble * np.exp(-t * 5.5)
    s += 0.75 * lowpass(noise, 2600.0) * np.exp(-t * 7.0)
    s += 0.65 * body
    s += 0.20 * highpass(noise, 3000.0) * np.exp(-t * 22.0)
    return fade(norm(s, 0.95), 1.0, 60.0)


def sfx_launch():
    dur = 0.62
    t = t_axis(dur)
    p = t / dur
    cut = 320.0 + 3400.0 * np.sin(np.pi * np.clip(p * 1.15, 0, 1)) ** 1.6
    noise = rng.normal(0, 1, t.size)
    s = bandpass(noise, 200.0, cut) * (np.sin(np.pi * p) ** 1.3) * 0.85
    s += 0.35 * np.sin(2 * math.pi * np.cumsum(120.0 + 520.0 * p) / SR) * np.exp(-t * 3.0)
    return fade(norm(s, 0.8), 2.0, 40.0)


def sfx_land():
    dur = 0.30
    t = t_axis(dur)
    thump = np.sin(2 * math.pi * np.cumsum(150.0 * np.exp(-t * 9.0)) / SR) * np.exp(-t * 12.0)
    grit = lowpass(rng.normal(0, 1, t.size), 1500.0) * np.exp(-t * 30.0)
    s = 0.9 * thump + 0.35 * grit
    return fade(norm(s, 0.85), 1.0, 40.0)


def sfx_click():
    dur = 0.07
    t = t_axis(dur)
    s = np.sin(2 * math.pi * 1450.0 * t) * np.exp(-t * 70.0)
    s += 0.25 * rng.normal(0, 1, t.size) * np.exp(-t * 150.0)
    return fade(norm(s, 0.45), 0.5, 20.0)


def sfx_upgrade():
    dur = 0.78
    notes = [523.25, 659.25, 783.99, 1046.5, 1318.5]
    out = np.zeros(int(dur * SR))
    step = 0.085
    for i, f in enumerate(notes):
        start = int(i * step * SR)
        n = out.size - start
        t = np.arange(n) / SR
        bell = np.sin(2 * math.pi * f * t) * np.exp(-t * 7.0)
        bell += 0.35 * np.sin(2 * math.pi * f * 2.01 * t) * np.exp(-t * 12.0)
        out[start:] += bell * 0.55
    return fade(norm(out, 0.8), 2.0, 40.0)


def sfx_powerup():
    dur = 0.45
    t = t_axis(dur)
    p = t / dur
    f = 340.0 + 1500.0 * (p ** 0.55)
    ph = 2 * math.pi * np.cumsum(f) / SR
    s = np.sin(ph) * 0.7 + 0.3 * np.sin(2.0 * ph)
    s *= np.sin(np.pi * p) ** 0.6
    s += 0.12 * np.sin(2 * math.pi * 9.0 * t) * np.sin(ph)
    return fade(norm(s, 0.75), 3.0, 40.0)


def sfx_nearmiss():
    dur = 0.28
    t = t_axis(dur)
    p = t / dur
    noise = rng.normal(0, 1, t.size)
    s = bandpass(noise, 900.0, 2600.0 + 3200.0 * p) * np.sin(np.pi * p) ** 1.2
    return fade(norm(s, 0.55), 3.0, 30.0)


def sfx_combo():
    dur = 0.22
    t = t_axis(dur)
    f = 660.0 + 500.0 * (t / dur)
    ph = 2 * math.pi * np.cumsum(f) / SR
    s = np.sin(ph) * np.exp(-t * 12.0) + 0.4 * np.sin(1.5 * ph) * np.exp(-t * 18.0)
    return fade(norm(s, 0.5), 1.0, 25.0)


def sfx_coin_pitch_ramp():
    """slightly brighter variant used for streak coins"""
    dur = 0.16
    t = t_axis(dur)
    f = 1180.0 + 900.0 * (t / dur) ** 0.7
    ph = 2 * math.pi * np.cumsum(f) / SR
    s = np.sin(ph) * np.exp(-t * 15.0) + 0.3 * np.sin(2.02 * ph) * np.exp(-t * 28.0)
    return fade(norm(s, 0.7), 1.0, 25.0)


# --------------------------------------------------------------------------
# Music (seamless loop)
# --------------------------------------------------------------------------
CHORDS = [
    # (bass midi, pad midi notes)
    (45, [57, 60, 64, 67]),   # Am7
    (41, [53, 57, 60, 64]),   # Fmaj7
    (48, [60, 64, 67, 71]),   # Cmaj7
    (43, [55, 59, 62, 64]),   # G6
]


def add_wrapped(buf, start, wave_data, gain=1.0):
    n = buf.size
    idx = (np.arange(wave_data.size) + start) % n
    np.add.at(buf, idx, wave_data * gain)


def music_loop(chord_sec=6.4):
    total = chord_sec * len(CHORDS)
    n = int(total * SR)
    buf = np.zeros(n)

    for ci, (bass, pad) in enumerate(CHORDS):
        start = int(ci * chord_sec * SR)

        # --- pad: slow swell, wraps around the loop point
        seg = int((chord_sec + 2.6) * SR)
        t = np.arange(seg) / SR
        a = np.clip(t / 1.5, 0.0, 1.0)
        r = np.clip((seg / SR - t) / 2.2, 0.0, 1.0)
        e = (a * r) ** 1.4
        pad_wave = np.zeros(seg)
        for m in pad:
            f = midi(m)
            pad_wave += np.sin(2 * math.pi * f * t) * 0.55
            pad_wave += np.sin(2 * math.pi * f * 1.0035 * t) * 0.35
            pad_wave += np.sin(2 * math.pi * f * 2.0 * t) * 0.10
        pad_wave *= e / len(pad)
        # gentle low-pass for warmth
        pad_wave = lowpass(pad_wave, 2200.0)
        add_wrapped(buf, start, pad_wave, 0.34)

        # --- bass
        bseg = int(2.9 * SR)
        tb = np.arange(bseg) / SR
        fb = midi(bass)
        bass_wave = np.sin(2 * math.pi * fb * tb) * np.exp(-tb * 1.9)
        bass_wave += 0.22 * np.sin(2 * math.pi * fb * 2.0 * tb) * np.exp(-tb * 3.4)
        bass_wave *= np.clip(tb / 0.02, 0, 1)
        add_wrapped(buf, start, bass_wave, 0.20)

        # --- arpeggio (16 notes per chord)
        pattern = [0, 1, 2, 3, 2, 1, 2, 3]
        step = chord_sec / 16.0
        for i in range(16):
            m = pad[pattern[i % len(pattern)]]
            if i >= 8:
                m += 12
            f = midi(m)
            nseg = int(1.1 * SR)
            ta = np.arange(nseg) / SR
            tri = 2.0 * np.abs(2.0 * ((f * ta) % 1.0) - 1.0) - 1.0
            pluck = tri * np.exp(-ta * 6.5) * np.clip(ta / 0.006, 0, 1)
            add_wrapped(buf, start + int(i * step * SR), pluck, 0.085)

    # --- simple stereo-ish shimmer via short feedback delay
    d = int(0.245 * SR)
    wet = np.zeros(n)
    for tap, g in ((1, 0.30), (2, 0.16), (3, 0.08)):
        sh = np.roll(buf, d * tap)
        wet += sh * g
    mix = buf + wet

    # --- airy top end
    mix = mix + 0.015 * bandpass(rng.normal(0, 1, n), 4000.0, 9000.0)

    mix = norm(mix, 0.72)
    # guarantee zero crossing at loop seam
    seam = int(0.02 * SR)
    mix[:seam] *= np.linspace(0.0, 1.0, seam)
    mix[-seam:] *= np.linspace(1.0, 0.0, seam)
    return mix


# --------------------------------------------------------------------------
# Icons
# --------------------------------------------------------------------------
def make_icons():
    from PIL import Image, ImageDraw, ImageFilter

    os.makedirs(ICON_DIR, exist_ok=True)

    def sky(size, pad=0):
        w = size
        img = Image.new("RGB", (w, w), (11, 18, 32))
        d = ImageDraw.Draw(img)
        top = (28, 78, 140)
        bot = (120, 205, 235)
        for y in range(w):
            p = y / (w - 1)
            p = p ** 0.85
            c = tuple(int(top[i] + (bot[i] - top[i]) * p) for i in range(3))
            d.line([(0, y), (w, y)], fill=c)
        # sun glow
        glow = Image.new("RGB", (w, w), (0, 0, 0))
        gd = ImageDraw.Draw(glow)
        cx, cy, r = int(w * 0.74), int(w * 0.24), int(w * 0.17)
        gd.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(255, 236, 170))
        glow = glow.filter(ImageFilter.GaussianBlur(w * 0.055))
        img = Image.blend(img, Image.blend(img, glow, 0.0), 0.0)
        img = Image.composite(img, img, Image.new("L", (w, w), 0))
        base = np.asarray(img).astype(np.float32)
        g = np.asarray(glow).astype(np.float32)
        base = np.clip(base + g * 0.55, 0, 255).astype(np.uint8)
        img = Image.fromarray(base)
        # soft clouds
        cl = Image.new("RGBA", (w, w), (0, 0, 0, 0))
        cd = ImageDraw.Draw(cl)
        for (px, py, pr, al) in ((0.18, 0.72, 0.13, 150), (0.33, 0.78, 0.10, 120),
                                 (0.62, 0.83, 0.16, 110), (0.86, 0.70, 0.09, 100)):
            cd.ellipse([w * (px - pr), w * (py - pr * 0.62), w * (px + pr), w * (py + pr * 0.62)],
                       fill=(255, 255, 255, al))
        cl = cl.filter(ImageFilter.GaussianBlur(w * 0.02))
        img = Image.alpha_composite(img.convert("RGBA"), cl).convert("RGB")
        return img

    def plane_glyph(size, scale=1.0, shadow=True):
        """clean top-down jet silhouette on a transparent layer"""
        S = size * 4  # supersample
        layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        c = S / 2.0
        u = S * 0.5 * scale  # unit

        def P(x, y):
            return (c + x * u, c + y * u)

        # fuselage: pointed nose at +0.86, tapered tail at -0.82
        body = [P(0.86, 0.0), P(0.40, -0.085), P(-0.55, -0.085),
                P(-0.82, -0.035), P(-0.82, 0.035), P(-0.55, 0.085),
                P(0.40, 0.085)]
        # main wings, swept back
        wing_t = [P(0.10, -0.055), P(-0.42, -0.66), P(-0.26, -0.68), P(-0.02, -0.055)]
        wing_b = [P(0.10, 0.055), P(-0.42, 0.66), P(-0.26, 0.68), P(-0.02, 0.055)]
        # tailplanes
        tail_t = [P(-0.52, -0.05), P(-0.76, -0.34), P(-0.66, -0.35), P(-0.44, -0.05)]
        tail_b = [P(-0.52, 0.05), P(-0.76, 0.34), P(-0.66, 0.35), P(-0.44, 0.05)]

        if shadow:
            sh = Image.new("RGBA", (S, S), (0, 0, 0, 0))
            sd = ImageDraw.Draw(sh)
            for poly in (wing_t, wing_b, tail_t, tail_b, body):
                off = [(x + S * 0.011, y + S * 0.020) for (x, y) in poly]
                sd.polygon(off, fill=(6, 20, 40, 135))
            sh = sh.filter(ImageFilter.GaussianBlur(S * 0.011))
            layer = Image.alpha_composite(layer, sh)

        d = ImageDraw.Draw(layer)
        d.polygon(tail_b, fill=(196, 216, 238, 255))
        d.polygon(tail_t, fill=(212, 228, 246, 255))
        d.polygon(wing_b, fill=(186, 208, 232, 255))
        d.polygon(wing_t, fill=(226, 238, 252, 255))
        d.polygon(body, fill=(255, 255, 255, 255))
        # wing root shading for depth
        d.polygon([P(0.10, -0.055), P(-0.10, -0.28), P(-0.02, -0.055)],
                  fill=(242, 248, 255, 255))
        # cockpit
        d.ellipse([c + u * 0.16, c - u * 0.052, c + u * 0.40, c + u * 0.052],
                  fill=(30, 78, 132, 255))
        d.ellipse([c + u * 0.19, c - u * 0.040, c + u * 0.36, c + u * 0.010],
                  fill=(120, 190, 235, 255))
        # motion streaks
        for (yy, ln, al) in ((-0.26, 0.26, 120), (0.30, 0.20, 100), (0.0, 0.14, 70)):
            x0 = c - u * 0.92
            d.rounded_rectangle([x0, c + u * yy - u * 0.020, x0 + u * ln, c + u * yy + u * 0.020],
                                radius=u * 0.020, fill=(255, 255, 255, al))
        return layer.resize((size, size), Image.LANCZOS)

    # main store icon 512
    base = sky(512).convert("RGBA")
    base.alpha_composite(plane_glyph(512, 0.86))
    base.convert("RGB").save(os.path.join(ICON_DIR, "icon_512.png"))
    base.convert("RGB").resize((192, 192), Image.LANCZOS).save(os.path.join(ICON_DIR, "icon_192.png"))
    base.convert("RGB").resize((144, 144), Image.LANCZOS).save(os.path.join(ICON_DIR, "icon_144.png"))

    # adaptive: background is a plain gradient, foreground keeps 66% safe zone
    bg = sky(432).convert("RGB")
    bg.save(os.path.join(ICON_DIR, "adaptive_bg_432.png"))
    fg = Image.new("RGBA", (432, 432), (0, 0, 0, 0))
    fg.alpha_composite(plane_glyph(432, 0.60))
    fg.save(os.path.join(ICON_DIR, "adaptive_fg_432.png"))

    # feature graphic 1024x500 for the Play Store listing
    fgimg = sky(1024).crop((0, 0, 1024, 1024)).resize((1024, 1024))
    feat = fgimg.crop((0, 262, 1024, 762)).convert("RGBA")
    feat.alpha_composite(plane_glyph(500, 0.72), (40, 0))
    feat.convert("RGB").save(os.path.join(ICON_DIR, "feature_1024x500.png"))
    print("  icons written to assets/icon/")


def main():
    print("audio:")
    write_wav("coin.wav", sfx_coin())
    write_wav("coin2.wav", sfx_coin_pitch_ramp())
    write_wav("crash.wav", sfx_crash())
    write_wav("launch.wav", sfx_launch())
    write_wav("land.wav", sfx_land())
    write_wav("click.wav", sfx_click())
    write_wav("upgrade.wav", sfx_upgrade())
    write_wav("powerup.wav", sfx_powerup())
    write_wav("nearmiss.wav", sfx_nearmiss())
    write_wav("combo.wav", sfx_combo())
    print("music:")
    write_wav("music.wav", music_loop())
    print("icons:")
    make_icons()


if __name__ == "__main__":
    main()
