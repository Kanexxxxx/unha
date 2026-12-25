// Pegadas: a sola de cada calçado e o rastro de cada família de bicho. Branco = fundo raso, cinza = parte funda.
// O jogo pinta com a cor do chão (neve azulada, lama escura). Todas apontam para CIMA (a direção de quem anda).
const B_ = '#ffffff', F_ = '#b4b4b4';
const vaz = (corpo, buraco) => { const m = uid(); DF += `<mask id="${m}"><rect x="-130" y="-130" width="260" height="260" fill="#fff"/>${buraco}</mask>`; return `<g mask="url(#${m})">${corpo}</g>`; };
const sola = 'M-6-112C28-116 50-88 48-48 46-20 32-4 32 18 34 44 40 58 36 84 32 108 14 116-4 114-26 112-36 94-34 70-32 48-28 34-32 14-38-10-46-26-44-58-42-90-28-110-6-112Z';
const risco = (d, w = 8, c = '#000') => tra(d, c, w);
const esp = (f) => `<g transform="scale(-1 1)">${f}</g>`;
arte('pg_rastro', 1000, 800, () => cel_([
  // 0 chinelo de dedo: borracha lisa, três furos da tira e ondinhas
  vaz(cam(sola, B_), risco('M-30-56Q0-72 34-56M-24-32Q4-46 32-32M-20 44Q2 32 26 44M-22 66Q2 54 28 66M-20 88Q2 76 26 88', 7) + ret(-6, -90, 12, 12, '#000', 5) + ret(-30, -6, 12, 10, '#000', 4) + ret(20, -6, 12, 10, '#000', 4)),
  // 1 tênis de escola: colmeia na frente, barras no salto, e o cadarço desamarrado arrastando do lado
  vaz(cam(sola, B_), [-84, -62, -40, -18].map((y, k) => risco(`M-40 ${y}l13 10 13-10 13 10 13-10 13 10 13-10 13 10`, 6)).join('') + risco('M-40 12H40', 9) + risco('M-34 42H40M-34 60H40M-34 78H40M-30 95H34', 7)) + tra('M46-6Q70-2 62 18T84 44 74 72', B_, 7),
  // 2 tênis de mola: bico pequeno e a espiral carimbada
  cam('M-34-78C-32-112 32-114 36-78 38-54 22-44 0-44-22-44-36-54-34-78Z', B_) + tra('M0 34C8 28 18 36 12 46 2 60-22 50-20 30-16 4 24-2 38 22 54 54 24 88-10 82-48 76-60 34-40 2', B_, 12),
  // 3 tênis foguete: sola em seta e a labareda chamuscada no calcanhar
  vaz(cam('M0-118C30-96 44-66 42-26L36 30-34 30-42-26C-44-66-30-96 0-118Z', B_), risco('M-26-40L0-66 26-40M-26-14L0-40 26-14M-24 12L0-14 24 12', 9)) + cam('M-36 40L-44 84-22 66-14 118 2 72 18 112 22 64 44 86 36 40Z', F_) + cam('M-16 42L-12 72 0 58 10 74 16 42Z', B_),
  // 4 tênis de nuvem: duas nuvenzinhas, a da ponta e a do calcanhar, com o sopro entre elas
  [[0, -50, 1], [0, 62, .72]].map(([x, y, k]) => `<g transform="translate(${x} ${y}) scale(${k})">` + cam('M-46 34C-72 32-72-2-48-6-50-34-20-46-6-30 6-56 44-48 42-18 70-18 72 32 44 34Z', B_) + tra('M-30 14C-30 0-14-4-6 6M10 12C10-4 30-6 34 8', F_, 7) + '</g>').join('') + tra('M-40 12C-20 2-8 22 10 12S34 6 44 12', B_, 7),
  // 5 ave: três dedos com unha e o de trás
  [-38, 0, 38].map(a => `<g transform="rotate(${a})">` + cam('M-9 12C-14-30-12-66-7-84L0-112 7-84C12-66 14-30 9 12Z', B_) + tra('M-8-24H8M-8-46H8M-7-66H7', F_, 5) + '</g>').join('') + cam('M-9 0L-7 44 0 78 7 44 9 0Z', B_) + eli(0, 6, 17, 17, F_),
  // 6 bicho de pata macia: almofada em coração e quatro dedos
  cam('M0 78C-22 60-52 74-54 40-54 10-28-10 0-12 28-10 54 10 54 40 52 74 22 60 0 78Z', B_) + cam('M0 58C-14 46-32 54-34 36-32 18-16 8 0 6 16 8 32 18 34 36 32 54 14 46 0 58Z', F_) + [[-58, -22, -24], [-24, -62, -8], [24, -62, 8], [58, -22, 24]].map(([x, y, a]) => eli(x, y, 17, 25, B_, a)).join(''),
  // 7 casco fendido
  cam('M-7-96C-40-88-60-40-56 10-52 54-34 72-8 70Z', B_) + cam('M7-96C40-88 60-40 56 10 52 54 34 72 8 70Z', B_) + tra('M-18-60C-36-34-42 4-36 40M18-60C36-34 42 4 36 40', F_, 9) + cam('M-36 88l22-6 4 18-22 6ZM36 88l-22-6-4 18 22 6Z', F_),
  // 8 pé descalço (Curupira anda ao contrário; Saci pisa com um só)
  cam('M-34-36C-32-60 32-62 38-32 42-4 26 14 24 40 24 62 28 74 22 92 14 112-16 112-22 90-26 72-20 50-24 26-28 2-36-14-34-36Z', B_) + [[-32, -80, 17, 21, -8], [-3, -90, 12, 16, 0], [19, -84, 11, 14, 8], [37, -72, 10, 13, 16], [50, -54, 9, 11, 26]].map(q => eli(q[0], q[1], q[2], q[3], B_, q[4])).join('') + cam('M-14 74C-14 58 14 58 16 74 16 96-12 98-14 74Z', F_),
  // 9 lagarto: dois pezinhos abertos e o risco do rabo no meio
  [-1, 1].map(s => `<g transform="translate(${s * 58} ${s * 26}) scale(${s} 1)">` + [-46, -14, 18, 52].map(a => `<g transform="rotate(${a})">` + cam('M-6 4L-4-34 0-50 4-34 6 4Z', B_) + '</g>').join('') + eli(0, 6, 14, 14, B_) + '</g>').join('') + tra('M4-118C-14-70 16-40 0 0S-14 70 6 118', F_, 9),
  // 10 sapo: membrana entre os dedos
  cam('M0 60L-84 6Q-70-14-56-34-40-30-30-34-16-60 0-96 16-60 30-34 40-30 56-34 70-14 84 6Z', B_) + tra('M0 48L-74 4M0 48L-46-30M0 48L0-84M0 48L46-30M0 48L74 4', F_, 7) + [[-80, 6], [-54, -36], [0, -96], [54, -36], [80, 6]].map(([x, y]) => eli(x, y, 11, 11, B_)).join(''),
  // 11 pneu de calhambeque: espinha de peixe
  [-46, 46].map(x => ret(x - 22, -128, 44, 256, B_, 0) + [0, 1, 2, 3, 4, 5].map(k => risco(`M${x - 22} ${-112 + k * 43}L${x} ${-128 + k * 43} ${x + 22} ${-112 + k * 43}`, 9, F_)).join('')).join(''),
  // 12 bichinho de seis patas: tracinhos em zigue-zague
  [-1, 1].map(s => [-80, -36, 8, 52, 92].map((y, k) => tra(`M${s * 22} ${y + 8}L${s * (46 + 6 * (k % 2))} ${y - 10}l${s * 12} 14`, B_, 9)).join('')).join('') + tra('M0-112V-84M0-62V-34M0-12V16M0 38V66M0 88V112', F_, 7),
  // 13 comida: farelo que caiu
  [...Array(17)].map((_, i) => { const a = r(i * 3) * 6.28, d = 100 * Math.sqrt(r(i * 5 + 1)), q = 7 + 13 * r(i * 7); return `<g transform="translate(${po(d, a)}) rotate(${fx(90 * r(i))})">` + cam(`M${-q} ${-q * .4}L${-q * .2} ${-q}L${q} ${-q * .5}L${q * .7} ${q * .7}L${-q * .5} ${q * .8}Z`, i % 3 ? B_ : F_) + '</g>'; }).join(''),
  // 14 molhado: pingos grandes em leque e a ondinha que abre no chão
  [[0, -62, 1.5, 0], [-46, -20, 1.1, -24], [46, -20, 1.1, 24], [-24, 34, .9, -12], [28, 38, .8, 14]].map(([x, y, k, a]) => `<g transform="translate(${x} ${y}) rotate(${a}) scale(${k})">` + cam('M0-34C14-12 20-2 20 8 20 20 10 26 0 26S-20 20-20 8C-20-2-14-12 0-34Z', B_) + tra('M-8 8C-8 14-4 17 0 18', F_, 5) + '</g>').join('') + tra('M-70 74Q-52 60-34 74T2 74 38 74 74 74M-40 100Q-26 88-12 100T16 100 44 100', B_, 8),
  // 15 monstro: patona de cinco garras
  cam('M0 104C-46 108-74 70-66 22-60-14-30-30 0-30S60-14 66 22C74 70 46 108 0 104Z', B_) + cam('M0 84C-30 86-46 62-42 32-34 8 34 8 42 32 46 62 30 86 0 84Z', F_) + [-58, -29, 0, 29, 58].map(a => `<g transform="translate(0 22) rotate(${a})">` + eli(0, -70, 14, 19, B_) + cam('M-8-96L0-138 8-96Q0-90-8-96Z', F_) + '</g>').join(''),
  // 16 botina e galocha: bico redondo, cravos e salto separado
  vaz(cam('M0-114C38-114 54-84 50-44 48-12 40 2 38 14H-38C-40 2-48-12-50-44-54-84-38-114 0-114Z', B_), [-88, -62, -36, -10].map((y, k) => ret(-34 + (k == 0 ? 10 : 0), y, k == 0 ? 20 : 28, 14, '#000', 4) + ret(6, y, k == 0 ? 20 : 28, 14, '#000', 4)).join('')) + vaz(cam('M-38 34H38C44 78 38 114 0 114S-44 78-38 34Z', B_), risco('M-30 56H30M-30 76H30M-24 95H24', 8)),
  // 17 cobra grande: o S arrastado com marca de escama
  tra('M0 128C-70 96-70 40 0 10S70-84 0-128', B_, 42) + tra('M0 128C-70 96-70 40 0 10S70-84 0-128', F_, 8, 'stroke-dasharray="12 16"'),
  // 18 polvo: um braço só, enrolado na ponta, com as ventosas em fila
  tra('M-34 118C-70 60 30 40 18-14 8-58-54-50-46-86-38-114 10-112 6-82', B_, 34) + [[-44, 88], [-20, 56], [10, 28], [14, -8], [-10, -40], [-42, -62]].map(([x, y]) => tra(`M${x - 7} ${y + 6}a9 9 0 1 1 13 0`, F_, 6)).join('') + [70, 20, -40].map((y, k) => tra(`M${40 + 8 * k} ${y}l22-10`, B_, 8)).join(''),
  // 19 panela, pote e caixa: o fundo apoiado em quatro pezinhos, com o amassado do peso
  ret(-78, -78, 156, 156, B_, 34) + ret(-56, -56, 112, 112, F_, 24) + ret(-40, -40, 80, 80, B_, 18) + [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([x, y]) => ret(x * 88 - 16, y * 88 - 16, 32, 32, F_, 9)).join('')
], 5, 200));
