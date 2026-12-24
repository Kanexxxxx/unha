// node fundos.js [--prova] [ids] : pinta out/fd_<id>.png e out/fr_<id>.png (ou prova/<id>.png com o bicho por cima)
const { chromium } = require('playwright'); const path = require('path'); const fs = require('fs');
const src = fs.readFileSync(__dirname + '/../docs/docs.js', 'utf8'); const fam = eval('(' + src.match(/const fam = (\{.*?\});/s)[1] + ')');
(async () => { let css = ''; for (const [d, [n, w]] of Object.entries(fam)) { const f = path.resolve(__dirname, `../node_modules/@fontsource/${d}/files/${d}-latin-${w}-normal.woff2`); if (fs.existsSync(f)) css += `@font-face{font-family:'${n}';src:url(file://${f})}`; }
  const PV = process.argv.includes('--prova'); const pd = process.argv.slice(2).filter(a => a[0] !== '-');
  for (const q of ['/out', '/prova']) fs.mkdirSync(__dirname + q, { recursive: true });
  const b = await chromium.launch({ args: ['--allow-file-access-from-files'] });
  const nova = async () => { const p = await b.newPage({ viewport: { width: 1024, height: 512 } }); p.on('pageerror', e => console.log('erro', e.message)); await p.goto('file://' + __dirname + '/fundos.html'); await p.addStyleTag({ content: css }); await p.evaluate(async () => { for (const f of document.fonts) await f.load().catch(() => 0); }); return p; };
  const ps = await Promise.all([nova(), nova(), nova()]); const fila = pd.length ? pd : await ps[0].evaluate(() => window.lista()); const tot = fila.length;
  await Promise.all(ps.map(async p => { while (fila.length) { const id = fila.shift(); try { if (PV) { await p.evaluate(i => window.pinta(i, 'prova'), id); await p.waitForTimeout(60); await p.screenshot({ path: `${__dirname}/prova/${id}.png` }); } else { const tem = await p.evaluate(i => window.pinta(i, 'f'), id); await p.screenshot({ path: `${__dirname}/out/fd_${id}.png` }); if (tem) { await p.evaluate(i => window.pinta(i, 'p'), id); await p.screenshot({ path: `${__dirname}/out/fr_${id}.png`, omitBackground: true }); } } } catch (e) { console.log(id, e.message.split('\n')[0]); } } }));
  console.log(tot, 'cenas'); await b.close(); })();
