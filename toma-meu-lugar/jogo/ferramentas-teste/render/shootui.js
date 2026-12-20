// uso: node shootui.js ui.json saida.png [fundo.png] [escala]
const { chromium } = require('playwright');
const path = require('path');
const fs = require('fs');
const [ui, out, bg, scale] = process.argv.slice(2);
(async () => {
  const data = JSON.parse(fs.readFileSync(ui));
  const s = +(scale || 2);
  const browser = await chromium.launch({ args: ['--allow-file-access-from-files'] });
  const page = await browser.newPage({ viewport: { width: data.size[0]*s, height: data.size[1]*s } });
  page.on('pageerror', e => console.log('error:', e.message));
  page.on('console', m => console.log('console:', m.text()));
  let url = 'file://' + path.resolve(__dirname, 'ui.html') + '?ui=' + encodeURIComponent(path.resolve(ui)) + '&scale=' + s;
  if (bg) url += '&bg=' + encodeURIComponent(path.resolve(bg));
  await page.goto(url);
  await page.waitForFunction('window.ready === true', { timeout: 60000 });
  await page.screenshot({ path: out });
  await browser.close();
})();
