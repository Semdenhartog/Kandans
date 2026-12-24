# Maakt een Instagram-verhaal (1080x1920): echte loper + echte advieskaart uit de app.
# python3 tools/insta/verhaal.py <foto.jpg> <fx> "<kop>" "<onderregel>" <uit.jpg>   (vanuit de repo-root)
# Bovenste 250 en onderste 340 px blijven vrij van tekst (daar staan de knoppen van Instagram).
import sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
W, H = 1080, 1920
F = 'assets/fonts/'
CREME, GOUD = (242, 234, 218), (201, 162, 90)
foto, fx, kop, sub, uit = sys.argv[1], float(sys.argv[2]), *sys.argv[3:6]

im = Image.open(foto).convert('RGB')
s = max(W / im.width, H / im.height)
im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
x, y = int((im.width - W) * fx), (im.height - H) // 2
im = im.crop((x, y, x + W, y + H))
g = Image.new('L', (1, H))
for y in range(H):
    boven = max(0, 1 - y / 1000) ** .7 * 215
    onder = max(0, (y - 900) / 1020) ** .8 * 235
    g.putpixel((0, y), int(max(boven, onder)))
im = Image.composite(Image.new('RGB', (W, H), (14, 12, 10)), im, g.resize((W, H)))

# echte advieskaart uit site/app/vandaag.jpg (tot en met gevoel/wind/regen)
kaart = Image.open('site/app/vandaag.jpg').convert('RGB').crop((31, 352, 509, 722))
b = 700
kaart = kaart.resize((b, round(kaart.height * b / kaart.width)), Image.LANCZOS)
m = Image.new('L', kaart.size, 0)
ImageDraw.Draw(m).rounded_rectangle((0, 0, *kaart.size), 40, fill=255)
kx, ky = (W - b) // 2, 1505 - kaart.height
sch = Image.new('L', (W, H), 0)
ImageDraw.Draw(sch).rounded_rectangle((kx, ky + 20, kx + b, ky + 20 + kaart.height), 40, fill=150)
im = Image.composite(Image.new('RGB', (W, H)), im, sch.filter(ImageFilter.GaussianBlur(30)))
im.paste(kaart, (kx, ky), m)

d = ImageDraw.Draw(im)
y = 270
f = ImageFont.truetype(F + 'Saira-ExtraBold.ttf', 104)
for r in kop.split('|'):
    d.text((80, y), r, font=f, fill=CREME); y += 112
f = ImageFont.truetype(F + 'DMSans-Medium.ttf', 40)
d.text((W / 2, 1530), sub, font=f, fill=GOUD, anchor='ma')
k = Image.open('assets/logo/k_goud.webp').convert('RGBA')
k = k.resize((70, int(70 * k.height / k.width)))
im.paste(k, (W - 80 - k.width, 285), k)
im.save(uit, quality=92)
