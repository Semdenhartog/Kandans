"""Eigen muziek bij tech-film 2: 27 s, 120 slagen/min, klappen op de wissels van film2.js. python3 muziek2.py uit.wav"""
from ritme import *
zet = Mix(27.0)
# plas en telefoon: dreun, regen, spanning
zet(dreun(2.2), 0, 1); zet(laag(ruis(4), 5000) * np.linspace(1, .25, 4 * SR) * .13, 0); zet(vlak([110, 164.8, 220, 261.6], 4), 0, 1.7)
for x in (.5, 1, 1.5, 2.5, 3): zet(dreun(.7), x, .5)
zet(veeg(), 1.3, .9); zet(klap(), 1.6, .8)
for i in range(14): zet(pluk(660 * 2 ** (rng.integers(0, 10) / 12), .07), 2.4 + i * .06, .3, rng.uniform(-.7, .7))
zet(stijg(1.4), 2.6, 1.2)
# tunnel, netwerk, minuten: de motor draait
beat(zet, 4, 8.5, True, .95); zet(vlak([110, 220, 261.6, 329.6], 4.5), 4, .8)
for x in (6.25, 6.7, 7.15, 7.6):
    for i in range(12): zet(pluk(1760, .03), x + i * .035, .3, .4)
beat(zet, 8.5, 11.2, False, .85)
for i in range(86): zet(pluk(330 * 2 ** (i / 86 * 2), .06), 8.5 + i * .0313, .38, -.7 + 1.4 * i / 86)
zet(stijg(1.1), 10.1, 1.2)
for i in range(11): zet(klap(), 10.5 + i * .0625, .25 + .05 * i)
for f in (440, 659.3, 880, 1318.5): zet(pluk(f, 1), 11.2, 1.2)
zet(vlak([110, 220, 329.6, 440], 1), 11.2, 1.6); zet(stijg(.5), 11.5)
# 10:35 en lopen
beat(zet, 12, 22.5); zet(vlak([220, 261.6, 329.6, 440], 11), 12, .9); zet(stijg(.6), 22.4, 1.2)
for x, g in ((2, .9), (4, 1.2), (6, .8), (8.5, 1), (11.2, 1.1), (12, 1.2), (13.5, .7), (15.5, 1.1), (16.5, .8), (18, .8), (21, .7), (22, .7), (23, .7), (24.25, 1.3)): zet(dreun(), x, g); zet(storing(), x, .7)
for x in (6, 13.5, 16.5, 18, 21, 22): zet(veeg(), x - .2, .9)
for i in range(40): zet(pluk(880 * 2 ** (rng.integers(0, 12) / 12), .08), 23 + i * .031, .25 + i * .01, rng.uniform(-.8, .8))
zet(vlak([110, 220, 261.6, 329.6, 440], 3.6), 23.4, 2)
for i, f in enumerate((440, 523.3, 659.3, 880)): zet(pluk(f, .9), 24.25 + i * .25, .8)
zet.bewaar(sys.argv[1])
