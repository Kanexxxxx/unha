// Páginas duplas do álbum: 1024 x 480. Cada lugar é colado num papel (ou pano, ou azulejo) diferente. O meio fica calmo: é onde entram as figurinhas.
const W = 1024, H = 480;
const grao = (o = .5) => `<rect width="${W}" height="${H}" fill="#000" filter="url(#gr)" opacity="${o}"/>`;
const dobra = () => ret(452, 0, 60, H, lg(['rgba(0,0,0,0)', 'rgba(20,8,0,.42)'], 1)) + ret(512, 0, 60, H, lg(['rgba(20,8,0,.34)', 'rgba(0,0,0,0)'], 1)) + ret(510, 0, 3, H, 'rgba(20,8,0,.5)') + ret(28, 0, 6, H, 'rgba(255,255,255,.05)');
const pag = (id, fn) => arte('pg_' + id, W, H, () => fn() + grao() + dobra());
const chao = (...c) => ret(0, 0, W, H, lg(c));
// letreiro com contorno e sombra
const let_ = (x, y, q, tam, f, c, b, rot = 0, bw = 9, sh = 5) => `<g transform="translate(${x} ${y}) rotate(${rot})" font-family="${FT[f]}" font-size="${tam}" text-anchor="middle"><text y="${sh}" fill="none" stroke="rgba(0,0,0,.4)" stroke-width="${bw}" stroke-linejoin="round">${q}</text><text fill="none" stroke="${b}" stroke-width="${bw}" stroke-linejoin="round">${q}</text><text fill="${c}">${q}</text></g>`;
const fita = (x, y, w, c, rot) => G(cam(`M${-w / 2} -11L${w / 2} -11L${w / 2 - 5} -4L${w / 2} 2L${w / 2 - 5} 11L${-w / 2} 11L${-w / 2 + 5} 4L${-w / 2} -3Z`, c), x, y, 1, rot, 'opacity=".82"');
const croche = (x, y, R, c) => cir(x, y, R * .9, 'none', `stroke="${c}" stroke-width="3"`) + [1, .74, .5].map((k, a) => seq(24 - a * 6, i => { const n = 24 - a * 6, t = i / n * 6.283; return cir(fx(x + Math.cos(t) * R * k), fx(y + Math.sin(t) * R * k), R * .1 * (1 - a * .12), 'none', `stroke="${c}" stroke-width="3.2"`); })).join('') + seq(12, i => { const t = i / 12 * 6.283; return tra(`M${x} ${y}L${fx(x + Math.cos(t) * R * .86)} ${fx(y + Math.sin(t) * R * .86)}`, c, 2.4); }) + cir(x, y, R * .16, c);
const formiga = (x, y, k, rot, carga) => G(eli(-9, 0, 6, 4.4, '#2a1410') + cir(0, 0, 3.4, '#2a1410') + cir(7, 0, 4, '#2a1410') + tra('M-2 0L-6 9M0 0L1 10M3 0L8 9M-2 0L-6-9M0 0L1-10M3 0L8-9M9-3L15-8M9 3L15 8', '#2a1410', 1.6) + (carga ? cam('M8-8C16-20 28-14 24-4 18-2 12-2 8-8Z', carga) : ''), x, y, k, rot);
const hibisco = (x, y, k, c, c2, rot = 0) => G(seq(5, i => G(cam('M0 0C-20-10-22-38-6-42 0-46 6-46 10-40 24-32 16-8 0 0Z', c) + tra('M0-4C-2-16 0-26 2-34M0-6C-7-16-10-24-10-30', c2, 1.6), 0, 0, 1, i * 72)) + tra('M0 0L14-20', '#ffe27a', 4) + seq(5, i => cir(12 + (i % 3) * 3, -16 - i * 2, 2.4, '#ffb52e')) + cir(0, 0, 6, c2), x, y, k, rot);
const vitoria = (x, y, k, rot, c = '#5fae3c', c2 = '#3c7f2c') => { const fat = (a, b, dy) => { let d = 'M0 0'; for (let i = 0; i <= 40; i++) { const t = .2 + i / 40 * 5.85; d += `L${fx(Math.cos(t) * a)} ${fx(dy + Math.sin(t) * b)}`; } return d + 'Z'; }; return G(eli(4, 10, 60, 42, 'rgba(0,20,16,.4)') + cam(fat(60, 43, 0), '#a63c5e') + cam(fat(55, 38, -2), c) + seq(11, i => { const t = .35 + i / 10 * 5.5; return tra(`M0-2L${fx(Math.cos(t) * 50)} ${fx(-2 + Math.sin(t) * 34)}`, c2, 2.2); }), x, y, k, rot); };
const cristal = (x, y, k, rot) => G(tra('M0-30V30M-26-15L26 15M-26 15L26-15M-7-24L0-17 7-24M-7 24L0 17 7 24M-24-6L-15-9-17-18M24 6L15 9 17 18M-24 6L-15 9-17 18M24-6L15-9 17-18', '#fff', 3.6), x, y, k, rot);

pag('terreiro', () => { const T = '#b5553a', T2 = '#9c4530';
  let q = ret(0, 0, W, H, '#c9653f') + seq(260, i => eli(fx(r(i) * W), fx(r(i + 400) * H), 3 + r(i * 3) * 8, 1.5 + r(i * 5) * 3, r(i * 7) > .5 ? T : '#d97a50', `opacity="${.25 + .5 * r(i * 9)}"`));
  q += seq(9, i => tra(`M${-20 + i * 130} ${470 - r(i) * 40}q40-8 80 2`, T2, 2));
  // caderno de receitas aberto, colado no terreiro
  q += [[26, 66, 462, 398, -1.1], [538, 60, 462, 402, .9]].map(([x, y, w, h, a], n) => G(ret(6, 8, w, h, 'rgba(40,8,0,.4)', 6) + ret(0, 0, w, h, '#fbf0d2', 5) + seq(18, i => ret(12, 26 + i * 21, w - 24, 1.6, 'rgba(90,130,190,.26)')) + ret(n ? w - 44 : 42, 0, 1.8, h, 'rgba(214,70,60,.45)') + seq(9, i => cir(n ? w - 16 : 16, 24 + i * 44, 7, '#a24a30')) , x, y, 1, a)).join('');
  q += croche(960, 440, 74, '#fff6e2') + croche(56, 430, 60, '#fff6e2');
  q += seq(11, i => formiga(372 + i * 24, 470 - 6 * Math.sin(i), .74, 4 * Math.sin(i * 2), i % 3 ? '' : ['#5fae3c', '#e8b23c', '#d8442e'][i % 3 + (i % 2)]));
  q += hibisco(24, 56, 1.05, '#e2323e', '#8c1026', -20) + hibisco(74, 34, .7, '#ff6d5e', '#a81c30', 30) + folha(48, 74, .42, '#3c8a3a', 150) + hibisco(1002, 70, .9, '#f6b22c', '#c9571c', 30) + folha(966, 40, .4, '#3c8a3a', -110);
  q += let_(262, 52, 'O Terreiro', 58, 'lob', '#ffe9b0', '#7a1f1c', -2, 13) + txt(770, 46, 'os primeiros, que ciscam na porta', 23, 'mao', '#fff2d0', 1);
  q += fita(478, 82, 64, '#f2c14a', 38) + fita(548, 76, 64, '#4aa6a0', -40); return q; });

pag('varanda', () => { let q = ret(0, 0, W, H, '#f4ead2') + azul(0, 0, W, 78, 39, '#f7f3e6', '#1e5aa8', '#e0a52c') + ret(0, 74, W, 9, '#1b3f78') + ret(0, 83, W, 5, 'rgba(0,0,0,.2)');
  q += ret(0, 88, W, 300, lg(['#f8efd9', '#efdcb6'])) + seq(60, i => eli(fx(r(i) * W), fx(100 + r(i + 90) * 270), 20 + 40 * r(i * 3), 6, '#e6cfa4', 'opacity=".35"'));
  q += ret(0, 388, W, 92, lg(['#a5322a', '#7e1f1e'])) + seq(12, i => tra(`M${i * 94 - 40} 480L${i * 86 + 30} 388`, 'rgba(255,210,190,.16)', 2.5)) + ret(0, 384, W, 7, '#c9a56a');
  // sombra do cobogó no reboco
  q += `<g opacity=".13">` + seq(7, i => seq(4, j => G(ret(-30, -30, 60, 60, '#6b3a1c', 8) + cir(0, 0, 21, '#f8efd9') + ret(-3, -30, 6, 60, '#6b3a1c') + ret(-30, -3, 60, 6, '#6b3a1c'), 596 + i * 64 + j * 14, 130 + j * 66))) + '</g>';
  const samb = (x, k, s) => tra(`M${x} 0V54`, '#6b4a30', 3) + seq(17, i => { const a = -1.5 + i / 16 * 3, L = (84 + 30 * r(i + s)) * k; const ex = Math.sin(a) * L, ey = 62 + Math.cos(a) * L * .85; return tra(`M${x} 60Q${fx(x + ex * .7)} ${fx(40)} ${fx(x + ex)} ${fx(ey)}`, ['#3f8f3c', '#2c6f34', '#62b04a'][i % 3], 4) + seq(7, m => { const t = .3 + m * .11, px = (1 - t) * (1 - t) * x + 2 * (1 - t) * t * (x + ex * .7) + t * t * (x + ex), py = (1 - t) * (1 - t) * 60 + 2 * (1 - t) * t * 40 + t * t * ey; return eli(fx(px), fx(py), 9 * k, 3, ['#3f8f3c', '#2c6f34', '#62b04a'][i % 3], `transform="rotate(${fx(a * 40 + (m % 2 ? 50 : -50))} ${fx(px)} ${fx(py)})"`); }); }) + cam(`M${x - 24} 50H${x + 24}L${x + 16} 82H${x - 16}Z`, '#b8623a') + ret(x - 27, 46, 54, 9, '#cf7748', 4);
  q += samb(72, 1, 1) + samb(956, 1.05, 7);
  q += G(ret(-168, -34, 336, 68, '#12305e', 10) + ret(-162, -29, 324, 58, '#f9f6ec', 7) + ret(-155, -23, 310, 46, 'none', 5, 'stroke="#1e5aa8" stroke-width="3"') + txt(0, 17, 'VARANDA, 27', 43, 'osw', '#174a90') + cir(-148, 0, 4, '#8a97a8') + cir(148, 0, 4, '#8a97a8'), 300, 50, 1, -1.5);
  q += G(ret(4, 6, 270, 40, 'rgba(60,20,0,.35)', 3) + ret(0, 0, 270, 40, '#ffe9a3', 2) + txt(135, 28, 'quem mora do portão pra dentro', 21, 'mao', '#5a3416'), 640, 22, 1, 1.5) + fita(775, 24, 56, '#d8442e', -4);
  // chinelo esquecido e rodo
  q += G(eli(0, 0, 13, 27, '#2f6fc0') + tra('M-8-4L0-15 8-4', '#ffd34a', 4), 470, 446, 1, 70) + G(eli(0, 0, 13, 27, '#2f6fc0') + tra('M-8-4L0-15 8-4', '#ffd34a', 4), 552, 440, 1, 110); return q; });

pag('feira', () => { let q = ret(0, 0, W, H, '#dfd5bd');
  // jornal de embrulho
  q += seq(8, c => seq(34, l => { const x = 18 + c * 126; if (c % 3 === 1 && l > 8 && l < 18) return ''; return ret(x, 100 + l * 11, 108 - (l % 6 === 5 ? 50 * r(c * 9 + l) : 0), 3.4, 'rgba(60,56,50,.2)'); })) + seq(3, i => ret(144 + i * 378, 196, 108, 104, 'rgba(60,56,50,.14)')) + txt(250, 132, 'CHUCHU DERRUBA PREFEITO', 25, 'alf', 'rgba(50,46,40,.26)') + txt(772, 132, 'PASTEL BATE RECORDE DE VENTO', 23, 'alf', 'rgba(50,46,40,.26)');
  q += cam('M610 300C690 260 760 340 700 390 640 420 560 370 610 300Z', 'rgba(170,120,40,.13)') + cir(170, 396, 46, 'none', 'stroke="rgba(110,60,20,.16)" stroke-width="7"');
  // lona listrada
  q += seq(17, i => { const x = i * 64 - 32, c = i % 2 ? '#f7f1e2' : '#e2462c'; return cam(`M${x} 0H${x + 64}V62C${x + 64} 92 ${x} 92 ${x} 62Z`, c) + cam(`M${x} 50H${x + 64}V62C${x + 64} 92 ${x} 92 ${x} 62Z`, 'rgba(0,0,0,.1)'); }) + ret(0, 0, W, 12, 'rgba(0,0,0,.22)') + ret(0, 84, W, 14, lg(['rgba(0,0,0,.25)', 'rgba(0,0,0,0)']));
  q += G(cam('M-176-34L170-38 178 30 90 34-172 36Z', '#c99a5c') + cam('M-176-34L170-38 178 30 90 34-172 36Z', 'none', 'stroke="#8c6030" stroke-width="3"') + txt(0, 13, 'FEIRA DE DOMINGO', 34, 'pin', '#1d1410'), 268, 46, 1, -2);
  q += G(cir(0, 0, 38, '#ffd22e') + seq(18, i => { const a = i / 18 * 6.283; return cam(`M${fx(Math.cos(a - .14) * 36)} ${fx(Math.sin(a - .14) * 36)}L${fx(Math.cos(a) * 50)} ${fx(Math.sin(a) * 50)}L${fx(Math.cos(a + .14) * 36)} ${fx(Math.sin(a + .14) * 36)}Z`, '#ffd22e'); }) + txt(0, -4, 'É A', 20, 'pin', '#c02018') + txt(0, 20, 'XEPA', 26, 'pin', '#c02018'), 944, 60, 1, 10);
  // frutas na beira
  const mel = (x, y, k, rot) => G(cam('M-60 0A60 60 0 0 0 60 0Z', '#2f7d36') + cam('M-53 0A53 53 0 0 0 53 0Z', '#e9f3c8') + cam('M-48 0A48 48 0 0 0 48 0Z', '#e8374a') + seq(6, i => eli(-32 + i * 13, 12 + 10 * (i % 2), 2.6, 4.6, '#2a0c10')), x, y, k, rot);
  const ban = (x, y, k, rot) => G(cam('M-40-14C-24 22 20 30 44 6 46 2 42-2 38 0 18 14-14 8-32-18Z', '#ffcf2e') + tra('M-34-14C-18 14 14 20 40 3', '#d99a16', 3) + cir(-37, -17, 5, '#5a3a14'), x, y, k, rot);
  q += mel(66, 446, .95, -14) + ban(150, 456, .9, 6) + ban(160, 440, .8, -14) + mel(968, 452, .85, 16) + cir(884, 452, 24, '#f08c1e') + cir(877, 444, 7, '#ffc163') + cir(846, 460, 22, '#ee7a14') + folha(890, 430, .2, '#3c8a3a', 40) + G(ret(-26, -18, 52, 34, '#fff', 3) + txt(0, 9, '3 por 2', 17, 'pin', '#1a5a9c'), 505, 456, 1, -6); return q; });

pag('igarape', () => { let q = ret(0, 0, W, H, rg([['#2f8a6c'], ['#176049'], ['#0a3a34']], .5, .45, .8));
  q += seq(46, i => tra(`M${fx(r(i) * W)} ${fx(r(i + 70) * H)}q${20 + 30 * r(i * 3)} ${-8 + 16 * r(i * 5)} ${50 + 50 * r(i * 7)} 0`, 'rgba(180,240,200,.16)', 2.5));
  q += [[180, 330, 3], [800, 180, 9]].map(([x, y, s]) => `<g opacity=".28">` + seq(3, i => G(cam('M-34 0C-14-16 14-14 28 0 14 14-14 16-34 0ZM26 0L44-12 40 0 44 12Z', '#06221f'), x + i * 58, y + 24 * Math.sin(i * 2 + s), 1, -14)) + '</g>').join('');
  q += vitoria(20, 440, 1.7, -10) + vitoria(1006, 452, 1.9, 200) + vitoria(1010, 130, 1.0, 20, '#76bf48') + vitoria(-4, 150, .95, 160, '#76bf48') + vitoria(512, 470, 1.0, 40);
  q += hibisco(70, 416, .8, '#ffd4e4', '#d85a94', 0) + hibisco(962, 128, .5, '#ffd4e4', '#d85a94', 20);
  // faixa marajoara
  const mar = (x) => G(tra('M0 30V6H26V24H10V15H18', '#f6e3b8', 4.4) + tra('M36 4V28H62V10H46V19H54', '#f6e3b8', 4.4), x, 0);
  q += ret(0, 0, W, 38, '#8c2f1c') + ret(0, 36, W, 6, '#f6e3b8') + ret(0, 42, W, 3, '#1b0f0a') + seq(15, i => mar(4 + i * 72)) + ret(0, 45, W, 10, lg(['rgba(0,0,0,.35)', 'rgba(0,0,0,0)']));
  q += let_(284, 104, 'Igarapé do Boto', 52, 'lob', '#eaffd0', '#0b3b30', -2, 12) + txt(770, 92, 'debaixo d’água também conta', 23, 'mao', '#c9f2d4', 1); return q; });

pag('freezer', () => { let q = ret(0, 0, W, H, lg(['#d9f1fb', '#a9d8ef', '#7cb9de']));
  q += seq(9, i => ret(i * 118 - 10, 0, 6, H, 'rgba(255,255,255,.3)')) + seq(5, i => ret(0, 90 + i * 84, W, 4, 'rgba(255,255,255,.26)'));
  q += seq(120, i => cir(fx(r(i) * W), fx(r(i + 50) * H), 1 + 3 * r(i * 3), '#fff', `opacity="${fx(.25 + .5 * r(i * 7))}"`));
  // napolitano escorrendo
  const esc = (c, b, s, a) => { let d = `M0 0H${W}V${b}`; for (let x = W; x > 0; x -= 46) { const p = b + a * r(x + s); d += `C${x - 6} ${fx(p + 22)} ${x - 26} ${fx(p + 24)} ${x - 28} ${fx(p)}C${x - 30} ${b - 8} ${x - 44} ${b - 8} ${x - 46} ${b}`; } return cam(d + 'Z', c); };
  q += esc('#f6e6bd', 74, 1, 30) + esc('#f49ab4', 50, 5, 22) + esc('#6d3d26', 24, 9, 18) + seq(30, i => tra(`M${20 + i * 34} ${8 + 8 * r(i)}l8 3`, 'rgba(255,255,255,.25)', 3));
  q += seq(26, i => cam(`M${i * 42 - 6} ${H}L${i * 42 + 12} ${fx(H - 26 - 46 * r(i + 3))}L${i * 42 + 34} ${H}Z`, i % 2 ? 'rgba(255,255,255,.75)' : 'rgba(224,246,255,.75)'));
  q += cristal(52, 150, 1.1, 10) + cristal(980, 170, 1.3, 24) + cristal(944, 400, .7, 4) + cristal(98, 400, .7, 14) + cristal(512, 130, .7, 0);
  q += G(ret(-170, -30, 340, 60, 'rgba(255,255,255,.92)', 8) + ret(-170, -30, 340, 60, 'none', 8, 'stroke="#2a78b8" stroke-width="4"') + txt(0, 16, 'FREEZER ESQUECIDO', 38, 'bun', '#1b5c9c', 0, 'textLength="312" lengthAdjust="spacingAndGlyphs"') + seq(9, i => cam(`M${-164 + i * 38} 28l8 ${14 + 14 * r(i)} 8${-14 - 14 * r(i)}z`, 'rgba(255,255,255,.92)')), 270, 70, 1, -1.5);
  q += G(ret(4, 5, 250, 38, 'rgba(0,30,60,.3)') + ret(0, 0, 250, 38, '#fff6a8') + txt(125, 27, 'não abrir. tem coisa aí.', 23, 'mao', '#4a3a10'), 660, 96, 1, 2); return q; });

pag('sertao', () => { const P = '#1c120e'; let q = ret(0, 0, W, H, lg(['#f0b45a', '#f3cb82', '#eab266']));
  // xilogravura: sol, serra, cacto e milho em preto
  const talho = (n, x, y, w, h, s) => seq(n, i => { const yy = y + h * i / n; return cam(`M${fx(x + 8 * r(i + s))} ${fx(yy)}L${fx(x + w - 14 * r(i * 3 + s))} ${fx(yy - 2)}L${fx(x + w - 30 * r(i * 5 + s))} ${fx(yy + 2.4)}Z`, P, 'opacity=".12"'); });
  q += talho(34, 0, 60, 512, 400, 1) + talho(34, 512, 60, 512, 400, 4);
  q += cir(512, 8, 74, P) + cir(512, 8, 62, '#d8432a') + seq(19, i => { const a = .1 + i / 18 * 2.95; return cam(`M${fx(512 + Math.cos(a - .05) * 82)} ${fx(8 + Math.sin(a - .05) * 82)}L${fx(512 + Math.cos(a) * (i % 2 ? 120 : 104))} ${fx(8 + Math.sin(a) * (i % 2 ? 120 : 104))}L${fx(512 + Math.cos(a + .05) * 82)} ${fx(8 + Math.sin(a + .05) * 82)}Z`, P); }) + cir(494, 22, 5, P) + cir(530, 22, 5, P) + tra('M492 42Q512 58 532 42', P, 5);
  q += cam(`M0 480V440L60 424 130 446 220 430 330 452 420 440 512 456 620 436 720 452 820 432 920 446 1024 424V480Z`, P) + seq(60, i => tra(`M${fx(r(i) * W)} ${fx(458 + 20 * r(i + 9))}l${fx(10 + 20 * r(i * 3))} -2`, '#f0b45a', 2));
  const cac = (x, y, k) => G(cam('M-18 0V-110C-18-140 18-140 18-110V0ZM-18-40H-40C-58-40-56-60-56-90-56-104-36-104-36-90V-60H-18ZM18-54H36V-86C36-102 58-102 58-86-54 58-36 40-36H18Z'.replace('58-86-54 58-36 40-36', '58-86V-54C58-38 50-36 40-36'), P) + seq(3, i => ret(-10 + i * 9, -108, 2.6, 100, '#f0b45a')) + cir(0, -136, 7, '#d8432a'), x, y, k);
  q += cac(48, 446, 1) + cac(112, 450, .58);
  const mi = (x, y, k, s) => G(tra('M0 0C-4-50 4-90 0-140', P, 8) + cam('M0-30C-40-60-50-90-46-110-30-90-10-70 0-44ZM0-50C40-80 50-104 48-126 26-104 8-86 0-66Z', P) + cam('M0-62C22-66 26-110 14-122 0-118-6-84 0-62Z', P) + seq(4, i => tra(`M4 ${-72 - i * 12}l14-3`, '#f3cb82', 3)) + tra('M0-140L-12-162M0-140L0-168M0-140L12-162', P, 4), x, y, k, s);
  q += mi(930, 446, .9, -3) + mi(972, 450, 1.05, 2) + mi(1010, 448, .95, 5);
  q += `<g font-family="Rye" text-anchor="middle"><text x="214" y="56" font-size="36" fill="${P}">SERTÃO DE CORDEL</text><text x="800" y="56" font-size="38" fill="${P}">E O MILHARAL</text></g>` + ret(50, 70, 330, 5, P) + ret(50, 78, 330, 2, P) + ret(654, 70, 300, 5, P) + ret(654, 78, 300, 2, P); return q; });

pag('mata', () => { let q = ret(0, 0, W, H, rg([['#5d9a4a'], ['#2c6a3a'], ['#0d3524']], .5, .5, .75)) + raios(700, -80, 9, '#fff2a8', .13, 900, .3);
  q += seq(26, i => cir(fx(r(i) * W), fx(60 + r(i + 40) * 380), fx(12 + 34 * r(i * 3)), '#e6ffb0', 'opacity=".07"'));
  q += [[-10, 90, 1.5, 118, '#14492c'], [10, 260, 1.7, 84, '#1f6238'], [-14, 440, 1.8, 50, '#0f3f28'], [1034, 80, 1.6, -118, '#14492c'], [1020, 270, 1.7, -88, '#1f6238'], [1036, 450, 1.8, -50, '#0f3f28'], [150, 500, 1.1, 10, '#175030'], [860, 500, 1.2, -14, '#175030']].map(([x, y, k, a, c]) => costela(x, y, k * .62, c, a)).join('');
  q += folha(-6, 170, .9, '#2f8a44', 100, '#123f24') + folha(0, 370, .9, '#3c9a4c', 72, '#123f24') + folha(1030, 176, .9, '#2f8a44', -100, '#123f24') + folha(1024, 372, .9, '#3c9a4c', -72, '#123f24');
  // cipó com letreiro de madeira
  q += tra('M0 10C200 60 300-10 512 26 720 60 830 0 1024 14', '#4a3318', 9) + tra('M0 10C200 60 300-10 512 26 720 60 830 0 1024 14', '#7a5a2c', 4);
  q += tra('M160 30V44M380 22V42', '#4a3318', 5) + G(cam('M-170-26L-150-32 160-30 176-20 168 30 150 36-160 32-176 20Z', '#6b4420') + cam('M-164-22L-148-27 156-25 169-17 162 25 148 30-156 27-169 17Z', '#8f6030') + tra('M-150-8C-60-14 60-4 150-10M-150 12C-60 6 40 16 154 10', '#6b4420', 2.5) + txt(0, 15, 'MATA E SERRA', 40, 'alf', '#f6e8b4'), 270, 66, 1, -1.5);
  q += txt(776, 76, 'quanto mais fundo, mais calado', 24, 'mao', '#dcf5b8', 1);
  q += seq(4, i => G(cir(0, 0, 5, '#ffe14a') + cam('M0-3C-14-20-22-6-6 2ZM0-3C14-20 22-6 6 2Z', ['#3aa0ff', '#ff7a3a', '#ffd23a', '#ff5a8c'][i]), [96, 940, 520, 430][i], [120, 118, 446, 118][i], 1, i * 40)); return q; });

pag('panelao', () => { let q = ret(0, 0, W, H, rg([['#4a3a3c'], ['#2a1f24'], ['#120b10']], .5, .4, .8));
  // ferro martelado
  q += seq(190, i => eli(fx(r(i) * W), fx(r(i + 200) * H), 14, 10, 'none', 'stroke="rgba(255,190,150,.07)" stroke-width="3"'));
  q += luz(512, 520, 420, '#ff5a1c', .75) + luz(140, 500, 260, '#ff8a2a', .5) + luz(900, 500, 260, '#ff8a2a', .5);
  q += cam('M0 0H1024V66C860 100 700 58 512 84 320 108 180 60 0 88Z', '#1a1216') + tra('M0 88C180 60 320 108 512 84 700 58 860 100 1024 66', '#7b5a58', 5);
  q += seq(17, i => cham(i * 66 - 10, 486, .8 + .7 * r(i), '#c8281a', '#ff7a1e', '#ffd84a')) + seq(46, i => cir(fx(r(i) * W), fx(120 + r(i + 30) * 340), fx(1.4 + 2.6 * r(i * 3)), ['#ffb52e', '#ff6a1e', '#ffe48a'][i % 3], `opacity="${fx(.4 + .6 * r(i * 7))}"`));
  q += fumo(70, 330, 1.5, '#d9b8a8', .16) + fumo(950, 340, 1.6, '#d9b8a8', .16);
  q += seq(9, i => G(cam('M-12 0C-12-13 6-15 12-5 16 5 6 12 0 7-6 13-12 9-12 0Z', '#2b0f10') + tra('M-6-4C-2-8 4-8 7-4', '#a8685c', 2.6), 40 + i * 118, 430 + 22 * Math.sin(i * 2), 1.2, i * 50));
  q += let_(236, 60, 'PANELÃO', 60, 'bun', '#ffcf4a', '#7e1410', -2, 12) + txt(772, 52, 'cuidado: ainda está quente', 24, 'mao', '#ffc79a', 1); return q; });

pag('noite', () => { let q = ret(0, 0, W, H, rg([['#2c3f86'], ['#18225a'], ['#0a0d30']], .5, .5, .8)) + estrelas(150, 3, '#fff', 470);
  // carta do céu: círculos, graus e constelações de bicho
  q += `<g opacity=".5">` + [[256, 276], [768, 276]].map(([x, y]) => [196, 150, 100].map((R, k) => cir(x, y, R, 'none', `stroke="#c9b26a" stroke-width="${k ? 1.2 : 2}" ${k === 1 ? 'stroke-dasharray="3 7"' : ''}`)).join('') + seq(36, i => { const a = i / 36 * 6.283; return tra(`M${fx(x + Math.cos(a) * 196)} ${fx(y + Math.sin(a) * 196)}L${fx(x + Math.cos(a) * (i % 3 ? 189 : 180))} ${fx(y + Math.sin(a) * (i % 3 ? 189 : 180))}`, '#c9b26a', 1.6); })).join('') + '</g>';
  const con = (pts, lig) => lig.map(([a, b]) => tra(`M${pts[a]}L${pts[b]}`, 'rgba(255,240,190,.55)', 1.8)).join('') + pts.map(p => cam('M0-8 1.6-1.6 8 0 1.6 1.6 0 8-1.6 1.6-8 0-1.6-1.6Z', '#fff6d0', `transform="translate(${p[0]} ${p[1]})"`)).join('');
  q += con([[24, 130], [60, 104], [96, 140], [70, 176], [30, 180], [16, 220]], [[0, 1], [1, 2], [2, 3], [3, 4], [4, 0], [4, 5]]) + con([[930, 120], [968, 150], [1002, 126], [990, 190], [946, 200]], [[0, 1], [1, 2], [1, 3], [3, 4], [4, 0]]) + con([[470, 90], [512, 120], [556, 96], [534, 60], [492, 58]], [[0, 1], [1, 2], [2, 3], [3, 4], [4, 0]]);
  q += cam('M0 480V452C80 430 150 462 240 446 330 430 420 464 512 448 610 432 700 464 800 446 890 432 960 456 1024 440V480Z', '#050718') + G(casa(0, 0, .5, '#101430', '#070a1c', '#ffcf5a'), 90, 456) + G(casa(0, 0, .42, '#101430', '#070a1c', '#ffcf5a'), 938, 452);
  q += cir(50, 42, 30, '#ffe9a0') + cir(63, 36, 27, '#141d50') + let_(260, 58, 'Bichos da Noite', 49, 'lob', '#ffeaa6', '#0a0d30', -1.5, 11) + txt(772, 48, 'só saem depois das oito', 24, 'mao', '#c8d4ff', 1); return q; });

pag('chuva', () => { let q = ret(0, 0, W, H, lg(['#33465f', '#4f6a80', '#6f8a94']));
  // vidro da janela molhado, com a rua do outro lado
  q += `<g opacity=".55">` + seq(12, i => cir(fx(r(i) * W), fx(180 + 200 * r(i + 5)), fx(24 + 40 * r(i * 3)), ['#ffcf6a', '#ff8a5a', '#9fe0e8'][i % 3], 'opacity=".28"')) + '</g>';
  q += zig(60, 210, 1.5, 'rgba(255,240,150,.8)', 8) + zig(972, 220, 1.7, 'rgba(255,240,150,.8)', -10) + luz(60, 180, 130, '#fff2a0', .4) + luz(972, 190, 140, '#fff2a0', .4);
  q += seq(70, i => { const x = r(i) * W, y = 90 + r(i + 60) * 330, k = 2 + 5 * r(i * 3) ** 2; return cir(fx(x), fx(y), fx(k), 'rgba(230,246,255,.28)') + cir(fx(x - k * .3), fx(y - k * .3), fx(k * .35), 'rgba(255,255,255,.8)'); }) + seq(16, i => tra(`M${fx(30 + i * 64 + 20 * r(i))} ${fx(80 + 60 * r(i + 4))}q${fx(-6 + 12 * r(i))} 50 0 ${fx(90 + 130 * r(i + 8))}`, 'rgba(225,244,255,.3)', 3.4));
  // caixilho de madeira e poça
  q += ret(0, 0, W, 16, '#5a3a22') + ret(0, 0, 14, H, '#5a3a22') + ret(W - 14, 0, 14, H, '#5a3a22') + ret(0, H - 30, W, 30, '#5a3a22') + ret(0, H - 34, W, 6, '#8a5f38') + eli(230, 472, 90, 8, 'rgba(190,225,240,.5)') + eli(800, 474, 110, 7, 'rgba(190,225,240,.5)');
  const gc = (x, y, k, cs, rot) => G(seq(8, i => cam(`M0-60C${-74 + i * 18}-52 ${-84 + i * 21}-16 ${-80 + i * 20} 0Q${-70 + i * 20} -9 ${-60 + i * 20} 0C${-62 + i * 20}-16 ${-52 + i * 18}-52 0-60Z`, cs[i % cs.length])) + tra('M0-68V-56M0 0V52C0 66 18 66 18 52', '#2a1c18', 5), x, y, k, rot);
  q += gc(956, 86, .72, ['#e23b3b', '#ffd23a', '#2f8fd8', '#3cae5a'], 14) + gc(46, 74, .52, ['#ff6fa8', '#fff3d6'], -16);
  q += let_(286, 66, 'Chuva e Trovoada', 47, 'lob', '#fff6cf', '#22324a', -1.5, 11) + txt(740, 56, 'corre, que é agora', 26, 'mao', '#e8f6ff', 1); return q; });
