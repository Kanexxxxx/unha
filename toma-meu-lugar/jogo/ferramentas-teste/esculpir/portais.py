# Peças das passagens das portas (uma cena por região). Gera SVG e fotografa no Chromium com fundo transparente.
import math, random, os, json
INK='#1b2230'
out={}
def svg(n,w,h,body,defs=''): out[n]=(w,h,f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}"><defs>{defs}</defs>{body}</svg>')
def P(pts): return ' '.join(f'{x:.1f},{y:.1f}' for x,y in pts)
def poly(pts,fill,sw=8,extra=''): return f'<polygon points="{P(pts)}" fill="{fill}" stroke="{INK}" stroke-width="{sw}" stroke-linejoin="round" {extra}/>'
R=random.Random(4)
# ---- feira: toldo de lona com placa pintada
n=9; w=1024/n; b=''
for i in range(n):
    c='#d63d2e' if i%2==0 else '#fff1d6'; x=i*w
    b+=f'<rect x="{x:.1f}" y="-10" width="{w+1:.1f}" height="560" fill="{c}"/><rect x="{x:.1f}" y="-10" width="{w*.22:.1f}" height="560" fill="#000" opacity=".10"/><rect x="{x+w*.62:.1f}" y="-10" width="{w*.16:.1f}" height="560" fill="#fff" opacity=".16"/>'
b+='<rect width="1024" height="560" fill="url(#g)"/>'
for i in range(n):
    c='#d63d2e' if i%2==0 else '#fff1d6'; x=i*w
    b+=f'<path d="M{x:.1f} 548 h{w:.1f} v44 a{w/2:.1f} {w/2-6:.1f} 0 0 1 -{w:.1f} 0 z" fill="{c}" stroke="{INK}" stroke-width="7"/><path d="M{x+12:.1f} 596 a{w/2-12:.1f} {w/2-20:.1f} 0 0 0 {w-24:.1f} 0" fill="none" stroke="#e8a92e" stroke-width="5" stroke-dasharray="9 7"/>'
b+=f'<rect x="-10" y="530" width="1044" height="26" fill="#9a6236" stroke="{INK}" stroke-width="7"/><path d="M0 538 H1024" stroke="#c98d56" stroke-width="4"/>'
for x,y,q,rr,cc in ((74,430,'R$ 2',-9,'#ffd23f'),(850,440,'É HOJE!',7,'#8fd6c4'),(110,96,'TEM TROCO',6,'#fff'),(740,82,'PROVE ANTES',-6,'#ffd23f')):
    b+=f'<g transform="translate({x} {y}) rotate({rr})"><path d="M50 -34 V0" stroke="{INK}" stroke-width="4"/><rect x="-14" y="0" width="{len(q)*19+26}" height="50" rx="5" fill="{cc}" stroke="{INK}" stroke-width="5"/><text x="{(len(q)*19-2)/2}" y="36" font-family="Bangers,Anton,Impact" font-size="33" text-anchor="middle" fill="{INK}">{q}</text></g>'
b+=f'<rect x="196" y="196" width="632" height="196" rx="16" fill="{INK}"/><rect x="190" y="186" width="632" height="196" rx="16" fill="#1f6f63" stroke="{INK}" stroke-width="8"/><rect x="208" y="204" width="596" height="160" rx="9" fill="none" stroke="#f3c64b" stroke-width="5"/>'
svg('toldo',1024,660,b,'<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-opacity=".30"/><stop offset=".45" stop-opacity="0"/><stop offset="1" stop-opacity=".16"/></linearGradient>')
# frutas que rolam: laranja, melancia, abacaxi, caju
b=f'<g><circle cx="128" cy="128" r="98" fill="#f7941d" stroke="{INK}" stroke-width="9"/><path d="M60 88a80 80 0 0 1 62-38" stroke="#ffd08a" stroke-width="16" fill="none" stroke-linecap="round"/><path d="M128 34c22-26 58-24 70-8-22 18-50 20-70 8z" fill="#4f9d3a" stroke="{INK}" stroke-width="7"/>'+''.join(f'<circle cx="{128+R.uniform(-60,60):.0f}" cy="{140+R.uniform(-50,60):.0f}" r="4" fill="#d9740b"/>' for _ in range(16))+'</g>'
b+=f'<g transform="translate(256)"><path d="M18 76 A112 112 0 0 0 238 76 z" fill="#3f8f3a" stroke="{INK}" stroke-width="9"/><path d="M38 78 A92 92 0 0 0 218 78 z" fill="#f3f3c8"/><path d="M50 78 A78 78 0 0 0 206 78 z" fill="#e8413c"/>'+''.join(f'<ellipse cx="{x}" cy="{y}" rx="6" ry="10" fill="{INK}"/>' for x,y in((86,98),(118,122),(150,100),(172,118),(128,92),(104,132)))+'</g>'
b+=f'<g transform="translate(512)"><path d="M128 84C92 20 70 26 60 14c4 30 20 46 34 62C70 60 52 62 40 58c18 26 42 36 62 38h52c20-2 44-12 62-38-12 4-30 2-54 18 14-16 30-32 34-62-10 12-32 6-68 70z" fill="#3f8f3a" stroke="{INK}" stroke-width="7" stroke-linejoin="round"/><ellipse cx="128" cy="166" rx="66" ry="80" fill="#e9a21f" stroke="{INK}" stroke-width="9"/>'+'<clipPath id="ab"><ellipse cx="128" cy="166" rx="64" ry="78"/></clipPath><g clip-path="url(#ab)">'+''.join(f'<path d="M{70+k*24} {104+abs(k-2)*7} L{70+k*24-34+k*8} 226" stroke="#a5660f" stroke-width="5"/><path d="M{88+k*22} {104+abs(k-2)*7} L{88+k*22+30-(4-k)*8} 228" stroke="#a5660f" stroke-width="5"/>' for k in range(5))+f'</g><ellipse cx="128" cy="166" rx="66" ry="80" fill="none" stroke="{INK}" stroke-width="9"/></g>'
b+=f'<g transform="translate(768)"><path d="M128 70c50-24 92 6 78 66-10 44-44 62-78 62s-68-18-78-62c-14-60 28-90 78-66z" fill="#f0483a" stroke="{INK}" stroke-width="9"/><path d="M74 96c-12 14-12 38-4 56" stroke="#ffb199" stroke-width="14" stroke-linecap="round" fill="none"/><path d="M128 192c34-4 44 20 30 38-14 16-48 12-52-10-2-14 8-26 22-28z" fill="#7c8a3c" stroke="{INK}" stroke-width="8"/><path d="M128 72c-4-22 6-38 20-46" stroke="{INK}" stroke-width="10" fill="none" stroke-linecap="round"/></g>'
svg('frutas',1024,256,b)
# ---- mata: folha de costela-de-adão com sulco de verdade
from shapely.geometry import Polygon, Point, LineString
from shapely.ops import unary_union
def ring(g): return list(g.exterior.coords)
pts=[]
for i in range(200):
    t=i/200*2*math.pi; r=1-math.sin(t)*.08; x=16*math.sin(t)**3; y=13*math.cos(t)-5*math.cos(2*t)-2*math.cos(3*t)-math.cos(4*t); pts.append((512+x*28,470-y*31))
leaf=Polygon(pts).buffer(6)
cuts=[]
for s in(-1,1):
    for k in range(6):
        y0=300+k*92; x0=512+s*(92+8*math.sin(k)); L=520; a=math.radians(-20+k*13); x1=x0+s*math.cos(a)*L; y1=y0+math.sin(a)*L
        cuts.append(unary_union([Polygon([(x0,y0-9),(x0,y0+9),(x1,y1+58),(x1,y1-40)]),Point(x0,y0).buffer(15)]))
    for k in range(4): cuts.append(LineString([(512+s*56,382+k*92),(512+s*74,388+k*92)]).buffer(9))
g=leaf.difference(unary_union(cuts)); g=max(g.geoms,key=lambda q:q.area) if g.geom_type!='Polygon' else g
g=g.buffer(-9).buffer(18).buffer(-9)
d='M'+' L'.join(f'{x:.1f} {y:.1f}' for x,y in g.exterior.coords)+'Z'+''.join('M'+' L'.join(f'{x:.1f} {y:.1f}' for x,y in q.coords)+'Z' for q in g.interiors)
b=f'<path d="{d}" fill="url(#g)" fill-rule="evenodd" stroke="{INK}" stroke-width="13" stroke-linejoin="round"/><clipPath id="c"><path d="{d}" clip-rule="evenodd"/></clipPath><g clip-path="url(#c)">'
for s in(-1,1):
    for k in range(7):
        y0=250+k*88; a=math.radians(-18+k*13); b+=f'<path d="M512 {y0} Q{512+s*170:.0f} {y0+math.sin(a)*120-10:.0f} {512+s*math.cos(a)*470:.0f} {y0+math.sin(a)*470+10:.0f}" stroke="#a9dc6a" stroke-width="8" fill="none" opacity=".85"/><path d="M512 {y0+12} Q{512+s*170:.0f} {y0+math.sin(a)*120+4:.0f} {512+s*math.cos(a)*470:.0f} {y0+math.sin(a)*470+26:.0f}" stroke="#0c3d25" stroke-width="7" fill="none" opacity=".45"/>'
b+='<path d="M512 150 V930" stroke="#c4ec86" stroke-width="15"/><path d="M524 170 V900" stroke="#0c3d25" stroke-width="7" opacity=".5"/><path d="M0 0H512V1024H0z" fill="#fff" opacity=".07"/></g>'
b+=f'<path d="M512 226 V20" stroke="{INK}" stroke-width="36" stroke-linecap="round"/><path d="M512 230 V24" stroke="#6fae4a" stroke-width="18" stroke-linecap="round"/>'
svg('folhona',1024,1024,b,'<linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#4fae4c"/><stop offset="1" stop-color="#176343"/></linearGradient>')
b=''
for i,(c,p) in enumerate((('#ffd84a','v'),('#ff9d3c','r'),('#9df07a','v'),('#ffe9a0','r'))):
    b+=f'<g transform="translate({i*256} 0)">'+''.join(f'<ellipse cx="{x}" cy="64" rx="{44 if p=="r" else 50}" ry="{46 if p=="r" else 34}" fill="{c}"/><ellipse cx="{x+4}" cy="64" rx="{20 if p=="r" else 9}" ry="{24 if p=="r" else 30}" fill="#10151f"/><circle cx="{x-9}" cy="48" r="8" fill="#fff"/>' for x in(68,188))+'</g>'
svg('olhos',1024,128,b)
# ---- igarapé: crista que emenda, vitória-régia e peixe
W=1024; f=lambda x,a=0:92+34*math.sin(x/W*2*math.pi*2+a)+13*math.sin(x/W*2*math.pi*5+1+a)
top=[(x,f(x)) for x in range(0,W+1,8)]
b=f'<polygon points="{P(top+[(W,310),(0,310)])}" fill="#1f8fb4"/><polyline points="{P([(x,y+34) for x,y in top])}" fill="none" stroke="#57c3d8" stroke-width="16"/><polyline points="{P([(x,y+82+8*math.sin(x/64*2*math.pi/2)) for x,y in top])}" fill="none" stroke="#1878a0" stroke-width="12" stroke-dasharray="90 38"/><polyline points="{P([(x,y+9) for x,y in top])}" fill="none" stroke="#eafcff" stroke-width="20"/>'
for k in range(16):
    x=k*64+20; y=f(x)+22; rr=9+(k*7%5)*3; b+=f'<circle cx="{x}" cy="{y:.0f}" r="{rr}" fill="#eafcff"/>'
b+=f'<polyline points="{P(top)}" fill="none" stroke="{INK}" stroke-width="9"/>'
svg('onda',1024,300,b)
b=f'<path d="M256 256 L470 180 A226 226 0 1 0 470 332 Z" fill="#2f7f3d" stroke="{INK}" stroke-width="12" stroke-linejoin="round"/><path d="M256 256 L440 194 A196 196 0 1 0 440 318 Z" fill="#63b84e" stroke="#c8547a" stroke-width="9"/>'
for k in range(15):
    a=math.radians(28+k*21.8); b+=f'<path d="M256 256 L{256+math.cos(a)*188:.0f} {256+math.sin(a)*188:.0f}" stroke="#3b8b3c" stroke-width="7"/>'
    for r0 in(80,130): b+=f'<path d="M{256+math.cos(a)*r0:.0f} {256+math.sin(a)*r0:.0f} L{256+math.cos(a+.19)*(r0+34):.0f} {256+math.sin(a+.19)*(r0+34):.0f}" stroke="#3b8b3c" stroke-width="5"/>'
for k in range(9): b+=f'<ellipse cx="150" cy="118" rx="18" ry="54" fill="{"#ffd7e6" if k%2 else "#fff"}" stroke="{INK}" stroke-width="5" transform="rotate({k*40} 150 170)"/>'
b+=f'<circle cx="150" cy="170" r="20" fill="#f6c83e" stroke="{INK}" stroke-width="5"/>'
svg('regia',512,512,b)
b=f'<path d="M392 128 L494 48 Q470 128 494 208 Z" fill="#e4532f" stroke="{INK}" stroke-width="10" stroke-linejoin="round"/><path d="M190 60 Q250 -4 318 54Z" fill="#e4532f" stroke="{INK}" stroke-width="9"/><path d="M20 134 Q120 20 280 52 Q380 74 412 128 Q380 184 280 206 Q120 236 20 134Z" fill="#f2b134" stroke="{INK}" stroke-width="10"/><path d="M36 146 Q130 222 280 196 Q360 180 396 138 Q260 176 36 146Z" fill="#fff0c0"/>'
for r in range(3):
    for k in range(6-r): b+=f'<path d="M{190+k*34+r*15} {92+r*26} q16 12 0 26" stroke="#b8661a" stroke-width="6" fill="none"/>'
b+=f'<circle cx="92" cy="114" r="22" fill="#fff" stroke="{INK}" stroke-width="7"/><circle cx="87" cy="116" r="10" fill="{INK}"/><path d="M24 144 q22 12 38 2" stroke="{INK}" stroke-width="7" fill="none" stroke-linecap="round"/><path d="M150 72 q26 58 0 122" stroke="#b8661a" stroke-width="8" fill="none"/><path d="M190 150 q50 0 64 40 q-44 8 -64 -40z" fill="#e4532f" stroke="{INK}" stroke-width="7"/>'
svg('peixe',512,256,b)
# ---- serra: nuvem de xilogravura e o raio que rasga
c=[(150,330,120),(300,230,150),(480,180,160),(660,210,170),(840,300,140),(920,380,92),(90,400,84),(420,360,180),(640,370,180)]
g=unary_union([Point(x,y).buffer(r,64) for x,y,r in c]+[Polygon([(60,380),(970,380),(950,440),(80,440)]),Point(240,420).buffer(90),Point(800,420).buffer(96)]).buffer(-6)
d='M'+' L'.join(f'{x:.1f} {y:.1f}' for x,y in g.exterior.coords)+'Z'
b=f'<path d="{d}" fill="url(#g)" stroke="{INK}" stroke-width="13"/>'
def spi(x,y,r,s=1,tn=1.6):
    p=[]
    for i in range(60):
        t=i/59; a=math.pi*2*tn*t+2.6; q=r*(1-t*.9); p.append((x+s*math.cos(a)*q,y+math.sin(a)*q))
    return f'<polyline points="{P(p)}" fill="none" stroke="#4e4a78" stroke-width="10" stroke-linecap="round"/>'
for x,y,r,s in((290,250,92,1),(500,200,98,-1),(700,250,104,1),(850,340,76,-1),(150,360,68,-1),(420,392,66,1),(590,400,60,-1)): b+=spi(x,y,r,s)
svg('nuvem',1024,560,b,'<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#f1eefc"/><stop offset=".6" stop-color="#b9b3dc"/><stop offset="1" stop-color="#7d77ad"/></linearGradient>')
L=[(150,-10),(96,190),(170,214),(70,430),(150,452),(60,690),(140,706),(84,1034)]; Rr=[(120,1034),(208,660),(128,640),(222,398),(140,378),(236,168),(166,146),(214,-10)]
svg('raio',300,1024,f'<polygon points="{P(L+Rr)}" fill="#ffd93b" stroke="{INK}" stroke-width="13" stroke-linejoin="round"/><polyline points="{P([(182,-10),(132,168),(202,190),(108,408),(184,430),(96,668),(172,686),(102,1034)])}" fill="none" stroke="#fffbe0" stroke-width="17" stroke-linejoin="round"/>')
# ---- freezer: porta de geladeira
b=f'<rect x="-20" y="-20" width="1064" height="700" fill="#bfe6e2"/><rect width="1024" height="660" fill="url(#g)"/><rect x="26" y="24" width="972" height="612" rx="44" fill="none" stroke="#8fc3c4" stroke-width="10"/><rect x="34" y="32" width="956" height="596" rx="38" fill="none" stroke="#f4fffd" stroke-width="6"/>'
b+=f'<rect x="64" y="196" width="46" height="270" rx="22" fill="{INK}" opacity=".25" transform="translate(8 10)"/><rect x="60" y="190" width="46" height="270" rx="22" fill="url(#m)" stroke="{INK}" stroke-width="8"/><rect x="72" y="206" width="9" height="236" rx="4" fill="#fff" opacity=".8"/>'
for i,(t,cc) in enumerate(zip('BRRRR',('#e4532f','#f2b134','#3f9f5f','#3f7fd0','#c8547a'))): b+=f'<text x="{196+i*54}" y="{196+(i*17%23)}" transform="rotate({(-9,7,-4,11,-8)[i]} {196+i*54} 186)" font-family="Bangers,Anton,Impact" font-size="76" fill="{cc}" stroke="{INK}" stroke-width="9" paint-order="stroke">{t}</text>'
b+=f'<g transform="translate(746 122) rotate(5)"><rect width="206" height="166" fill="#fff" stroke="{INK}" stroke-width="5"/><circle cx="156" cy="46" r="20" fill="#f6c83e"/><path d="M14 140 q50 -40 90 0 t90 0" stroke="#3f9f5f" stroke-width="8" fill="none"/><ellipse cx="78" cy="104" rx="26" ry="32" fill="#ffd9b0" stroke="{INK}" stroke-width="5"/><path d="M68 98v8M88 98v8" stroke="{INK}" stroke-width="6"/><path d="M66 116q12 10 24 0" stroke="#e4532f" stroke-width="5" fill="none"/><circle cx="103" cy="4" r="17" fill="#e4532f" stroke="{INK}" stroke-width="6"/></g>'
b+=f'<g transform="translate(720 392) rotate(-6)"><rect width="230" height="140" fill="#ffe98a" stroke="{INK}" stroke-width="5"/><text x="115" y="50" font-family="Patrick Hand,Kalam,Comic Neue" font-size="34" text-anchor="middle" fill="{INK}">não mexa no</text><text x="115" y="88" font-family="Patrick Hand,Kalam,Comic Neue" font-size="40" text-anchor="middle" fill="#c23a26">PUDIM!!!</text><text x="150" y="122" font-family="Patrick Hand,Kalam,Comic Neue" font-size="26" fill="{INK}">– Chica</text><path d="M98 -18 h34 l8 26 h-50z" fill="#3f9f5f" stroke="{INK}" stroke-width="6"/></g>'
b+=f'<g transform="translate(140 446)"><path d="M40 22C26-8 14 0 8-10c2 18 10 24 18 32M46 22c14-30 26-22 32-32-2 18-10 24-18 32" fill="#3f8f3a" stroke="{INK}" stroke-width="6"/><ellipse cx="43" cy="58" rx="32" ry="40" fill="#e9a21f" stroke="{INK}" stroke-width="7"/><path d="M20 40l44 40M66 40l-44 40" stroke="#a5660f" stroke-width="5"/></g>'
b+=f'<g transform="translate(212 246) rotate(-1.2)"><rect x="8" y="10" width="500" height="186" fill="{INK}" opacity=".3"/><rect width="500" height="186" fill="#fffdf3" stroke="{INK}" stroke-width="7"/>'+''.join(f'<path d="M12 {k}H488" stroke="#a9cfe4" stroke-width="3"/>' for k in range(44,180,28))+f'<circle cx="250" cy="4" r="22" fill="#f2b134" stroke="{INK}" stroke-width="7"/><path d="M238 -4 q8-8 16-4" stroke="#fff" stroke-width="5" fill="none"/></g>'
svg('geladeira',1024,660,b,'<linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#e2faf6"/><stop offset=".5" stop-color="#bfe6e2"/><stop offset="1" stop-color="#93c8c9"/></linearGradient><linearGradient id="m"><stop offset="0" stop-color="#f4f7fa"/><stop offset="1" stop-color="#8d9aa8"/></linearGradient>')
# ---- panelão: tampa de alumínio batida
b=f'<circle cx="512" cy="512" r="498" fill="#8f98a3" stroke="{INK}" stroke-width="15"/>'
for k in range(180):
    a0=math.radians(k*2); a1=math.radians(k*2+2.3); v=.5+.5*math.cos(a0*2-.8); v=v**2*.75+.25*R.random()*.5+.1; c=int(150+92*v); b+=f'<path d="M512 512 L{512+488*math.cos(a0):.1f} {512+488*math.sin(a0):.1f} L{512+488*math.cos(a1):.1f} {512+488*math.sin(a1):.1f}Z" fill="rgb({c},{c+4},{min(255,c+10)})"/>'
for r,o,ww in((470,.5,9),(456,.35,5),(392,.28,4),(330,.22,4),(262,.4,8),(250,.2,4),(180,.2,3)): b+=f'<circle cx="512" cy="512" r="{r}" fill="none" stroke="#3b4350" stroke-width="{ww}" opacity="{o}"/><circle cx="512" cy="{514}" r="{r-ww}" fill="none" stroke="#fff" stroke-width="3" opacity="{o}"/>'
for k in range(26):
    a=R.uniform(0,6.28); q=R.uniform(280,430); b+=f'<ellipse cx="{512+q*math.cos(a):.0f}" cy="{512+q*math.sin(a):.0f}" rx="{R.uniform(9,24):.0f}" ry="{R.uniform(7,16):.0f}" fill="#3b4350" opacity=".13"/>'
b+=f'<circle cx="780" cy="250" r="17" fill="{INK}"/><circle cx="780" cy="250" r="25" fill="none" stroke="#5a6472" stroke-width="7"/>'
b+=f'<circle cx="520" cy="424" r="92" fill="#000" opacity=".25"/><circle cx="512" cy="412" r="88" fill="#23262e" stroke="{INK}" stroke-width="12"/><circle cx="512" cy="412" r="62" fill="#343944"/><path d="M462 392a54 54 0 0 1 44-34" stroke="#9aa3b2" stroke-width="13" stroke-linecap="round" fill="none"/><circle cx="512" cy="412" r="17" fill="#c6cdd6" stroke="{INK}" stroke-width="6"/><path d="M500 412h24" stroke="{INK}" stroke-width="5"/>'
b+=f'<rect x="206" y="548" width="612" height="176" rx="20" fill="#b83a22" stroke="{INK}" stroke-width="10"/><rect x="224" y="566" width="576" height="140" rx="12" fill="none" stroke="#ffd9a0" stroke-width="5"/>'
svg('tampa',1024,1024,b)
# ---- sertão: folhetos de cordel com xilogravura
def xilo(k):
    I='#1d1715'
    if k==0: return f'<circle cx="150" cy="96" r="50" fill="{I}"/>'+''.join(f'<path d="M{150+60*math.cos(a):.0f} {96+60*math.sin(a):.0f} L{150+88*math.cos(a+.12):.0f} {96+88*math.sin(a+.12):.0f} L{150+60*math.cos(a+.26):.0f} {96+60*math.sin(a+.26):.0f}Z" fill="{I}"/>' for a in [i*math.pi/7 for i in range(14)])+f'<g stroke="PP" stroke-width="6" fill="none" stroke-linecap="round"><path d="M130 86h12M158 86h12M130 112q20 18 40 0M150 90v14"/></g><path d="M10 262q70-40 140-18t140-14v60H10z" fill="{I}"/><g stroke="{I}" stroke-width="20" stroke-linecap="round" fill="none"><path d="M66 250v-86M42 214v-30M42 214h24M90 204v-26M90 204h-24"/></g>'
    if k==1: return f'<path d="M10 268q90-24 280 0v30H10z" fill="{I}"/><path d="M74 168q60-34 128-8l24-48 12-34 10 30 28 20-4 14-26 4-20 44-6 74h-16l-6-52-70 4-4 48h-16l-8-54q-24-12-26-42z" fill="{I}"/><path d="M236 86q-34-40-58-22M244 84q-4-44 28-50" stroke="{I}" stroke-width="11" fill="none"/><circle cx="246" cy="112" r="5" fill="PP"/><path d="M96 176h80M100 190h70M104 204h60" stroke="PP" stroke-width="5"/>'
    return f'<path d="M150 110q-70-70-140-46 40 14 56 44-24-8-40 0 40 14 60 42 20 26 64 30t64-30q20-28 60-42-16-8-40 0 16-30 56-44-70-24-140 46z" fill="{I}"/><path d="M150 82l16 26-16 34-16-34z" fill="{I}"/><path d="M134 184l-14 40 30-12 30 12-14-40z" fill="{I}"/><circle cx="144" cy="102" r="5" fill="PP"/><path d="M52 92l44 34M248 92l-44 34M76 84l36 38M224 84l-36 38" stroke="PP" stroke-width="6"/><path d="M10 274q70-22 140-6t140-8v38H10z" fill="{I}"/>'
b=''
for i,(pp,tt,sb) in enumerate((('#f6b7a8','O SOL QUE','ESQUECEU DE IR'),('#f7dc8a','O BODE QUE','ENGOLIU A LUA'),('#a9d6cf','A ASA QUE','VAREOU O CÉU'))):
    x=14+i*338; b+=f'<g transform="translate({x} 30)"><rect x="8" y="10" width="318" height="466" fill="#000" opacity=".28"/><rect width="318" height="466" fill="{pp}" stroke="{INK}" stroke-width="7"/><path d="M0 0h26v466H0z" fill="#000" opacity=".10"/><rect x="18" y="18" width="282" height="430" fill="none" stroke="#1d1715" stroke-width="5"/><text x="159" y="66" font-family="Rye,Alfa Slab One,Anton" font-size="33" text-anchor="middle" fill="#1d1715">{tt}</text><text x="159" y="104" font-family="Rye,Alfa Slab One,Anton" font-size="{33 if len(sb)<13 else 28}" text-anchor="middle" fill="#1d1715">{sb}</text><g transform="translate(9 124)">{xilo(i).replace("PP",pp)}</g></g>'
svg('folhetos',1024,520,b)
b=f'<rect x="8" y="8" width="48" height="112" rx="8" fill="#d9a566" stroke="{INK}" stroke-width="7"/><path d="M32 12v104" stroke="{INK}" stroke-width="6"/><path d="M4 56h56" stroke="#8d97a5" stroke-width="12"/><path d="M18 18v90" stroke="#f4d3a0" stroke-width="5"/>'
svg('pregador',64,128,b)
# ---- milharal: palha e pipoca
d='M150 1016 C20 860 16 420 60 200 C80 90 130 30 150 6 C170 30 220 90 240 200 C284 420 280 860 150 1016Z'
b=f'<path d="{d}" fill="url(#g)" stroke="{INK}" stroke-width="11"/><clipPath id="c"><path d="{d}"/></clipPath><g clip-path="url(#c)">'
for k in range(-6,7): b+=f'<path d="M150 10 C{150+k*24} 220 {150+k*25} 800 150 1014" stroke="{"#8f8f34" if k%2 else "#fbf3b4"}" stroke-width="{4 if k%2 else 7}" fill="none" opacity=".75"/>'
b+='</g>'
svg('palha',300,1024,b,'<linearGradient id="g" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#8fa83c"/><stop offset=".45" stop-color="#e9dd86"/><stop offset="1" stop-color="#7d9434"/></linearGradient>')
b=''
for i in range(4):
    r2=random.Random(20+i); bl=[(128+math.cos(a*1.26+i)*r2.uniform(38,58),124+math.sin(a*1.26+i)*r2.uniform(34,52),r2.uniform(36,50)) for a in range(5)]+[(128,124,46)]
    g=unary_union([Point(x,y).buffer(r,48) for x,y,r in bl]); d='M'+' L'.join(f'{x:.1f} {y:.1f}' for x,y in g.exterior.coords)+'Z'
    b+=f'<g transform="translate({i*256} 0)"><path d="{d}" fill="#fff6dc" stroke="{INK}" stroke-width="9"/>'+''.join(f'<path d="M{x-r*.5:.0f} {y+r*.25:.0f} a{r*.6:.0f} {r*.6:.0f} 0 0 0 {r:.0f} 0" stroke="#e8c980" stroke-width="7" fill="none" stroke-linecap="round"/>' for x,y,r in bl[:5])+f'<ellipse cx="128" cy="130" rx="17" ry="13" fill="#d8922e" stroke="{INK}" stroke-width="5"/></g>'
svg('pipoca',1024,256,b)
os.makedirs('svg',exist_ok=True)
for n,(w,h,s) in out.items(): open(f'svg/{n}.svg','w').write(s)
json.dump({n:[w,h] for n,(w,h,_) in out.items()},open('svg/lista.json','w'))
