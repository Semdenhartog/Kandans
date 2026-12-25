// Gereedschap voor de tech-film: camera, 3D-lijnen, tekst, gloed. Alles hangt alleen van t af, dus elk beeld is herhaalbaar.
const W=1080,H=1920,G=document.createElement('canvas');G.width=W;G.height=H;const X=G.getContext('2d');
const B1=document.createElement('canvas');B1.width=270;B1.height=480;const B2=document.createElement('canvas');B2.width=90;B2.height=160;
const cl=(x,a=0,b=1)=>Math.min(b,Math.max(a,x)),p=(t,a,b)=>cl((t-a)/(b-a)),out=x=>1-(1-x)**4,io=x=>x<.5?4*x**3:1-(2-2*x)**3/2,mix=(a,b,k)=>a+(b-a)*k;
const rnd=i=>{const s=Math.sin(i*127.1+11.7)*43758.5453;return s-Math.floor(s)};
const GOUD='#e9c47c',LICHT='#fff1cd',IJS='#5fe3ff',NACHT='#04070d';
let cam={x:0,y:0,z:0,yaw:0,pitch:0,f:1100,cy:H/2};
function kijk(x,y,z,tx,ty,tz,f=1100,cy=H/2){const dx=tx-x,dy=ty-y,dz=tz-z;cam={x,y,z,yaw:Math.atan2(dx,dz),pitch:Math.atan2(dy,Math.hypot(dx,dz)),f,cy}}
function ruimte(x,y,z){x-=cam.x;y-=cam.y;z-=cam.z;const c=Math.cos(cam.yaw),s=Math.sin(cam.yaw),a=x*c-z*s,b=x*s+z*c,d=Math.cos(cam.pitch),e=Math.sin(cam.pitch);return[a,y*d-b*e,y*e+b*d]}
const beeld=q=>[W/2+q[0]*cam.f/q[2],cam.cy-q[1]*cam.f/q[2],cam.f/q[2]],NAB=.12;
const punt=(x,y,z)=>{const q=ruimte(x,y,z);return q[2]<NAB?null:beeld(q)};
function lijn(a,b){let q=ruimte(...a),r=ruimte(...b);if(q[2]<NAB&&r[2]<NAB)return;if(q[2]<NAB||r[2]<NAB){const k=(NAB-q[2])/(r[2]-q[2]),m=[mix(q[0],r[0],k),mix(q[1],r[1],k),NAB];q[2]<NAB?q=m:r=m}q=beeld(q);r=beeld(r);X.moveTo(q[0],q[1]);X.lineTo(r[0],r[1])}
function streep(a,b,kleur,w,al){if(al<=.003)return;X.strokeStyle=kleur;X.lineWidth=w;X.globalAlpha=al;X.beginPath();lijn(a,b);X.stroke();X.globalAlpha=1}
function vlek(x,y,r,al,k='233,196,124'){const g=X.createRadialGradient(x,y,0,x,y,r);g.addColorStop(0,`rgba(${k},${al})`);g.addColorStop(1,`rgba(${k},0)`);X.fillStyle=g;X.fillRect(x-r,y-r,2*r,2*r)}
function vloer(kleur,y=0,al=.3,n=24,st=1,cx=0,cz=0){for(let i=-n;i<=n;i++){const a=al*(1-Math.abs(i)/n);streep([cx+i*st,y,cz-n*st],[cx+i*st,y,cz+n*st],kleur,1.6,a);streep([cx-n*st,y,cz+i*st],[cx+n*st,y,cz+i*st],kleur,1.6,a)}}
// tekst met een korte storing bij het verschijnen: u = seconden sinds het verschijnen
function tekst(s,y,maat,kleur,u=9,{font='S',al=1,sp=0,x=W/2,lijnuit='center',schaal=1}={}){if(u<0)return;X.save();X.font=`${maat}px ${font}`;X.letterSpacing=sp+'px';X.textAlign=lijnuit;X.textBaseline='middle';X.translate(x+sp/2*(lijnuit=='center'),y);const k=schaal*(1+.12*Math.exp(-u*12));X.scale(k,k);
  const st=Math.exp(-u*11);X.globalAlpha=al*cl(.35+u*9);if(st>.06){X.globalCompositeOperation='lighter';X.fillStyle='#ff3b5c';X.globalAlpha*=.6;X.fillText(s,-34*st,0);X.fillStyle='#19c8ff';X.fillText(s,34*st,4*st);X.globalCompositeOperation='source-over';X.globalAlpha=al*cl(.35+u*9)}
  X.fillStyle=kleur;X.fillText(s,0,0);X.restore()}
const kader=(x,y,w,h,k,al,l=34)=>{X.strokeStyle=k;X.globalAlpha=al;X.lineWidth=4;X.beginPath();for(const[a,b,c,d]of[[x,y,1,1],[x+w,y,-1,1],[x,y+h,1,-1],[x+w,y+h,-1,-1]]){X.moveTo(a+c*l,b);X.lineTo(a,b);X.lineTo(a,b+d*l)}X.stroke();X.globalAlpha=1};
// vlak met foto, gedraaid om de verticale as (in smalle stroken getekend)
function scherm(img,cx,cy,w,h,hoek,al,t){const n=160,c=Math.cos(hoek),s=Math.sin(hoek),D=2100,pt=u=>{const x=(u-.5)*w,z=D+x*s;return[cx+x*c*D/z,D/z]};X.globalAlpha=al;
  for(let i=0;i<n;i++){const a=pt(i/n),b=pt((i+1)/n),k=(a[1]+b[1])/2;if(b[0]<=a[0])continue;X.drawImage(img,img.width*i/n,0,img.width/n,img.height,a[0],cy-h/2*k,b[0]-a[0]+.8,h*k)}
  const a=pt(0),b=pt(1);X.beginPath();X.moveTo(a[0],cy-h/2*a[1]);X.lineTo(b[0],cy-h/2*b[1]);X.lineTo(b[0],cy+h/2*b[1]);X.lineTo(a[0],cy+h/2*a[1]);X.closePath();X.save();X.clip();
  X.fillStyle='#00121c';X.globalAlpha=al*.16;for(let y=cy-h;y<cy+h;y+=6)X.fillRect(0,y,W,2);const v=cy-h*.6+((t*.55)%1)*h*1.2,g=X.createLinearGradient(0,v-150,0,v+10);g.addColorStop(0,'rgba(95,227,255,0)');g.addColorStop(1,'rgba(150,238,255,.26)');X.globalAlpha=al;X.fillStyle=g;X.fillRect(0,v-150,W,160);X.restore();
  X.strokeStyle=LICHT;X.globalAlpha=al*.9;X.lineWidth=3;X.stroke();X.globalAlpha=1}
// afwerking: gloed, storing op de wissel, flits, korrelrand
function afwerken(C,t,wissels){const c=C.getContext('2d');c.globalCompositeOperation='source-over';c.globalAlpha=1;c.filter='none';c.drawImage(G,0,0);
  for(const[b,r,a]of[[B1,5,.4],[B2,5,.32]]){const q=b.getContext('2d');q.clearRect(0,0,b.width,b.height);q.filter=`blur(${r}px)`;q.drawImage(G,0,0,b.width,b.height);q.filter='none';c.globalCompositeOperation='lighter';c.globalAlpha=a;c.imageSmoothingQuality='high';c.drawImage(b,0,0,W,H)}
  c.globalCompositeOperation='source-over';c.globalAlpha=1;let k=0,z=0;for(const[w,h]of wissels){if(t>=w&&t<w+.17)k=Math.max(k,h*(1-(t-w)/.17));if(t>=w&&t<w+.12)z=Math.max(z,h*(1-(t-w)/.12)**2)}
  if(k>0)for(let i=0;i<9;i++){const y=rnd(i+t*30|0+i*7)*H,h=20+rnd(i*3+Math.round(t*30))*120;c.drawImage(C,0,y,W,h,(rnd(i*5+Math.round(t*30))-.5)*190*k,y,W,h)}
  if(z>0){c.globalAlpha=z*.75;c.fillStyle='#fff3d6';c.fillRect(0,0,W,H);c.globalAlpha=1}
  const g=c.createRadialGradient(W/2,H/2,700,W/2,H/2,1250);g.addColorStop(0,'rgba(0,0,0,0)');g.addColorStop(1,'rgba(0,0,0,.6)');c.fillStyle=g;c.fillRect(0,0,W,H)}
