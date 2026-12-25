// node render.js <map met film.html en beelden> <uitmap> <eerste> <stap> [losse seconden ...]
const { chromium } = require('playwright');
(async () => {
  const [map, uit, k, n, ...los] = process.argv.slice(2);
  const b = await chromium.launch({ args: ["--allow-file-access-from-files"] }), p = await b.newPage({ viewport: { width: 1080, height: 1920 } });
  p.on('pageerror', e => { console.error(String(e)); process.exit(1); });
  await p.goto('file://' + map + '/film.html'); await p.evaluate('klaar');
  const fr = los.length ? los.map(s => Math.round(s * 30)) : [...Array(+process.env.BEELDEN || 660).keys()].filter(i => i % n == k);
  for (const i of fr) { await p.evaluate(t => seek(t), i / 30); await p.screenshot({ path: `${uit}/${String(i).padStart(4, '0')}.jpg`, type: 'jpeg', quality: 95 }); }
  await b.close();
})();
