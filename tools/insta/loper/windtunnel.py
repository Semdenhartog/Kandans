"""Echte stromingsberekening (lattice-Boltzmann, D2Q9) rond het silhouet van de loper; rook als inktlijnen, zoals Mareys rookproeven uit 1901.
python3 windtunnel.py <werkmap> <aantal beelden>  -> wind/0000.png (inkt-dekking), 30 per seconde."""
import cv2,numpy as np,json,sys,os
from numba import njit,prange
D=sys.argv[1];N=int(sys.argv[2]);L=json.load(open(D+'/loop.json'));NX,NY,F=360,640,3;os.makedirs(D+'/wind',exist_ok=True)
Z=float(sys.argv[3]) if len(sys.argv)>3 else 1.12;PX,PY=500,720  # schaal en plek van het ankerpunt op 1080x1920
MA=[]
for k in range(L['n']):
    m=cv2.imread(f"{D}/spr/masker{k:02d}.png",0);M=np.float32([[Z/F,0,(PX-L['ax']*Z)/F],[0,Z/F,(PY-L['ay']*Z)/F]]);MA.append(cv2.GaussianBlur(cv2.warpAffine(m,M,(NX,NY)),(0,0),2.2).astype(np.float32))
cx=np.array([0,1,0,-1,0,1,-1,-1,1]);cy=np.array([0,0,1,0,-1,1,1,-1,-1]);w=np.array([4/9]+[1/9]*4+[1/36]*4);op=np.array([0,3,4,1,2,7,8,5,6]);U0=.095
@njit(parallel=True,fastmath=True)
def stap(f,g,vast,ux,uy,tau0):
    for y in prange(NY):
        for x in range(NX):
            q=np.empty(9)
            for i in range(9):
                a,b=x-cx[i],(y-cy[i])%NY
                if a<0 or a>=NX: q[i]=w[i]*(1+3*cx[i]*U0+4.5*(cx[i]*U0)**2-1.5*U0*U0) if a<0 else f[i,y,x]
                elif vast[b,a]: q[i]=f[op[i],y,x]
                else: q[i]=f[i,b,a]
            if vast[y,x]:
                ux[y,x]=0;uy[y,x]=0
                for i in range(9): g[i,y,x]=w[i]
                continue
            r=q.sum();u=(q[1]+q[5]+q[8]-q[3]-q[6]-q[7])/r;v=(q[2]+q[5]+q[6]-q[4]-q[7]-q[8])/r
            s=(u*u+v*v)**.5
            if s>.22: u*=.22/s;v*=.22/s
            ux[y,x]=u;uy[y,x]=v;uu=1.5*(u*u+v*v);xx=0.;xy=0.;yy=0.
            e=np.empty(9)
            for i in range(9):
                c=3*(cx[i]*u+cy[i]*v);e[i]=w[i]*r*(1+c+.5*c*c-uu);d=q[i]-e[i];xx+=cx[i]*cx[i]*d;xy+=cx[i]*cy[i]*d;yy+=cy[i]*cy[i]*d
            Q=(xx*xx+2*xy*xy+yy*yy)**.5;tau=.5*(tau0+(tau0*tau0+18*1.4142*.0256*Q/r)**.5)  # Smagorinsky
            for i in range(9): g[i,y,x]=q[i]-(q[i]-e[i])/tau
f=np.zeros((9,NY,NX));
for i in range(9): f[i]=w[i]*(1+3*cx[i]*U0+4.5*(cx[i]*U0)**2-1.5*U0*U0)
g=f.copy();ux=np.full((NY,NX),U0);uy=np.zeros((NY,NX));rij=np.arange(16,NY,11);lijn=[[] for _ in rij];rng=np.random.default_rng(3)
def meet(P):
    x=np.clip(P[:,0],0,NX-1.01);y=np.clip(P[:,1],0,NY-1.01);a=x.astype(int);b=y.astype(int);s=x-a;t=y-b
    h=lambda A:A[b,a]*(1-s)*(1-t)+A[b,a+1]*s*(1-t)+A[b+1,a]*(1-s)*t+A[b+1,a+1]*s*t
    return np.stack([h(ux),h(uy)],1)
S=26;WARM=110
for n in range(-WARM,N):
    for k in range(S):
        if k%4==0: u=(n%2+k/S)/2;q=n//2;vast=MA[q%L['n']]*(1-u)+MA[(q+1)%L['n']]*u>105  # houdingen vloeien in elkaar over
        stap(f,g,vast,ux,uy,.512);f,g=g,f
        if k%2==0:
            for j,r in enumerate(rij):
                if k%4==0: lijn[j].insert(0,np.array([0.,r]))
                P=np.array(lijn[j]);P=P+meet(P)*2;lijn[j]=[q for q in P if q[0]<NX-1.5]
    if n<0: continue
    im=np.zeros((1920,1080),np.uint8)
    for j,l in enumerate(lijn):
        P=np.array(l)*F;d=np.hypot(*np.diff(P,axis=0).T);knip=np.where(d>42)[0]
        for deel in np.split(P,knip+1):
            if len(deel)>2: cv2.polylines(im,[np.round(deel*16).astype(np.int32)],False,255,3,cv2.LINE_AA,4)
    cv2.imwrite(f'{D}/wind/{n:04d}.png',im)
print('max snelheid',np.hypot(ux,uy).max(),'nan',np.isnan(ux).any())
