// Het rekenhart in beeld. Namen, factoren en formules komen uit lib/domain/start_time_scoring.dart; de getallen zijn voorbeelden.
const VELD=['temperatuur','gevoel','regenkans','regen mm/u','windkracht','windrichting','windstoten','vocht','uv-index','weercode','daglicht','kwartierdata'];
const EENH=[[-2,14,'°'],[-6,12,'°'],[0,100,'%'],[0,4,' mm'],[4,38,' km/u'],[0,359,'°'],[12,62,' km/u'],[48,99,'%'],[0,3,''],[0,80,''],[0,1,''],[0,96,'']];
const waarde=(k,i,t)=>{const[a,b,e]=EENH[k],v=a+(b-a)*rnd(i*3.1+Math.floor(t*12+rnd(i)*9)*.37);return(e==' mm'?v.toFixed(1).replace('.',','):Math.round(v))+e};
const mono=(s,x,y,m,k,al,lijn='center')=>{if(al<=.02||m<3)return;X.font=m+'px M';X.textAlign=lijn;X.textBaseline='middle';X.fillStyle=k;X.globalAlpha=al;X.fillText(s,x,y);X.globalAlpha=1};
function tunnel(u){ // vlucht door een buis van weerdata
  const v=u*u*5+u*11;kijk(Math.sin(u*1.3)*.35,Math.cos(u)*.3,0,0,0,10,900,980);vlek(540,980,420,.4,'60,190,230');
  for(let i=0;i<54;i++){const z=((i*.8-v)%43+43)%43+.3,n=28,r=3.1;X.strokeStyle=i%6?IJS:GOUD;X.lineWidth=Math.min(6,9/z);X.globalAlpha=cl(1.1-z/36)*.42;X.beginPath();for(let j=0;j<n;j++){const a=j/n*6.2832+u*.4*(i%2?1:-1),b=a+6.2832/n*(i%3?1:.55);lijn([Math.cos(a)*r,Math.sin(a)*r,z],[Math.cos(b)*r,Math.sin(b)*r,z])}X.stroke();X.globalAlpha=1}
  const it=[];for(let i=0;i<620;i++){const z=((rnd(i)*46-v*(1+.25*rnd(i+77)))%46+46)%46+.7,a=rnd(i+300)*6.2832,r=1.5+rnd(i+600)*1.5;it.push([z,i,a,r])}it.sort((a,b)=>b[0]-a[0]);
  for(const[z,i,a,r]of it){const q=punt(Math.cos(a)*r,Math.sin(a)*r,z);if(!q||q[0]<-250||q[0]>1330||q[1]<-60||q[1]>1980)continue;const k=i%VELD.length,m=Math.min(92,q[2]*.17),al=cl(1.15-z/30)*cl((z-.7)*1.4);
    if(i%3)mono(waarde(k,i,t0),q[0],q[1],m,i%7==0?GOUD:'#c4f4ff',al);else mono(VELD[k],q[0],q[1],m*.72,IJS,al*.8);if(i%2)streep([Math.cos(a)*r,Math.sin(a)*r,z+.3],[Math.cos(a)*r,Math.sin(a)*r,z+1.4],i%7==0?GOUD:IJS,Math.min(3,q[2]*.006),al*.5)}
  X.fillStyle=NACHT;X.globalAlpha=.55;X.fillRect(0,300,W,220);X.globalAlpha=1;tekst(u<1?'Elke windvlaag.':'Elke bui.',408,u<1?128:190,'#fff',u<1?u:u-1)}
const FAC=[['warmte',0],['kou',6.2],['regen',14.4],['wind',11.8],['windstoten',10],['donker',10],['uv',0],['benauwd',0],['gladheid',20],['onweer',40]];
const FORM=['wind   = v · cos(θ) per routestuk','regen  = kans × 0,30 + mm × 8','kou    = (optimum − gevoel) × 2,5','score  = 100 − Σ straf'];
function netwerk(u){ // 12 metingen -> 10 factoren -> 1 score, met lopende signalen
  const dr=u*.55+.3,z=mix(11.5,8.6,io(p(u,0,2.6)));kijk(Math.sin(dr)*z,2.2+u*.7,-Math.cos(dr)*z,0,2.25,0,1180,890);vlek(540,700,760,.32,'40,150,200');vloer(IJS,-1.2,.2,14,1);
  const kring=(n,r,y,o)=>[...Array(n).keys()].map(i=>[Math.cos(i/n*6.2832+o)*r,y,Math.sin(i/n*6.2832+o)*r]);
  const A=kring(12,3.3,-.6,0),M=kring(24,2.7,1.2,u*.25),F=kring(10,2.15,3,-u*.2),T=[[0,5,0]],lg=[[A,M,.35],[M,F,.42],[F,T,1]];
  X.globalCompositeOperation='lighter';lg.forEach(([a,b,kans],l)=>a.forEach((q,i)=>b.forEach((r,j)=>{const s=rnd(i*31+j*7+l*911);if(s>kans)return;const op_=p(u,l*.18,l*.18+.35);streep(q,r,l==2?GOUD:IJS,l==2?3:1.5,(l==2?.6:.27)*op_);
    const f=(u*(1.5+s*2)+rnd(i+j*17))%1,g=Math.max(0,f-.16),pt=k=>[mix(q[0],r[0],k),mix(q[1],r[1],k),mix(q[2],r[2],k)];if(s<kans*.55||l==2)streep(pt(g),pt(f),l==2?LICHT:'#d5f8ff',l==2?7:4,.95*op_)})));X.globalCompositeOperation='source-over';
  const bol=(q,r,k,al=1)=>{const s=punt(...q);if(!s)return null;vlek(s[0],s[1],r*s[2]*3.2,.5*al,k==GOUD?'233,196,124':'95,227,255');X.fillStyle='#fff';X.globalAlpha=al;X.beginPath();X.arc(s[0],s[1],r*s[2],0,7);X.fill();X.strokeStyle=k;X.lineWidth=3;X.beginPath();X.arc(s[0],s[1],r*s[2]*2,0,7);X.stroke();X.globalAlpha=1;return s};
  A.forEach(q=>bol(q,.045,IJS));M.forEach(q=>bol(q,.03,IJS,.8));
  F.map((q,i)=>[bol(q,.06,GOUD),i]).filter(e=>e[0]).sort((a,b)=>a[0][0]-b[0][0]).forEach(([s,i],n)=>{const l=n<5,al=p(u,.3+(n%5)*.09,.45+(n%5)*.09),w=FAC[i][1]*(.8+.4*rnd(Math.floor(t0*15)+i*9));KAD.push([s,i,l,al,w])});
  for(const l of[true,false])KAD.filter(e=>e[2]==l).sort((a,b)=>a[1]-b[1]).forEach(([s,i,,al,w],n)=>{const y=520+n*132,x=l?40:810;if(al<=0)return;X.strokeStyle=GOUD;X.globalAlpha=.5*al;X.lineWidth=2;X.beginPath();X.moveTo(l?x+230:x,y+46);X.lineTo(l?x+262:x-32,y+46);X.lineTo(s[0],s[1]);X.stroke();
    X.fillStyle=NACHT;X.globalAlpha=.82*al;X.fillRect(x,y,230,100);X.globalAlpha=1;kader(x,y,230,100,FAC[i][1]?GOUD:IJS,.9*al,18);mono(FAC[i][0],x+18,y+32,28,'#fff',al,'left');mono(FAC[i][1]?'−'+w.toFixed(1).replace('.',','):'0,0',x+18,y+70,34,FAC[i][1]?GOUD:IJS,al,'left')});KAD.length=0;
  const s=bol(T[0],.12,GOUD);if(s){for(let j=0;j<3;j++){const r=(u*1.3+j/3)%1;X.strokeStyle=GOUD;X.globalAlpha=1-r;X.lineWidth=4;X.beginPath();X.ellipse(s[0],s[1],40+r*190,(40+r*190)*.34,0,0,7);X.stroke()}X.globalAlpha=1}
  X.fillStyle=NACHT;X.globalAlpha=.78;X.fillRect(70,1290,940,310);X.globalAlpha=1;kader(70,1290,940,310,IJS,.85);FORM.forEach((f,i)=>{const n=Math.floor(p(u,.25+i*.45,.65+i*.45)*f.length);if(n<=0)return;mono(f.slice(0,n)+(n<f.length?'█':''),110,1345+i*67,38,i==3?LICHT:'#c4f4ff',1,'left')});
  tekst('10 factoren.',330,170,'#fff',u)}
const KAD=[];
const val=m=>{const a=score(Math.floor(m/5)),b=score(Math.min(N-1,Math.floor(m/5)+1));return m==635?1:Math.min(.8,mix(a,b,m%5/5))};
function minuten(u){ // 24 x 60 = 1.440 vakjes; dezelfde stappen als de app: alle uren -> 3 beste uren -> 1 moment
  const s1=1.1,s2=1.9,s3=2.7,k=io(p(u,2.2,3.3)),dr=mix(-.75+u*.28,.12,k),r=mix(17.5,8,k),bx=(35-29.5)*.24,bz=(11.5-10)*.62;
  kijk(mix(0,bx,k)+Math.sin(dr)*r,mix(13,3.8,k),mix(0,bz,k)-Math.cos(dr)*r,mix(0,bx,k),mix(.4,1.4,k),mix(0,bz,k),1150,1010);vlek(540,1010,860,.25,u>s3?'233,196,124':'40,150,200');vloer(IJS,-.03,.16,18,1);
  const top=h=>h>=9&&h<=11,L=[];for(let h=0;h<24;h++)for(let m=0;m<60;m++){const x=(m-29.5)*.24,z=(11.5-h)*.62;L.push([ruimte(x,0,z)[2],h,m,x,z])}L.sort((a,b)=>b[0]-a[0]);
  for(const[d,h,m,x,z]of L){const i=h*60+m,b=i==635,op_=out(p(u,.04+Math.hypot(m-30,(h-12)*2)*.011,.04+Math.hypot(m-30,(h-12)*2)*.011+.3)),v=val(i);let H0=v*3.3*op_,al=.85,kl=v>.55?GOUD:v>.3?'#8fdcd8':IJS;
    if(u>=s1&&u<s2){const g=Math.abs((u-s1)/(s2-s1)*24-h);if(g<1.1){kl='#fff';H0*=1.35}}
    if(u>=s2&&!top(h)){const f=p(u,s2+rnd(i)*.3,s2+.25+rnd(i)*.35);H0*=1-f*.96;al=mix(.85,.22,f);if(f>.02&&f<.75)kl='#ff4d6a'}
    if(u>=s3&&top(h)&&!b){const f=p(u,s3+rnd(i)*.25,s3+.2+rnd(i)*.3);H0*=1-f*.86;al=mix(.85,.4,f);if(f>.02&&f<.7)kl='#ff4d6a'}
    if(b&&u>=s3)continue;const q=punt(x,0,z);if(!q)continue;streep([x,0,z],[x,H0+.04,z],kl,cl(q[2]*.15,1.5,34),al);if(al>.6){const e=punt(x,H0+.04,z);if(e){const w=cl(q[2]*.15,1.5,34);X.fillStyle='#fff';X.globalAlpha=.75;X.fillRect(e[0]-w/2,e[1]-2,w,3.5);X.globalAlpha=1}}}
  if(u>=s3){const w=u-s3,q=punt(bx,0,bz),hz=3.3*out(p(w,0,.3));for(let i=0;i<24;i++){const a=(1-i/24)**.6;streep([bx,hz*i/24,bz],[bx,hz*(i+1.05)/24,bz],GOUD,.34*q[2],.35*a);streep([bx,hz*i/24,bz],[bx,hz*(i+1.05)/24,bz],LICHT,.13*q[2],a)}vlek(q[0],q[1],440,.6)}
  const st=u<s1?['1.440','minuten',0]:u<s2?['24','uren doorgerekend',s1]:u<s3?['3','beste uren over',s2]:['1','minuut wint',s3];
  tekst(st[0],340,300,u>=s3?LICHT:'#fff',u-st[2]);tekst(st[1],525,82,u>=s3?GOUD:IJS,u-st[2]);
  if(u<s3){const x=110,y=1500;X.fillStyle=NACHT;X.globalAlpha=.75;X.fillRect(80,y-50,920,150);X.globalAlpha=1;kader(80,y-50,920,150,IJS,.85);const i=Math.floor(p(u,0,s3)*1439);mono('start '+uur(i)+'   straf '+(100*(1-val(i))).toFixed(1).replace('.',','),x,y,38,'#c4f4ff',1,'left');X.fillStyle=IJS;X.globalAlpha=.25;X.fillRect(x,y+48,860,12);X.globalAlpha=1;X.fillStyle=GOUD;X.fillRect(x,y+48,860*p(u,0,s3),12)}}
