// node reels.js <map> <raad|route> <uitmap> <seconden> <eerste> <stap>
const { chromium } = require('playwright');
(async () => {
  const [d, r, uit, sec, k, n] = process.argv.slice(2), b = await chromium.launch(), p = await b.newPage({ viewport: { width: 1080, height: 1920 } });
  p.on('pageerror', e => { console.error(String(e)); process.exit(1); });
  await p.goto(`file://${d}/reels.html?r=${r}`); await p.evaluate('klaar');
  for (let i = +k; i < sec * 30; i += +n) { await p.evaluate(t => seek(t), i / 30); await p.screenshot({ path: `${uit}/${String(i).padStart(4, '0')}.jpg`, type: 'jpeg', quality: 94 }); }
  await b.close();
})();
