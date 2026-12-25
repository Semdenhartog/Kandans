"""Gedeeld ritme van de tech-films: synthbas, storing en de beat op 120 slagen/min."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'promo'))
from klank import *
AK = [(55.0, [220, 261.6, 329.6]), (43.65, [174.6, 220, 261.6]), (65.41, [196, 261.6, 329.6]), (49.0, [196, 246.9, 293.7])]
def zaag(f, s, dicht=900):  # brommende synthbas
    t = T(s); x = sum(2 * ((t * f * d) % 1) - 1 for d in (1, 1.006, .994, 2)); return laag(x, dicht) * env(s, .005, s * .7) * .16
def storing(s=.16): x = np.repeat(rng.standard_normal(int(s * SR / 40) + 1), 40)[:int(s * SR)]; return x * env(s, .001, .06) * .3
def beat(zet, a, b, arp=True, vol=1):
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
