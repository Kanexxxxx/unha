// node shootmany.js nome1 nome2 … : igual ao shootui, mas num navegador só (para vídeo)
const { chromium } = require('playwright'); const path = require('path'); const fs = require('fs');
(async () => { const b = await chromium.launch({ args: ['--allow-file-access-from-files'] }); let page;
  for (const n of process.argv.slice(2)) { const f = path.resolve('ui_' + n + '.json'); const d = JSON.parse(fs.readFileSync(f));
    page ||= await b.newPage({ viewport: { width: d.size[0]*1.5, height: d.size[1]*1.5 } });
    await page.goto('file://' + path.resolve(__dirname, 'ui.html') + '?ui=' + encodeURIComponent(f) + '&scale=1.5&bg=' + encodeURIComponent(path.resolve('shots4/milha_rua.png'))); await page.waitForFunction('window.ready === true', { timeout: 60000 }); await page.screenshot({ path: 'p_' + n + '.png' }); }
  await b.close(); })();
