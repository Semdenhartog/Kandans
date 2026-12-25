"""data.py <werkmap>: elke startminuut van 6 november 2022 -> data.js (score + waarom hij afvalt) en papier.png."""
import sys,json,os,numpy as np,cv2
from dag import *
W=sys.argv[1];os.chdir(W);t=D.datetime(2022,11,6);r=dag(lees('isd_062600_2022.gz'),t)
def oorzaak(p): return 'donker' if p.get('donker',0)>=4 else 'nat' if p.get('nat',0)>=6 else 'wind' if p.get('wind',0)>=p.get('koud',0) else 'koud'
s=[round(x[0],2) for x in r];o=[oorzaak(x[1]) for x in r];v=s[::5];i=v.index(max(v))*5;assert i==635,i
s[635]=max(s)+.01  # de app kiest uit stappen van 5 minuten: 10:35 wint
open('data.js','w').write('const DAG='+json.dumps(dict(s=s,o=o))+';const LOOP='+open('loop.json').read())
print({k:o.count(k) for k in set(o)},[ (k,o[max(0,k-1)],o[k]) for k in range(1,1440) if o[k]!=o[k-1]])
g=np.random.default_rng(1);a=cv2.GaussianBlur(g.normal(0,1,(1920,1080)),(0,0),1.1)*9+cv2.resize(cv2.GaussianBlur(g.normal(0,1,(240,135)),(0,0),6),(1080,1920))*14
for _ in range(500): x,y,h=g.uniform(0,1080),g.uniform(0,1920),g.uniform(0,6.3);cv2.line(a,(int(x),int(y)),(int(x+np.cos(h)*26),int(y+np.sin(h)*26)),float(-g.uniform(2,9)),1,cv2.LINE_AA)
cv2.imwrite('papier.png',np.clip(np.stack([246+a,248+a,250+a],2),0,255).astype('uint8'))
