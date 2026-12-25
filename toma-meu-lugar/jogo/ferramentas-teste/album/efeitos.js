// Efeitos coloridos: a pancada de cada luva, as lascas que cada uma solta, a festa de bandeirinhas e a moeda que gira.
// Folhas 2x2 e 4x4 viram partículas (uma célula sorteada por partícula, ou quadro a quadro na moeda).
const cel_ = (D, n, lado, v = 260) => D.map((d, i) => `<svg x="${(i % n) * lado}" y="${Math.floor(i / n) * lado}" width="${lado}" height="${lado}" viewBox="${-v / 2} ${-v / 2} ${v} ${v}">${d}</svg>`).join('');
const cont_ = (d, c, w = 7) => cam(d, c, `stroke="${OL_}" stroke-width="${w}" stroke-linejoin="round" stroke-linecap="round"`);
const estr_ = (n, R, q, s = 1, tr = 0) => 'M' + Array.from({ length: n * 2 }, (_, i) => { const a = i / n / 2 * 6.2832 + tr, k = i % 2 ? q * (1 + .16 * (r(i * 3 + s) - .5)) : 1 - .22 * r(i * 5 + s); return po(R * k, a).join(' '); }).join('L') + 'Z';
const txt_ = (x, y, s) => `<text x="${x}" y="${y}" font-family="Permanent Marker" font-size="${s}" text-anchor="middle" fill="#d8342f">1,99</text>`;
const raio_ = (s = 1) => `M${-8 * s} ${-58 * s}L${26 * s} ${-58 * s} ${10 * s} ${-14 * s} ${34 * s} ${-14 * s} ${-18 * s} ${60 * s} ${-4 * s} ${8 * s} ${-28 * s} ${8 * s}Z`;

// ---------------------------------------------------------------- a pancada de cada luva (3x3, 340 px)
arte('ef_pancada', 1020, 1020, () => cel_([
  // lã: a estrela desfia e os fios saem em caracol
  rod(9, i => { const k = .88 + .24 * r(i * 3), c = ['#ff6f61', '#ffd23f', '#3aa0d8'][i % 3], d = 'M42 0C70-26 84 18 100-4S122-22 116-30'; return `<g transform="scale(${fx(k)})">` + tra(d, OL_, 15) + tra(d, c, 8) + '</g>'; }) + cont_(estr_(11, 78, .72, 4), '#ff6f61', 8) + cam(estr_(11, 60, .74, 9), '#fff3dc') + seq(6, i => tra(`M${-36 + i * 3} ${-22 + i * 9}Q0 ${-36 + i * 11} ${36 - i * 3} ${-20 + i * 9}`, i % 2 ? '#ff6f61' : '#ffb3a4', 5)),
  // pano de prato: pano xadrez estalando, com a barra de crochê
  (() => { const c = uid(), d = estr_(10, 108, .6, 7); DF += `<clipPath id="${c}"><path d="${d}"/></clipPath>`; return cam(estr_(10, 124, .62, 7), OL_) + cam(estr_(10, 116, .62, 7), '#ffffff') + `<g clip-path="url(#${c})">` + ret(-120, -120, 240, 240, '#fff6ea') + `<g transform="rotate(17)">` + seq(6, i => ret(-126 + i * 44, -150, 22, 300, 'rgba(232,52,52,.62)')) + seq(6, i => ret(-150, -126 + i * 44, 300, 22, 'rgba(232,52,52,.62)')) + '</g></g>' + rod(10, i => tra('M62 0H86', '#fff', 5)); })(),
  // remendada: costura que estoura e o algodão pula para fora
  rod(8, i => cont_('M46-13C60-34 78-24 82-22 98-30 112-14 106-2 116 12 98 26 86 20 72 32 54 22 46 13Z', '#fffdf6', 6) + tra('M66-8Q80-16 90-4', '#cfc6b8', 4)) + cont_(estr_(8, 74, .74, 3), '#d23238', 8) + cont_('M-34-30L30-36 38 26-28 34Z', '#ffc93c', 5) + [[-12, -12], [14, 6], [-8, 18]].map(([x, y]) => seq(5, i => cir(x + 7 * Math.cos(i * 1.2566), y + 7 * Math.sin(i * 1.2566), 4.6, '#ec3f86')) + cir(x, y, 3.6, '#fff')).join('') + seq(9, i => tra(i < 5 ? `M${-32 + i * 15} -41V-28` : `M${-30 + (i - 5) * 17} 24V38`, '#fff', 4.5)),
  // panela: PLÉM — a tampa treme em anéis tortos
  [118, 98, 78].map((R, k) => rod(5 + k, i => { const a = .72 + .2 * r(i + k * 7); return tra(`M${R} 0A${R} ${R} 0 0 1 ${po(R, a)}`, OL_, 14 - k) + tra(`M${R} 0A${R} ${R} 0 0 1 ${po(R, a)}`, ['#f4f8fb', '#a9bac8', '#ffd76a'][k], 7 - k); })).join('') + cont_(estr_(12, 62, .8, 2), '#dfe7ee', 8) + tra('M-40 22L-22 36M30-38L42-20M-36-18L-22-34', '#8fa2b2', 6) + cont_('M-34-4C-30-26 30-26 34-4L34 12H20V0C16-10-16-10-20 0V12H-34Z', '#e8443a', 6) + tra('M-14-16H10', '#ffb0a0', 4),
  // ouro de feira: resplendor de altar com strass e etiqueta de preço
  rod(18, i => cont_(i % 2 ? 'M40-6L88 0 40 6Z' : 'M40-9L120 0 40 9Z', i % 2 ? '#ff9a2e' : '#ffd23f', 5)) + cont_(estr_(9, 62, .78, 6), '#fff0a6', 7) + rod(6, i => cont_('M20-9L30 0 20 9 10 0Z', ['#ff5470', '#38c6d0', '#8a5be8'][i % 3], 4) + tra('M15-1L20-6', '#fff', 3)) + cir(0, 0, 8, '#fff') + `<g transform="translate(58 56) rotate(24)">` + cont_('M-32-17H22L36 0 22 17H-32Z', '#fffdf4', 5) + cir(22, 0, 4, OL_) + txt_(-8, 9, 23) + '</g>',
  // trovão: nuvem de verão e raios que se abrem em galho
  rod(7, i => { const k = .84 + .2 * r(i * 5); return `<g transform="scale(${fx(k)})">` + cont_('M34-8L66-16 60-3 96-14 84-1 122 3 82 12 88 2 52 13 60 3 34 9Z', i % 2 ? '#8fe6ff' : '#ffe75a', 5) + '</g>'; }) + cont_('M-52 24C-74 18-70-12-48-12-46-42-8-50 4-30 26-46 54-28 48-8 70-4 66 26 46 26Z', '#4b5f9e', 7) + cam('M-46 12C-56 2-48-6-38-4-34-32-8-36 2-20 20-32 40-22 36-4 24 6-20 14-46 12Z', '#7f97d8') + `<g transform="translate(0 26) scale(.86)">` + cont_(raio_(.78), '#ffe75a', 8) + '</g>',
  // cruzado: o golpe dos golpes, duas estrelas cruzadas
  cont_(estr_(14, 124, .5, 8), '#ff5a3c', 9) + cam(estr_(14, 100, .5, 8), '#ffb52e') + cont_(estr_(10, 78, .56, 2, .3), '#fff6d0', 6) + rod(4, i => `<g transform="rotate(45)">` + cont_('M20-10L112-3 112 3 20 10Z', '#fff', 5) + '</g>') + cont_('M0-26L8-9 27-8 13 5 18 24 0 14-18 24-13 5-27-8-8-9Z', '#ff5a3c', 5),
  // espantalho: palha para todo lado
  rod(26, i => { const a = 24 + 10 * r(i * 3), b = 88 + 34 * r(i * 7), y = 18 * (r(i * 5) - .5), d = `M${fx(a)} 0Q${fx((a + b) / 2)} ${fx(y * 2)} ${fx(b)} ${fx(y)}`; return tra(d, OL_, 13) + tra(d, ['#ffd970', '#e6a83a', '#fff0b0'][i % 3], 7); }) + cont_(estr_(9, 46, .74, 5), '#e2703a', 6) + tra('M-20-14L-4 2M-4-14L-20 2M10-14L26 2M26-14L10 2', OL_, 6) + tra('M-14 18Q3 26 20 16', OL_, 5),
  // saco de treino: borracha que afunda e devolve
  rod(12, i => cont_(`M${78 + 10 * (i % 2)} -9L${fx(108 + 12 * (i % 2))} 0 ${78 + 10 * (i % 2)} 9Q${70 + 10 * (i % 2)} 0 ${78 + 10 * (i % 2)} -9Z`, i % 2 ? '#fff' : '#ffb52e', 5)) + cont_('M-44-66C-20-78 24-76 46-62 58-20 40-8 58 60 24 76-22 74-52 62-38 6-60-14-44-66Z', '#e8443a', 8) + cam('M-46-30L50-26 46-6-50-8ZM-48 34L56 36 57 54-52 54Z', '#ffd23f') + tra('M-30 4L-12 16M-12 4L-30 16M14 4L32 16M32 4L14 16', OL_, 6) + tra('M-10 26Q4 18 16 28', OL_, 5) + tra('M-32-58Q-8-66 14-64', '#ffb0a0', 6),
], 3, 340));

// ---------------------------------------------------------------- lascas de cada luva (2x2, 512 px)
const lasca_ = (id, D) => arte(id, 1024, 1024, () => cel_(D(), 2, 512));
lasca_('ef_l_la', () => [
  (() => { const d = 'M-86 40C-60-60-10-70 0-20S60 60 84-34'; return tra(d, OL_, 30) + tra(d, '#ff6f61', 17) + tra(d, 'rgba(255,255,255,.4)', 4); })(),
  (() => { const d = 'M-70-56C70-84 84 20 10 28S-52-22 6-26 46 6 24 78'; return tra(d, OL_, 30) + tra(d, '#ffd23f', 17) + tra(d, 'rgba(255,255,255,.5)', 4); })(),
  rod(16, i => cont_('M22-12L92-16 86 0 92 16 22 12Z', i % 2 ? '#3aa0d8' : '#7fd0f4', 6)) + cir(0, 0, 34, '#3aa0d8') + tra('M-18-8L12-20M-20 8L18-6M-8 20L20 8', '#d3f1ff', 6),
  cont_('M0 84C-90 20-70-62-28-62-8-62 0-44 0-34 0-44 8-62 28-62 70-62 90 20 0 84Z', '#ff8f84', 9) + seq(4, i => tra(`M${-56 + i * 12} ${-22 + i * 24}Q0 ${-4 + i * 24} ${56 - i * 12} ${-22 + i * 24}`, '#fff3dc', 6)),
]);
lasca_('ef_l_pano', () => { const xad = (d, a, s) => { const c = uid(); DF += `<clipPath id="${c}"><path d="${d}"/></clipPath>`; return `<g clip-path="url(#${c})">` + ret(-120, -120, 240, 240, '#fff6ea') + `<g transform="rotate(${a})">` + seq(5, i => ret(-110 + i * 48, -160, 24, 320, 'rgba(232,52,52,.62)')) + seq(5, i => ret(-160, -110 + i * 48, 320, 24, 'rgba(232,52,52,.62)')) + '</g></g>' + tra(d, OL_, 9); };
  return [xad('M-78-62L-30-74 4-58 72-70 82 10 58 66 8 54-34 74-84 40Z', 8), xad('M-90 58L-60-30-10-78 30-40 88-50 60 20 10 76-40 48Z', 34),
    // colher de pau
    `<g transform="rotate(38)">` + cont_('M-10-8H10L13 100Q0 112-13 100Z', '#c98a4b', 8) + cont_('M-34-56C-34-104 34-104 34-56 34-20 14-8 0-8S-34-20-34-56Z', '#dda15e', 8) + tra('M-18-60C-18-84 6-90 14-80', '#f7d3a0', 6) + '</g>',
    // folha de louro
    `<g transform="rotate(-30)">` + cont_('M0-96C52-54 52 30 0 78-52 30-52-54 0-96Z', '#5da24a', 9) + tra('M0-74V104', '#2f6a34', 8) + seq(4, i => tra(`M0 ${-40 + i * 26}L-26 ${-58 + i * 26}M0 ${-40 + i * 26}L26 ${-58 + i * 26}`, '#a4d57e', 5)) + '</g>']; });
lasca_('ef_l_remendo', () => [
  // chumaço de algodão
  cont_('M-62 34C-96 16-82-30-48-28-44-70 14-76 26-44 66-56 92-14 66 8 80 44 34 66 14 48-8 70-52 62-62 34Z', '#fffdf6', 9) + tra('M-34 4C-28-18-2-18 0 2M20 22C28 8 46 10 48 24', '#cfc6b8', 7),
  // retalho florido
  cont_('M-76-60L64-74 78 56-62 72Z', '#ffc93c', 9) + [[-34, -26], [28, -30], [-4, 20], [44, 34], [-46, 42]].map(([x, y]) => seq(5, i => cir(x + 11 * Math.cos(i * 1.2566), y + 11 * Math.sin(i * 1.2566), 7.4, '#ec3f86')) + cir(x, y, 5.6, '#fff')).join('') + seq(6, i => tra(`M${-62 + i * 24} ${fx(-72 - i * 1.6)}V${-50 - i * 2}`, '#fff', 6)),
  // carretel
  cont_('M-52-78H52V-52H-52ZM-52 52H52V78H-52Z', '#dda15e', 9) + cont_('M-38-52H38V52H-38Z', '#3a78c8', 9) + seq(5, i => tra(`M-34 ${-34 + i * 18}L34 ${-42 + i * 18}`, '#9cc6f4', 6)) + tra('M38 30C70 40 60 90 96 84', '#3a78c8', 7),
  // mola do enchimento
  (() => { const d = 'M-40 84L44 66-48 46 48 26-48 4 48-16-46-38 44-58-30-80'; return tra(d, OL_, 26) + tra(d, '#c4d0da', 13) + tra(d, 'rgba(255,255,255,.7)', 4); })(),
]);
lasca_('ef_l_panela', () => [
  // porca
  cont_('M-44-76H44L88 0 44 76H-44L-88 0Z', '#b9c6d2', 10) + cont_('M-22-38H22L44 0 22 38H-22L-44 0Z', '#4a4450', 7) + tra('M-38-58H34', '#fff', 8),
  // parafuso
  `<g transform="rotate(32)">` + cont_('M-20-42H20V72L0 98-20 72Z', '#93a4b3', 9) + seq(5, i => tra(`M-22 ${-20 + i * 22}L22 ${-32 + i * 22}`, OL_, 6)) + cont_('M-56-92H56V-62Q56-42 36-42H-36Q-56-42-56-62Z', '#d9e2ea', 9) + tra('M-26-74H26', OL_, 8) + '</g>',
  // panelinha que se soltou do jogo
  cont_('M-98-22H98V0H-98Z', '#93a4b3', 9) + cont_('M-64-40H64V44Q64 70 38 70H-38Q-64 70-64 44Z', '#dfe7ee', 10) + tra('M-44-18V34', '#fff', 9) + cont_('M-72-56H72V-36H-72Z', '#b9c6d2', 8) + cir(-18, 10, 8, OL_) + cir(26, 10, 8, OL_) + tra('M-6 30Q4 40 14 30', OL_, 6),
  // lasca de alumínio amassado
  cont_('M-86 6L-40-74-6-46 50-82 88-10 46 22 58 74-6 50-46 78Z', '#dfe7ee', 10) + tra('M-50-8L-14-22 26-46M-14-22L6 14 40 8M6 14L-26 44', '#8fa2b2', 7) + tra('M-66 0L-40-50', '#fff', 7),
]);
lasca_('ef_l_feira', () => [
  // strass
  cont_('M-56-60H56L92-14 0 88-92-14Z', '#38c6d0', 10) + tra('M-92-14H92M-56-60L-28-14 0 88 28-14 56-60M-28-14L0-60 28-14', '#d6fbff', 6),
  // estrela dourada de cartolina
  cont_('M0-92L26-32 90-28 40 14 58 78 0 42-58 78-40 14-90-28-26-32Z', '#ffd23f', 10) + tra('M-16-22L0-60M-46-14L-20-14', '#fff7c4', 9),
  // etiqueta de preço
  `<g transform="rotate(-18)">` + cont_('M-94-40H50L92 0 50 40H-94Z', '#fffdf4', 9) + cir(58, 0, 9, OL_) + tra('M58 0C84-20 96-60 70-84', '#d8342f', 5) + txt_(-22, 20, 54) + '</g>',
  // lantejoula em fita
  seq(5, i => { const x = -80 + i * 40, y = 26 * Math.sin(i * 1.4); return cont_(`M${x - 22} ${fx(y)}a22 22 0 1 0 44 0a22 22 0 1 0-44 0Z`, ['#ff5470', '#ffd23f', '#8a5be8'][i % 3], 7) + cir(x - 6, y - 7, 5, '#fff'); }),
]);
lasca_('ef_l_trovao', () => [
  cont_(raio_(1.5), '#ffe75a', 11) + tra('M-4-76L22-76', '#fffbd0', 8),
  cont_('M-88 34L-30-16-44-30 26-74 6-28 84-40 10 24 24 38-40 78-24 34Z', '#8fe6ff', 10) + tra('M-18-22L20-52', '#fff', 8),
  // pingo grosso de chuva de verão
  cont_('M10-96C20-46 70-18 62 30 54 78-46 82-58 30-64-10-8-40 10-96Z', '#4fb0ff', 10) + tra('M-36 26C-34 44-20 54-6 56', '#dff3ff', 10),
  // nuvenzinha com cara de brava
  cont_('M-68 44C-102 36-96-10-62-10-58-62 4-72 18-36 54-58 94-24 78 2 102 14 92 46 66 46Z', '#5d73b8', 10) + tra('M-38-8L-16 2M34-8L12 2', '#fff', 8) + cir(-22, 14, 7, '#fff') + cir(18, 14, 7, '#fff') + tra('M-14 32Q-2 24 10 32', '#fff', 6),
]);
// ---------------------------------------------------------------- tontura de quem voou
lasca_('ef_l_tonto', () => [
  // passarinho tonto
  cont_('M-56 8C-60-44 10-66 40-28 62-26 74-12 74-2L48 6C44 54-34 66-56 8Z', '#ffcf3a', 9) + cont_('M62-16L98-4 62 10Z', '#f07a1f', 7) + cont_('M-34 2C-60-18-92-14-98 2-80 26-44 28-22 14Z', '#ffab1f', 8) + tra('M14-30L30-14M30-30L14-14', OL_, 7) + tra('M-6-54C-14-76 2-84 12-78', OL_, 7),
  cont_('M0-92L26-32 90-28 40 14 58 78 0 42-58 78-40 14-90-28-26-32Z', '#fff0a6', 10) + tra('M-24-6L-8 8M-8-6L-24 8M8-6L24 8M24-6L8 8', OL_, 6) + tra('M-10 24Q0 18 10 24', OL_, 5),
  // caracol de zonzo
  (() => { const d = 'M4 4C-14 6-18-18 2-22 34-26 42 18 10 32-34 48-66 4-46-36-22-80 58-76 74-18 86 34 50 78 10 84'; return tra(d, OL_, 28) + tra(d, '#b48af0', 15) + tra(d, 'rgba(255,255,255,.5)', 4); })(),
  // chinelo que escapou do pé
  `<g transform="rotate(28)">` + cont_('M-34-84C-10-104 38-96 40-52 40-20 26 4 32 40 36 88-34 96-38 48-40 10-50-60-34-84Z', '#3a8cf0', 10) + tra('M-20-30L4-62 26-26', OL_, 17) + tra('M-20-30L4-62 26-26', '#fff', 9) + '</g>',
]);
// ---------------------------------------------------------------- faísca e poeira (para o jogo tingir)
lasca_('ef_l_brilho', () => [
  cam('M0-116C8-26 26-8 116 0 26 8 8 26 0 116-8 26-26 8-116 0-26-8-8-26 0-116Z', '#fff'),
  cam('M-92 14L84-40Q98-34 90-22L-84 34Q-98 26-92 14Z', '#fff') + cam('M-20 62L64 36 70 48-12 74Z', '#e2e2e2'),
  rod(6, i => cam('M22-7L104 0 22 7Z', i % 2 ? '#dcdcdc' : '#fff')) + cir(0, 0, 14, '#fff'),
  cam('M0-70L56 0 0 70-56 0Z', '#fff') + cam('M0-70L0 70-56 0Z', '#d6d6d6'),
]);
lasca_('ef_l_poeira', () => [
  cam('M-78 40C-116 20-98-34-60-26-56-82 26-90 38-44 84-56 112 0 78 24 74 68 18 76 2 54-20 80-70 76-78 40Z', '#fff') + tra('M-46 20C-52-14-10-26 0 2 6 22-22 30-24 12M28 14C38-10 66 0 58 22', '#c4c4c4', 9),
  cam('M-96 24C-88-10-50-14-36 0-30-46 30-54 44-14 74-22 100 6 90 32 60 52-70 54-96 24Z', '#fff') + tra('M-10 20C-12-8 26-12 28 10', '#c4c4c4', 9),
  cam('M-40 52C-84 44-76-12-34-10-26-52 42-46 42-4 82 6 72 56 34 56 20 72-22 72-40 52Z', '#f2f2f2') + tra('M-16 24C-14 2 16 4 14 24', '#bdbdbd', 9) + cir(-70, -46, 16, '#fff') + cir(66, -54, 11, '#e6e6e6'),
  cam('M-60-6C-70-52-6-70 14-38 58-50 78-2 52 20 56 58-10 64-24 38-64 48-82 12-60-6Z', '#fff') + tra('M-20 8C-36-18 4-34 16-8 24 14-6 26-10 8', '#c4c4c4', 9),
]);
// ---------------------------------------------------------------- festa: bandeirinha, balão, fita, pipoca, estrela (4x4)
arte('ef_l_festa', 1024, 1024, () => { const band = (a, b, k) => cont_('M-62-84H62V84L0 36-62 84Z', a, 9) + [cam('M-62-30H62V-4H-62Z', b), rod(1, () => cont_('M0-58L10-36 34-34 16-18 22 6 0-8-22 6-16-18-34-34-10-36Z', b, 0)), seq(5, i => cir(-36 + (i % 3) * 36 - (i > 2 ? -18 : 0), -54 + (i > 2 ? 34 : 0), 11, b)), seq(3, i => cam(`M${-62 + i * 42} -80L${-41 + i * 42} -34 ${-20 + i * 42} -80Z`, b))][k] + tra('M-70-88H70', OL_, 11);
  const fita = (c, d) => tra(d, OL_, 32) + tra(d, c, 18) + tra(d, 'rgba(255,255,255,.35)', 5);
  return cel_([band('#e8443a', '#ffd23f', 0), band('#2f86d8', '#fff', 1), band('#ffc93c', '#e8443a', 3), band('#3fae5a', '#ffe98a', 2),
    fita('#ff7ab0', 'M-80 70C-20 60-66 14-14 8S30-34 6-40 40-90 84-74'), fita('#38c6d0', 'M-88-40C-60-90-24-8-6-46S44 50 58 6 80 60 60 86'), band('#8a5be8', '#ffd23f', 1), band('#ff7a2e', '#fff', 2),
    // balão de São João
    cont_('M0-96L56-40 40 40H-40L-56-40Z', '#ff5a3c', 9) + cam('M0-90L18-40 12 36H-12L-18-40Z', '#ffd23f') + tra('M-56-40H56', OL_, 7) + cont_('M-22 40H22L16 62H-16Z', '#ffe98a', 7) + tra('M-8 62L-12 92M8 62L12 92', '#ff5a3c', 7),
    // pipoca
    cont_('M-60 22C-94-4-66-56-32-44-28-88 34-88 40-46 78-52 96 0 62 20 66 62 14 76 0 50-18 78-66 64-60 22Z', '#fff8e4', 9) + tra('M-26 0C-22-18 0-18 2 0M22 14C30 0 46 6 44 18', '#e6b34a', 8) + cam('M-10 40L4 26 16 42Z', '#c97a24'),
    // cata-vento
    rod(4, i => cont_('M0 0L78-10 78-62Z', ['#ff5a3c', '#ffd23f', '#38c6d0', '#ff7ab0'][i], 7)) + cir(0, 0, 13, '#fff') + cir(0, 0, 6, OL_),
    // estrela de papel
    cont_('M0-92L26-32 90-28 40 14 58 78 0 42-58 78-40 14-90-28-26-32Z', '#ffd23f', 9) + cam('M0-92L0 6-26-32ZM90-28L0 6 40 14ZM58 78L0 6 0 42ZM-58 78L0 6-40 14ZM-90-28L0 6-26-32Z', 'rgba(240,120,20,.45)'),
    band('#ec3f86', '#fff', 3), band('#1fa39a', '#ffd23f', 0),
    fita('#a8d84a', 'M-84-60C-40-88-46-10-8-30S6 40 40 20 74 34 80 74'),
    // milho
    `<g transform="rotate(24)">` + cont_('M0-92C40-70 40 20 0 66-40 20-40-70 0-92Z', '#ffcf3a', 9) + seq(6, i => tra(`M-24 ${-50 + i * 17}H24`, '#e89a1c', 5)) + tra('M0-78V46', '#e89a1c', 5) + cont_('M-34-16C-52 30-24 76 0 90 4 50-6 20-34-16ZM34-16C52 30 24 76 0 90-4 50 6 20 34-16Z', '#5da24a', 8) + '</g>',
  ], 4, 256); });
// ---------------------------------------------------------------- a moeda da Chocadeira: 16 quadros de giro (pintinho de um lado, ovo do outro)
arte('ef_moeda', 1024, 1024, () => cel_(Array.from({ length: 16 }, (_, i) => { const a = i / 16 * 6.2832, k = Math.cos(a), s = Math.max(.07, Math.abs(k)), esp = 26 * Math.sin(a), lado = k >= 0 ? 1 : -1; let q = '';
  // espessura: a borda aparece do lado para onde ela vira
  q += `<g transform="translate(${fx(-esp / 2)} 0) scale(${fx(s)} 1)">` + cir(0, 0, 112, OL_) + '</g>' + ret(fx(Math.min(-esp / 2, esp / 2)), -112, fx(Math.abs(esp)), 224, OL_) + `<g transform="translate(${fx(-esp / 2)} 0) scale(${fx(s)} 1)">` + cir(0, 0, 103, '#b06a10') + '</g>' + ret(fx(Math.min(-esp / 2, esp / 2)), -102, fx(Math.abs(esp)), 204, '#c98216') + (Math.abs(esp) > 9 ? seq(9, j => tra(`M${fx(-esp / 2)} ${-80 + j * 20}H${fx(esp / 2)}`, '#8a4e0c', 4)) : '');
  let f = cir(0, 0, 112, OL_) + cir(0, 0, 102, lg([['#ffe777', 0], ['#ffc021', .55], ['#f09a12', 1]], 1)) + cir(0, 0, 78, 'none', 'stroke="#c77c10" stroke-width="7"') + rod(24, () => cir(90, 0, 4, '#c77c10'));
  if (lado > 0) f += cam('M-50 22C-56-34-20-56 0-56S56-34 50 22C44 52-44 52-50 22Z', '#fff2a8') + ol_('M-50 22C-56-34-20-56 0-56S56-34 50 22C44 52-44 52-50 22Z', 7) + cam('M-10-54C-20-72-4-78 0-68 6-82 20-74 10-54Z', '#fff2a8') + ol_('M-10-54C-20-72-4-78 0-68 6-82 20-74 10-54', 6) + cir(-22, -8, 9, OL_) + cir(22, -8, 9, OL_) + cir(-19, -11, 3.4, '#fff') + cir(25, -11, 3.4, '#fff') + cam('M-13 2H13L0 18Z', '#e8641c') + ol_('M-13 2H13L0 18Z', 5) + cir(-36, 12, 6.5, '#ff9a5a') + cir(36, 12, 6.5, '#ff9a5a');
  else f += cam('M0-62C34-62 50-8 46 18 42 52-42 52-46 18-50-8-34-62 0-62Z', '#fff2a8') + ol_('M0-62C34-62 50-8 46 18 42 52-42 52-46 18-50-8-34-62 0-62Z', 7) + tra('M-44 8L-26-8-10 10 8-8 24 10 44-6', '#c77c10', 7) + tra('M-26-26C-22-40-14-48-6-50', '#fff', 7);
  f += tra('M-82-36A90 90 0 0 1 -34-82', 'rgba(255,255,255,.85)', 11);
  return q + `<g transform="translate(${fx(esp / 2)} 0) scale(${fx(s)} 1)">${f}</g>`; }), 4, 256));
// ---------------------------------------------------------------- ícones do placar: Força, Pique e o ovo (o ovo é claro para o jogo tingir)
arte('ef_placar', 512, 512, () => cel_([
  // Força: luva de lã com cara de valente
  cont_('M-74 6C-96-40-70-96-14-98 52-102 88-66 84-10 80 34 58 48 50 58H-46C-52 44-66 34-74 6Z', '#e8443a', 13) + cont_('M-74 2C-108-2-112 48-78 52-52 54-40 30-44 8-50-8-64-6-74 2Z', '#ff6a55', 12) + cont_('M-54 56H58V92Q58 104 46 104H-42Q-54 104-54 92Z', '#fff3dc', 12) + tra('M-28 64V96M2 64V96M32 64V96', '#e0c9a0', 8) + tra('M-36-72Q0-88 40-70', '#ffb0a0', 13) + tra('M-12-34L10-22M62-34L42-22', OL_, 11) + cir(4, -6, 9, OL_) + cir(48, -6, 9, OL_) + tra('M14 20Q26 12 40 20', OL_, 9),
  // Pique: tênis de asa correndo
  cont_('M-88-22C-74-14-54-18-46-36L-12-40C10-6 38 8 78 12 100 16 104 34 102 48H-90C-100 20-98-4-88-22Z', '#38a8ee', 12) + cont_('M-94 48H104C106 72 96 80 84 80H-74C-90 80-96 68-94 48Z', '#fff', 12) + tra('M-14-14L8-28M6 4L26-12M28 16L46 0', '#fff', 10) + cont_('M-52 6C-88-6-118-42-116-72-98-58-84-58-72-60-82-74-84-88-80-100-54-70-24-50-20-14Z', '#ffe06a', 11) + tra('M-94 64H-60M-40 64H84', '#ff7a2e', 7),
  // ovo
  cont_('M0-104C52-104 84-26 78 24 72 78 38 102 0 102S-72 78-78 24C-84-26-52-104 0-104Z', '#fff', 12) + cam('M54-40C84 26 56 88 0 92 60 60 66 14 54-40Z', '#cfcfcf') + tra('M-46-20C-42-46-32-62-20-72', '#fff', 14),
  // ovo assustado (barulho no ninho)
  cont_('M0-104C52-104 84-26 78 24 72 78 38 102 0 102S-72 78-78 24C-84-26-52-104 0-104Z', '#fff6dc', 12) + cir(-26, 2, 16, OL_) + cir(26, 2, 16, OL_) + cir(-21, -4, 6, '#fff') + cir(31, -4, 6, '#fff') + cont_('M-12 38C-12 26 12 26 12 38 12 56-12 56-12 38Z', '#8a2a22', 6) + cam('M-60-52L-40-66-30-48-10-68 4-50', 'none'),
], 2, 256));
// ---------------------------------------------------------------- ícones dos botões: soco, loja, álbum
arte('ef_botoes', 512, 512, () => cel_([
  // soco: a luva clara vindo na sua direção, com os riscos da velocidade
  tra('M-116 18H-88M-120 48H-80M-112 78H-84', OL_, 20) + tra('M-116 18H-88M-120 48H-80M-112 78H-84', '#ffe06a', 9) + `<g transform="translate(18 0) rotate(62) scale(.94)">` + cont_('M-74 6C-96-40-70-96-14-98 52-102 88-66 84-10 80 34 58 48 50 58H-46C-52 44-66 34-74 6Z', '#ffd23f', 14) + cont_('M-54 56H58V92Q58 104 46 104H-42Q-54 104-54 92Z', '#fff', 13) + tra('M-28 64V96M2 64V96M32 64V96', '#c9d3da', 8) + tra('M-36-74Q0-90 40-72', '#fff6c4', 13) + '</g>' + cont_('M-14 58C-30 32-4 14 18 30 40 44 40 74 18 80 2 84-8 74-14 58Z', '#ffe27a', 12) + tra('M8-26L30-14M78-22L60-12', OL_, 11) + cir(28, 2, 8.5, OL_) + cir(64, 2, 8.5, OL_) + tra('M38 22Q48 16 58 22', OL_, 8),
  // loja: sacola xadrez de feira com a etiqueta
  tra('M-46-34C-50-108 48-108 46-34', OL_, 26) + tra('M-46-34C-50-108 48-108 46-34', '#ff9a2e', 11) + (() => { const c = uid(), d = 'M-84-40H84L98 88Q98 102 84 102H-84Q-98 102-98 88Z'; DF += `<clipPath id="${c}"><path d="${d}"/></clipPath>`; return cont_(d, '#fff6ea', 13) + `<g clip-path="url(#${c})">` + seq(5, i => ret(-96 + i * 44, -40, 22, 150, 'rgba(56,150,232,.6)')) + seq(3, i => ret(-110, -28 + i * 48, 220, 24, 'rgba(56,150,232,.6)')) + '</g>' + tra(d, OL_, 12); })() + `<g transform="translate(34 38) rotate(12)">` + cont_('M-34-26H24L46 0 24 26H-34Z', '#ffd23f', 9) + cir(24, 0, 6, OL_) + tra('M-18-8H6M-18 8H0', '#c8382c', 8) + '</g>',
  // álbum: o livrão aberto na figurinha do pintinho
  cont_('M-104-70C-66-88-26-84 0-62 26-84 66-88 104-70V74C66 58 26 62 0 84-26 62-66 58-104 74Z', '#e8443a', 13) + cam('M-90-64C-60-76-24-72-4-54V66C-28 50-60 48-90 58ZM90-64C60-76 24-72 4-54V66C28 50 60 48 90 58Z', '#fff6e2') + tra('M0-56V68', OL_, 8) + `<g transform="translate(-46 0) rotate(-6)">` + ret(-31, -38, 62, 74, '#38c6d0', 6) + cam('M-22 24C-26-8-12-20 0-20S26-8 22 24Z', '#ffd23f') + cir(-8, 0, 5, OL_) + cir(9, 0, 5, OL_) + cam('M-6 7H7L0 15Z', '#e8641c') + '</g>' + ret(20, -42, 30, 34, '#ffb0c8', 5) + ret(56, -44, 26, 34, '#a8d84a', 5) + ret(20, 4, 30, 34, '#ffd97a', 5) + tra('M58 8H80M58 22H80', '#cfb98a', 6),
  '',
], 2, 256));
