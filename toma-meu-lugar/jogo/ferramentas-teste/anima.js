// node anima.js cena.json pasta W H camx,y,z,tx,ty,tz,fov [ini fim passo] : desenha cada quadro
const { chromium } = require('playwright'); const path = require('path'); const fs = require('fs');
const [f, pasta, W, H, cam, ini, fim, passo] = process.argv.slice(2);
(async () => {
  const d = JSON.parse(fs.readFileSync(f)); fs.mkdirSync(pasta, { recursive: true });
  const b = await chromium.launch({ args: ['--use-gl=angle','--use-angle=swiftshader','--allow-file-access-from-files','--enable-unsafe-swiftshader'] });
  const p = await b.newPage({ viewport: { width: +W, height: +H } }); p.on('pageerror', e => console.log(e.message));
  await p.goto('file://' + path.resolve(__dirname, 'vista.html') + '?chao=1'); await p.waitForFunction('window.ready === true');
  const [x,y,z,a,c,e,fov] = cam.split(',').map(Number); await p.evaluate(() => window.redim && window.redim());
  const v = (p,q) => p.map((k,i)=>k-q[i]), n = p => { const l=Math.hypot(...p); return p.map(k=>k/l); }, cr=(p,q)=>[p[1]*q[2]-p[2]*q[1],p[2]*q[0]-p[0]*q[2],p[0]*q[1]-p[1]*q[0]];
  const bk = n(v([x,y,z],[a,c,e])), rt = n(cr([0,1,0],bk)), up = cr(bk,rt), M = [x,y,z, rt[0],up[0],bk[0], rt[1],up[1],bk[1], rt[2],up[2],bk[2]];
  for (let i = +(ini||0); i < Math.min(d.q.length, +(fim||1e9)); i += +(passo||1)) {
    const parts = d.q[i].map((l, j) => l.length ? { ...d.ps[j], c: l.slice(0,12), z: l.slice(12) } : null).filter(Boolean);
    await p.evaluate(q => window.cena(q), { parts, cam: M, fov }); await p.screenshot({ path: `${pasta}/f${String(i).padStart(4,'0')}.png` });
  }
  await b.close();
})();
