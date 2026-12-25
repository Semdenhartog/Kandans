// Scènes met echte loopbeelden (Pexels), met een scan die randen oplicht. FR = de twee beelden van dit moment, geladen in film2.js.
let FR=[];
function basis(u,{zoom=1,mx=540,my=960,scan=1.1,donker=.25}={}){X.save();X.translate(mx,my);X.scale(zoom,zoom);X.translate(-mx,-my);X.drawImage(FR[0],0,0,W,H);
  X.fillStyle=NACHT;X.globalAlpha=donker;X.fillRect(0,0,W,H);X.globalAlpha=1;const y=((u/scan)%1)*(H+500)-100,g0=y-520;
  X.save();X.beginPath();X.rect(0,g0,W,520);X.clip();X.globalCompositeOperation='lighter';X.drawImage(FR[1],0,0,W,H);X.globalAlpha=.6;X.drawImage(FR[1],0,0,W,H);X.restore();
  X.globalCompositeOperation='lighter';X.globalAlpha=.14;X.drawImage(FR[1],0,0,W,H);X.globalCompositeOperation='source-over';X.globalAlpha=1;
  const g=X.createLinearGradient(0,y-120,0,y);g.addColorStop(0,'rgba(95,227,255,0)');g.addColorStop(1,'rgba(95,227,255,.3)');X.fillStyle=g;X.fillRect(0,y-120,W,120);X.fillStyle='#d9f8ff';X.fillRect(0,y,W,4);X.restore();
  X.fillStyle='#000';X.globalAlpha=.13;for(let i=0;i<H;i+=5)X.fillRect(0,i,W,2);X.globalAlpha=1}
const schaduw=(y,h,a=.8)=>{const g=X.createLinearGradient(0,y,0,y+h);g.addColorStop(0,'rgba(4,7,13,0)');g.addColorStop(.35,`rgba(4,7,13,${a})`);g.addColorStop(1,`rgba(4,7,13,${a})`);X.fillStyle=g;X.fillRect(0,y,W,h)};
const meet=(naam,w,x,y,u,k=IJS)=>{if(u<0)return;const o=out(p(u,0,.25));X.fillStyle=NACHT;X.globalAlpha=.7*o;X.fillRect(x,y,300,118);X.globalAlpha=1;kader(x-30*(1-o),y-30*(1-o),300+60*(1-o),118+60*(1-o),k,o,22);mono(naam,x+20,y+34,26,k,o,'left');X.font='50px S';X.fillStyle='#fff';X.globalAlpha=o;X.textAlign='left';X.fillText(w,x+20,y+82);X.globalAlpha=1};
function plas(u){basis(u,{zoom:1.02+u*.03,scan:1.5});for(let i=0;i<150;i++){const z=.4+rnd(i)*.9,x=rnd(i+500)*1200-60,y=(rnd(i+900)*2100+u*2800*z)%2100-120;X.strokeStyle='#cfeeff';X.globalAlpha=z*.35;X.lineWidth=2;X.beginPath();X.moveTo(x,y);X.lineTo(x-10*z,y+90*z);X.stroke()}X.globalAlpha=1;
  schaduw(980,940,.72);tekst('1.440',1240,340,'#fff',u+.12,{sp:-6});tekst('minuten in een dag.',1440,96,IJS,u-.3)}
function straal(x,y,u,n=70){X.globalCompositeOperation='lighter';const g=X.createLinearGradient(x,y,x,y-900);g.addColorStop(0,'rgba(95,227,255,.6)');g.addColorStop(1,'rgba(95,227,255,0)');X.fillStyle=g;X.globalAlpha=cl(u*3)*.8;X.beginPath();X.moveTo(x-55,y);X.lineTo(x+55,y);X.lineTo(x+430,y-900);X.lineTo(x-430,y-900);X.fill();
  for(let i=0;i<n;i++){const f=(rnd(i)+u*(.5+rnd(i+9)))%1,s=(rnd(i+50)-.5)*2;mono(i%3?waarde(i%12,i,t0):VELD[i%12],x+s*mix(40,400,f),y-f*880,18+16*f,i%5?'#c4f4ff':GOUD,cl(u*3)*(1-f))}X.globalCompositeOperation='source-over'}
function tel1(u){const k=p(u,1.45,2)**3,x=575,y=1110;basis(u,{zoom:1.03+u*.03+k*9,mx:x,my:y,scan:1.6});if(k<.5){straal(x,y-20,u-.35);const o=out(p(u,.2,.5));kader(x-130-90*(1-o),y-110-90*(1-o),260+180*(1-o),220+180*(1-o),GOUD,o*(1-k*2),40);schaduw(1220,700,.8*(1-k*2));if(u<1.6){tekst('Eén is de beste',1390,122,LICHT,u-.1);tekst('om te gaan lopen.',1525,96,'#fff',u-.55)}}
  if(k>0){X.fillStyle='#bff2ff';X.globalAlpha=k*k;X.fillRect(0,0,W,H);X.globalAlpha=1}}
function tel2(u){basis(u,{zoom:1.02+u*.02,scan:1.7,donker:.32});const x=800,y=1520,k=out(p(u,.15,.65));straal(x,y,u,26);X.save();X.translate(0,560);X.scale(1,-1);schaduw(0,560,.75);X.restore();
  if(k>0)scherm(IMG.kaart,mix(x,470,k),mix(y,1255,k)+Math.sin(u*2.6)*8,570*k+4,934*k+6,mix(1.3,-.24+u*.12,k),cl(k*1.5),u);tekst('Je ziet waarom.',300,124,'#fff',u)}
function veters(u){basis(u,{zoom:1.02+u*.04,scan:1.1});schaduw(1180,740);tekst('Nu.',1430,300,LICHT,u-.08)}
function loop(u){basis(u,{zoom:1+u*.04,scan:1.2});meet('tempo','5:16 /km',60,1090,u-.1);meet('hartslag','152',720,1090,u-.35);meet('wind mee','14 km/u',60,1250,u-.6,GOUD);meet('regen','0 mm',720,1250,u-.85);schaduw(1330,590,.7);tekst('Precies goed.',1510,136,'#fff',u-.1)}
function race(u){basis(u,{zoom:1.02+u*.04,scan:.9,donker:.2});X.save();X.translate(0,860);X.scale(1,-1);schaduw(0,860,.8);X.restore();tekst('Zelfde rondje.',420,132,'#fff',u)}
function duo(u){basis(u,{zoom:1.02+u*.05,scan:.9,donker:.2});schaduw(1100,820,.75);tekst('Beter moment.',1400,132,LICHT,u)}
