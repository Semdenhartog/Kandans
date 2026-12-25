"""Film "Zelfde rondje": echte beelden, de dag spoelt terug van 17:10 naar 10:35.
Algoritme: tijdens het terugspoelen toont elke beeldkolom een ander moment van de dag; bij stilstand vallen ze samen.
python3 film.py <clipmap> <uitmap> [deel aantal | b1,b2,...]"""
import cv2, numpy as np, sys, os
from PIL import Image, ImageDraw, ImageFont
C, U = sys.argv[1:3]; W, H, F = 1080, 1920, 25; N = 660
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../../assets/')
S = lambda n: ImageFont.truetype(A+'fonts/Saira-ExtraBold.ttf', n)
T = lambda n: ImageFont.truetype(A+'fonts/DMSans-SemiBold.ttf', n)
cv2.setNumThreads(2)

def clip(naam, begin, n, stap=1., midden=.5, zoom=1.):
    """n beelden vanaf begin (s), met snelheid stap, staand uitgesneden. Tussenbeelden worden gemengd."""
    v = cv2.VideoCapture(f'{C}/{naam}.mp4'); r = v.get(5); i0 = begin*r; uit = []; idx = [i0+k*stap*r/F for k in range(n)]
    v.set(1, int(i0)); p = int(i0); ok, a = v.read(); ok, b = v.read()
    for q in idx:
        while p < int(q):
            a = b; ok, nb = v.read(); b = nb if ok else b; p += 1
        f = a if stap >= 1 else cv2.addWeighted(a, 1-(q-p), b, q-p, 0)
        h, w = f.shape[:2]; bh = int(h/zoom); bw = min(w, int(bh*W/H)); x = int((w-bw)*midden); y = (h-bh)//2
        uit.append(cv2.resize(f[y:y+bh, x:x+bw], (W, H), interpolation=cv2.INTER_AREA if bw > W else cv2.INTER_CUBIC))
    return uit

def kleur(f, licht=1., warm=0., verz=1., contrast=1.):
    g = f.astype(np.float32)/255; g = np.clip(g*licht, 0, 1.4); g = (g-.42)*contrast+.42
    l = g@np.float32([.114, .587, .299]); g = l[..., None]+(g-l[..., None])*verz
    g *= np.float32([1-warm, 1, 1+warm]); g = np.where(g > .8, .8+.2*np.tanh((g-.8)/.2), g)
    return (np.clip(g, 0, 1)*255).astype(np.uint8)
guur = lambda f: kleur(f, .86, -.05, .72, 1.1)
mooi = lambda f: kleur(f, 1.16, .035, 1.1, 1.04)

VAK = [('v_5310966', 3.1, 60, .5, guur), ('v_5310963', 3.55, 40, .5, guur), ('v_5310962', .75, 30, .5, guur), ('v_5310971', 1.02, 45, .5, guur)]
SPRING = 190; AAN = 350
KNOP = [(0, 0, 1030), (34, 74, 1005), (60, 88, 995), (76, 128, 930), (104, 143, 910), (120, 186, 750), (146, 203, 735), (160, 226, 635)]  # beeld, plek op de band, klok

def band():
    """De dag achterstevoren op één band: plas, straat, gang, spiegelbeeld, schemering, regen, wolken, zij."""
    b = [guur(f) for n, s, k, m, _ in VAK[::-1] for f in clip(n, s+.05, {60: 20, 40: 12, 30: 10, 45: 14}[k], {60: 3, 40: 3, 30: 3, 45: 1.}[k], m)[::-1]]
    b += [kleur(f, .95, .02, .95) for f in clip('v_12259469', 5, 48, 16, .5)[::-1]]
    b += [kleur(f, 1.15, -.03, .8, 1.12) for f in clip('w_2491284', 3, 52, 1.1, .45)[::-1]]
    b += [kleur(f, 1.02, -.02, .85, 1.1) for f in clip('v_33541662', .4, 56, 2.4, .5)[::-1]]
    b += [mooi(f) for f in clip('v_5310961', 3.6, 44, 1.)]
    return b

def op(b, k):
    """k=0: plek op de band, k=1: klok. Oneven stukken lopen rustig door, even stukken razen."""
    for j, (p, q) in enumerate(zip(KNOP, KNOP[1:])):
        if b <= q[0]:
            e = (b-p[0])/(q[0]-p[0]); e = e if j % 2 else e*e*(3-2*e)
            return p[k+1]*(1-e)+q[k+1]*e
    return KNOP[-1][k+1]

def terug(B, b):
    m = op(b, 0); snel = max(0, (op(min(160, b+3), 0)-op(max(0, b-3), 0))/6-.75)
    spreid = min(62, snel*26); K = 60; kb = W//K; uit = np.empty((H, W, 3), np.uint8)
    for k in range(K):
        d = (k/(K-1)-.5)*(1 if b < 90 else -1); i = int(round(np.clip(m+d*spreid, 0, len(B)-1))); uit[:, k*kb:(k+1)*kb] = B[i][:, k*kb:(k+1)*kb]
    return uit

def tekst(d, s, y, f, vul=(255, 255, 255, 255), x=80): d.text((x, y), s, font=f, fill=vul, anchor='ls')
def klok(d, m, y, g, a=255):
    m = int(round(m)); f = S(g); c = g*.62; x = 72
    for z in f'{m//60:02d}:{m%60:02d}':
        b = c if z != ':' else g*.33; d.text((x+b/2, y), z, font=f, fill=(255, 255, 255, a), anchor='ms'); x += b
WOORD = [(34, 62, 'Te donker.'), (76, 106, 'Te nat.'), (120, 148, 'Te veel wind.')]
ease = lambda q: 1-(1-min(1, max(0, q)))**3

def beeld(n, G):
    im = None; laag = Image.new('RGBA', (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(laag)
    if n < SPRING:
        s = 0
        for v in G['voor']:
            if n < s+len(v): im = v[n-s]; break
            s += len(v)
        if im is None: im = G['voor'][-1][-1]
        y = 1290 if n < 60 else 590
        klok(d, 1030, y, 300)
        if n >= 168: tekst(d, 'Verkeerd moment.', y+120, T(112))
        else: tekst(d, 'Een rondje om', y-240, T(74))
    elif n < AAN:
        b = n-SPRING; im = terug(G['band'], b); klok(d, op(b, 1), 590, 300)
        for a, z, w in WOORD:
            if a <= b < z: tekst(d, w, 710, T(112))
    else:
        s = AAN
        for v in G['na']:
            if n < s+len(v): im = v[n-s]; break
            s += len(v)
        if n < 450: klok(d, 635, 590, 300)
        if 385 <= n < 450: tekst(d, 'Zelfde rondje.', 710, T(112))
        elif 450 <= n < 490: tekst(d, 'Zelfde rondje.', 335, T(100), (24, 22, 20, 255))
        elif 490 <= n < 530: tekst(d, 'Beter moment.', 1420, T(108))
    im = Image.fromarray(im[..., ::-1])
    if n >= 604:
        q = ease((n-604)/16); im = Image.blend(im, Image.new('RGB', (W, H), (20, 18, 16)), .5*q)
        k = G['kaart']; r = k.rotate(-2.2, expand=True, resample=Image.BICUBIC); im.paste(r, (72, int(270+(1-q)*1500)), r)
        if n >= 616:
            l = G['k']; laag.paste(l, (72, 1158), l); tekst(d, 'Kadans', 1266, S(118), x=212); tekst(d, 'Weet wanneer je gaat.', 1365, T(62))
        if n >= 628: tekst(d, 'Vanaf 7 januari in Google Play', 1440, T(44)); tekst(d, 'Tijden zijn een voorbeeld. Beeld: Pexels.', 1500, T(26), (255, 255, 255, 190))
    f = np.asarray(im).astype(np.float32); a = np.asarray(laag).astype(np.float32); al = a[..., 3]*(a[..., 0] > 128)
    if al.max() and n < 604: f *= 1-.42*np.clip(cv2.GaussianBlur(cv2.resize(al, (270, 480)), (0, 0), 14)/255*1.5, 0, 1).repeat(4, 0).repeat(4, 1)[..., None]
    f = f*(1-a[..., 3:]/255)+a[..., :3]*a[..., 3:]/255
    r = np.random.default_rng(n).normal(0, 3.2, (H//2, W//2)).astype(np.float32); f += cv2.resize(r, (W, H))[..., None]
    return np.clip(f, 0, 255).astype(np.uint8)[..., ::-1]

def laad(bl):
    G = {}
    if min(bl) < SPRING:
        G['voor'] = [[guur(f) for f in clip(n, s, k, 1., m)] for n, s, k, m, _ in VAK[:3]]
        p = [guur(f) for f in clip('v_5310971', .98, 26, 1.)]  # loopt uit in stilstand op de spat
        G['voor'].append([p[min(25, int(round(25*(1-(1-min(1, i/34))**1.35))))] for i in range(60)])
    if max(bl) >= SPRING and min(bl) < AAN: G['band'] = band()
    if max(bl) >= AAN:
        r = clip('v_5310959', 10.35, 78, 1.); G['na'] = [[mooi(f) for f in v] for v in (clip('v_5310961', 5.0, 100, 1.), clip('v_5310970', 3.4, 40, 1.), clip('v_5310969', 1.75, 40, 1.), r)]
        G['na'][-1] += [G['na'][-1][-1]]*60
        k = Image.open(f'{C}/kaart.png').convert('RGBA'); k = k.resize((500, k.height*500//k.width), Image.LANCZOS); m = Image.new('RGBA', (k.width+24, k.height+24), (250, 246, 238, 255)); m.paste(k, (12, 12), k); G['kaart'] = m
        k = Image.open(A+'logo/k_goud.webp').convert('RGBA'); k = k.crop(k.getbbox()); G['k'] = k.resize((k.width*118//k.height, 118), Image.LANCZOS)
    return G
if __name__ == '__main__':
    bl = [int(x) for x in sys.argv[3].split(',')] if ',' in sys.argv[3] else list(range(N))[int(sys.argv[3])*N//int(sys.argv[4]):(int(sys.argv[3])+1)*N//int(sys.argv[4])]
    os.makedirs(U, exist_ok=True); G = laad(bl)
    for n in bl: cv2.imwrite(f'{U}/{n:04d}.jpg', beeld(n, G), [1, 95])
