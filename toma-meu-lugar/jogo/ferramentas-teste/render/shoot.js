// uso: node shoot.js cena.json '{"nome":[px,py,pz,lx,ly,lz,fov]}' pastaSaida [largura altura]
const { chromium } = require('playwright');
const path = require('path');
const [scene, viewsJson, outDir, w, h] = process.argv.slice(2);
(async () => {
  const browser = await chromium.launch({ args: ['--use-gl=angle','--use-angle=swiftshader','--allow-file-access-from-files','--enable-unsafe-swiftshader'] });
  const page = await browser.newPage({ viewport: { width: +(w||1280), height: +(h||720) } });
  page.on('pageerror', e => console.log('error:', e.message));
  page.on('console', m => { if (!m.text().includes('GL Driver')) console.log('console:', m.text()); });
  await page.goto('file://' + path.resolve(__dirname, 'viewer.html') + '?scene=' + encodeURIComponent(scene));
  await page.waitForFunction('window.ready === true', { timeout: 300000 });
  for (const [name, v] of Object.entries(JSON.parse(viewsJson))) {
    await page.evaluate(v => window.view(...v), v);
    await page.screenshot({ path: `${outDir}/${name}.png` });
  }
  await browser.close();
})();
