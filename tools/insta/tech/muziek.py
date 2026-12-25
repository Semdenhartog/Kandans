"""Eigen muziek bij de tech-film: 20 s, 120 slagen/min, klappen op de wissels van film.html. python3 muziek.py uit.wav"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'promo'))
from klank import *
zet = Mix(20.0)
AK = [(55.0, [220, 261.6, 329.6]), (43.65, [174.6, 220, 261.6]), (65.41, [196, 261.6, 329.6]), (49.0, [196, 246.9, 293.7])]
def zaag(f, s, dicht=900):  # brommende synthbas
    t = T(s); x = sum(2 * ((t * f * d) % 1) - 1 for d in (1, 1.006, .994, 2)); return laag(x, dicht) * env(s, .005, s * .7) * .16
def storing(s=.16): x = np.repeat(rng.standard_normal(int(s * SR / 40) + 1), 40)[:int(s * SR)]; return x * env(s, .001, .06) * .3
def beat(a, b, arp=True, vol=1):
    x = a
    while b - x > 1e-6:
        q = round((x - a) * 2); r, ak = AK[int(x // 2) % 4]
        zet(kick(), x, vol)
        if q % 2: zet(klap(), x, 1.1 * vol, .1)
        for i in range(4): zet(hat(i == 2), x + i * .125, .8 * vol, -.3 + .2 * i)
        for i in range(1, 4): zet(zaag(r * (2 if i == 3 else 1), .12), x + i * .125, 1.1)
        if arp:
            for i in range(4): zet(pluk(ak[(q * 4 + i) % 3] * (4 if i % 3 == 0 else 2), .2), x + i * .125, .6, .5 if i % 2 else -.5)
        x += .5
zet(dreun(2.2), 0, .9); zet(laag(ruis(3), 5000) * np.linspace(1, .3, 3 * SR) * .1, 0); zet(vlak([110, 220, 261.6, 329.6], 3), 0, 1.6)
for x in (1, 1.5, 2): zet(dreun(.7), x, .55); zet(storing(), x, .8)
zet(stijg(1), 2)
beat(3, 5.5, False, .8)
for i in range(72): zet(pluk(330 * 2 ** (i / 72 * 1.6), .06), 3.35 + i * .0313, .35, -.7 + 1.4 * i / 72)
zet(stijg(1.0), 5.5, 1.2)
for i in range(16): zet(klap(), 5.5 + i * .0625, .25 + .04 * i)
for f in (440, 659.3, 880, 1318.5): zet(pluk(f, 1), 6.5, 1.2)
zet(vlak([110, 220, 329.6, 440], 1), 6.5, 1.6); zet(stijg(.5), 7)
beat(7.5, 15.5)
zet(vlak([220, 261.6, 329.6, 440], 8), 7.5, .9)
zet(stijg(.5), 15.5, 1.1)
for x, g in ((3, .8), (6.5, .9), (7.5, 1.2), (9, .8), (13, .8), (16, .6), (17.25, 1.3)): zet(dreun(), x, g); zet(storing(), x, .7)
for x in (9, 13, 14, 15): zet(veeg(), x - .2, .9)
for i in range(40): zet(pluk(880 * 2 ** (rng.integers(0, 12) / 12), .08), 16 + i * .031, .25 + i * .01, rng.uniform(-.8, .8))
zet(vlak([110, 220, 261.6, 329.6, 440], 3.6), 16.4, 2)
for i, f in enumerate((440, 523.3, 659.3, 880)): zet(pluk(f, .9), 17.25 + i * .25, .8)
zet.bewaar(sys.argv[1])
