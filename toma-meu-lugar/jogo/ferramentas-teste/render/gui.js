// Desenha uma árvore de GUI exportada do Roblox num canvas 2D (aproximação fiel de layout, cor, texto).
const FAMILIES = {
  'FredokaOne': 'Fredoka One', 'Montserrat': 'Montserrat', 'LuckiestGuy': 'Luckiest Guy', 'Bangers': 'Bangers', 'PermanentMarker': 'Permanent Marker', 'GothamSSm': 'Montserrat', 'Gotham': 'Montserrat', 'Oswald': 'Oswald',
};
export function familyOf(ff) {
  if (!ff) return 'sans-serif';
  const m = /families\/([A-Za-z]+)\.json/.exec(ff);
  const key = m ? m[1] : ff;
  return FAMILIES[key] ? `"${FAMILIES[key]}"` : 'sans-serif';
}
function rgba(hex, a) {
  const n = parseInt(hex, 16);
  return `rgba(${(n >> 16) & 255},${(n >> 8) & 255},${n & 255},${a})`;
}
function mulHex(a, b) {
  const x = parseInt(a, 16), y = parseInt(b, 16);
  const ch = s => Math.round((((x >> s) & 255) * ((y >> s) & 255)) / 255);
  return ((ch(16) << 16) | (ch(8) << 8) | ch(0)).toString(16).padStart(6, '0');
}
function radius(n) {
  if (!n.cr) return 0;
  return Math.min(n.s[0], n.s[1]) * n.cr[0] + n.cr[1];
}
function rrect(ctx, x, y, w, h, r) {
  r = Math.max(0, Math.min(r, w / 2, h / 2));
  ctx.beginPath();
  ctx.moveTo(x + r, y); ctx.arcTo(x + w, y, x + w, y + h, r); ctx.arcTo(x + w, y + h, x, y + h, r);
  ctx.arcTo(x, y + h, x, y, r); ctx.arcTo(x, y, x + w, y, r); ctx.closePath();
}
function sampleT(t, keys) {
  for (let i = 0; i < keys.length - 1; i++) {
    const [t0, v0] = keys[i], [t1, v1] = keys[i + 1];
    if (t >= t0 && t <= t1) return v0 + (v1 - v0) * ((t - t0) / Math.max(1e-6, t1 - t0));
  }
  return keys[keys.length - 1][1];
}
function makeFill(ctx, n, baseHex, alpha) {
  if (!n.gr) return rgba(baseHex, alpha);
  const { c, t, r, o } = n.gr;
  const cx = n.p[0] + n.s[0] / 2, cy = n.p[1] + n.s[1] / 2;
  const ang = (r * Math.PI) / 180;
  const dx = Math.cos(ang), dy = Math.sin(ang);
  const half = (Math.abs(dx) * n.s[0] + Math.abs(dy) * n.s[1]) / 2;
  const ox = o[0] * n.s[0], oy = o[1] * n.s[1];
  const g = ctx.createLinearGradient(cx + ox - dx * half, cy + oy - dy * half, cx + ox + dx * half, cy + oy + dy * half);
  const times = new Set(); c.forEach(k => times.add(k[0])); t.forEach(k => times.add(k[0]));
  [...times].sort((a, b) => a - b).forEach(tm => {
    // cor por interpolação simples entre chaves
    let col = c[0][1];
    for (let i = 0; i < c.length - 1; i++) if (tm >= c[i][0] && tm <= c[i + 1][0]) {
      const f = (tm - c[i][0]) / Math.max(1e-6, c[i + 1][0] - c[i][0]);
      const A = parseInt(c[i][1], 16), B = parseInt(c[i + 1][1], 16);
      const mix = s => Math.round(((A >> s) & 255) * (1 - f) + ((B >> s) & 255) * f);
      col = ((mix(16) << 16) | (mix(8) << 8) | mix(0)).toString(16).padStart(6, '0');
    }
    if (tm >= c[c.length - 1][0]) col = c[c.length - 1][1];
    g.addColorStop(tm, rgba(mulHex(col, baseHex), alpha * (1 - sampleT(tm, t))));
  });
  return g;
}
function wrapLines(ctx, text, maxW, wrap) {
  const out = [];
  for (const para of String(text).split('\n')) {
    if (!wrap) { out.push(para); continue; }
    let line = '';
    for (const w of para.split(' ')) {
      const test = line ? line + ' ' + w : w;
      if (ctx.measureText(test).width > maxW && line) { out.push(line); line = w; } else line = test;
    }
    out.push(line);
  }
  return out;
}
function drawText(ctx, n, alpha) {
  if (!n.tx) return;
  let size = n.fs;
  ctx.textBaseline = 'middle';
  let lines;
  if (n.sc) {
    // TextScaled: maior fonte (até 100) cujas linhas cabem na caixa, como o Roblox faz
    for (size = Math.floor(n.mx || 100); size > 4; size -= 1) {
      ctx.font = `${n.fw || 400} ${size}px ${familyOf(n.ff)}`;
      lines = wrapLines(ctx, n.tx, n.s[0], n.wr);
      const widest = Math.max(...lines.map(l => ctx.measureText(l).width));
      if (widest <= n.s[0] + 0.5 && lines.length * size * (n.lh || 1) <= n.s[1] + 0.5) break;
    }
  } else {
    ctx.font = `${n.fw || 400} ${size}px ${familyOf(n.ff)}`;
    lines = wrapLines(ctx, n.tx, n.s[0], n.wr);
  }
  const lh = size * (n.lh || 1);
  const total = lh * lines.length;
  // a fonte do Roblox (Gotham) é mais estreita que a substituta: aperta na largura medida pelo Roblox
  let kx = 1;
  if (!n.sc && n.tb && n.tb[0] > 0 && Math.round(n.tb[1] / lh) === lines.length) {
    const widest = Math.max(...lines.map(l => ctx.measureText(l).width));
    // desligado: TextBounds no servidor usa fonte reserva, não serve de régua
  }
  let y0 = n.p[1] + (n.ya === 'Top' ? 0 : n.ya === 'Bottom' ? n.s[1] - total : (n.s[1] - total) / 2) + lh / 2;
  const ta = 1 - (n.tt || 0);
  lines.forEach((line, i) => {
    const w = ctx.measureText(line).width * kx;
    const x = n.p[0] + (n.xa === 'Left' ? 0 : n.xa === 'Right' ? n.s[0] - w : (n.s[0] - w) / 2);
    const y = y0 + i * lh;
    ctx.save();
    if (kx !== 1) { ctx.translate(x, 0); ctx.scale(kx, 1); ctx.translate(-x, 0); }
    if (n.ts && n.ts[2] < 1) {
      ctx.lineJoin = 'round'; ctx.lineWidth = n.ts[1] * 2; ctx.strokeStyle = rgba(n.ts[0], alpha * ta * (1 - n.ts[2]));
      ctx.strokeText(line, x, y);
    }
    ctx.fillStyle = n.gr ? makeFill(ctx, { ...n, p: [x, y - size / 2], s: [w, size] }, n.tc, alpha * ta) : rgba(n.tc, alpha * ta);
    ctx.fillText(line, x, y);
    ctx.restore();
  });
}
function drawNode(ctx, n, alpha, parentR) {
  const a = alpha * (n.gt !== undefined ? 1 - n.gt : 1);
  if (a <= 0.001) return;
  ctx.save();
  const cx = n.p[0] + n.s[0] / 2, cy = n.p[1] + n.s[1] / 2;
  const dr = (n.r || 0) - parentR;
  if (dr) { ctx.translate(cx, cy); ctx.rotate(dr * Math.PI / 180); ctx.translate(-cx, -cy); }
  const r = radius(n);
  if (n.bt < 1) {
    rrect(ctx, n.p[0], n.p[1], n.s[0], n.s[1], r);
    ctx.fillStyle = makeFill(ctx, n, n.bg, a * (1 - n.bt));
    ctx.fill();
  }
  if (n.im) {
    const id = (String(n.im).match(/\d{6,}/) || [''])[0], pic = window.PICS && window.PICS[id];
    if (pic) {
      ctx.save(); rrect(ctx, n.p[0], n.p[1], n.s[0], n.s[1], r); ctx.clip(); ctx.globalAlpha = a * (1 - (n.it || 0));
      const k = n.ir && n.ir[2] > 0 ? n.ir : [0, 0, pic.width, pic.height];
      ctx.drawImage(pic, k[0], k[1], k[2], k[3], n.p[0], n.p[1], n.s[0], n.s[1]); ctx.restore();
    } else { rrect(ctx, n.p[0], n.p[1], n.s[0], n.s[1], r); ctx.fillStyle = rgba(n.ic || 'ffffff', a * 0.25 * (1 - (n.it || 0))); ctx.fill(); }
  }
  if (n.st && n.st[2] < 1) {
    const t = n.st[1];
    rrect(ctx, n.p[0] - t / 2, n.p[1] - t / 2, n.s[0] + t, n.s[1] + t, r + t / 2);
    ctx.lineWidth = t; ctx.strokeStyle = rgba(n.st[0], a * (1 - n.st[2])); ctx.stroke();
  }
  drawText(ctx, n, a);
  if (n.ch) {
    if (n.clip || n.k === 'ScrollingFrame' || n.k === 'CanvasGroup') { rrect(ctx, n.p[0], n.p[1], n.s[0], n.s[1], r); ctx.clip(); }
    const kids = n.ch.map((c, i) => [c, i]).sort((x, y) => (x[0].zi - y[0].zi) || (x[1] - y[1]));
    for (const [c] of kids) drawNode(ctx, c, a, n.r || 0);
  }
  ctx.restore();
}
export function drawTree(ctx, tree, scale = 1) {
  ctx.save(); ctx.scale(scale, scale);
  const kids = tree.ch.map((c, i) => [c, i]).sort((x, y) => (x[0].zi - y[0].zi) || (x[1] - y[1]));
  for (const [c] of kids) drawNode(ctx, c, 1, 0);
  ctx.restore();
}
export async function loadFonts() {
  const faces = [
    ['Fredoka One', 'node_modules/@fontsource/fredoka-one/files/fredoka-one-latin-400-normal.woff2', '400'],
    ['Montserrat', 'node_modules/@fontsource/montserrat/files/montserrat-latin-500-normal.woff2', '500'],
    ['Montserrat', 'node_modules/@fontsource/montserrat/files/montserrat-latin-700-normal.woff2', '700'],
    ['Montserrat', 'node_modules/@fontsource/montserrat/files/montserrat-latin-800-normal.woff2', '800'],
    ['Montserrat', 'node_modules/@fontsource/montserrat/files/montserrat-latin-900-normal.woff2', '900'],
    ['Permanent Marker', 'node_modules/@fontsource/permanent-marker/files/permanent-marker-latin-400-normal.woff2', '400'],
    ['Luckiest Guy', 'node_modules/@fontsource/luckiest-guy/files/luckiest-guy-latin-400-normal.woff2', '400'],
    ['Oswald', 'node_modules/@fontsource/oswald/files/oswald-latin-400-normal.woff2', '400'],
    ['Oswald', 'node_modules/@fontsource/oswald/files/oswald-latin-500-normal.woff2', '500'],
    ['Oswald', 'node_modules/@fontsource/oswald/files/oswald-latin-600-normal.woff2', '600'],
    ['Oswald', 'node_modules/@fontsource/oswald/files/oswald-latin-700-normal.woff2', '700'],
    ['Montserrat', 'node_modules/@fontsource/montserrat/files/montserrat-latin-400-normal.woff2', '400'],
    ['Montserrat', 'node_modules/@fontsource/montserrat/files/montserrat-latin-600-normal.woff2', '600'],
    ['Bangers', 'node_modules/@fontsource/bangers/files/bangers-latin-400-normal.woff2', '400'],
  ];
  for (const [fam, url, w] of faces) {
    try { const f = new FontFace(fam, `url(${url})`, { weight: w }); await f.load(); document.fonts.add(f); } catch (e) { console.log('font fail', fam, w, e.message); }
  }
}
