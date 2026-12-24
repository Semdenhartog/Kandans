// node tools/insta/week/maak.js <map met beelden.html, foto's en lettertypes> <uitmap>
const { chromium } = require('playwright');
(async () => {
  const [d, uit] = process.argv.slice(2), b = await chromium.launch(), p = await b.newPage({ viewport: { width: 1080, height: 1920 } });
  p.on('pageerror', e => { console.error(String(e)); process.exit(1); });
  await p.goto(`file://${d}/beelden.html`);
  const n = await p.evaluate('namen');
  for (let i = 0; i < n.length; i++) {
    const fout = await p.evaluate(i => toon(i), i); if (fout.length) console.log('PAST NIET', n[i][0], fout);
    await p.screenshot({ path: `${uit}/${n[i][0]}.jpg`, type: 'jpeg', quality: 92, clip: { x: 0, y: 0, width: 1080, height: n[i][1] } });
  }
  await b.close();
})();
