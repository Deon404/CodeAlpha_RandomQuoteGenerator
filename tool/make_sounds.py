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


def glide(start, end, t, fall):
    """Sine that slides from one pitch to another."""
    pitch = end + (start - end) * np.exp(-t / fall)
    return np.sin(2 * np.pi * np.cumsum(pitch) / RATE)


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


def hit():
    """A drum with a bright edge. The middle tones carry on phone speakers."""
    t = time(0.6)
    s = 0.7 * glide(190, 68, t, 0.035) * np.exp(-t / 0.14)
    s += 1.1 * glide(620, 290, t, 0.03) * np.exp(-t / 0.11)
    s += 0.9 * band(noise(t), 1700, 1.2) * np.exp(-t / 0.025)
    for pitch in (2350, 3520, 4710):
        s += 0.07 * np.sin(2 * np.pi * pitch * t) * np.exp(-t / 0.11)
    save("hit", np.tanh(1.8 * s), 0.75)


def swish():
    """Air moving past, a little brighter as it goes."""
    t = time(0.32)
    x = t / t[-1]
    s = band(noise(t), 700 + 3600 * x**1.4, 2.2)
    shape = np.sin(np.pi * x**0.75) ** 1.5
    tone = np.sin(2 * np.pi * np.cumsum(620 + 480 * x) / RATE)
    save("swish", (s + 0.1 * tone) * shape, 0.5)


def slash():
    """The blade, its ring, and 160 ms later the name breaking apart."""
    t = time(1.6)
    s = np.zeros_like(t)
    c = time(0.17)
    x = c / c[-1]
    add(s, band(noise(c), 1500 + 5000 * x, 1.6) * np.sin(np.pi * x**0.6) ** 1.2, 0)
    ring = time(1.0)
    for pitch, level in ((2130, 1), (3390, 0.8), (4870, 0.55), (5630, 0.4)):
        wave_ = np.sin(2 * np.pi * pitch * ring) * np.exp(-ring * pitch / 750)
        add(s, 0.28 * level * wave_, 0.05)
    b = time(0.4)
    burst = band(noise(b), 3800, 0.8) * np.exp(-b / 0.06)
    add(s, burst + 0.8 * glide(240, 80, b, 0.03) * np.exp(-b / 0.09), 0.16)
    for _ in range(70):
        at = 0.16 + min(rng.exponential(0.28), 1.2)
        p = time(0.16)
        ping = np.sin(2 * np.pi * rng.uniform(2200, 7600) * p)
        ping *= np.exp(-p / rng.uniform(0.008, 0.045))
        add(s, rng.uniform(0.08, 0.3) * np.exp(-(at - 0.16) / 0.5) * ping, at)
    save("slash", np.tanh(1.2 * s), 0.8)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for make in (tap, hit, swish, slash):
        make()
