"""Reels 2 t/m 7 januari: echte loopbeelden + tekst. python3 reels.py <clipmap> <reel> <uit.mp4> [b1,b2,... = alleen losse beelden]
Beeldnabewerking en tekst komen uit ../terug/film.py; muziek uit muziek.py. 25 beelden/s, knippen op de slag."""
import os, sys, subprocess, tempfile
import numpy as np, cv2
from PIL import Image, ImageDraw
H_ = os.path.dirname(os.path.abspath(__file__)); C, WAT, UIT = sys.argv[1:4]
sys.argv = [sys.argv[0], C, '-']+sys.argv[4:]; sys.path.insert(0, H_+'/../terug')
from film import clip, guur, mooi, kleur, S, T, W, H, A, ease
GOUD, WIT = (236, 200, 132, 255), (255, 255, 255, 255)
koel = lambda f: kleur(f, .9, -.03, .85, 1.05)
zacht = lambda f: kleur(f, .74, .02, .95, 1.05)
donker = lambda f: kleur(f, .5, .0, .7, 1.)

def tk(s, y, f, vanaf=0, k=WIT, x=80, tot=999): return ('t', s, y, f, vanaf, k, x, tot)
def kaart(p, vak, b, x, y, vanaf=0, hoek=-2): return ('k', p, vak, b, x, y, vanaf, hoek)
APP = H_+'/../../../site/app/'
def eind(regel, n=70): return dict(n=n, c=('v_5310959', 13.1, 0, .5), g=donker, t=[('logo',), tk('Weet wanneer je gaat.', 1010, T(76), 6), tk(regel, 1100, T(56), 12, GOUD)])

def cijfer(uur, score, waarom, c, g, n=40):
    return dict(n=n, c=c, g=g, tel=score, t=[tk(uur, 480, S(150)), tk(waarom, 1260, T(84), 8)])
def vraag(s, c, g, n=40): return dict(n=n, c=c, g=g, t=[tk(r, 560+i*140, T(124)) for i, r in enumerate(s)])

R = {
 'cijfer': [dict(n=50, c=('v_5310961', 1.2, 1, .5), g=mooi, t=[tk('Elk uur krijgt', 430, T(116)), tk('een cijfer.', 555, T(116), 10)]),
  cijfer('07:00', 81, 'Nog donker.', ('v_5310963', 3.4, 1, .5), guur), cijfer('10:35', 97, 'Licht en droog.', ('v_5310959', 8.4, 1, .5), mooi),
  cijfer('12:20', 93, 'Er komt wind.', ('v_33541662', .4, 1.6, .5), koel), cijfer('15:20', 53, 'Bui.', ('w_2491284', 3, 1, .45), koel), cijfer('17:10', 47, 'Nat én donker.', ('v_5310971', 1.0, .7, .5), guur),
  dict(n=60, c=('v_5310969', 1.6, 1, .5), g=mooi, t=[tk('Kies de hoogste.', 1420, T(112)), tk('Echte dag: De Bilt, 6 november 2022.', 1490, T(36), 10)]), eind('Vanaf 7 januari in Google Play')],
 'raadsel': [dict(n=50, c=('v_5310962', .6, .6, .5), g=guur, t=[tk('Het is 8 graden.', 480, T(116)), tk('Er staat 25 km/u wind.', 600, T(82), 22)]),
  dict(n=50, c=('v_33541662', .4, 1.6, .5), g=koel, t=[tk('Hoe koud', 480, T(136)), tk('voelt dat?', 630, T(136), 10)]),
  dict(n=120, c=('v_5310963', .2, .8, .5), g=donker, t=[tk('A', 640, S(190), 0, GOUD), tk('8 graden', 632, T(120), 0, x=290), tk('B', 880, S(190), 15, GOUD), tk('6 graden', 872, T(120), 15, x=290), tk('C', 1120, S(190), 30, GOUD), tk('4 graden', 1112, T(120), 30, x=290)], balk=(45, 120)),
  dict(n=80, c=('v_5310966', 3.0, .5, .5), g=guur, t=[tk('A, B of C?', 1130, S(170)), tk('Zet het in de reacties.', 1240, T(74), 10), tk('Antwoord om 18:30 in ons verhaal.', 1320, T(52), 18, GOUD)])],
 'schema': [dict(n=40, c=('v_7884012', 3, 1, .5), g=zacht, t=[tk('Waar train', 480, T(130)), tk('jij voor?', 620, T(130), 8)])]+
  [dict(n=n, c=c, g=zacht, t=[tk(s, 560, S(150))]) for s, n, c in [('Beginnen', 20, ('v_7877146', 2, 1, .5)), ('5 kilometer', 20, ('v_5310959', 10.3, 1, .5)), ('10 kilometer', 20, ('v_32740423', 1, 1, .5)), ('Een halve', 20, ('v_12510395', 2, 1, .5)), ('Een hele', 20, ('v_12510395', .3, 1, .5)), ('Terugkomen', 20, ('v_5310972', .3, 1, .5))]]+
  [dict(n=40, c=('v_5310961', 5.4, 1, .5), g=mooi, t=[tk('Zes vragen.', 520, S(160))]), dict(n=60, c=('v_7876571', 2, 1, .5), g=zacht, t=[tk('Eén schema.', 520, S(160)), tk('Voor jouw dagen.', 630, T(84), 20)]), eind('Vanaf 7 januari in Google Play')],
 'route': [dict(n=40, c=('v_5310972', .3, 1, .5), g=mooi, t=[tk('Zelfde rondje.', 480, T(124)), tk('Andere wind.', 610, T(124), 14)]),
  dict(n=110, c=('v_5310962', 2, .6, .5), g=donker, route=(1, 'Wind: zuidwest', 'Eerst tegen, dan mee. Fijn.')), dict(n=110, c=('v_5310962', 4.6, .6, .5), g=donker, route=(-1, 'Wind: noordoost', 'Eerst mee, dan tegen. Au.')),
  dict(n=50, c=('v_33541662', .4, 1.6, .5), g=koel, t=[tk('Kadans checkt', 500, T(120)), tk('de wind op', 630, T(120)), tk('jouw route.', 760, T(120))]), eind('Vanaf 7 januari in Google Play')],
 'vragen': [vraag(['Regent het', 'straks?'], ('w_2491284', 3, 1, .45), koel), vraag(['Is het dan', 'nog licht?'], ('v_12259469', 5, 14, .5), koel), vraag(['Hoe hard', 'waait het?'], ('v_33541662', .4, 2.2, .5), koel), vraag(['Wat trek', 'ik aan?'], ('v_7884012', 3, 1, .5), koel),
  vraag(['Ga ik nu,', 'of straks?'], ('v_5310961', 5.2, 1, .5), koel, 50), dict(n=70, c=('v_5310959', 10.35, 1, .5), g=mooi, t=[tk('Morgen', 480, T(140)), tk('weet je het.', 630, T(140))]), eind('7 januari in Google Play')],
 'zowerkthet': [dict(n=50, c=('v_8381081', 6.8, 1, .5), g=mooi, t=[tk('Je wilt lopen.', 1330, T(112)), tk('Maar wanneer?', 1450, T(112), 18)]),
  dict(n=80, c=('v_33541662', .4, 1.2, .5), g=donker, t=[tk('1', 440, S(170), 0, GOUD), tk('Kadans kiest je tijd.', 425, T(80), x=200), kaart(C+'/kaart.png', None, 660, 200, 520, 6)]),
  dict(n=80, c=('v_5310972', .3, .8, .5), g=donker, t=[tk('2', 440, S(170), 0, GOUD), tk('Je route, met de wind.', 425, T(76), x=200), kaart(APP+'route.jpg', (0, 390, 540, 900), 800, 130, 520, 6, 2)]),
  dict(n=80, c=('v_5310970', 1, 1, .5), g=donker, t=[tk('3', 440, S(170), 0, GOUD), tk('Lopen maar.', 425, T(92), x=200), kaart(APP+'opnemen.jpg', (0, 170, 540, 1010), 640, 210, 510, 6)]),
  dict(n=60, c=('v_5310969', 1.6, 1, .5), g=mooi, t=[tk('Klaar.', 1420, S(170))]), eind('Nu in Google Play', 80)],
}
PT = np.array([[476,112],[476,108],[445,108],[445,90],[262,90],[268,98],[262,115],[252,150],[234,148],[196,162],[192,195],[170,196],[160,215],[154,233],[122,240],[118,250],[84,268],[66,300],[66,315],[78,322],[78,380],[105,381],[176,384],[220,388],[272,312],[288,312],[290,291],[332,291],[336,197],[415,193],[415,165],[420,150],[453,148],[477,146],[477,114]], float)
def route(d, i, n, w):
    """Echte route (Amsterdamse Bos); kleur = looprichting t.o.v. de wind (1 = zuidwest, -1 = noordoost)."""
    kant, kop, sub = w; p = PT; p = np.stack([540+(p[:, 0]-272)*2.05, 930+(p[:, 1]-240)*2.05], 1)
    L = np.r_[0, np.cumsum(np.hypot(*np.diff(p, axis=0).T))]; u = np.linspace(0, L[-1], 401); q = np.stack([np.interp(u, L, p[:, k]) for k in (0, 1)], 1)
    v = np.diff(q, axis=0); v /= np.hypot(*v.T)[:, None]+1e-9; tegen = kant*(v@np.array([-.707, .707])); tegen = np.convolve(tegen, np.ones(15)/15, 'same')
    d.line([tuple(a) for a in q], fill=(255, 255, 255, 70), width=8); m = int(400*min(1, i/(n-25)))
    for k in range(m):
        c = (226, 92, 70, 255) if tegen[k] > .3 else (120, 190, 110, 255) if tegen[k] < -.3 else (225, 215, 195, 255)
        d.line([tuple(q[k]), tuple(q[k+1])], fill=c, width=22); d.ellipse([q[k][0]-11, q[k][1]-11, q[k][0]+11, q[k][1]+11], fill=c)
    x, y = q[m]; d.ellipse([x-24, y-24, x+24, y+24], fill=WIT)
    d.text((80, 440), kop, font=S(112), fill=WIT, anchor='ls')
    if i > n-45: d.text((80, 1480), sub, font=T(76), fill=WIT, anchor='ls')
    d.text((80, 1360), 'Rood: tegen', font=T(64), fill=(240, 120, 98, 255), anchor='ls'); d.text((560, 1360), 'Groen: mee', font=T(64), fill=(150, 215, 140, 255), anchor='ls')
    h = tegen[:200].mean(), tegen[200:].mean(); return h

def teken(s, i, im, B):
    laag = Image.new('RGBA', (W, H)); d = ImageDraw.Draw(laag); im = Image.fromarray(im[..., ::-1])
    if 'route' in s: route(d, i, s['n'], s['route'])
    if 'tel' in s:
        v = int(round(s['tel']*ease(i/14))); d.text((66, 1130), str(v), font=S(560), fill=GOUD if s['tel'] < 97 else WIT, anchor='ls')
    if 'balk' in s and i >= s['balk'][0]: q = 1-(i-s['balk'][0])/(s['balk'][1]-s['balk'][0]); d.rounded_rectangle([80, 1210, 80+920*max(.02, q), 1228], 9, fill=GOUD)
    for t in s.get('t', []):
        if t[0] == 't' and t[4] <= i < t[7]: d.text((t[6], t[2]), t[1], font=t[3], fill=t[5], anchor='ls')
        if t[0] == 'logo':
            k = B['k']; laag.paste(k, (80, 760), k); d.text((250, 893), 'Kadans', font=S(160), fill=WIT, anchor='ls')
        if t[0] == 'k' and i >= t[6]:
            _, p, vak, b, x, y, va, hoek = t; r = B[p]; q = ease((i-va)/12); im.paste(r, (x, int(y+(1-q)*1500)), r)
    a = np.asarray(laag).astype(np.float32); f = np.asarray(im).astype(np.float32); al = a[..., 3]
    if al.max(): f *= 1-.42*np.clip(cv2.resize(cv2.GaussianBlur(cv2.resize(al, (270, 480)), (0, 0), 14), (W, H))/255*1.5, 0, 1)[..., None]
    f = f*(1-a[..., 3:]/255)+a[..., :3]*a[..., 3:]/255; f += cv2.resize(np.random.default_rng(i).normal(0, 3, (H//2, W//2)).astype(np.float32), (W, H))[..., None]
    return np.clip(f, 0, 255).astype(np.uint8)

def main():
    sc = R[WAT]; tot = sum(s['n'] for s in sc); los = [int(x) for x in sys.argv[3].split(',')] if len(sys.argv) > 3 else None
    k = Image.open(A+'logo/k_goud.webp').convert('RGBA'); k = k.crop(k.getbbox()); B = {'k': k.resize((k.width*140//k.height, 140), Image.LANCZOS)}
    for s in sc:
        for t in s.get('t', []):
            if t[0] == 'k':
                r = Image.open(t[1]).convert('RGBA'); r = r.crop(t[2]) if t[2] else r; r = r.resize((t[3], r.height*t[3]//r.width), Image.LANCZOS)
                m = Image.new('RGBA', (r.width+24, r.height+24), (250, 246, 238, 255)); m.paste(r, (12, 12), r); B[t[1]] = m.rotate(t[7], expand=True, resample=Image.BICUBIC)
    if not los:
        wav = tempfile.mktemp('.wav'); knip = list(np.cumsum([0]+[s['n'] for s in sc])); subprocess.run([sys.executable, H_+'/muziek.py', WAT, wav, ','.join(map(str, knip))], check=True)
        ff = subprocess.Popen(f'ffmpeg -v error -y -f rawvideo -pix_fmt rgb24 -s {W}x{H} -r 25 -i - -i {wav} -vf format=yuv420p -c:v libx264 -preset medium -threads 2 -crf 21 -maxrate 11M -bufsize 22M -c:a aac -b:a 192k -af loudnorm=I=-14:TP=-1.5:LRA=11 -ar 44100 -shortest -movflags +faststart {UIT}'.split(), stdin=subprocess.PIPE)
    b = 0
    for s in sc:
        if not los or any(b <= x < b+s['n'] for x in los):
            n, t0, st, m = s['c']; fr = clip(n, t0, s['n'] if st else 1, st or 1, m)
            for i in range(s['n']):
                if los and b+i not in los: continue
                im = teken(s, i, s['g'](fr[i if st else 0]), B)
                if los: cv2.imwrite(f'{UIT}_{b+i:04d}.jpg', im[..., ::-1])
                else: ff.stdin.write(im.tobytes())
        b += s['n']
    if not los: ff.stdin.close(); ff.wait(); os.remove(wav)
    print(WAT, tot/25, 's')
if __name__ == '__main__': main()
