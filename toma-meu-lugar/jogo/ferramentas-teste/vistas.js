// node vistas.js ui_a.json ui_b.json ... : desenha de verdade o que há dentro de cada vitrine 3D da tela e grava bichos/v3_*.png
const { chromium } = require('playwright'); const path = require('path'); const fs = require('fs');
(async () => {
  const b = await chromium.launch({ args: ['--use-gl=angle','--use-angle=swiftshader','--allow-file-access-from-files','--enable-unsafe-swiftshader'] });
  const p = await b.newPage({ viewport: { width: 560, height: 560 } }); p.on('pageerror', e => console.log(e.message));
  await p.goto('file://' + path.resolve(__dirname, 'vista.html') + '?clear=1'); await p.waitForFunction('window.ready === true');
  for (const f of process.argv.slice(2)) { const d = JSON.parse(fs.readFileSync(f)); let n = 0; const fila = []; const anda = q => { if (q.v3 && q.v3.parts.length) fila.push(q); (q.c || q.ch || q.kids || []).forEach(anda); for (const k in q) if (Array.isArray(q[k]) && q[k][0] && typeof q[k][0] === 'object' && !['c','ch','kids'].includes(k)) q[k].forEach(x => x && typeof x === 'object' && anda(x)); }; anda(d);
    for (const q of fila) { const nome = 'v3_' + path.basename(f, '.json') + '_' + n++; await p.setViewportSize({ width: Math.max(64, Math.min(900, Math.round(q.s[0]*2))), height: Math.max(64, Math.min(900, Math.round(q.s[1]*2))) }); await p.evaluate(v => window.redim && window.redim(), 0); await p.evaluate(v => window.cena(v), q.v3); await p.screenshot({ path: 'bichos/' + nome + '.png', omitBackground: true }); q.vp = nome; delete q.v3; }
    fs.writeFileSync(f, JSON.stringify(d)); console.log(f, n); }
  await b.close();
})();