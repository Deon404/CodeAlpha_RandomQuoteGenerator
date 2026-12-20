"""Makes the app's sound effects from scratch, so they are free to publish.

Run from the project folder (needs numpy): python tool/make_sounds.py
"""

import wave
from pathlib import Path

import numpy as np

RATE = 44100
OUT = Path("assets/sounds")
rng = np.random.default_rng(7)


def time(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def noise(t):
    return rng.uniform(-1, 1, len(t))


def band(signal, centre, q):
    """Band-pass filter whose centre can move over time."""
    centre = np.broadcast_to(centre, signal.shape)
    low = mid = 0.0
    out = np.empty_like(signal)
    for i, x in enumerate(signal):
        f = 2 * np.sin(np.pi * min(centre[i], RATE / 7) / RATE)
        low += f * mid
        mid += f * (x - low - mid / q)
        out[i] = mid
    return out / max(np.abs(out).max(), 1e-9)


def add(base, part, at):
    start = int(at * RATE)
    part = part[: len(base) - start]
    base[start : start + len(part)] += part


def save(name, signal, peak):
    fade = int(0.02 * RATE)
    signal = signal.copy()
    signal[-fade:] *= np.linspace(1, 0, fade)
    signal *= peak / np.abs(signal).max()
    with wave.open(str(OUT / f"{name}.wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes((signal * 32767).astype("<i2").tobytes())


def tap():
    """A wooden tick, then a small drop of ink."""
    t = time(0.18)
    wood = np.sin(2 * np.pi * 1150 * t) + 0.6 * np.sin(2 * np.pi * 1870 * t)
    s = wood * np.exp(-t / 0.014) + 0.3 * noise(t) * np.exp(-t / 0.003)
    d = time(0.11)
    drop = np.sin(2 * np.pi * np.cumsum(420 + 5200 * d) / RATE)
    add(s, 0.55 * drop * np.sin(np.pi * d / d[-1]) ** 0.6 * np.exp(-d / 0.04), 0.04)
    save("tap", s, 0.5)


def swish():
    """Air moving past, a little brighter as it goes."""
    t = time(0.32)
    x = t / t[-1]
    s = band(noise(t), 700 + 3600 * x**1.4, 2.2)
    shape = np.sin(np.pi * x**0.75) ** 1.5
    tone = np.sin(2 * np.pi * np.cumsum(620 + 480 * x) / RATE)
    save("swish", (s + 0.1 * tone) * shape, 0.5)


def burn():
    """A flame catching and rushing upwards, with a few soft crackles."""
    t = time(1.6)
    x = t / t[-1]
    shape = np.minimum(x / 0.35, 1) ** 1.5 * (1 - x) ** 1.2
    flutter = 1 + 0.25 * np.sin(2 * np.pi * 13 * t) * np.sin(2 * np.pi * 5 * t)
    s = band(noise(t), 380 + 900 * x, 0.9) + 0.35 * band(noise(t), 2200, 0.8)
    s *= shape * flutter
    for _ in range(14):
        c = time(0.02)
        crackle = noise(c) * np.exp(-c / 0.003)
        add(s, rng.uniform(0.05, 0.16) * crackle, rng.uniform(0.2, 1.25))
    save("burn", s, 0.6)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for make in (tap, swish, burn):
        make()
