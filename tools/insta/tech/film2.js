// Montage van film 2: 27 s, 120 slagen/min. [begin, scène, fragment met loopbeeld]
const DAT=new URLSearchParams(location.search).get('d')||'Vanaf 7 januari in Google Play',IMG={};let t0=0;window.VOET='Tijden en cijfers zijn voorbeelden. Videobeelden: Pexels.';
const SC=[[0,plas,'plas'],[2,tel1,'tel1'],[4,tunnel],[6,netwerk],[8.5,minuten],[12,moment],[13.5,tel2,'tel2'],[15.5,veters,'veters'],[16.5,loop,'loop'],[18,u=>route(u*1.3)],[21,race,'race'],[22,duo,'duo'],[23,slot]];
const WIS=[[2,.7],[4,1],[6,.6],[8.5,.7],[9.6,.25],[10.4,.35],[11.2,.8],[12,1],[13.5,.7],[15.5,.8],[16.5,.7],[18,.7],[21,.7],[22,.5],[23,.8],[24.25,.3]];
const laad=f=>{const i=new Image;i.src=f;return i.decode().then(()=>i)},nr=n=>String(n).padStart(4,'0');
window.seek=async t=>{t0=t;let s=SC[0];for(const q of SC)if(t>=q[0]-1e-6)s=q;const u=t-s[0];if(s[2]){const n=nr(Math.round(u*30)+1);FR=await Promise.all([laad(`v/${s[2]}_${n}.jpg`),laad(`v/${s[2]}_r${n}.jpg`)])}
  X.setTransform(1,0,0,1,0,0);X.globalAlpha=1;X.globalCompositeOperation='source-over';X.fillStyle=NACHT;X.fillRect(0,0,W,H);s[1](u);afwerken(document.getElementById('c'),t,WIS)};
window.klaar=Promise.all([document.fonts.load('10px S'),document.fonts.load('10px M'),...[['k','k_goud.webp'],['kaart','kaart.png']].map(async([n,f])=>{IMG[n]=await laad(f)})]);
