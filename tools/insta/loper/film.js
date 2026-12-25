// "1.440 keer": één loper vertrekt elke minuut van 6 november 2022. Alles is papier en inkt; wie afvalt staat in data.js (echt weer, echte rekenregels).
const W=1080,H=1920,X=document.getElementById('c').getContext('2d'),PAPIER='#efe8da',INKT='#1c1a18',BLAUW='#2c5b84',WIT='#fffdf6',B={};
const cl=(x,a=0,b=1)=>Math.min(b,Math.max(a,x)),mix=(a,b,u)=>a+(b-a)*u,p=(t,a,b)=>cl((t-a)/(b-a)),io=u=>u*u*(3-2*u),uit=u=>1-(1-u)**3,inn=u=>u*u*u;
const rnd=i=>{const s=Math.sin(i*127.1+11.7)*43758.5453;return s-Math.floor(s)},laad=f=>{const i=new Image;i.src=f;return i.decode().then(()=>i)},n4=n=>String(n).padStart(4,'0'),n3=n=>String(n).padStart(3,'0'),kl=m=>`${String(m/60|0).padStart(2,'0')}:${String(m%60).padStart(2,'0')}`;
// de dag als bladzijde: 48 halve uren onder elkaar, 30 minuten naast elkaar
const KX=33,KY=37.4,WIN=635,TUN=740,plek=i=>[76+KX*(i%30+.5),58+KY*((i/30|0)+.5)],SCH=1/16;
const T={man:0,buiten:1.9,los:3.5,wijd:6.3,donker:6.9,nat:9.1,duik:11.1,tunnel:12.1,weg:15.0,terug:15.5,aftel:17.1,een:19.5,naar:20.7,plak:21.7,eind:24.3,klaar:27.6};window.T=T;
let L,af,rij,laatste;
function voorbereid(){L=LOOP;af=new Float64Array(1440).fill(1e9);const rest=[];
  for(let i=0;i<1440;i++){const r=i/30|0,k=i%30,o=DAG.o[i];if(o=='donker')af[i]=T.donker+(r<20?r*.075:(47-r)*.085)+k*.008;else if(o=='nat')af[i]=T.nat+(r-28)*.12+rnd(i)*.55;else rest.push(i)}
  rest.sort((a,b)=>DAG.s[a]-DAG.s[b]||rnd(a)-rnd(b));laatste=rest.slice(-60).filter(i=>i!=WIN);laatste.push(WIN);const kans=rest.filter(i=>!laatste.includes(i));
  kans.forEach(i=>af[i]=T.terug+.35+(i%30)*.022+rnd(i)*.25);af[TUN]=T.weg;
  laatste.slice(0,-1).forEach((i,n)=>af[i]=T.aftel+2.1*(1-(1-n/59)**.62));window.AF=laatste.map(i=>af[i]);
  B.wol=[...Array(48)].map((_,r)=>[...Array(62)].map((_,k)=>[rnd(r*99+k)*5-2.5,rnd(r*77+k+5)*5-2.5]))}
// camera: een houding is [zoom, verschuiving x, y]; ertussen één doorlopende beweging
const naar=(i,z,sx,sy)=>{const[x,y]=plek(i);return[z,sx-x*z,sy-y*z]},WIJD=[1,0,0];
const cam=(a,b,u)=>{if(u<=0)return a;if(u>=1)return b;const z=a[0]*(b[0]/a[0])**u,v=Math.abs(b[0]-a[0])<1e-6?u:(z-a[0])/(b[0]-a[0]);return[z,mix(a[1],b[1],v),mix(a[2],b[2],v)]};
function camera(t){const q=L.plek[n3(START)],A=naar(WIN,16,q[0],q[1]),V=naar(TUN,16*1.12,500,720),e=L.plek[n3(SLOT)],E=naar(WIN,16,e[0],e[1]);
  if(t<T.duik)return cam(A,WIJD,io(p(t,T.los+.25,T.wijd)));if(t<T.terug)return cam(WIJD,V,io(p(t,T.duik,T.tunnel)));if(t<T.naar)return cam(V,WIJD,io(p(t,T.terug,T.terug+1.1)));return cam(WIJD,E,io(p(t,T.naar,T.plak)))}
const START=77;let SLOT=99;
const fase=(i,b)=>{const o=i==WIN?((START-L.begin)/2-Math.floor(T.los*15)):Math.floor(rnd(i+7)*L.n);return(((b+o)%L.n)+L.n)%L.n};
function loper(i,t,C,b){const[z,tx,ty]=C;let[x,y]=plek(i),d=t-af[i],draai=0,sy=1,sx=1,al=1,o=DAG.o[i];x=x*z+tx;y=y*z+ty;const g=z*SCH;if(x<-500*g-60||x>W+500*g+60||y<-700*g||y>H+500*g)return;
  if(i!=WIN&&z>9&&t>T.duik&&t<T.terug+.4&&i!=TUN)al=1-p(z,9,15);
  if(d>0){if(o=='donker'){if(d>.12)return}
    else if(o=='nat'){const u=p(d,0,.55);sy=1-.86*inn(u);sx=1+.25*u;y+=z*21*inn(u);draai=-.25*u;al=1-p(d,.4,.62)}
    else if(i==TUN||t<T.aftel){const s=d*(i==TUN?1:.9+rnd(i));x+=(i==TUN?2600:1500)*s*s+120*s;y+=Math.sin(s*7+rnd(i)*6)*60*s-420*s*s*(rnd(i+3)-.25);draai=s*(5+rnd(i)*7);sx=Math.cos(s*9);if(d>1.4)return}
    else{y+=900*d*d*2.4;draai=(rnd(i)-.5)*5*d;if(d>1.2)return}}
  if(al<=0)return;const k=fase(i,b),nm=i==WIN?(g<.16?'c':'k'):g<.16?'s':g<.42?'m':'g',im=B[nm+String(k).padStart(2,'0')];
  X.save();X.translate(x,y);X.rotate(draai);X.scale(sx,sy);X.globalAlpha=al;if(g>.42){X.shadowColor='rgba(40,30,15,.35)';X.shadowBlur=14;X.shadowOffsetX=8;X.shadowOffsetY=12}X.drawImage(im,-L.ax*g,-L.ay*g,L.w*g,L.h*g);X.restore()}
function nacht(t,C){const[z,tx,ty]=C;X.fillStyle=INKT; // inktrol per halfuur, alleen waar het echt donker was
  for(let r=0;r<48;r++){let a=-1,e=-1;for(let k=0;k<30;k++)if(DAG.o[r*30+k]=='donker'){if(a<0)a=k;e=k}if(a<0)continue;const u=uit(p(t,af[r*30+a]-.05,af[r*30+a]+.3));if(u<=0)continue;
    const x0=(a?76+KX*a:-30),x1=mix(x0,e==29?1110:76+KX*(e+1),u),y0=58+KY*r-1,y1=y0+KY+2,w=B.wol[r];X.beginPath();
    for(let k=0;k<=30;k++)X.lineTo(mix(x0,x1,k/30)*z+tx,(y0+(r==0||DAG.o[(r-1)*30+Math.min(29,k)]!='donker'?w[k][0]:-3)-(r==0?80:0))*z+ty);
    for(let k=0;k<6;k++)X.lineTo((x1+w[k][1]*(u<1?9:3))*z+tx,mix(y0,y1,k/5)*z+ty);
    for(let k=30;k>=0;k--)X.lineTo(mix(x0,x1,k/30)*z+tx,(y1+(r==47||DAG.o[Math.min(1439,(r+1)*30+Math.min(29,k))]!='donker'?w[k+31][0]:3)+(r==47?90:0))*z+ty);X.fill()}}
function regen(t,C){if(t<T.nat-.5)return;const[z,tx,ty]=C;X.strokeStyle=BLAUW;X.lineCap='round';const y0=58+KY*28,y1=58+KY*34;
  for(let i=0;i<520;i++){const x=rnd(i)*1080,doel=mix(y0,y1,rnd(i+400)),st=T.nat-.45+rnd(i+90)*1.5,d=t-st;if(d<0)continue;const y=Math.min(doel,-80+d*2600),l=y<doel?90:15+rnd(i)*24;X.lineWidth=(1.1+rnd(i+8)*1.7)*z;X.globalAlpha=.85;X.beginPath();X.moveTo((x+l*.18)*z+tx,(y-l)*z+ty);X.lineTo(x*z+tx,y*z+ty);X.stroke()}X.globalAlpha=1}
function uren(C,al){const[z,tx,ty]=C;if(z>1.8||al<=0)return;X.font=`${17*z}px D`;X.textAlign='right';X.textBaseline='middle';X.globalAlpha=al;for(let u=0;u<24;u++){const y=(58+KY*(u*2+.5))*z+ty;X.fillStyle=DAG.o[u*60]=='donker'&&nu>af[u*60]+.1?WIT:INKT;X.fillText(String(u).padStart(2,'0'),60*z+tx,y)}X.globalAlpha=1}
let nu=0;const RO=[-.018,.011,-.008,.016,-.013];
function strook(s,t,a,b,y,{x=84,m=64,r=0}={}){if(t<a||t>=b)return;const d=t-a,k=d<.067?1.05:1;X.save();X.translate(x,y);X.rotate(RO[r%5]+(d<.067?.02:0));X.scale(k,k);X.font=m+'px D';const w=X.measureText(s).width;X.shadowColor='rgba(40,30,15,.3)';X.shadowBlur=10;X.shadowOffsetX=3;X.shadowOffsetY=5;X.fillStyle=WIT;X.beginPath();X.moveTo(-26,-m*.78);X.lineTo(w+24,-m*.82);X.lineTo(w+28,m*.66);X.lineTo(-23,m*.7);X.fill();X.shadowColor='transparent';X.fillStyle=INKT;X.textAlign='left';X.textBaseline='middle';X.fillText(s,0,0);X.restore()}
function vel(im,x,y,r,gat){const O=B.off,o=O.getContext('2d');o.globalCompositeOperation='source-over';o.clearRect(0,0,W,H);o.drawImage(im,0,0,W,H);if(gat){o.globalCompositeOperation='destination-out';o.drawImage(B['k'+gat[2]],gat[0]-L.ax,gat[1]-L.ay)}
  X.save();X.translate(W/2+x,H/2+y);X.rotate(r);X.shadowColor='rgba(40,30,15,.45)';X.shadowBlur=40;X.shadowOffsetY=18;X.drawImage(O,-W/2,-H/2);X.restore()}
function eind(u){const f=uit(p(u,0,.3));X.save();X.translate(540,mix(2700,560,f));X.rotate(-.028);X.shadowColor='rgba(40,30,15,.4)';X.shadowBlur=34;X.shadowOffsetX=8;X.shadowOffsetY=16;X.fillStyle=WIT;X.fillRect(-296,-478,592,956);X.shadowColor='transparent';X.drawImage(B.kaart,-280,-462,560,918);X.restore();
  if(u>.55){X.drawImage(B.k,84,1112,150,150*B.k.height/B.k.width);X.fillStyle=INKT;X.textAlign='left';X.textBaseline='middle';X.font='118px S';X.fillText('Kadans',262,1178)}
  if(u>.9){X.font='54px D';X.fillText('Weet wanneer je gaat.',88,1322)}if(u>1.2){X.font='40px D';X.fillText('Vanaf 7 januari in Google Play',88,1396)}
  X.font='23px D';X.globalAlpha=.62;['Weer: KNMI-station De Bilt, 6 november 2022. Beeld: Pexels.','De app rekent per uur en daarna in stappen van 5 minuten.','Het schermbeeld is een voorbeeld.'].forEach((s,i)=>X.fillText(s,88,1476+i*34));X.globalAlpha=1}
window.seek=async t=>{nu=t=Math.round(t*30)/30;const b=Math.floor(t*15+1e-6);X.setTransform(1,0,0,1,0,0);X.globalAlpha=1;X.fillStyle=PAPIER;X.fillRect(0,0,W,H);
  if(t<T.buiten){X.drawImage(await laad(`man/${n4(Math.round(t*30)+1)}.jpg`),0,0,W,H);strook('Hoe laat ga jij lopen?',t,0,9,1440,{r:0});return}
  const fr=START+Math.round((t-T.los)*30);if(t<T.los){X.drawImage(await laad(`in/${n3(fr)}.jpg`),0,0,W,H);strook('Hij wist het ook niet.',t,T.buiten+.15,9,1190,{r:1});return}
  const plakfr=SLOT+Math.round((t-T.plak-.27)*30);if(t>=T.plak+.27&&t<T.eind){X.drawImage(await laad(`in/${n3(plakfr)}.jpg`),0,0,W,H);strook('10:35',t,T.plak+.27,99,360,{m:190,r:3});strook('Morgen is het een andere minuut.',t,T.plak+1.25,99,545,{m:54,r:0});return}
  if(t<T.eind){const C=camera(t),[z]=C;uren(C,p(t,T.wijd-.5,T.wijd)*(t<T.naar?1:1-p(t,T.naar,T.naar+.3)));
    const v=[];for(let i=0;i<1440;i++)if(t<af[i]+1.5&&i!=WIN)v.push(i);const los=i=>t>af[i]&&DAG.o[i]!='donker'&&DAG.o[i]!='nat';v.forEach(i=>los(i)||loper(i,t,C,b));loper(WIN,t,C,b);nacht(t,C);regen(t,C);uren(C,t>T.donker?p(t,T.wijd-.5,T.wijd)*(t<T.naar?1:1-p(t,T.naar,T.naar+.3)):0);
    if(t>=T.tunnel-.15&&t<T.terug){const w=Math.min(95,Math.round((t-T.tunnel+.15)*30)),im=await laad(`wind/${n4(w)}.png`);X.save();X.beginPath();const x0=W*inn(p(t,T.weg+.12,T.terug-.03));X.rect(x0,0,W*uit(p(t,T.tunnel-.15,T.tunnel+.75))-x0,H);X.clip();X.drawImage(im,0,0);X.restore();loper(TUN,t,C,b)}
    v.forEach(i=>los(i)&&loper(i,t,C,b));
    if(t<T.los+.55){const u=inn(p(t,T.los,T.los+.55));vel(await laad(`in/${n3(START)}.jpg`),-260*u,2300*u,-.35*u,[...L.plek[n3(START)],String(fase(WIN,Math.floor(T.los*15))).padStart(2,'0')])}
    if(t>=T.plak){const u=uit(p(t,T.plak,T.plak+.23));const e=L.plek[n3(SLOT)];vel(await laad(`in/${n3(SLOT)}.jpg`),0,-2100*(1-u),.12*(1-u),[...e,String(fase(WIN,b)).padStart(2,'0')]);loper(WIN,t,C,b)}
    strook('Dus vertrekt hij elke minuut.',t,T.los+.6,T.wijd-.35,1190,{r:2});strook('1.440 keer.',t,T.wijd-.2,T.donker+.35,1190,{r:3,m:84});strook('Te donker.',t,T.donker+.5,T.nat-.15,900,{r:0,m:84});strook('Te nat.',t,T.nat+.15,T.duik+.2,800,{r:4,m:84});
    strook('Wind tegen.',t,T.tunnel+.35,T.weg+.1,1420,{r:1,m:84});strook('22 km/u uit het zuiden, om '+kl(TUN),t,T.tunnel+1.1,T.weg+.1,1540,{r:0,m:42});
    if(t>=T.aftel&&t<T.een+.1){const n=laatste.filter(i=>af[i]>t).length;strook(n>1?'Nog '+n+'.':'Nog 1.',t,T.aftel,T.een+.1,1190,{r:2,m:84})}
    if(t>=T.een+.35&&t<T.naar+.1){const[x,y]=plek(WIN);X.fillStyle=INKT;X.font='34px D';X.textAlign='left';X.textBaseline='middle';X.fillText('10:35',x+30,y+3)}
  }else eind(t-T.eind);
  X.globalCompositeOperation='multiply';X.drawImage(B.papier,0,0);X.globalCompositeOperation='source-over'};
window.klaar=(async()=>{await Promise.all([document.fonts.load('10px S'),document.fonts.load('10px D')]);L=LOOP;const ns=[];for(let k=0;k<L.n;k++)for(const s of['k','g','m','s','c'])ns.push([s+String(k).padStart(2,'0'),`spr/${s}${String(k).padStart(2,'0')}.png`]);
  await Promise.all([...ns,['papier','papier.png'],['kaart','kaart.png'],['k','k_goud.webp']].map(async([n,f])=>{B[n]=await laad(f)}));B.off=Object.assign(document.createElement('canvas'),{width:W,height:H});voorbereid();
  const nuf=fase(WIN,Math.floor((T.plak+.27)*15));SLOT=0;for(const f of Object.keys(L.plek).map(Number).sort((a,b)=>a-b))if(!SLOT&&f>=85&&((((f-L.begin)/2)%L.n)+L.n)%L.n==nuf)SLOT=f})();
