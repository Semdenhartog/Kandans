"""Geluid zonder muziek: voetstappen, regen, wind, papier. Loopt gelijk met T en af in film.js. python3 geluid.py tijden.json uit.wav"""
import json,sys,numpy as np,wave
from scipy.signal import butter,sosfilt,fftconvolve
J=json.load(open(sys.argv[1]));T=J['T'];AF=J['af'];CY=J['n']/15/2;SR=44100;DUR=T['klaar'];N=int(DUR*SR);g=np.random.default_rng(4);uit=np.zeros((N,2))
def fil(x,a,b): return sosfilt(butter(2,[a,b],'band',fs=SR,output='sos'),x)
def zet(x,t,v=1,pan=0):
    i=int(t*SR)
    if i<0 or i>=N:return
    x=x[:N-i];uit[i:i+len(x),0]+=x*v*(1-max(0,pan));uit[i:i+len(x),1]+=x*v*(1+min(0,pan))
def stap(): # hak, grind, afzet
    n=int(.2*SR);t=np.arange(n)/SR;f=g.uniform(62,84);x=np.sin(2*np.pi*(f*t+18*(1-np.exp(-t*40))/40*3))*np.exp(-t*34)*.9
    k=fil(g.normal(0,1,n),900,6500)*(np.exp(-t*60)*.5+np.exp(-((t-.055)/.02)**2)*.4)*(g.random(n)**3*2);return x+k*.55
ST=[stap() for _ in range(24)];S=lambda:ST[g.integers(24)]
def ruisband(d,a,b): return fil(g.normal(0,1,int(d*SR)),a,b)
def klik(): n=int(.05*SR);t=np.arange(n)/SR;return (np.sin(2*np.pi*1450*t)*np.exp(-t*150)*.5+fil(g.normal(0,1,n),2000,9000)*np.exp(-t*220)*.5)
def papier(d,op=False):
    n=int(d*SR);t=np.linspace(0,1,n);return fil(g.normal(0,1,n),700,7500)*(t**2 if op else np.sin(np.pi*t)**.7)*(.5+.5*np.abs(fil(g.normal(0,1,n),4,30))*6)
# buitenlucht onder de echte beelden
for a,b in((0,T['los']),(T['plak']+.27,T['eind'])):
    x=ruisband(b-a,250,2600)*.016;x*=np.minimum(1,np.minimum(np.arange(len(x)),np.arange(len(x))[::-1])/(.08*SR));zet(x,a)
t=T['buiten']
while t<T['eind']+1.6: # de winnaar loopt altijd door
    stil=T['tunnel']-.6<t<T['terug'];v=.16 if stil else .8 if (t<T['los']+.6 or t>T['een']-.2) else .4
    if t>T['eind']: v*=1-(t-T['eind'])/1.6
    zet(S(),t,v);t+=CY
# 1.440 lopers: het aantal stappen volgt hoeveel er in beeld en over zijn
def dichtheid(t):
    if t<T['los']+.3 or T['tunnel']-.1<t<T['terug']+.1 or t>T['een']: return 0
    op=min(1,max(0,(t-T['los']-.3)/2.3))**2
    if t>=T['terug']: op=1
    af=1 if t<T['donker'] else 1-.6*min(1,(t-T['donker'])/2) if t<T['nat'] else .4-.12*min(1,(t-T['nat'])/1.2) if t<T['terug']+.4 else .25*max(0,1-(t-T['terug']-.4)/1)
    r=sum(a>t for a in AF) if t>T['aftel'] else 60
    return op*af*900+(r-1)*2.7*(1 if t>T['terug'] else op)
t=T['los']
while t<T['een']:
    d=dichtheid(t)
    for _ in range(g.poisson(d*.02)): zet(S(),t+g.random()*.02,.055+.35/(d**.5+3),g.uniform(-.8,.8))
    t+=.02
zet(papier(.55),T['los'],.5);zet(papier(.24,True),T['plak'],.6);zet(S(),T['plak']+.22,1.6)
for r in range(10): zet(papier(.3),T['donker']+r*.13,.2,(-1)**r*.5)
x=ruisband(3.2,1200,9000);t=np.arange(len(x))/SR;x*=np.interp(t,[0,.5,1.6,2.2,3.2],[0,.1,.13,.05,0]);zet(x,T['nat']-.5)
for _ in range(260): zet(klik(),T['nat']-.4+g.random()*1.9,.05*g.random()+.02,g.uniform(-.9,.9))
d=T['terug']+1.5-T['duik'];n=int(d*SR);t=np.arange(n)/SR;vv=np.interp(t+T['duik'],[T['duik'],T['tunnel'],T['weg']-.2,T['weg'],T['weg']+.4,T['terug']+1,T['terug']+1.5],[0,.55,.75,1.5,1.2,.7,0]);w=g.normal(0,1,n)
zet((fil(w,160,520)*(1+.4*np.sin(2*np.pi*.9*t))+fil(w,520,900)*(.4+.3*np.sin(2*np.pi*1.7*t+1)))*vv*.5,T['duik']);zet(papier(.5),T['weg'],.7,.5)
for k,a in enumerate(AF[:-1]): zet(klik(),a,.25+.5*(k/59)**2,g.uniform(-.5,.5))
for a,v in((T['los']+.6,.3),(T['wijd']-.2,.4),(T['donker']+.5,.3),(T['nat']+.15,.3),(T['tunnel']+.35,.3),(T['eind']+.02,.6),(T['eind']+.55,.4),(T['eind']+.9,.25),(T['eind']+1.2,.25)): zet(klik(),a,v)
gal=g.normal(0,1,(int(.5*SR),2))*np.exp(-np.arange(int(.5*SR))/SR*11)[:,None];nat=np.stack([fftconvolve(uit[:,c],gal[:,c])[:N] for c in(0,1)],1);uit+=nat*.018
uit=np.tanh(uit*1.5);uit/=np.abs(uit).max()/.9
with wave.open(sys.argv[2],'wb') as f: f.setnchannels(2);f.setsampwidth(2);f.setframerate(SR);f.writeframes((uit*32767).astype('<i2').tobytes())
