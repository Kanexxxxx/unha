// node retratos.js id1 id2 ... : retrato limpo 640x640 de cada bicho em docs/b/<id>.png
const { chromium } = require('playwright'); const path = require('path'); const fs = require('fs');
(async () => {
  const b = await chromium.launch({ args: ['--use-gl=angle','--use-angle=swiftshader','--allow-file-access-from-files','--enable-unsafe-swiftshader'] });
  const p = await b.newPage({ viewport: { width: 640, height: 640 } }); p.on('pageerror', e => console.log(e.message));
  await p.goto('file://' + path.resolve(__dirname, 'vista.html') + '?clear=1'); await p.waitForFunction('window.ready === true');
  const out = '../mesh/out/'; const all = fs.readdirSync(out);
  for (const id of process.argv.slice(2)) {
const vi = '../mesh/vivo/info_' + id + '.json'; // bicho em pedaços: junta todas as peças
    const cara = process.env.CARA || ''; const ks = fs.existsSync(vi) ? Object.keys(JSON.parse(fs.readFileSync(vi)).pecas).filter(n => !/^(Pisca|Feliz)/.test(n) || (cara && n.startsWith(cara))).map(n => n === 'Corpo' ? id : id + '__' + n) : all.filter(f => f === id + '.glb' || (f.startsWith(id + '__') && f.endsWith('.glb'))).map(f => f.slice(0, -4));
    await p.evaluate(ks => window.retrato(ks), ks); await p.screenshot({ path: 'docs/b/' + id + '.png', omitBackground: true });
  }
  await b.close();
})();
