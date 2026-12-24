// A seta do ninho: tábua pintada à mão, apontando para cima. Casas: tábua calma, tábua rachada (perigo), ovo no ninho, exclamação. A tábua gira no jogo; o desenho fica sempre em pé.
arte('ef_seta', 1024, 256, () => {
  const forma = 'M0-112C10-112 74-50 92-26 98-16 88-6 76-8L46-13 50 78C50 92 42 98 30 98L-31 96C-43 96-50 90-49 77L-45-13-77-7C-90-6-97-17-91-28-72-52-10-112 0-112Z';
  const tabua = (c, cs, cl, ex) => `<g>${cam(forma, 'rgba(20,24,34,.45)', 'transform="translate(5 9)"')}${cam(forma, '#1b2230', 'stroke="#1b2230" stroke-width="17" stroke-linejoin="round"')}${cam(forma, cs)}
    <clipPath id="s${c.slice(1)}"><path d="${forma}"/></clipPath><g clip-path="url(#s${c.slice(1)})"><g transform="translate(-5 -7)">${cam(forma, c)}</g>
    ${seq(9, i => tra(`M${-88 + i * 22} -120C${-94 + i * 22 + 8 * r(i)} -40 ${-80 + i * 22 - 9 * r(i * 3)} 30 ${-88 + i * 22} 110`, cs, fx(1.6 + 2 * r(i * 2))))}
    ${tra('M-84-30C-60-58-22-96-3-106', cl, 7)}${tra('M-40-6V74', cl, 5)}</g>${ex}</g>`;
  const prego = (x, y) => cir(x, y, 6, '#4a5160') + cir(x - 1.6, y - 1.8, 2.2, '#cfd6e2');
  const ovo = eli(0, -20, 23, 30, '#1b2230') + eli(0, -21, 18.5, 25.5, '#fff6e2') + eli(-6, -31, 5, 8, '#ffffff') + [[-7, -12], [6, -24], [8, -8]].map(p => cir(p[0], p[1], 2.8, '#d8563c')).join('')
    + cam('M-36 8C-24 14 24 14 36 8 36 32 20 44 0 44-20 44-36 32-36 8Z', '#1b2230') + cam('M-31 13C-20 18 20 18 31 13 30 30 17 39 0 39-17 39-30 30-31 13Z', '#b8682c')
    + seq(9, i => tra(`M${-27 + i * 6.4} ${17 + 3 * r(i)}L${-20 + i * 5.4 + 6 * r(i * 3)} ${30 + 6 * r(i * 5)}`, i % 2 ? '#f0b45e' : '#7a3f1a', 3)) + tra('M-36 9L-44 2M36 9L45 3M-30 16L-41 18M30 16L42 18', '#f0b45e', 3.4);
  const sinal = cam('M-15-62C-8-68 10-67 16-61L10 14C6 20-5 20-9 14Z', '#1b2230') + cam('M-10-57C-5-61 6-61 11-57L6 9C4 13-3 13-5 9Z', '#fff6e2') + cir(0, 40, 14, '#1b2230') + cir(0, 40, 9.5, '#fff6e2');
  const calma = tabua('#ffc83a', '#d9962a', '#ffe69a', prego(0, -86) + prego(0, 84)
    + tra('M-26 62C-14 54 14 54 26 62M-18 72C-8 66 8 66 18 72', '#d9962a', 4));
  const perigo = tabua('#e6432f', '#a82218', '#ff9a78', prego(0, -86) + prego(-24, 82)
    + cam('M46 14L22 26 36 34 16 50 44 44Z', '#1b2230') + tra('M-46 58L-26 66-34 76-20 90', '#1b2230', 5) + tra('M-44 57L-27 64', '#ff9a78', 2.4))
    + [[-1, 0], [1, 0]].map(([k]) => tra(`M${k * 70} 26Q${k * 78} 44 ${k * 70} 62`, '#1b2230', 11) + tra(`M${k * 70} 26Q${k * 78} 44 ${k * 70} 62`, '#ffc83a', 5) + tra(`M${k * 90} 18Q${k * 101} 44 ${k * 90} 70`, '#1b2230', 11) + tra(`M${k * 90} 18Q${k * 101} 44 ${k * 90} 70`, '#ffc83a', 5)).join('');
  return `<svg x="0" y="0" width="256" height="256" viewBox="-128 -128 256 256">${calma}</svg><svg x="256" y="0" width="256" height="256" viewBox="-128 -128 256 256">${perigo}</svg><svg x="512" y="0" width="256" height="256" viewBox="-64 -58 128 128">${ovo}</svg><svg x="768" y="0" width="256" height="256" viewBox="-66 -70 132 132">${sinal}</svg>`; });
