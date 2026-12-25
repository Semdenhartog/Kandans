"""Rekent elke startminuut van echte dagen (KNMI De Bilt, via NOAA ISD) door met de regels uit start_time_scoring.dart (easy, 45 min)."""
import gzip,glob,math,datetime as D,json,sys,re
OPT=(8.,16.);LUS=[(0,1),(60,1.5),(150,1),(200,1.2),(240,1),(300,1.3)]  # looprichting, km: een gewoon rondje
def lees(f):
    d={}
    for r in gzip.open(f,'rt',errors='ignore'):
        if r[41:46]!='FM-12': continue
        try: t=D.datetime.strptime(r[15:27],'%Y%m%d%H%M')
        except: continue
        wd,ws,T,dp=int(r[60:63]),int(r[65:69]),int(r[87:92]),int(r[93:98])
        if ws==9999 or T==9999 or dp==9999: continue
        mm=0.
        m=re.search(r'AA\d01(\d{4})',r)
        if m and m[1]!='9999': mm=int(m[1])/10
        g=re.search(r'OC1(\d{4})',r); T/=10;dp/=10;v=ws/10*3.6
        rh=100*math.exp(17.625*dp/(243+dp)-17.625*T/(243+T))
        e=rh/100*6.105*math.exp(17.27*T/(237.7+T)); at=T+.33*e-.7*ws/10-4
        code=[int(x) for x in re.findall(r'[AM]W\d(\d\d)\d',r)]
        d[t]=dict(T=T,f=at,v=v,d=wd if wd<999 else 0,mm=mm,h=rh,on=any(c in(17,29) or c>=95 for c in code),g=(int(g[1])/10*3.6 if g else 0))
    return d
def zon(dag):
    n=dag.timetuple().tm_yday;de=math.radians(-23.44*math.cos(2*math.pi*(n+10)/365));la=math.radians(52.1)
    h=math.degrees(math.acos((math.sin(math.radians(-.83))-math.sin(la)*math.sin(de))/(math.cos(la)*math.cos(de))))/15
    B=2*math.pi*(n-81)/364;eq=9.87*math.sin(2*B)-7.53*math.cos(B)-1.5*math.sin(B);m=12-5.18/15-eq/60;return m-h,m+h
def zomer(t):
    a=D.datetime(t.year,3,31);a-=D.timedelta((a.weekday()+1)%7);b=D.datetime(t.year,10,31);b-=D.timedelta((b.weekday()+1)%7)
    return a+D.timedelta(hours=1)<=t<b+D.timedelta(hours=1)
def straf(w,licht):
    p={}
    if w['f']>OPT[1]:p['warm']=(w['f']-OPT[1])*4.5
    elif w['f']<OPT[0]:p['koud']=(OPT[0]-w['f'])*2.5
    r=(60 if w['mm']>.1 else 0)*.3+min(20,w['mm']*8)
    if r:p['nat']=r
    tot=sum(k for _,k in LUS);hd=tl=0
    for b,k in LUS:
        c=w['v']*math.cos(math.radians(w['d']-b));hd+=max(0,c)*k/tot;tl+=max(0,-c)*k/tot
    e=max(0,hd-.4*tl)+.2*w['v'];q=max(0,e-4)*1.2
    if q:p['wind']=q
    if w['g']>50:p['wind']=p.get('wind',0)+10
    if not licht:p['donker']=10
    if w['h']>80 and w['f']>16:p['benauwd']=(w['h']-80)*.4
    if w['T']<=.5 and w['mm']>0:p['glad']=20
    if w['on']:p['onweer']=40
    return p
def op(d,t):
    a=t.replace(minute=0);b=a+D.timedelta(hours=1);A,B=d.get(a),d.get(b)
    if not A or not B:return None
    x=t.minute/60;w={k:A[k]*(1-x)+B[k]*x for k in('T','f','v','h')};w['d']=(A['d']+((B['d']-A['d']+180)%360-180)*x)%360
    w['mm']=B['mm'];w['on']=B['on'];w['g']=B['g'];return w  # regen/stoten horen bij het afgelopen uur
def dag(d,dt,stap=1):
    off=2 if zomer(dt+D.timedelta(hours=10)) else 1;op_,on=zon(dt);uit=[]
    for m in range(0,1440,stap):
        som={}
        for k in range(0,45,10):
            t=dt+D.timedelta(minutes=m+k)-D.timedelta(hours=off);w=op(d,t)
            if w is None:return None
            u=t.hour+t.minute/60
            for a,b in straf(w,op_<=u<=on).items():som[a]=som.get(a,0)+b/5
        uit.append((100-sum(som.values()),som))
    return uit
if __name__=='__main__':
    y=sys.argv[1];d=lees(f'isd_062600_{y}.gz');t=D.datetime(int(y),1,2)
    while t.year==int(y) and t.month<13:
        r=dag(d,t,5)
        if r:
            s=[x[0] for x in r];i=s.index(max(s))
            h=[max(x[1],key=x[1].get) if x[1] else '-' for x in r];n=sum(a=='nat' for a in h);w=sum(a=='wind' for a in h);q=sum(a=='donker' for a in h)
            if s[i]>=86 and i*5%60 and 480<=i*5<=1140 and n>=36 and w>=36 and q>20: print(t.date(),f'{i*5//60:02d}:{i*5%60:02d}',round(s[i]),'nat',n,'wind',w,'donker',q,'mediaan',round(sorted(s)[144]),'min',round(min(s)),round(op(d,t+D.timedelta(minutes=i*5-60))['f']))
        t+=D.timedelta(1)
