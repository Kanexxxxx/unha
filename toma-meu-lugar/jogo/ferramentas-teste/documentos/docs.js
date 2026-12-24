// node docs.js [ids] : pinta docs/out/doc_<id>.png e docs/slots.json
const { chromium } = require('playwright'); const path = require('path'); const fs = require('fs');
const fam = { 'oswald':['Oswald',500], 'patrick-hand':['Patrick Hand',400], 'kalam':['Kalam',400], 'special-elite':['Special Elite',400], 'permanent-marker':['Permanent Marker',400], 'lobster':['Lobster',400], 'rye':['Rye',400], 'bungee':['Bungee',400], 'pacifico':['Pacifico',400], 'vt323':['VT323',400], 'creepster':['Creepster',400], 'abril-fatface':['Abril Fatface',400], 'alfa-slab-one':['Alfa Slab One',400], 'limelight':['Limelight',400], 'unifrakturcook':['UnifrakturCook',700], 'chewy':['Chewy',400], 'cabin-sketch':['Cabin Sketch',400], 'cinzel-decorative':['Cinzel Decorative',400], 'bangers':['Bangers',400], 'ultra':['Ultra',400], 'montserrat':['Montserrat',700], 'luckiest-guy':['Luckiest Guy',400] };
(async () => {
  let css = ''; for (const [d, [n, w]] of Object.entries(fam)) { const f = path.resolve(__dirname, `../node_modules/@fontsource/${d}/files/${d}-latin-${w}-normal.woff2`); if (!fs.existsSync(f)) { console.log('sem fonte', d); continue; } css += `@font-face{font-family:'${n}';src:url(file://${f})}`; }
  css += `@font-face{font-family:'Caveat';src:url(file://${require('child_process').execSync("find / -name 'Caveat-700-latin.woff2' -not -path '/proc/*' 2>/dev/null | head -1").toString().trim()})}`;
  const b = await chromium.launch({ args: ['--allow-file-access-from-files'] }); const p = await b.newPage({ viewport: { width: 640, height: 600 } });
  p.on('pageerror', e => console.log('erro', e.message)); p.on('console', m => console.log(m.text()));
  await p.goto('file://' + __dirname + '/docs.html'); await p.addStyleTag({ content: css }); for (const q of ['/out', '/prova']) fs.mkdirSync(__dirname + q, { recursive: true });
  await p.evaluate(async () => { for (const f of document.fonts) await f.load().catch(() => console.log('fonte', f.family)); });
  const R = JSON.parse(fs.readFileSync(__dirname + '/real.json')); const J = __dirname + '/slots.json'; const S = fs.existsSync(J) ? JSON.parse(fs.readFileSync(J)) : {}; const PV = process.argv.includes('--prova'); const pd = process.argv.slice(2).filter(a => a[0] !== '-'); const ids = pd.length ? pd : await p.evaluate(() => window.lista());
  for (const id of ids) { S[id] = await p.evaluate(([i, v, r]) => window.pinta(i, v, r), [id, PV, R[id]]); await p.screenshot({ path: `${__dirname}/${PV ? 'prova' : 'out'}/doc_${id}.png`, omitBackground: true }); }
  fs.writeFileSync(J, JSON.stringify(S, null, 1)); console.log(ids.length, 'documentos'); await b.close();
})();
