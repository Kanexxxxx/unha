// uso: node shootglb.js '[[arquivo,x,z,rotY],...]' '{"nome":[px,py,pz,lx,ly,lz,fov]}' pasta [w h]
const { chromium } = require('playwright'); const path = require('path');
const [items, views, outDir, w, h] = process.argv.slice(2);
(async () => {
  const b = await chromium.launch({ args: ['--use-gl=angle','--use-angle=swiftshader','--allow-file-access-from-files','--enable-unsafe-swiftshader'] });
  const p = await b.newPage({ viewport: { width: +(w||800), height: +(h||800) } });
  p.on('console', m => { if (!m.text().includes('GL Driver')) console.log(m.text()); });
  await p.goto('file://' + path.resolve(__dirname, 'preview.html') + '?clear=1&items=' + encodeURIComponent(items));
  await p.waitForFunction('window.ready === true', { timeout: 120000 });
  for (const [n, v] of Object.entries(JSON.parse(views))) { await p.evaluate(v => window.view(...v), v); await p.screenshot({ omitBackground: true, path: `${outDir}/${n}.png` }); }
  await b.close();
})();
