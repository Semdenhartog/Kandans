"""Muziek per reel, slag = 10 beelden (150/min). python3 muziek.py <reel> uit.wav knip1,knip2,... (knippen in beelden, laatste = einde)"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'promo'))
from klank import *
wat, uit, k = sys.argv[1:4]; k = [int(x)/25 for x in k.split(',')]; b = .4; z = Mix(k[-1]); slot = k[-2]
N = lambda m: 440*2**((m-69)/12)
AK = dict(cijfer=[(33, 57, 64, 72), (29, 57, 60, 69), (36, 55, 64, 72), (31, 55, 62, 71)], raadsel=[(38, 53, 62, 69), (38, 53, 62, 70)], schema=[(36, 60, 64, 67), (41, 60, 65, 69), (33, 60, 64, 69), (31, 59, 62, 67)],
  route=[(34, 58, 62, 69), (31, 58, 62, 67), (39, 58, 63, 67), (29, 57, 60, 65)], vragen=[(33, 57, 60, 64), (33, 57, 60, 65)], zowerkthet=[(38, 57, 62, 66), (43, 59, 62, 67), (35, 57, 62, 66), (33, 57, 61, 64)])[wat]
q = {'raadsel': 2, 'vragen': 4}.get(wat); stil = (k[q], k[q+1]) if q else (99, 99); n = int(round(slot/b))
for i in range(n):
    s = i*b; a = AK[i//4 % len(AK)]; vol = not stil[0] <= s < stil[1]; vroeg = s < k[1]
    if i % 4 == 0 and vol: z(vlak([N(m) for m in a[1:]], min(1.6, slot-s)), s, 1.5)
    if vol and not vroeg:
        z(kick(), s, .55); z(bas(N(a[0]), .3), s, .6); z(hat(i % 4 == 3), s+b/2, .9)
        if i % 2 and wat not in ('raadsel', 'vragen'): z(klap(), s, .4)
        if wat in ('schema', 'zowerkthet'): z(hat(False), s+b/4, .5); z(hat(False), s+3*b/4, .5)
    elif not vol: z(pluk(N(86 if i % 2 else 81), .06), s, .7); z(kick(), s, .25)
    if vol:
        for j in range(2): z(pluk(N(a[1+(i*2+j) % 3]+(12 if (i+j) % 3 == 0 else 0)), .5), s+j*b/2, .9, .4*(-1)**j)
for c in k[1:-2]: z(veeg(), max(0, c-.2), .5); z(dreun(.8), c, .3)
z(stijg(1.2), slot-1.2, .5); z(dreun(1.8), slot, .7); a = AK[0]; z(vlak([N(m) for m in a[1:]], k[-1]-slot), slot, 2.4)
for j, m in enumerate(a[1:]+(a[1]+12,)): z(pluk(N(m+12), .9), slot+j*b/2, .8)
z.bewaar(uit)
