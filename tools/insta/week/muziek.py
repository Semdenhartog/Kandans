"""Muziek voor de twee reels: python3 muziek.py raad|route uit.wav (elk een eigen tempo en sfeer)."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'promo'))
from klank import *
wat, uit = sys.argv[1:3]
if wat == 'raad':   # quizklok, 100 slagen/min: tik, tik, en een afteller van 9 tot 12 s
    z = Mix(14); b = .6
    z(dreun(1.2), 0, .6)
    for i in range(int(9 / b)):
        z(pluk(1318 if i % 2 else 988, .07), i * b, .8, .3 if i % 2 else -.3); z(bas((55, 55, 65.4, 49)[i // 4 % 4], .3), i * b, .7)
        if i % 2: z(hat(True), i * b + b / 2)
        for k, f in enumerate((220, 261.6, 329.6)): z(pluk(f, .2), i * b + k * .1, .45)
    for k in (1.2, 3.6, 6.0): z(veeg(), k - .2); z(dreun(.9), k, .5)
    for k in range(3): z(kick(), 9 + k); z(pluk(880, .3), 9 + k, 1.6); z(kick(), 9.5 + k, .5)
    z(stijg(2.9), 9.1, .8); z(dreun(2), 12, 1); z(vlak([220, 277.2, 329.6, 440], 2), 12, 2)
else:               # rustige looppas, 88 slagen/min in G
    z = Mix(12); b = 60 / 88
    ak = [(98, (392, 493.9, 587.3)), (73.4, (370, 440, 587.3)), (82.4, (392, 493.9, 659.3)), (65.4, (392, 523.3, 659.3))]
    for i in range(int(11 / b)):
        r, a = ak[i // 4 % 4]
        if i % 4 == 0: z(vlak([r * 2, *(f / 2 for f in a)], 4 * b), i * b, 1.2)
        if i >= 2: z(kick(), i * b, .55); z(hat(False), i * b + b / 2, .8)
        if i >= 2 and i % 2: z(klap(), i * b, .35)
        for k in range(2): z(pluk(a[(i * 2 + k) % 3], .5), i * b + k * b / 2, .8, .35 if k else -.35)
    z(dreun(2), 9, .6)
    for k, f in enumerate((783.99, 987.8, 1174.7)): z(pluk(f, .9), 9 + k * .17, .9)
z.bewaar(uit)
