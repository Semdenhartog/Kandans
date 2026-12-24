"""Eigen muziek bij de promofilm: 22 s, 120 slagen/min, klappen precies op de wissels. python3 muziek.py uit.wav
Zelfde aanpak als de promo van Routely, maar met een eigen toonsoort (d-mineur), regen in de opening en een lopend motief."""
import sys
from klank import *
zet = Mix(22.0)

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
zet.bewaar(sys.argv[1])
