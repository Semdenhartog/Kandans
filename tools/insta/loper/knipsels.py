"""Maakt papieren uitknipsels van de loper: python3 knipsels.py <werkmap met in/ en knip/>."""
import cv2,numpy as np,glob,sys,os,json
D=sys.argv[1];fs=sorted(glob.glob(D+'/knip/*.png'));W,H,AX,AY=760,1060,380,400
def laad(f):
    a=cv2.imread(f.replace('knip/','in/').replace('.png','.jpg'));m=cv2.imread(f,0)
    n,l,s,_=cv2.connectedComponentsWithStats((m>90).astype('uint8'));k=1+s[1:,4].argmax()
    houd=cv2.dilate((l==k).astype('uint8'),np.ones((25,25)));m=(m*houd).astype(np.float32)
    ys,xs=np.where(m>128);y0,y1=ys.min(),ys.max();t=(ys>y0+.16*(y1-y0))&(ys<y0+.5*(y1-y0))
    return a,m,xs[t].mean(),y0
R=[laad(f) for f in fs];cx=np.array([r[2] for r in R]);cy=np.array([r[3] for r in R])
S=[]
for (a,m,x,y) in R:
    M=np.float32([[1,0,AX-x],[0,1,AY-330-y]]);S.append((cv2.warpAffine(a,M,(W,H)),cv2.warpAffine(m,M,(W,H))))
n=len(S);b,p=[f[-7:-4] for f in fs].index('087'),10;S[b+4]=S[[f[-7:-4] for f in fs].index('115')]  # cyclus 87-105, met de hand gekozen
os.makedirs(D+'/spr',exist_ok=True)
def bewaar(naam,a,m,rand,grijs,h=None,zw=0):
    m=np.clip((m-60)*1.6,0,255);A=m[...,None]/255
    if rand: r=cv2.GaussianBlur(cv2.dilate(m,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(2*rand+1,)*2)),(0,0),1.2)
    else: r=m
    c=a.astype(np.float32)
    if grijs:
        g=cv2.cvtColor(a,cv2.COLOR_BGR2GRAY).astype(np.float32);g=np.clip((g-40-zw)*(1.12+zw/90),0,255)[...,None]/255;c=np.array([30,34,38])*(1-g)+np.array([226,238,244])*g
    c=c*A+np.array([244,250,252])*(1-A);o=np.dstack([c,np.maximum(r,m)]).astype(np.uint8)
    if h: # voorvermenigvuldigd verkleinen, anders donkere randjes
        f=o.astype(np.float32);f[...,:3]*=f[...,3:]/255;f=cv2.resize(f,(round(W*h/H),h),interpolation=cv2.INTER_AREA);f[...,:3]/=np.maximum(f[...,3:],1)/255;o=np.clip(f,0,255).astype(np.uint8)
    cv2.imwrite(f'{D}/spr/{naam}.png',o)
for k in range(p):
    a,m=S[b+k]
    bewaar(f'k{k:02d}',a,m,5,False);bewaar(f'g{k:02d}',a,m,5,True);bewaar(f'm{k:02d}',a,m,16,True,360);bewaar(f's{k:02d}',a,m,0,True,120,45);bewaar(f'c{k:02d}',a,m,0,False,120)
    cv2.imwrite(f'{D}/spr/masker{k:02d}.png',m.astype('uint8'))
json.dump(dict(begin=int(fs[b][-7:-4]),n=p,ax=AX,ay=AY,w=W,h=H,plek={fs[i][-7:-4]:[float(cx[i]),float(cy[i]+330)] for i in range(n)}),open(D+'/loop.json','w'))
