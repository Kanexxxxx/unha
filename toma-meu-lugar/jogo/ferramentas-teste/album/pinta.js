// node pinta.js [ids] : desenha out/<id>.png (3 folhas ao mesmo tempo)
const { chromium } = require('playwright'); const path = require('path'); const fs = require('fs');
const src = fs.readFileSync(__dirname + '/../docs/docs.js', 'utf8'); const fam = eval('(' + src.match(/const fam = (\{.*?\});/s)[1] + ')');
(async () => { let css = ''; for (const [d, [n, w]] of Object.entries(fam)) { const f = path.resolve(__dirname, `../node_modules/@fontsource/${d}/files/${d}-latin-${w}-normal.woff2`); if (fs.existsSync(f)) css += `@font-face{font-family:'${n}';src:url(file://${f})}`; }
  const b = await chromium.launch({ args: ['--allow-file-access-from-files'] });
  const nova = async () => { const p = await b.newPage({ viewport: { width: 1024, height: 1024 } }); p.on('pageerror', e => console.log('erro', e.message)); await p.goto('file://' + __dirname + '/album.html'); await p.addStyleTag({ content: css }); await p.evaluate(async () => { for (const f of document.fonts) await f.load().catch(() => 0); }); return p; };
  const ps = await Promise.all([nova(), nova(), nova()]); const todas = await ps[0].evaluate(() => window.artes()); const a = process.argv.slice(2); const fila = a.length ? todas.filter(t => a.some(x => t.startsWith(x))) : todas; const n = fila.length;
  await Promise.all(ps.map(async p => { while (fila.length) { const id = fila.shift(); try { const [w, h] = await p.evaluate(i => window.desenha(i), id); await p.evaluate(() => window.imagens()); await p.waitForTimeout(40); await p.screenshot({ path: `${__dirname}/out/${id}.png`, omitBackground: true, clip: { x: 0, y: 0, width: w, height: h } }); } catch (e) { console.log('ERRO', id, e.message.slice(0, 200)); } } }));
  console.log(n, 'peças'); await b.close(); })();
