// Marcas de efeito: 16 desenhos (4x4, 256 px). As 12 primeiras deitam no chão e crescem; as 4 últimas ficam de frente. Em branco e cinza, para o jogo tingir.
const po = (R, a) => [fx(Math.cos(a) * R), fx(Math.sin(a) * R)], rod = (n, fn) => seq(n, i => { const a = i / n * 6.2832; return `<g transform="rotate(${fx(a * 57.2958)})">${fn(i, a)}</g>`; });
arte('ef_marcas', 1024, 1024, () => { const D = [
  // poeira: rolos de fumaça em caracol, abertos para fora
  rod(9, i => { const k = .8 + .35 * r(i + 2); return G(cam('M-22 4C-30-14-14-28 0-22 6-38 32-34 32-16 48-12 46 10 30 12 14 20-14 18-22 4Z', '#d8d8d8') + cam('M-16 0C-20-12-8-20 2-15 8-28 26-25 26-12 36-8 34 4 24 6 8 12-10 10-16 0Z', '#fff') + tra('M4-4C12-12 22-4 14 2 10 5 6 2 8-1', '#a8a8a8', 3.6), 88, 0, k, 90 + 24 * (r(i * 3) - .5)); }) + rod(18, i => cir(56 + 14 * r(i * 5), 0, 2.4 + 2.6 * r(i), 'rgba(255,255,255,.8)')),
  // água: duas ondas quebradas e pingos
  rod(7, i => tra(`M108 0A108 108 0 0 1 ${po(108, .62 + .16 * r(i))}`, '#fff', 8) + tra(`M${po(98, .1)}A98 98 0 0 1 ${po(98, .5)}`, 'rgba(180,180,180,.8)', 4)) + rod(5, i => tra(`M72 0A72 72 0 0 1 ${po(72, .8)}`, '#fff', 6)) + rod(3, () => tra(`M38 0A38 38 0 0 1 ${po(38, 1.3)}`, '#f2f2f2', 5)) + rod(8, i => cam('M118-5C128-6 128 6 118 5 112 3 108 0 106 0 108 0 112-3 118-5Z', '#fff')),
  // giz: rabisco de pancada, risco por risco
  rod(15, i => { const a = 40 + 12 * r(i), b = 84 + 38 * r(i * 3 + 1); return tra(`M${fx(a)} ${fx(-4 + 8 * r(i * 5))}Q${fx((a + b) / 2)} ${fx(-9 + 18 * r(i * 7))} ${fx(b)} ${fx(-3 + 6 * r(i * 2))}`, '#fff', fx(5 + 4 * r(i * 4))) + tra(`M${fx(a + 6)} 9L${fx(a + 26)} 10`, 'rgba(255,255,255,.55)', 3); }) + tra('M-44 8C-40-34 4-52 32-30 58-6 38 44-4 42-42 40-50 2-28-22', 'rgba(255,255,255,.75)', 4),
  // racha: o chão que abriu
  rod(7, i => { const k = .8 + .5 * r(i * 3), y = 10 * (r(i) - .5); return G(cam('M8-7L44-13 60-3 92-12 124-4 94 1 66 11 48 2 26 11 6 7Z', '#8c8c8c') + cam('M10-3L44-8 60 1 90-7 66 6 48-1 28 6Z', '#4a4a4a') + tra('M44-13L58-30 74-36M66 11L74 26', '#7a7a7a', 4), 4, y, k * .9, 14 * (r(i * 9) - .5)); }) + cam('M-20-12L-4-24 16-18 26-2 14 18-6 22-24 8Z', '#4a4a4a') + rod(10, i => cam('M96-6L108-3 104 7 94 5Z', '#d2d2d2')),
  // corrente: elos que fecham o ninho
  rod(14, i => i % 2 ? ret(82, -21, 24, 42, 'none', 12, 'stroke="#fff" stroke-width="9"') + tra('M85-10V10', '#9a9a9a', 3) : ret(88, -23, 12, 46, '#cfcfcf', 6) + ret(90, -18, 3.5, 32, '#fff', 2)) + G(tra('M-14-4V-18A14 14 0 0 1 14-18V-4', '#dcdcdc', 8) + ret(-22, -6, 44, 36, '#fff', 7) + cir(0, 8, 6, '#6a6a6a') + ret(-2.5, 8, 5, 13, '#6a6a6a', 2), 0, -4, 1.1),
  // renda: toalhinha de crochê que se abre
  rod(16, () => cam('M86-20C116-26 124-10 122 0 124 10 116 26 86 20Z', '#fff') + cir(103, 0, 8, '#8d8d8d') + cir(103, 0, 4, '#fff') + cir(116, 11, 2.4, '#9a9a9a') + cir(116, -11, 2.4, '#9a9a9a')) + cir(0, 0, 87, 'none', 'stroke="#fff" stroke-width="7"') + rod(12, () => cam('M50 0C62-13 76-10 84 0 76 10 62 13 50 0Z', 'rgba(255,255,255,.92)') + cir(68, 0, 3, '#8d8d8d')) + cir(0, 0, 49, 'none', 'stroke="#fff" stroke-width="5" stroke-dasharray="7 5"'),
  // pétalas em roda: nasceu
  rod(11, i => G(cam('M-26 0C-16-22 14-24 30-4 32 0 32 4 30 6 12 20-14 20-26 0Z', i % 2 ? '#fff' : '#dedede') + tra('M-18 0Q6-6 24 1', '#a6a6a6', 3), 92 - 12 * (i % 2), 0, .95, 48)) + rod(8, i => G(cam('M-12 0C-6-11 8-11 15-1 8 10-6 10-12 0Z', '#fff'), 54, 0, 1, 40 + 30 * r(i))),
  // palha: capim arrumado em volta do ovo
  rod(46, i => tra(`M${fx(70 + 26 * r(i * 3))} -12Q${fx(82 + 26 * r(i * 5))} 0 ${fx(74 + 34 * r(i * 7))} ${fx(16 + 12 * r(i))}`, ['#fff', '#d6d6d6', '#eee', '#bdbdbd'][i % 4], fx(3.4 + 2.6 * r(i * 2)))) + rod(9, i => tra('M100 0L122 -7', '#fff', 4)),
  // patas: quem fareja a caça, em caracol
  seq(10, i => { const [x, y] = po(34 + i * 9, i * .82); return G(cam('M-13 8C-15-4-6-10 0-10 6-10 15-4 13 8 8 15-8 15-13 8Z', '#fff') + eli(-14, -11, 5, 7, '#fff', 'transform="rotate(-24 -14 -11)"') + eli(-5, -18, 5, 7.4, '#fff') + eli(6, -18, 5, 7.4, '#fff') + eli(15, -11, 5, 7, '#fff', 'transform="rotate(24 15 -11)"'), x, y, .55 + i * .055, i * 47 + 180); }) + rod(12, () => tra('M116 0H124', 'rgba(255,255,255,.7)', 5)),
  // alvo: o risco no chão de quem vai apanhar o ovo caindo
  cir(0, 0, 110, 'none', 'stroke="#fff" stroke-width="9" stroke-dasharray="46 20" stroke-linecap="round"') + cir(0, 0, 92, 'none', 'stroke="rgba(255,255,255,.55)" stroke-width="4" stroke-dasharray="6 12"') + rod(4, () => cam('M104-15L66 0 104 15 96 0Z', '#fff')) + cam('M0-44C26-44 38-8 36 12 34 34 18 44 0 44-18 44-34 34-36 12-38-8-26-44 0-44Z', 'rgba(255,255,255,.35)') + tra('M0-44C26-44 38-8 36 12 34 34 18 44 0 44-18 44-34 34-36 12-38-8-26-44 0-44Z', '#fff', 7) + tra('M-24-4L-12 6 0-6 12 6 24-4', '#fff', 5),
  // faísca: raio que corre pelo chão
  rod(9, i => { const k = .75 + .4 * r(i * 3); return G(cam('M10-6L50-16 44-4 82-14 72-1 122-3 74 13 80 3 42 13 50 2 12 8Z', '#fff') + tra('M44-10L56-32 66-28 74-44', 'rgba(255,255,255,.7)', 3.4), 10, 0, k, 18 * (r(i) - .5)); }) + cir(0, 0, 20, '#fff'),
  // estrelas de São João
  rod(10, i => G(cam('M0-24L7-8 24-7 11 4 15 21 0 12-15 21-11 4-24-7-7-8Z', i % 2 ? '#fff' : '#d4d4d4') + (i % 2 ? '' : cir(0, 1, 5, '#fff')), 94 - 16 * (i % 2), 0, .92, 20)) + rod(20, i => cir(58 + 8 * (i % 2), 0, 3.6, '#fff')),
  // de frente: pancada, em estrela torta com hachura de cordel
  (() => { const p = (R, s) => 'M' + Array.from({ length: 22 }, (_, i) => po((i % 2 ? .56 + .1 * r(i + s) : .84 + .22 * r(i * 3 + s)) * R, i / 22 * 6.2832).join(' ')).join('L') + 'Z'; return cam(p(116, 1), '#6e6e6e') + cam(p(104, 1), '#fff') + rod(22, i => tra(`M${fx(50 + 8 * r(i))} 0H${fx(68 + 14 * r(i * 5))}`, '#8c8c8c', 4)) + cam(p(48, 1), '#e2e2e2'); })(),
  // fogo de estouro
  rod(9, i => { const k = .9 + .25 * r(i); return G(cam('M20-22C44-34 62-20 74-30 80-14 102-16 118 0 98 4 90 22 70 18 56 28 38 20 20 24Z', '#9d9d9d') + cam('M18-14C40-22 54-10 66-16 74-6 86-6 96 0 82 4 74 12 62 10 48 16 34 12 18 14Z', '#fff'), 0, 0, k); }) + cir(0, 0, 40, '#fff'),
  // luz talhada: raios de xilogravura
  rod(24, i => cam(i % 2 ? `M44-3.4L${fx(92 + 24 * r(i))} 0 44 3.4Z` : `M36-6L${fx(110 + 12 * r(i))} 0 36 6Z`, i % 2 ? '#d8d8d8' : '#fff')) + cir(0, 0, 32, '#fff') + rod(12, i => tra('M20-3L27 0 20 3', '#a4a4a4', 2.6)),
  // sumiu: nuvenzinha de susto com estrelinhas
  rod(8, i => cir(62, 0, 34 + 6 * r(i), '#c4c4c4')) + rod(8, i => cir(58, 0, 30 + 6 * r(i), '#fff')) + cir(0, 0, 54, '#fff') + tra('M-34-16C-24-32-4-30-2-16M10 14C24 2 42 12 34 28M-30 26C-22 16-8 20-10 32', '#b0b0b0', 5) + rod(5, i => G(cam('M0-13L4-4 13 0 4 4 0 13-4 4-13 0-4-4Z', '#fff'), 112, 0, .9, 0))];
  return D.map((d, i) => `<svg x="${(i % 4) * 256}" y="${Math.floor(i / 4) * 256}" width="256" height="256" viewBox="-130 -130 260 260">${d}</svg>`).join(''); });
