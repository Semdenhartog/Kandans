"""Eigen muziek bij de promofilm: 22 s, 120 slagen/min, klappen precies op de wissels. python3 muziek.py uit.wav
Zelfde aanpak als de promo van Routely, maar met een eigen toonsoort (d-mineur), regen in de opening en een lopend motief."""
import sys, wave
import numpy as np
SR, DUR = 44100, 22.0
n = int(SR * DUR); mix = np.zeros((n, 2)); rng = np.random.default_rng(12)
T = lambda s: np.arange(int(s * SR)) / SR

def zet(sig, sec, g=1.0, pan=0.0):
    i = int(sec * SR); j = min(n, i + len(sig))
    if j > i:
        mix[i:j, 0] += sig[:j - i] * g * (1 - max(pan, 0)); mix[i:j, 1] += sig[:j - i] * g * (1 + min(pan, 0))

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

AK = [(73.42, [293.7, 349.2, 440]), (58.27, [233.1, 293.7, 349.2]), (87.31, [261.6, 349.2, 440]), (65.41, [261.6, 329.6, 392])]
regen = laag(ruis(2.1), 6000) * .13; regen[int(1.5 * SR):] *= np.linspace(1, 0, len(regen) - int(1.5 * SR)); zet(regen, 0)
zet(vlak([146.8, 220], 1.6), 0, 1.4)
for k in range(3): zet(pluk(1760, .08), k * .5, .5)
zet(stijg(1.0), .5)
def beat(a, b, vol=True):
    x = a
    while b - x > 1e-6:
        q = round(x * 2); r, ak = AK[int((x - 1.5) // 2) % 4]
        zet(kick(), x)
        if q % 2 == 0: zet(klap(), x, 1, .1)
        for h in (0, .25): zet(hat(h > 0 and q % 2 == 0), x + h, 1, -.3)
        zet(bas(r, .23), x + .25)
        if vol:
            for i in range(4): zet(pluk(ak[(q * 4 + i) % 3] * (2 if i % 2 else 1)), x + i * .125, .8, .4 if i % 2 else -.4)
        x += .5
beat(1.5, 4)
zet(vlak([146.8, 220, 293.7], 1.6), 4, 1.6); zet(dreun(1.2), 4, .5); zet(dreun(1.2), 4.5, .7); zet(stijg(.95), 4.5)
# scanner: tikkend omhoog tot het moment gevonden is (8,25)
beat(5.5, 8, False)
for i in range(40): zet(pluk(440 * 2 ** (i / 40 * 1.5), .07), 5.9 + i * .0525, .42, -.6 + 1.2 * i / 40)
zet(stijg(.75), 7.5, .8)
for f in (587.3, 880, 1174.7): zet(pluk(f, 1.2) * np.exp(-T(1.2) / 1), 8.25, 1.3)
beat(8.5, 18)
zet(stijg(1.0), 17.5)
for k in (1.5, 5.5, 8.25, 9.5, 12.5, 15.5): zet(dreun(), k, .75)
for k in (11, 16.25, 17, 17.75): zet(veeg(), k - .2, .9); zet(dreun(.8), k, .4)
zet(dreun(2.6), 18.5, 1.1); zet(vlak([146.8, 220, 293.7, 349.2, 440], 3.5), 18.5, 2.2)
for i, f in enumerate((587.3, 698.5, 880, 1174.7)): zet(pluk(f, .9), 18.75 + i * .25, .8)
mix = np.tanh(mix * 1.3); f = int(.6 * SR); mix[-f:] *= np.linspace(1, 0, f)[:, None]; mix *= .85 / np.abs(mix).max()
with wave.open(sys.argv[1], 'wb') as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((mix * 32767).astype('<i2').tobytes())
