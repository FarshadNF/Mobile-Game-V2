"""Synthetic, wordless character voices. Windows: pip install numpy; python gen_voices.py"""
from pathlib import Path
import math
import wave
import numpy as np

RATE = 22050
EMOTIONS = ("happy", "scared", "proud", "annoyed", "surprised", "sad")
VOWELS = ((700, 1200, 2600), (390, 1950, 2750), (520, 1550, 2500),
          (480, 950, 2400), (330, 850, 2200))


def bandpass(signal, frequency, quality=5.0):
    """Stable second-order resonator; bandwidth controlled by Q."""
    omega = 2.0 * math.pi * frequency / RATE
    alpha = math.sin(omega) / (2.0 * quality)
    a0 = 1.0 + alpha
    b0, b2 = alpha / a0, -alpha / a0
    a1, a2 = -2.0 * math.cos(omega) / a0, (1.0 - alpha) / a0
    out = np.empty_like(signal)
    x1 = x2 = y1 = y2 = 0.0
    for i, x in enumerate(signal):
        y = b0 * x + b2 * x2 - a1 * y1 - a2 * y2
        out[i] = y
        x2, x1, y2, y1 = x1, x, y1, y
    return out


def syllable(duration, pitch, formants, contour, rng):
    count = int(RATE * duration)
    t = np.arange(count, dtype=np.float64) / RATE
    # Harmonic pulse train with tiny breath and continuously changing pitch.
    freq = pitch * (1.0 + contour * (t / duration - 0.5))
    phase = 2.0 * np.pi * np.cumsum(freq) / RATE
    source = sum(np.sin(h * phase) / h for h in range(1, 15))
    source += rng.normal(0.0, 0.035, count)
    voice = sum(g * bandpass(source, f, q) for g, f, q in
                zip((1.0, 0.7, 0.32), formants, (4.0, 6.0, 8.0)))
    attack = np.minimum(1.0, t / 0.025)
    release = np.minimum(1.0, (duration - t) / 0.045)
    return voice * np.maximum(0.0, np.minimum(attack, release))


def make_clip(person, emotion, variation):
    seed = 20261215 + variation * 101 + EMOTIONS.index(emotion) * 13 + (person == "nut") * 997
    rng = np.random.default_rng(seed)
    nut = person == "nut"
    length = float(rng.uniform(0.53, 0.82) if nut else rng.uniform(0.56, 1.04))
    syllables = int(rng.integers(3, 5) if nut else rng.integers(2, 4))
    gap = 0.018 if nut else 0.055
    each = (length - gap * (syllables - 1)) / syllables
    base = 245.0 if nut else 115.0
    pitch_shift = {"happy": 1.14, "scared": 1.42, "proud": 0.94,
                   "annoyed": 0.88, "surprised": 1.27, "sad": 0.80}[emotion]
    contour = {"happy": 0.22, "scared": 0.55, "proud": -0.12,
               "annoyed": -0.26, "surprised": 0.42, "sad": -0.40}[emotion]
    parts = []
    for i in range(syllables):
        vowel = VOWELS[int(rng.integers(len(VOWELS)))]
        pitch = base * pitch_shift * float(rng.uniform(0.92, 1.08)) * (1 + i * 0.025)
        parts.append(syllable(each, pitch, vowel, contour, rng))
        if i < syllables - 1:
            parts.append(np.zeros(int(gap * RATE)))
    sound = np.concatenate(parts)
    fade = min(int(0.018 * RATE), len(sound) // 3)
    sound[:fade] *= np.linspace(0, 1, fade)
    sound[-fade:] *= np.linspace(1, 0, fade)
    peak = float(np.max(np.abs(sound)))
    if peak:
        sound *= 0.84 / peak
    return np.int16(np.clip(sound, -1.0, 1.0) * 32767)


def main():
    out = Path(__file__).with_name("voices")
    out.mkdir(exist_ok=True)
    for person in ("bolt", "nut"):
        for emotion in EMOTIONS:
            for variation in range(1, 4):
                path = out / f"{person}_{emotion}_{variation}.wav"
                with wave.open(str(path), "wb") as wav:
                    wav.setnchannels(1)
                    wav.setsampwidth(2)
                    wav.setframerate(RATE)
                    wav.writeframes(make_clip(person, emotion, variation).tobytes())
    print(f"Wrote 36 mono WAV files to {out}")


if __name__ == "__main__":
    main()
