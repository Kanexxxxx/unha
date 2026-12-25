// Oficina de olhos: cada bicho tem íris, pupila, contorno e brilho desenhados para ele.
// node olhos.js [ids…] -> out/<id>_<L|R>_{base,iris,cheio}.png (512², quadro = 1,5 x o tamanho do olho)
const { chromium } = require('playwright'); const fs = require('fs');
const D = require('./lista.js');
const T = Math.PI * 2, P = (a, r, x = 256, y = 256) => [x + Math.cos(a) * r, y + Math.sin(a) * r];
const f1 = v => v.toFixed(1), mix = (a, b, t) => '#' + [1, 3, 5].map(i => Math.round(parseInt(a.slice(i, i + 2), 16) * (1 - t) + parseInt(b.slice(i, i + 2), 16) * t).toString(16).padStart(2, '0')).join('');
// contornos do olho aberto: [caminho, o que a pálpebra de cima corta]
const FORMA = {
  redondo: 'M256 84C338 84 402 158 402 258 402 356 338 428 256 428 174 428 110 356 110 258 110 158 174 84 256 84Z',
  gordo: 'M256 70C352 70 416 150 416 252 416 360 346 434 256 434 166 434 96 360 96 252 96 150 160 70 256 70Z',
  quadrinho: 'M256 82C344 80 404 122 404 214 404 340 346 430 256 430 166 430 108 340 108 214 108 122 168 80 256 82Z', // topo reto, base fina
  amendoa: 'M104 286C124 172 200 104 282 104 366 104 412 176 418 236 404 344 338 414 252 414 170 414 116 362 104 286Z',
  caido: 'M112 196C164 116 252 92 318 118 384 146 420 214 418 300 404 384 336 430 258 428 168 424 104 330 112 196Z',
  sono: 'M96 240Q256 176 416 240C416 352 344 428 256 428 168 428 96 352 96 240Z',
  bravo: 'M98 178L404 268C400 356 336 422 254 422 158 422 96 330 98 178Z',
  fino: 'M84 300C130 206 220 160 300 172 372 182 420 214 436 232 416 330 340 384 254 384 176 384 112 356 84 300Z',
  bola: 'M256 96A162 162 0 1 1 255.9 96Z',
};
const estrela = (n, R, r, rot = 0, x = 256, y = 256) => 'M' + Array.from({ length: n * 2 }, (_, i) => P(rot - T / 4 + i / n * T / 2, i % 2 ? r : R, x, y).map(f1).join(' ')).join('L') + 'Z';
const PUPILA = {
  bola: r => `<circle cx="256" cy="256" r="${r}"/>`, oval: r => `<ellipse cx="256" cy="256" rx="${r * .78}" ry="${r * 1.12}"/>`,
  fenda: r => `<path d="M256 ${256 - r * 1.75}Q${256 + r * .62} 256 256 ${256 + r * 1.75} ${256 - r * .62} 256 256 ${256 - r * 1.75}Z"/>`,
  barra: r => `<rect x="${256 - r * 1.35}" y="${256 - r * .48}" width="${r * 2.7}" height="${r * .96}" rx="${r * .4}"/>`,
  estrela: r => `<path d="${estrela(5, r * 1.35, r * .66)}" stroke-width="${r * .3}" stroke-linejoin="round" stroke="currentColor"/>`, brilho: r => `<path d="${estrela(4, r * 1.6, r * .5)}" stroke-width="${r * .2}" stroke-linejoin="round" stroke="currentColor"/>`,
  coracao: r => `<path transform="translate(256 ${256 + r * .15}) scale(${r / 50})" d="M0 52C-70 6-62-52-26-54-8-54 0-38 0-30 0-38 8-54 26-54 62-52 70 6 0 52Z"/>`,
  semente: r => `<path d="M256 ${256 - r * 1.5}Q${256 + r * 1.35} ${256 + r * .5} 256 ${256 + r * 1.2} ${256 - r * 1.35} ${256 + r * .5} 256 ${256 - r * 1.5}Z"/>`,
  lua: r => `<path d="M${256 + r * .5} ${256 - r * 1.15}A${r * 1.25} ${r * 1.25} 0 1 0 ${256 + r * .5} ${256 + r * 1.15} ${r * .95} ${r * .95} 0 1 1 ${256 + r * .5} ${256 - r * 1.15}Z"/>`,
  chama: r => `<path d="M256 ${256 - r * 1.7}C${256 + r * .3} ${256 - r * .8} ${256 + r * 1.1} ${256 - r * .2} ${256 + r * .9} ${256 + r * .6} ${256 + r * .6} ${256 + r * 1.3} ${256 - r * .6} ${256 + r * 1.3} ${256 - r * .9} ${256 + r * .6} ${256 - r * 1.05} ${256 - r * .1} ${256 - r * .2} ${256 - r * .4} 256 ${256 - r * 1.7}Z"/>`,
  hex: r => `<path d="${Array.from({ length: 6 }, (_, i) => (i ? 'L' : 'M') + P(i / 6 * T + .52, r * 1.12).map(f1).join(' ')).join('')}Z"/>`,
  espiral: r => `<path fill="none" stroke="currentColor" stroke-width="${r * .34}" stroke-linecap="round" d="M${Array.from({ length: 40 }, (_, i) => P(i * .36, 4 + i * r * .034).map(f1).join(' ')).join('L')}"/>`,
};
// o que mora dentro da íris (recebe raio e cores): é aqui que o olho vira só daquele bicho
const reps = (n, fn) => Array.from({ length: n }, (_, i) => fn(i, i / n * T)).join('');
const M = {
  raios: (r, c) => reps(34, (i, a) => { const q = P(a, r * .42), w = P(a + .05, r * (.74 + .16 * (i * 7 % 5) / 4)); return `<path d="M${q.map(f1)}L${w.map(f1)}" stroke="${i % 3 ? c.c3 : c.c1}" stroke-width="${4 + i % 3 * 2}" stroke-linecap="round" opacity=".55"/>`; }),
  petala: (r, c) => reps(8, (i, a) => `<ellipse cx="256" cy="${256 - r * .62}" rx="${r * .2}" ry="${r * .32}" fill="${c.c3}" opacity=".75" transform="rotate(${a / T * 360} 256 256)"/>`),
  gomos: (r, c) => reps(9, (i, a) => `<path d="M256 ${256 - r * .4}Q${256 + r * .24} ${256 - r * .74} 256 ${256 - r * .9} ${256 - r * .24} ${256 - r * .74} 256 ${256 - r * .4}Z" fill="${c.c3}" opacity=".7" transform="rotate(${a / T * 360 + 10} 256 256)"/>`),
  ondas: (r, c) => [0, 1, 2, 3].map(k => `<path d="M${256 - r} ${256 + r * (.12 + k * .22)}${'q18-20 36 0t36 0'.repeat(6)}" stroke="${k % 2 ? c.c3 : '#ffffff'}" stroke-width="9" fill="none" opacity="${.7 - k * .1}"/>`).join(''),
  bolhas: (r, c) => [[-.5, .4, .1], [.45, .5, .14], [.1, .72, .09], [-.2, .62, .06], [.62, .12, .07], [-.68, .05, .08]].map(([x, y, q]) => `<circle cx="${256 + x * r}" cy="${256 + y * r}" r="${q * r}" fill="none" stroke="${c.c3}" stroke-width="7"/><circle cx="${256 + (x - .03) * r}" cy="${256 + (y - .03) * r}" r="${q * r * .3}" fill="#fff"/>`).join(''),
  estrelas: (r, c) => [[-.55, .35, .16], [.5, .45, .2], [.02, .72, .12], [.66, -.05, .1], [-.66, -.1, .1], [-.25, .68, .07]].map(([x, y, q]) => `<path d="${estrela(4, q * r, q * r * .36, 0, 256 + x * r, 256 + y * r)}" fill="${c.c3}"/>`).join(''),
  anel: (r, c) => `<circle cx="256" cy="256" r="${r * .66}" fill="none" stroke="${c.c3}" stroke-width="${r * .13}" opacity=".85"/>`,
  duplo: (r, c) => `<circle cx="256" cy="256" r="${r * .78}" fill="none" stroke="${c.c3}" stroke-width="${r * .07}" opacity=".9"/><circle cx="256" cy="256" r="${r * .56}" fill="none" stroke="${c.c1}" stroke-width="${r * .08}" opacity=".7"/>`,
  brasas: (r, c) => reps(16, (i, a) => `<path d="M256 ${256 - r * .46}Q${256 + r * .1} ${256 - r * .7} 256 ${256 - r * (.8 + .16 * (i % 2))} ${256 - r * .1} ${256 - r * .7} 256 ${256 - r * .46}Z" fill="${i % 2 ? c.c3 : '#fff2b0'}" opacity=".85" transform="rotate(${a / T * 360} 256 256)"/>`),
  bola: (r, c) => reps(5, (i, a) => `<path d="${Array.from({ length: 5 }, (_, k) => (k ? 'L' : 'M') + P(k / 5 * T - T / 4, r * .24, 256, 256 - r * .84).map(f1).join(' ')).join('')}Z" fill="${c.c1}" transform="rotate(${a / T * 360} 256 256)"/><path d="M256 ${256 - r * .4}V${256 - r * .62}" stroke="${c.c1}" stroke-width="8" transform="rotate(${a / T * 360} 256 256)"/>`),
  granulado: (r, c) => reps(18, (i, a) => { const q = P(a * 5.1, r * (.5 + .4 * (i * 5 % 7) / 6)); return `<rect x="-11" y="-4" width="22" height="9" rx="4.5" fill="${['#ff5a8a', '#ffd23a', '#5ad0ff', '#ffffff', '#7be05a'][i % 5]}" transform="translate(${q.map(f1)}) rotate(${i * 67})"/>`; }),
  crateras: (r, c) => [[-.5, .4, .17], [.5, .3, .13], [.1, .7, .15], [-.62, -.12, .1], [.62, -.24, .08]].map(([x, y, q]) => `<circle cx="${256 + x * r}" cy="${256 + y * r}" r="${q * r}" fill="${c.c1}" opacity=".5"/><path d="M${256 + (x - q) * r} ${256 + y * r}A${q * r} ${q * r} 0 0 0 ${256 + (x + q) * r} ${256 + y * r}" stroke="${c.c3}" stroke-width="6" fill="none"/>`).join(''),
  teclas: (r, c) => reps(14, (i, a) => `<rect x="${256 - r * .11}" y="${256 - r * .92}" width="${r * .22}" height="${r * .42}" rx="6" fill="${i % 2 ? '#fff6e0' : c.c1}" transform="rotate(${a / T * 360} 256 256)"/>`),
  escamas: (r, c) => [0, 1, 2].map(k => reps(12 - k * 2, (i, a) => { const q = P(a + k * .3, r * (.88 - k * .18)); return `<circle cx="${f1(q[0])}" cy="${f1(q[1])}" r="${r * .13}" fill="${k % 2 ? c.c2 : c.c3}" stroke="${c.c1}" stroke-width="4" opacity=".75"/>`; })).join(''),
  folha: (r, c) => reps(6, (i, a) => `<g transform="rotate(${a / T * 360} 256 256)"><path d="M256 ${256 - r * .42}C${256 + r * .26} ${256 - r * .56} ${256 + r * .16} ${256 - r * .84} 256 ${256 - r * .96} ${256 - r * .16} ${256 - r * .84} ${256 - r * .26} ${256 - r * .56} 256 ${256 - r * .42}Z" fill="${c.c3}" opacity=".8"/><path d="M256 ${256 - r * .46}V${256 - r * .88}" stroke="${c.c1}" stroke-width="5"/></g>`),
  favo: (r, c) => [[-.5, .32], [0, .62], [.5, .32], [-.5, -.3], [.5, -.3], [0, -.62]].map(([x, y]) => `<path d="${Array.from({ length: 6 }, (_, i) => (i ? 'L' : 'M') + P(i / 6 * T, r * .27, 256 + x * r, 256 + y * r).map(f1).join(' ')).join('')}Z" fill="${c.c3}" stroke="${c.c1}" stroke-width="6" opacity=".7"/>`).join(''),
  chuva: (r, c) => [[-.5, .2], [-.2, .55], [.2, .35], [.5, .1], [.42, .62], [-.55, .62]].map(([x, y]) => `<path transform="translate(${256 + x * r} ${256 + y * r}) scale(${r / 150})" d="M0-26Q20 6 0 14-20 6 0-26Z" fill="${c.c3}"/>`).join(''),
  raio: (r, c) => reps(6, (i, a) => `<path d="M256 ${256 - r * .4}l12-22-16-4 14-34" stroke="${c.c3}" stroke-width="9" fill="none" stroke-linejoin="round" transform="rotate(${a / T * 360} 256 256)"/>`),
  linhas: (r, c) => reps(5, i => `<path d="M${256 - r} ${256 + r * (-.5 + i * .27)}H${256 + r}" stroke="${c.c3}" stroke-width="8" opacity=".6"/>`),
  listras: (r, c) => reps(12, (i, a) => `<path d="M256 256L${P(a, r * 1.1).map(f1)}L${P(a + T / 24, r * 1.1).map(f1)}Z" fill="${c.c3}" opacity=".6"/>`),
  liso: () => '',
};
const BRILHO = {
  duplo: r => `<ellipse cx="${256 - r * .34}" cy="${256 - r * .4}" rx="${r * .33}" ry="${r * .38}" transform="rotate(-18 ${256 - r * .34} ${256 - r * .4})"/><ellipse cx="${256 + r * .4}" cy="${256 + r * .34}" rx="${r * .16}" ry="${r * .19}" transform="rotate(-18 ${256 + r * .4} ${256 + r * .34})"/><circle cx="${256 + r * .58}" cy="${256 + r * .02}" r="${r * .06}"/><circle cx="${256 - r * .1}" cy="${256 + r * .66}" r="${r * .05}"/>`,
  janela: r => `<g transform="translate(${256 - r * .36} ${256 - r * .42}) rotate(-12)"><rect x="${-r * .3}" y="${-r * .32}" width="${r * .27}" height="${r * .3}" rx="7"/><rect x="${r * .03}" y="${-r * .32}" width="${r * .27}" height="${r * .3}" rx="7"/><rect x="${-r * .3}" y="${r * .04}" width="${r * .27}" height="${r * .26}" rx="7"/><rect x="${r * .03}" y="${r * .04}" width="${r * .27}" height="${r * .26}" rx="7"/></g><circle cx="${256 + r * .46}" cy="${256 + r * .42}" r="${r * .1}"/>`,
  estrela: r => `<path d="${estrela(4, r * .46, r * .15, 0, 256 - r * .36, 256 - r * .4)}"/><circle cx="${256 + r * .44}" cy="${256 + r * .36}" r="${r * .12}"/><circle cx="${256 + r * .2}" cy="${256 + r * .62}" r="${r * .06}"/>`,
  coracao: r => `<path transform="translate(${256 - r * .36} ${256 - r * .4}) rotate(-14) scale(${r / 170})" d="M0 52C-70 6-62-52-26-54-8-54 0-38 0-30 0-38 8-54 26-54 62-52 70 6 0 52Z"/><circle cx="${256 + r * .44}" cy="${256 + r * .4}" r="${r * .11}"/>`,
  meia: r => `<path d="M${256 - r * .72} ${256 - r * .1}A${r * .74} ${r * .74} 0 0 1 ${256 + r * .06} ${256 - r * .74}Q${256 - r * .3} ${256 - r * .42} ${256 - r * .72} ${256 - r * .1}Z"/><circle cx="${256 + r * .4}" cy="${256 + r * .44}" r="${r * .1}"/>`,
  fino: r => `<circle cx="${256 - r * .34}" cy="${256 - r * .36}" r="${r * .17}"/><circle cx="${256 + r * .32}" cy="${256 + r * .36}" r="${r * .07}"/>`,
};
// cílios e pálpebras: por cima de tudo que é base
const cilio = (n, k = 1, q = 172) => Array.from({ length: n }, (_, i) => { const a = Math.PI * (1.12 + i * .1), L = 52 * k * (1 - i * .13), s = P(a, 90, 256, 262), e = P(a - .05, q + L, 256, 262), n1 = P(a + .07, q + 6, 256, 262), n2 = P(a - .1, q + 6, 256, 262); return `<path d="M${s.map(f1)}L${n1.map(f1)}Q${P(a + .02, q + L * .6, 256, 262).map(f1)} ${e.map(f1)}Q${P(a - .13, q + L * .4, 256, 262).map(f1)} ${n2.map(f1)}Z" fill="${'currentColor'}"/>`; }).join('');
function camadas(id, lado) {
  const d0 = D[id], fr = d0.forma || 'redondo'; const RG = { redondo: 158, gordo: 172, quadrinho: 158, amendoa: 150, caido: 156, sono: 146, bravo: 136, bola: 148, fino: 108 }[fr]; const fofo = !/bravo|bola|fino/.test(fr);
  const o = { forma: 'redondo', c1: '#5a3012', c2: '#c07a2a', c3: '#ffd87a', branco: '#fffdf6', r: RG, pupila: 'bola', rp: Math.round(RG * (fofo ? .5 : .4)), tema: 'raios', brilho: 'duplo', tinta: '#1b1426', borda: 15, cil: 0, y: { redondo: -8, gordo: -10, quadrinho: -14, amendoa: 2, caido: 0, sono: 26, bravo: 30, bola: 0, fino: 14 }[fr], x: 0, ...D[id] };
  const m = lado === 'L' ? '' : 'transform="matrix(-1 0 0 1 512 0)"', F = FORMA[o.forma], r = o.r, u = id + lado;
  const defs = `<defs><clipPath id="c${u}"><path d="${F}" ${m}/></clipPath><clipPath id="i${u}"><circle cx="256" cy="256" r="${r}"/></clipPath>
    <radialGradient id="g${u}" cx=".5" cy=".62" r=".66"><stop offset="0" stop-color="${mix(o.c2, o.c3, .55)}"/><stop offset=".5" stop-color="${o.c2}"/><stop offset="1" stop-color="${o.c1}"/></radialGradient>
    <linearGradient id="s${u}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${mix(o.c1, '#0c0616', .55)}" stop-opacity="1"/><stop offset=".3" stop-color="${mix(o.c1, '#0c0616', .4)}" stop-opacity=".78"/><stop offset=".56" stop-color="${o.c1}" stop-opacity=".2"/><stop offset=".7" stop-color="${o.c1}" stop-opacity="0"/></linearGradient>
    <linearGradient id="b${u}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${mix(o.branco, '#7a7ab8', .55)}"/><stop offset=".45" stop-color="${o.branco}"/><stop offset="1" stop-color="${mix(o.branco, '#c8b8d8', .22)}"/></linearGradient></defs>`;
  const sombraIris = `<g clip-path="url(#c${u})"><circle cx="${256 + o.x * (lado === 'L' ? 1 : -1)}" cy="${256 + o.y + 10}" r="${r + 9}" fill="${mix(o.branco, '#3a2a5a', .4)}" opacity=".45"/></g>`;
  const base = `${defs}${o.cil ? `<g ${m} color="${o.tinta}">${cilio(o.cil, o.cilk || 1, o.cilr || (o.forma === 'sono' ? 158 : o.forma === 'amendoa' ? 160 : 164))}</g>` : ''}<path d="${F}" ${m} fill="${o.tinta}" stroke="${o.tinta}" stroke-width="${o.borda * 2}" stroke-linejoin="round"/><path d="${F}" ${m} fill="${o.fundo || `url(#b${u})`}"/>${sombraIris}
    <g ${m} stroke="${o.tinta}" fill="none"><g clip-path="none"><path d="${F}" stroke-width="${o.borda * .7}"/></g>${o.extra ? o.extra : ''}</g>`;
  // a luz de baixo é o que dá vida: meia-lua clara que atravessa a íris
  const iris = `${defs}<circle cx="256" cy="256" r="${r}" fill="${o.contorno || mix(o.c1, '#0c0616', .45)}"/><g clip-path="url(#i${u})"><circle cx="256" cy="256" r="${r - 9}" fill="url(#g${u})"/>${M[o.tema](r - 9, o)}<path d="M${256 - r * .72} ${256 + r * .34}Q256 ${256 + r * 1.18} ${256 + r * .72} ${256 + r * .34} 256 ${256 + r * .78} ${256 - r * .72} ${256 + r * .34}Z" fill="${mix(o.c3, '#ffffff', .35)}" opacity=".75"/><circle cx="256" cy="256" r="${r - 9}" fill="url(#s${u})"/></g>
    <g fill="${o.cp || '#120a1c'}" color="${o.cp || '#120a1c'}">${PUPILA[o.pupila](o.rp)}</g>${o.miolo ? `<circle cx="256" cy="${256 + o.rp * .2}" r="${o.rp * .34}" fill="${o.miolo}"/>` : ''}<g fill="${o.cb || '#ffffff'}">${BRILHO[o.brilho](r)}</g>`;
  const dx = o.x * (lado === 'L' ? 1 : -1);
  const palp = o.palp ? `<g clip-path="url(#c${u})"><g ${m}><path d="${o.palp}" fill="${o.cpalp}"/><path d="${o.palp}" fill="none" stroke="${o.tinta}" stroke-width="13"/></g></g><path d="${F}" ${m} fill="none" stroke="${o.tinta}" stroke-width="${o.borda}"/>` : '';
  return { base: base + palp, iris, cheio: `${base}<g clip-path="url(#c${u})"><g transform="translate(${dx} ${o.y})">${iris}</g></g>${palp}<path d="${F}" ${m} fill="none" stroke="${o.tinta}" stroke-width="${o.borda * .8}"/>`, dx, dy: o.y, r };
}
(async () => {
  const ids = process.argv.slice(2).length ? process.argv.slice(2) : Object.keys(D); const b = await chromium.launch(), p = await b.newPage({ viewport: { width: 512, height: 512 } });
  const info = fs.existsSync('info.json') ? JSON.parse(fs.readFileSync('info.json')) : {};
  p.on('console', m => m.type() === 'error' && console.log(m.text()));
  for (const id of ids) for (const l of ['L', 'R']) { const c = camadas(id, l);
    for (const k of ['base', 'iris', 'cheio']) { await p.setContent(`<body style="margin:0;background:transparent"><svg xmlns="http://www.w3.org/2000/svg" width="512" height="512">${c[k]}</svg>`); await p.screenshot({ path: `out/${id}_${l}_${k}.png`, omitBackground: true }); }
    const F = FORMA[D[id].forma || 'redondo']; const tp = await p.evaluate(F => { const e = document.createElementNS('http://www.w3.org/2000/svg', 'path'); e.setAttribute('d', F); const n = e.getTotalLength(); return Array.from({ length: 72 }, (_, i) => { const q = e.getPointAtLength(n * i / 72); return [q.x, q.y]; }); }, F);
    info[id + '_' + l] = { x: c.dx, y: c.dy, r: c.r, tinta: D[id].tinta || '#1b1426', cil: D[id].cil || 0, volta: l === 'L' ? tp : tp.map(q => [512 - q[0], q[1]]) }; }
  fs.writeFileSync('info.json', JSON.stringify(info)); await b.close(); console.log(ids.length, 'pares de olhos');
})();
