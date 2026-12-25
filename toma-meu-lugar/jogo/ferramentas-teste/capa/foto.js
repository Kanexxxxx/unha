// node foto.js spec.js [nomes…] : cada camada do spec vira out/<nome>.png transparente
const { chromium } = require('playwright'); const path = require('path'); const fs = require('fs');
(async () => { const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--allow-file-access-from-files', '--enable-unsafe-swiftshader'] });
  const E = require(path.resolve(process.argv[2])), so = process.argv.slice(3);
  for (const [n, d] of Object.entries(E)) { if (so.length && !so.includes(n)) continue; const p = await b.newPage({ viewport: { width: d.w, height: d.h }, deviceScaleFactor: d.pr || 1 }); p.on('pageerror', e => console.log(e.message)); p.on('console', m => /FALTA/.test(m.text()) && console.log(m.text()));
    await p.goto('file://' + __dirname + '/capa.html'); await p.waitForFunction('window.ready === true'); await p.evaluate(d => window.camada(d), d); await p.screenshot({ path: 'out/' + n + '.png', omitBackground: true }); await p.close(); console.log(n); }
  await b.close(); })();
