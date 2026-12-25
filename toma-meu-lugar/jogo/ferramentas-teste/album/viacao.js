// Viação Lua de Queijo: a passagem de quem volta pro ovo. Dois canhotos, a estradinha e o ônibus-ovo.
const mala_ = (x, y, s, c, d, o = 1) => `<g opacity="${o}" transform="translate(${x} ${y}) scale(${s}) rotate(-6)">` + tra('M-26-52V-72Q-26-82-16-82H16Q26-82 26-72V-52', d, 10) + ret(-84, -54, 168, 116, c, 16) + ret(-52, -54, 14, 116, d) + ret(38, -54, 14, 116, d) + ret(-84, -54, 168, 116, 'none', 16).replace('fill="none"', `fill="none" stroke="${d}" stroke-width="7"`) + cir(0, 4, 20, '#fff3dc') + cam('M0-12L5-3 15-2 7 5 10 15 0 9-10 15-7 5-15-2-5-3Z', d) + '</g>';
arte('rn_bilhete', 1024, 700, () => { const k = 1024 / 468, X = v => +(v * k).toFixed(1); let q = '';
  // papel do bilhete, com o serrilhado nas pontas
  const den = seq(16, i => `L${i % 2 ? 0 : 9} ${X(4 + i * 20)}`), p = `M9 0H1015` + seq(16, i => `L${i % 2 ? 1024 : 1015} ${X(4 + i * 20)}`) + `L1015 700H9` + seq(16, i => `L${i % 2 ? 0 : 9} ${X(304 - i * 20)}`) + 'Z';
  q += cam(p, lg([['#fffaea', 0], ['#f7ebcb', 1]])) + seq(34, i => tra(`M0 ${12 + i * 21}H1024`, 'rgba(120,150,190,.09)', 2));
  // cabeçalho: faixa da viação
  q += ret(9, 0, 1006, X(38), lg([['#35529a', 0], ['#263d78', 1]])) + ret(9, X(38), 1006, 7, '#ffc93c') + ret(9, X(38) + 11, 1006, 5, '#e0442f') + let_(X(300), X(27), 'Viação Lua de Queijo', 47, 'lob', '#ffe08a', '#182a58', -1, 5);
  // canhoto da ida: papel rosado, mala despachada
  const can = (x, w, c, d) => { const a = X(x), b = X(x + w), t = X(46), f = X(196); return cam(`M${a} ${t}H${b}V${f}H${a}Z`, c) + tra(`M${a + 7} ${t + 7}H${b - 7}V${f - 7}H${a + 7}Z`, d, 3) + seq(3, i => tra(`M${a + 20} ${X(103 + i * 30)}H${b - 20}`, d, 2, 'stroke-dasharray="6 9"')); };
  q += can(6, 230, '#ffdcd2', 'rgba(190,60,40,.38)') + can(246, 216, '#d5f0d2', 'rgba(40,130,60,.38)');
  q += mala_(X(196), X(168), 1.05, '#c9774a', '#7a3a20', .16) + `<g opacity=".2" transform="translate(${X(424)} ${X(150)})">` + tra('M0 90C-6 40 4 10 0-20', '#2f8a4a', 12) + cam('M0 20C-50 20-66-20-64-40-24-40 0-20 0 20ZM0-6C46-6 60-44 58-66 20-66 0-44 0-6Z', '#2f8a4a') + '</g>';
  // furinhos de destacar entre os dois
  q += cam(`M${X(236)} ${X(46)}H${X(246)}V${X(196)}H${X(236)}Z`, '#f7ebcb') + seq(15, i => cir(X(241), X(52 + i * 10), 6.5, '#b9a578')) ;
  // etiqueta de mala com barbante / fita de volta
  q += tra(`M${X(14)} ${X(62)}C${X(2)} ${X(52)} ${X(4)} ${X(42)} ${X(16)} ${X(44)}`, '#8a5a30', 5) + cam(`M${X(10)} ${X(62)}L${X(22)} ${X(48)}H${X(228)}V${X(76)}H${X(22)}Z`, '#d63a2c') + tra(`M${X(26)} ${X(51)}H${X(225)}V${X(73)}H${X(26)}`, 'rgba(255,240,220,.6)', 3) + cir(X(20), X(62), 8, '#ffe9cf');
  q += cam(`M${X(250)} ${X(48)}H${X(460)}L${X(452)} ${X(62)} ${X(460)} ${X(76)}H${X(250)}Z`, '#3a9a4c') + tra(`M${X(253)} ${X(51)}H${X(452)}M${X(253)} ${X(73)}H${X(452)}`, 'rgba(240,255,230,.6)', 3);
  // a estrada: placa de quilômetro, asfalto, ninho de partida e lua de chegada
  const y = X(257); q += cam(`M${X(100)} ${y + 34}C${X(180)} ${y + 22} ${X(300)} ${y + 40} ${X(466)} ${y + 26}V${y + 44}H${X(100)}Z`, '#a8cf7c') + ret(X(104), y - 22, X(350), 48, '#3c3a44', 24) + ret(X(104), y - 22, X(350), 7, 'rgba(255,255,255,.18)', 6) + seq(17, i => ret(X(116) + i * 44, y, 24, 6, '#ffd86a', 3));
  q += ret(X(46), y + 4, 12, 42, '#7a4a24') + ret(X(4), y - 34, X(92), 58, '#5a3416', 12) + ret(X(4) + 5, y - 30, X(92) - 10, 48, lg([['#4aa05a', 0], ['#2f7d44', 1]]), 9) + ret(X(4) + 10, y - 25, X(92) - 20, 38, 'none', 6).replace('fill="none"', 'fill="none" stroke="rgba(255,255,255,.75)" stroke-width="3"');
  q += `<g transform="translate(${X(449)} ${y - 6})">` + cir(0, 0, 40, '#2b1a14') + cir(0, 0, 35, '#ffd45a') + cir(-12, -10, 8, '#e2a52e') + cir(12, 8, 10, '#e2a52e') + cir(9, -17, 5, '#e2a52e') + cir(-9, 17, 5, '#e2a52e') + '</g>'; return q; });
// ônibus-ovo: casca de lataria, janela com pintinho no volante
arte('rn_onibus', 300, 220, () => { let q = cam('M22 176H282Q290 176 288 186H18Q16 176 22 176Z', 'rgba(10,20,30,.3)');
  q += cam('M20 150C14 74 78 18 168 20 244 22 288 88 282 150 280 168 268 172 256 172H42C28 172 21 166 20 150Z', lg([['#fff7e2', 0], ['#ffe2a8', 1]])) + cam('M20 132C60 124 240 124 283 132 285 162 276 172 256 172H42C24 172 18 158 20 132Z', '#e0442f') + tra('M20 132C60 124 240 124 283 132', '#ffc93c', 8) + ol_('M20 150C14 74 78 18 168 20 244 22 288 88 282 150 280 168 268 172 256 172H42C28 172 21 166 20 150Z', 8);
  q += [[66, 62, 44], [122, 48, 48]].map(([x, y, w]) => ret(x, y, w, 58, '#8fd4ee', 10) + cam(`M${x + 8} ${y + 50}L${x + 26} ${y + 6}H${x + 36}L${x + 18} ${y + 50}Z`, 'rgba(255,255,255,.55)') + ret(x, y, w, 58, 'none', 10).replace('fill="none"', `fill="none" stroke="${OL_}" stroke-width="6"`)).join('');
  q += cam('M184 50H226Q256 70 264 108H184Z', '#8fd4ee') + cir(216, 88, 22, '#ffd23f') + ol_('M200 70C204 62 226 62 232 72', 0) + olho_(222, 84, .8) + cam('M236 88L250 94 236 100Z', '#f07a1f') + ol_('M184 50H226Q256 70 264 108H184Z', 6);
  q += cir(274, 144, 9, '#fff3a8') + ret(14, 146, 12, 16, '#ffb0a0', 4);
  return q + [84, 218].map(x => cir(x, 176, 28, OL_) + cir(x, 176, 15, '#dfe6ea') + [0, 1.571, 3.142, 4.712].map(a => cir(+(x + 8 * Math.cos(a)).toFixed(1), +(176 + 8 * Math.sin(a)).toFixed(1), 2.4, '#6a7680')).join('')).join(''); });
