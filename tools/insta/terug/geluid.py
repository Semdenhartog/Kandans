"""Muziek bij "Zelfde rondje": 150 slagen/min (1 slag = 10 beelden). Het terugspoelen is het eerste deel, letterlijk achterstevoren.
python3 geluid.py uit.wav"""
import numpy as np, sys
from scipy.io import wavfile
from scipy.signal import fftconvolve, butter, sosfilt
R = 48000; L = int(26.4*R); rng = np.random.default_rng(7); uit = np.zeros((L, 2)); sp = lambda b: int(b/25*R)
def filt(x, f, soort): return sosfilt(butter(2, f, soort, fs=R, output='sos'), x, axis=0)
def zet(z, x, t, v=1., pan=0.):
    a = int(t*R); x = x[:max(0, len(z)-a)]; z[a:a+len(x)] += (x[:, None]*np.array([1-pan, 1+pan]) if x.ndim == 1 else x)*v
def toon(m, d, helder=1.):
    f = 440*2**((m-69)/12); t = np.arange(int(d*R))/R; x = np.zeros_like(t)
    for k in range(1, 9):
        fk = f*k*np.sqrt(1+.0004*k*k)
        if fk < 9000: x += np.sin(2*np.pi*fk*t+k)*np.exp(-t*(1.1+k*.9)*(f/220)**.4)*helder**(k-1)/k**1.25
    return x*np.minimum(1, t/.004)*np.minimum(1, (d-t)/.05)
def trom(h=1.):
    t = np.arange(int(.42*R))/R; return np.sin(2*np.pi*(47*t+3.4*(1-np.exp(-t*32))))*np.exp(-t*9)*h
def tik(d=.05, f=6500): return filt(rng.normal(0, 1, int(.12*R)), f, 'high')*np.exp(-np.arange(int(.12*R))/R/d*3)
def klap(): x = filt(rng.normal(0, 1, int(.3*R)), [900, 5200], 'band'); return x*np.exp(-np.arange(len(x))/R*17)
t = np.arange(int(2.4*R))/R; galm = rng.normal(0, 1, (len(t), 2))*np.exp(-t*2.9)[:, None]; galm = filt(galm, [250, 5200], 'band'); galm /= np.sqrt((galm**2).sum())
def nat(z, m): return z+m*np.stack([fftconvolve(z[:, i], galm[:, i])[:len(z)] for i in (0, 1)], 1)
def laag(n, d): t = np.arange(int(d*R))/R; f = 440*2**((n-69)/12); return (np.sin(2*np.pi*f*t)+.35*np.sin(4*np.pi*f*t))*np.minimum(1, t/.03)*np.minimum(1, (d-t)/.1)
# deel 1: kaal en laag, mineur
E = 7.0; a = np.zeros((int(E*R), 2))
for i, (b, n) in enumerate(zip([0, 4, 8, 12], [38, 34, 31, 33])): zet(a, laag(n, 1.55), b*.4, .2)
for i in range(16):
    zet(a, trom(), i*.4, .5 if i % 2 == 0 else .3)
    if i >= 6: zet(a, tik(.02), i*.4+.2, .05)
for b, n in [(0, 62), (1.5, 65), (3, 69), (4, 58), (5.5, 65), (7, 69), (8, 55), (9.5, 62), (11, 67), (12, 57), (13, 64)]: zet(a, toon(n, 2.2, .55), b*.4, .2, .25*(-1)**int(b))
zet(a, klap(), 5.75, .5); a = nat(a, .5); f = int(.12*R); eind = int(6.75*R); a[eind-f:eind] *= np.linspace(1, 0, f)[:, None]; a[eind:] = 0; uit[:len(a)] += a
# terugspoelen: deel 1 achterstevoren, versneld bij razen en gewoon bij stilstand
b = a[:eind][::-1]; n = sp(350)-sp(190); fr = np.arange(n)/R*25
raas = np.interp(fr, [0, 20, 34, 58, 66, 76, 102, 110, 120, 144, 152, 160], [1, 2.6, .8, .8, 2.6, .8, .8, 2.8, .8, .8, 3, 3.4]); p = np.cumsum(raas) % (len(b)-2); i = p.astype(int)
x = b[i]*(1-(p-i))[:, None]+b[i+1]*(p-i)[:, None]; g = np.linspace(.75, 1.25, n)[:, None]; g[-int(.06*R):] *= np.linspace(1, 0, int(.06*R))[:, None]; uit[sp(190):sp(190)+n] += filt(x*g, 70, 'high')
for q in (224, 266, 310): zet(uit, trom(1.1), q/25, .55); zet(uit, tik(.03, 3000), q/25, .12)
# deel 2: open, majeur, volle cadans
z = np.zeros((L-sp(350)+R, 2)); AK = [(34, [58, 65, 70, 74]), (41, [57, 65, 69, 72]), (43, [58, 62, 67, 74]), (39, [55, 63, 67, 70])]
for m in range(7):
    s = m*1.6; n0, ak = AK[m % 4] if m < 6 else AK[0]
    if m == 6: [zet(z, toon(k, 3, .6), s, .22) for k in ak]; zet(z, trom(), s, .6); zet(z, laag(34, 2), s, .2); break
    for k in range(4):
        zet(z, laag(n0, .3), s+k*.4+.02, .2)
        if m or k % 2 == 0: zet(z, trom(), s+k*.4, .62)
        if m: zet(z, tik(.02), s+k*.4+.2, .09); zet(z, tik(.012), s+k*.4+.3, .04)
        if m and k % 2: zet(z, klap(), s+k*.4, .2)
    for j, k in enumerate([0, 2, 1, 3, 2, 1, 3, 2]): zet(z, toon(ak[k]+(12 if j in (3, 6) else 0), 1.6, .62), s+j*.2, .2 if j else .3, .3*(-1)**j)
z = nat(z, .4); uit[sp(350):] += z[:L-sp(350)]
uit = np.tanh(uit/np.abs(uit).max()*1.6); uit[-int(.9*R):] *= np.linspace(1, 0, int(.9*R))[:, None]
wavfile.write(sys.argv[1], R, (uit/np.abs(uit).max()*.89*32767).astype(np.int16))
