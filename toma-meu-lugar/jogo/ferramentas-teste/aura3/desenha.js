// node desenha.js : cada camada vira out/<peca>__<camada>.png (512², transparente)
const { chromium } = require('playwright'), P = require('./pecas.js'), fs = require('fs');
(async () => { const b = await chromium.launch(), g = await b.newPage({ viewport: { width: 512, height: 512 } }), info = {};
  for (const [n, q] of Object.entries(P)) { info[n] = { alto: q.alto, centro: q.centro || 0, camadas: [] };
    for (const k of ['fora', 'meio', 'miolo', 'olho', 'tinta']) if (q[k]) { info[n].camadas.push(k); await g.setContent(`<body style="margin:0;background:transparent"><svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">${q[k]}</svg>`); await g.screenshot({ path: `out/${n}__${k}.png`, omitBackground: true }); } }
  fs.writeFileSync('out/info.json', JSON.stringify(info)); await b.close(); console.log(Object.keys(info).length, 'desenhos'); })();
