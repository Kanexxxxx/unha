// Fita da vida do Bicho-Papelão: tira de papelão rasgada com carimbo, e o rolo de fita que vai descolando. Em cima o fundo (832x208), embaixo a fita (620x66 em 180,212).
arte('ch_vida', 832, 288, () => {
  const borda = (() => { let p = 'M14 40'; for (let i = 1; i <= 26; i++) p += `L${14 + i * 31} ${26 + 12 * r(i * 3)}`; for (let i = 0; i <= 5; i++) p += `L${812 + 8 * r(i * 7)} ${40 + i * 27}`; for (let i = 25; i >= 0; i--) p += `L${14 + i * 31} ${186 + 10 * r(i * 5)}`; return p + 'L8 120Z'; })();
  const onda = seq(20, i => tra(`M${20 + i * 40} 36V186`, '#b98848', 3 + 2 * r(i))).toString();
  const rosto = `<g transform="translate(96 112) rotate(-6)">${cam('M-56-46L54-52 58 48-52 52Z', '#1b2230', 'stroke="#1b2230" stroke-width="12" stroke-linejoin="round"')}${cam('M-56-46L54-52 58 48-52 52Z', '#d9a864')}
    ${cam('M-40-22L-8-10-12 8-38 2Z', '#2a1a10')}${cam('M10-8L26-22 42-6 26 8Z', '#2a1a10')}${cam('M-32-13L-18-8-20 2-31-2Z', '#ffe14a')}${cam('M20-8L27-14 33-7 26-1Z', '#ffe14a')}
    ${tra('M-46-30L-8-16M10-20L46-34', '#1f2636', 7)}${cam('M-40 20L-30 36-20 20-10 38 0 20 10 38 20 20 30 36 42 18Z', '#fff3da')}${tra('M-42 19H44', '#1b2230', 5)}</g>`;
  return `<g>${cam(borda, 'rgba(20,24,34,.45)', 'transform="translate(5 8)"')}${cam(borda, '#1b2230', 'stroke="#1b2230" stroke-width="12" stroke-linejoin="round"')}${cam(borda, '#cf9d5c')}<clipPath id="bv"><path d="${borda}"/></clipPath><g clip-path="url(#bv)" opacity=".5">${onda}</g>
    <text x="180" y="96" font-family="Luckiest Guy" font-size="52" fill="#1b2230" textLength="600" lengthAdjust="spacingAndGlyphs">BICHO-PAPELÃO</text>
    <rect x="174" y="102" width="632" height="76" rx="8" fill="#6d4722"/>${seq(16, i => tra(`M${186 + i * 39} 112L${196 + i * 39} 168`, '#5a3819', 5))}${rosto}</g>
    <g transform="translate(180 212)"><rect width="620" height="66" fill="#e6432f"/><rect y="3" width="620" height="9" fill="#ff8a6a"/><rect y="55" width="620" height="11" fill="#b32a1c"/>
    ${seq(5, i => `<text x="${16 + i * 124}" y="50" font-family="Luckiest Guy" font-size="30" fill="#fff3da" textLength="104" lengthAdjust="spacingAndGlyphs">FRÁGIL</text>`)}</g>`; });
