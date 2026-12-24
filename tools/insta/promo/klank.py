"""Geluiden en mixer voor de filmpjes (alles zelf berekend, geen samples)."""
import wave
import numpy as np
SR = 44100
rng = np.random.default_rng(12)
T = lambda s: np.arange(int(s * SR)) / SR

class Mix:
    def __init__(self, dur): self.n = int(SR * dur); self.m = np.zeros((self.n, 2))
    def __call__(self, sig, sec, g=1.0, pan=0.0):
        i = int(sec * SR); j = min(self.n, i + len(sig))
        if j > i:
            self.m[i:j, 0] += sig[:j - i] * g * (1 - max(pan, 0)); self.m[i:j, 1] += sig[:j - i] * g * (1 + min(pan, 0))
    def bewaar(self, pad):
        m = np.tanh(self.m * 1.3); f = int(.6 * SR); m[-f:] *= np.linspace(1, 0, f)[:, None]; m *= .85 / np.abs(m).max()
        with wave.open(pad, 'wb') as w:
            w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((m * 32767).astype('<i2').tobytes())

def env(s, a, d): t = T(s); return np.clip(t / a, 0, 1) * np.exp(-t / d)
def laag(x, f):  # laagdoorlaat via FFT
    X = np.fft.rfft(x); q = np.fft.rfftfreq(len(x), 1 / SR); return np.fft.irfft(X / (1 + (q / f) ** 4), len(x))
def ruis(s): return rng.standard_normal(int(s * SR))
def kick(): t = T(.45); return np.sin(2 * np.pi * np.cumsum(44 + 120 * np.exp(-t * 30)) / SR) * env(.45, .001, .17) * 1.1
def klap(): return np.diff(ruis(.22), prepend=0) * env(.22, .001, .06) * .4
def hat(o): s = .16 if o else .05; return np.diff(np.diff(ruis(s), prepend=0), prepend=0) * env(s, .0005, .05 if o else .011) * .1
def dreun(s=1.8): t = T(s); return np.sin(2 * np.pi * (36 + 60 * np.exp(-t * 9)) * t) * np.exp(-t / .55) + laag(ruis(s), 5000) * np.exp(-t / .3) * .3
def pluk(f, s=.32): t = T(s); return (np.sin(2 * np.pi * f * t + 1.6 * np.sin(4 * np.pi * f * t) * np.exp(-t / .05)) + .3 * np.sin(4 * np.pi * f * t)) * env(s, .002, .11) * .2
def bas(f, s): t = T(s); return (np.sin(2 * np.pi * f * t) + .35 * laag(2 * ((t * f * 2) % 1) - 1, 500)) * env(s, .006, s * .8) * .65
def vlak(fs, s): t = T(s); return sum(np.sin(2 * np.pi * f * (1 + d) * t) for f in fs for d in (-.002, .002)) * np.clip(t / .4, 0, 1) * np.clip((s - t) / .4, 0, 1) * .035
def stijg(s): t = T(s); w = (t / s) ** 2; return (laag(ruis(s), 7000) * .35 + np.sin(2 * np.pi * np.cumsum(180 + 1300 * w) / SR) * .15) * w * .8
def veeg(s=.35): t = T(s); return laag(ruis(s), 3500) * np.sin(np.pi * t / s) ** 2 * .5
