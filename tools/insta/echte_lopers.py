# Maakt de vervangende Instagram-beelden (1080x1350) uit echte Pexels-foto's.
# python3 tools/insta/echte_lopers.py <map-met-pexels-fotos>   (vanuit de repo-root)
import json, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
W, H = 1080, 1350
F = 'assets/fonts/'
CREME, GOUD = (242, 234, 218), (201, 162, 90)
posts = json.load(open('marketing-2026-12/posts.json'))
k = Image.open('assets/logo/k_goud.webp').convert('RGBA')
k = k.resize((70, int(70 * k.height / k.width)))

def vul(im, fx, fy):
    w, h = im.size; r = W / H
    if w / h > r:
        nw = int(h * r); x = int((w - nw) * fx); im = im.crop((x, 0, x + nw, h))
    else:
        nh = int(w / r); y = int((h - nh) * fy); im = im.crop((0, y, w, y + nh))
    return im.resize((W, H), Image.LANCZOS)

def regels(d, tekst, font, breed):
    uit, r = [], ''
    for w in tekst.split():
        t = (r + ' ' + w).strip()
        if d.textlength(t, font=font) > breed and r: uit.append(r); r = w
        else: r = t
    return uit + [r]

for p in posts:
    im = vul(Image.open(f"{sys.argv[1]}/{p['pexels']}.jpg").convert('RGB'), p.get('fx', .5), p.get('fy', .5))
    # donker verloop onderin voor leesbaarheid
    g = Image.new('L', (1, H))
    for y in range(H):
        t = max(0, (y - H * .45) / (H * .55)); g.putpixel((0, y), int(235 * t ** 1.4))
    zwart = Image.new('RGB', (W, H), (14, 12, 10))
    im = Image.composite(zwart, im, g.resize((W, H)))
    d = ImageDraw.Draw(im)
    kop = ImageFont.truetype(F + 'Saira-ExtraBold.ttf', 92)
    sub = ImageFont.truetype(F + 'DMSans-Medium.ttf', 40)
    kr = regels(d, p['kop'], kop, W - 160)
    sr = regels(d, p['sub'], sub, W - 160)
    y = H - 110 - len(sr) * 52 - 24 - len(kr) * 100
    for r in kr: d.text((80, y), r, font=kop, fill=CREME); y += 100
    y += 24
    for r in sr: d.text((80, y), r, font=sub, fill=GOUD); y += 52
    im.paste(k, (W - 80 - k.width, 70), k)
    im.save(f"marketing-2026-12/posts/{p['nr']:02d}_{p['pexels']}.jpg", quality=92)
    print(p['nr'], p['kop'])
