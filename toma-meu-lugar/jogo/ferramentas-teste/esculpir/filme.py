# Gravuras do filminho de abertura (cordel animado). Cada peça é uma silhueta preta com talhos VAZADOS
# (o papel aparece pelo corte) e borda tremida de faca. Gera SVG; foto.js fotografa com fundo transparente.
import math, random, os, json
out={}
I='#1d1715'
R=random.Random(7)
def lente(x,y,a,L,W): # um talho de goiva: fino nas pontas, gordo no meio
    return f'<path transform="translate({x:.1f} {y:.1f}) rotate({a:.1f})" d="M{-L/2:.1f} 0 Q0 {-W:.1f} {L/2:.1f} 0 Q0 {W:.1f} {-L/2:.1f} 0Z"/>'
def leque(x,y,r0,r1,a0,a1,n,W): # talhos em leque (raios)
    s=''
    for i in range(n):
        a=a0+(a1-a0)*i/max(1,n-1); m=(r0+r1)/2; t=math.radians(a)
        s+=lente(x+math.cos(t)*m,y+math.sin(t)*m,a+R.uniform(-3,3),(r1-r0)*R.uniform(.8,1),W*R.uniform(.8,1.2))
    return s
def fila(x0,y0,x1,y1,n,a,L,W): # talhos em fila
    return ''.join(lente(x0+(x1-x0)*i/max(1,n-1),y0+(y1-y0)*i/max(1,n-1),a+R.uniform(-5,5),L*R.uniform(.75,1.1),W*R.uniform(.8,1.2)) for i in range(n))
def linha(d,w): return f'<path d="{d}" fill="none" stroke="#000" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'
def tr(l): return l.replace('#000','#fff') # traço preto vira parte da silhueta
def fig(n,w,h,preto,corte='',cor='',tremor=5):
    # preto: formas brancas na máscara; corte: formas pretas na máscara; cor: por baixo, em cor
    out[n]=(w,h,f'''<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}"><defs>
<filter id="f" x="-5%" y="-5%" width="110%" height="110%"><feTurbulence type="fractalNoise" baseFrequency=".045" numOctaves="2" seed="{len(out)+3}"/><feDisplacementMap in="SourceGraphic" scale="{tremor}" xChannelSelector="R" yChannelSelector="G"/></filter>
<mask id="m" maskUnits="userSpaceOnUse" x="0" y="0" width="{w}" height="{h}"><g filter="url(#f)"><g fill="#fff">{tr(preto)}</g><g fill="#000">{corte}</g></g></mask></defs>
<g filter="url(#f)">{cor}</g><rect width="{w}" height="{h}" fill="{I}" mask="url(#m)"/></svg>''')
def el(x,y,a,b,r=0): return f'<ellipse cx="{x}" cy="{y}" rx="{a}" ry="{b}" transform="rotate({r} {x} {y})"/>'
def re_(x,y,w,h,r=0): return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}"/>'
def pa(d): return f'<path d="{d}"/>'
VERM='#c8402c'; OURO='#e6a52a'; VERDE='#3f7d53'; AZUL='#2f6f8f'

# ---------------- geladeira: congelador em cima (cara), porta de baixo (boca)
corpo=re_(70,30,372,600,46)+re_(96,620,70,60,6)+re_(346,620,70,60,6)+re_(80,664,104,34,4)+re_(330,664,104,34,4)
furos=re_(92,52,328,168,28)+re_(104,250,304,350,20)
miolo=re_(92,52,328,168,28)
c=f'<g fill="none" stroke="#000" stroke-width="9">{re_(94,54,324,166,30)}{re_(94,240,324,372,30)}</g>'
c+=fila(120,632,390,632,9,0,26,7)+fila(82,90,82,590,14,90,30,6)+fila(430,90,430,590,14,90,30,6)
c+=f'<g>{fila(92,682,172,682,3,0,24,8)}{fila(342,682,422,682,3,0,24,8)}</g>'
c+=re_(118,266,276,318,14) # o vão de dentro (boca aberta)
d=''
for y in (372,478): d+=re_(118,y,276,16,3) # prateleiras
for x,y in ((160,336),(222,338),(290,334),(346,340),(180,444),(262,442),(332,444),(210,548),(300,546)): d+=el(x,y,25,34)
dc=''.join(lente(x-7,y-10,-60,26,6) for x,y in ((160,336),(222,338),(290,334),(346,340),(180,444),(262,442),(332,444),(210,548),(300,546)))
out_c=c
fig('geladeira',512,704,corpo,c,f'<rect x="100" y="250" width="312" height="350" fill="{OURO}"/>')
w,h,s=out['geladeira'] # o recheio vem por cima do vão
s=s.replace('</svg>',f'<g fill="{I}" filter="url(#f)">{d}</g><g fill="{OURO}">{dc}</g></svg>'); out['geladeira']=(w,h,s)
# porta (gira/achata para abrir): puxador, imãs, calendário, emendas
p=re_(8,8,308,362,26)
c=f'<g fill="none" stroke="#000" stroke-width="7">{re_(24,24,276,330,18)}</g>'+re_(262,120,20,110,10)
c+=fila(56,60,56,320,8,82,42,9)+fila(86,60,86,320,8,82,42,9)
c+=re_(120,64,104,112,4)+leque(196,280,14,46,0,330,11,9)
cor=f'<rect x="124" y="68" width="96" height="104" fill="#fff4d8"/><rect x="124" y="68" width="96" height="26" fill="{VERM}"/>'
fig('porta',324,378,p,c,cor)
w,h,s=out['porta']; out['porta']=(w,h,s.replace('</svg>',''.join(f'<rect x="{134+i%5*17}" y="{104+i//5*20}" width="9" height="10" fill="{I if i!=8 else VERM}"/>' for i in range(15))+'</svg>'))
# caras da geladeira: morta (x x) e espantada
xis=''.join(linha(f'M{x-30} 40 l60 60 M{x+30} 40 l-60 60',17) for x in (80,240))+linha('M118 142 q42 -22 84 0',12)
fig('cara1',320,170,xis)
olh=''.join(el(x,66,46,54) for x in (80,240))+el(160,142,18,16); cut=''.join(el(x,66,33,41) for x in (80,240))+el(160,142,8,7)
fig('cara2',320,170,olh,cut)
w,h,s=out['cara2']; out['cara2']=(w,h,s.replace('</svg>',f'<g fill="{I}">'+''.join(el(x,70,15,19) for x in (86,234))+'</g></svg>'))

for k in ('cara1','cara2'):
    w,h,s=out[k]; out[k]=(w,h,s.replace(f'height="{h}" fill="{I}"',f'height="{h}" fill="#f6e8c6"'))
# ---------------- fundo do quintal: casa, mangueira, cerca, varal
b=pa('M0 430 Q200 396 420 416 T1024 404 V512 H0Z')
b+=pa('M96 250 L230 158 L372 250 L352 250 V420 H118 V250Z')+re_(286,150,34,66)+pa('M60 262 L230 140 L404 262 L388 280 L230 172 L76 280Z')
b+=pa('M700 420 q26 -90 4 -168 h46 q-10 90 26 168z')+''.join(el(x,y,a,q) for x,y,a,q in((724,166,120,82),(634,204,72,52),(816,202,76,56),(724,96,82,52)))
b+=''.join(re_(x,352+(i%2)*6,16,74)+pa(f'M{x-4} {356+(i%2)*6} l12 -16 l12 16z') for i,x in enumerate(range(862,1020,30)))+re_(850,372,174,10)+re_(850,398,174,10)
b+=re_(436,300,10,124)+re_(610,300,10,124)+linha('M440 306 Q526 336 616 306',5)
b+=pa('M462 316 l42 8 l-4 60 l-40 -8z')+pa('M520 326 l22 0 l0 56 l14 0 l-4 14 l-32 0z')+pa('M566 322 l34 -6 l-4 32 l-12 -6 l-14 10z')
c=re_(150,300,52,120,3)+re_(248,300,66,56,3)+f'<g fill="#fff">{re_(277,300,7,56)}{re_(248,325,66,7)}{el(192,362,5,5)}</g>'
c+=''.join(fila(112+k*34,254-k*0,140+k*34,254,1,-35,24,6) for k in range(7))
c+=''.join(leque(x,y,r*.35,r*.92,a,a+280,13,10) for x,y,r,a in((724,160,96,10),(634,204,56,60),(816,202,60,-20),(724,96,58,120)))
c+=fila(720,270,730,410,6,84,30,7)+fila(742,270,752,410,6,96,28,6)
c+=''.join(lente(x,452+18*math.sin(x*.02)+R.uniform(-6,24),R.uniform(-6,6),R.uniform(30,64),7) for x in range(30,1010,44))
fumo=''
fig('quintal',1024,512,b,c)
# ---------------- ovo e cascas
OV='M128 14 C196 14 236 130 236 200 C236 268 188 306 128 306 C68 306 20 268 20 200 C20 130 60 14 128 14Z'
c=leque(128,190,36,84,0,330,12,13)+el(128,190,20,20)+fila(74,96,182,96,5,90,34,9)+fila(60,266,196,266,6,20,28,8)
fig('ovo',256,320,pa(OV),c)
Z='M-10 176 L38 150 L74 188 L112 146 L150 190 L188 150 L222 184 L270 158 '
def meia(n,lado):
    clip=Z+('L270 -10 L-10 -10Z' if lado==0 else 'L270 340 L-10 340Z')
    fig(n,256,320,f'<g clip-path="url(#k)">{pa(OV)}</g>',c)
    w,h,s=out[n]; out[n]=(w,h,s.replace('<defs>',f'<defs><clipPath id="k"><path d="{clip}"/></clipPath>'))
meia('casca1',0); meia('casca2',1)
# ---------------- bichos (cinco, 256 cada)
def olhos(x1,x2,y,r=17): return el(x1,y,r,r*1.15)+el(x2,y,r,r*1.15)
def pup(x1,x2,y,r=8): return el(x1+3,y+2,r,r*1.2)+el(x2-3,y+2,r,r*1.2)
B=[]
B.append((pa('M128 12 C150 60 214 110 214 170 C214 214 176 226 128 226 C80 226 42 214 42 170 C42 110 106 60 128 12Z')+re_(88,218,22,30,6)+re_(146,218,22,30,6)+el(92,248,22,9)+el(160,248,22,9),
 olhos(100,156,144)+pa('M104 190 q24 -16 48 0 q-24 14 -48 0z')+lente(96,116,24,44,8)+lente(160,116,-24,44,8)+fila(74,206,184,206,7,90,16,6)+fila(116,56,140,56,2,80,36,7),pup(100,156,144)))
B.append((pa('M128 16 C176 16 184 70 172 118 C162 156 186 190 168 226 C154 248 102 248 88 226 C70 190 94 156 84 118 C72 70 80 16 128 16Z')+pa('M80 96 C40 40 8 60 4 84 C22 82 30 92 34 104 C22 102 18 112 18 122 C40 112 60 124 80 128Z')+pa('M176 96 C216 40 248 60 252 84 C234 82 226 92 222 104 C234 102 238 112 238 122 C216 112 196 124 176 128Z'),
 olhos(108,148,150,14)+pa('M108 184 q20 16 40 0 q-20 6 -40 0z')+linha('M96 104 Q128 40 128 34 Q128 40 160 104',13)+lente(36,82,20,40,8)+lente(220,82,-20,40,8)+fila(100,216,156,216,5,90,16,6),pup(108,148,150,7)))
B.append((re_(94,30,68,196,34)+re_(26,92,34,84,17)+re_(26,142,86,34,17)+re_(196,62,34,92,17)+re_(144,120,86,34,17)+el(108,236,26,12)+el(150,236,26,12)+leque(128,34,2,34,200,340,7,16).replace('<path','<path fill="#fff"'),
 olhos(112,146,106,14)+el(129,142,9,11)+fila(108,176,108,216,3,90,24,6)+fila(130,176,130,216,3,90,24,6)+fila(150,176,150,216,3,90,24,6)+fila(43,108,43,150,3,90,20,6)+fila(213,80,213,136,3,90,20,6)+fila(128,44,128,76,2,90,22,7),pup(112,146,106,6)))
B.append((pa('M24 172 C20 92 74 52 134 56 C190 58 224 96 226 146 C226 196 180 222 128 222 C70 222 28 214 24 172Z')+pa('M118 60 C120 24 150 10 172 8 C164 26 172 48 176 66Z')+pa('M216 130 l38 -34 l-6 46 l8 40 l-44 -24z')+el(92,236,22,10)+el(154,236,22,10),
 el(84,112,24,26)+el(140,112,24,26)+pa('M40 160 L62 148 L78 176 L96 150 L114 178 L132 150 L150 178 L168 148 L188 160 Q180 204 116 206 Q54 204 40 160Z')+leque(150,60,4,38,-90,-40,3,7),el(90,114,10,13)+el(134,114,10,13)+pa('M62 206 L78 184 L94 206 L112 186 L130 206 L146 184 L164 202 Q116 214 62 206Z')))
B.append((linha('M196 214 C250 214 250 156 190 160 L84 162 C24 160 24 104 92 106 L150 108',38)+pa('M118 112 C100 70 120 34 160 34 C206 34 214 76 200 100 C186 124 146 128 118 112Z')+pa('M126 40 l6 -32 l18 22 l16 -28 l12 28 l24 -14 l-4 34z')+pa('M204 208 q36 -4 44 34 q-34 4 -58 -10z')+linha('M206 90 l28 8 M234 98 l12 -8 M234 98 l10 10',6),
 olhos(144,182,72,13)+fila(70,132,150,132,1,0,1,1)+fila(66,112,66,154,1,0,1,1)+fila(86,162,190,162,6,60,22,7)+fila(100,107,136,107,3,60,22,7)+fila(210,212,230,196,2,40,22,7)+lente(158,100,8,46,5),pup(144,182,72,6)))
for i,(b,c,o) in enumerate(B):
    fig(f'bicho{i+1}',256,256,b,c,tremor=4)
    w,h,s=out[f'bicho{i+1}']; out[f'bicho{i+1}']=(w,h,s.replace('</svg>',f'<g fill="{I}">{o}</g></svg>'))
# ---------------- a pessoa: corre com os braços para cima (dois passos)
def pessoa(n,pernas):
    b=el(132,96,42,44)+pa('M84 84 q10 -52 62 -48 q38 4 40 40 l34 8 q4 12 -8 14 l-128 -2z')+pa('M100 140 q34 -14 66 2 l10 112 q-42 18 -84 0z')
    b+=linha('M108 156 Q66 130 72 44',24)+linha('M160 156 Q206 130 196 44',24)+el(72,36,18,18)+el(196,36,18,18)+linha(pernas,30)
    c=el(150,102,6,8)+lente(154,122,-10,28,6)+fila(104,62,164,56,4,80,22,7)+lente(196,86,4,34,5)+fila(116,180,156,180,3,90,40,8)+fila(114,232,160,232,4,90,26,7)
    fig(n,256,384,b,c,tremor=4)
pessoa('corre1','M112 252 L76 304 L30 318 M152 252 L196 292 L188 352 L214 356')
pessoa('corre2','M116 252 L124 310 L84 352 L108 360 M150 252 L160 304 L142 350 L168 354')
# ---------------- o gambá ladrão, na ponta do pé (dois passos), e voando
def gamba(n,pernas,voa=False):
    b=pa('M150 96 q-16 -44 -46 -34 q-8 30 24 50z')+pa('M214 74 q10 -46 42 -36 q10 32 -20 52z')+pa('M118 130 C112 82 160 62 200 66 C250 66 276 96 284 122 L352 146 Q356 160 340 166 L262 178 C220 196 126 188 118 130Z')
    b+=el(344,154,14,12)+pa('M116 168 C70 190 66 268 110 296 Q170 322 214 288 C240 250 226 188 196 170Z')+linha('M84 262 C20 262 8 200 40 176 C60 162 74 184 58 194',15)
    b+=pa('M110 190 C50 120 22 160 26 206 C30 262 84 268 118 240Z')+linha(pernas,22)
    if voa: b+=linha('M196 196 L262 150 M190 220 L268 232',20)
    else: b+=linha('M196 196 L250 212 L262 188',20)+linha('M190 214 L236 240 L262 220',20)
    c=pa('M154 116 Q196 92 262 116 Q250 146 214 142 Q170 150 154 116Z')
    c+=fila(128,212,150,280,5,60,34,8)+fila(158,204,180,284,5,60,34,8)+lente(300,164,-6,60,5)+fila(48,180,92,236,4,50,34,8)+leque(120,84,4,26,40,90,2,7)+leque(238,66,4,26,60,110,2,7)
    fig(n,384,384,b,c,tremor=4)
    w,h,s=out[n]
    o=(linha('M176 112 l22 20 M198 112 l-22 20 M222 112 l20 20 M242 112 l-20 20',7).replace('#000',I)) if voa else el(192,120,9,12)+el(236,122,9,12)
    out[n]=(w,h,s.replace('</svg>',f'<g fill="{I}">{o}</g></svg>'))
gamba('gamba1','M130 288 L104 330 L132 362 L156 362 M184 290 L214 326 L206 360 L232 358')
gamba('gamba2','M136 288 L148 326 L126 356 L150 364 M186 290 L176 330 L196 362 L220 362')
gamba('gamba3','M120 288 L70 318 L54 350 M184 290 L214 334 L250 344',True)
# ---------------- luva de mola
b=linha('M760 128 L690 60 L620 196 L550 60 L480 196 L410 74 L352 160',24)+linha('M760 128 L690 196 L620 60 L550 196 L480 60 L410 182 L352 110',24)
b+=pa('M340 66 C340 50 300 44 270 50 L248 60 C200 20 60 10 26 84 C0 150 34 224 110 234 C170 242 226 224 250 200 L292 214 C322 216 340 206 340 190Z')
c=pa('M250 62 L262 200 L276 204 L264 56Z')+linha('M236 92 C170 70 120 92 128 124 C134 146 176 142 196 130',11)+leque(96,150,40,78,110,250,9,12)+leque(110,90,20,52,190,280,6,10)+fila(292,72,306,196,6,4,34,8)
c+=''.join(el(x,y,6,6) for x,y in((690,128),(550,128),(480,128),(620,128)))
fig('luva',768,256,b,c,f'<path d="M330 70 C330 54 300 50 270 56 L248 66 C200 28 66 18 34 86 C8 150 40 218 110 228 C170 236 226 218 250 194 L292 208 C318 210 330 200 330 186Z" fill="{VERM}"/>')
# ---------------- POF
pts=[]
for i in range(28):
    r=246 if i%2==0 else 168+R.uniform(-14,14); r*= .82 if i%4==2 else 1; a=i/28*2*math.pi; pts.append((256+math.cos(a)*r,256+math.sin(a)*r))
q=' '.join(f'{x:.0f},{y:.0f}' for x,y in pts); q2=' '.join(f'{256+(x-256)*.86:.0f},{256+(y-256)*.86:.0f}' for x,y in pts)
fig('pof',512,512,f'<polygon points="{q}"/>',f'<polygon points="{q2}"/>',f'<polygon points="{q}" fill="#fff4d8"/>')
w,h,s=out['pof']; out['pof']=(w,h,s.replace('</svg>',f'<text x="256" y="296" font-family="Rye" font-size="112" letter-spacing="-2" text-anchor="middle" fill="{VERM}" stroke="{I}" stroke-width="7" transform="rotate(-9 256 256)">POF!</text></svg>'))
# ---------------- estrada do mundo: uma tira que emenda, com um marco de cada região
b=pa('M0 300 Q128 270 256 292 T512 292 T768 292 T1024 300 V400 H0Z')
b+=pa('M20 300 V214 L74 180 L128 214 V300Z')+pa('M8 222 Q74 160 140 222 L128 236 Q116 222 104 236 Q90 222 74 236 Q60 222 46 236 Q34 222 20 236Z') # barraca da feira
b+=pa('M210 300 L238 150 L262 196 L282 110 L312 206 L330 176 L352 300Z') # freezer
b+=re_(416,150,26,150,13)+re_(376,196,22,58,11)+re_(376,236,54,20,10)+re_(462,176,22,58,11)+re_(430,218,54,20,10) # sertão
b+=pa('M548 238 h170 q-6 66 -56 72 h-58 q-50 -6 -56 -72z')+re_(530,226,206,16,8)+linha('M592 208 q-16 -24 4 -44 q18 -22 0 -44 M642 208 q-16 -24 4 -44 q18 -22 0 -44 M684 206 q-14 -20 2 -36',11) # panelão
b+=pa('M770 302 L836 158 L858 196 L896 118 L966 302Z') # serra
b+=pa('M900 40 l-34 56 h22 l-20 46 l60 -66 h-24 l22 -36z')
c=re_(48,246,52,54,2)+fila(38,214,112,214,5,80,22,7)+''.join(lente(x,y,a,L,9) for x,y,a,L in((244,206,-78,70),(284,164,-80,80),(300,250,-70,60),(330,230,-76,60),(262,250,-84,50),(228,262,-76,40)))
c+=fila(429,170,429,280,5,90,20,7)+fila(562,254,704,254,7,80,22,8)+fila(576,284,690,284,6,80,20,7)
c+=''.join(lente(x,y,a,L,9) for x,y,a,L in((826,210,-66,70),(880,170,-66,70),(904,214,66,70),(850,256,-66,60),(930,262,66,56),(884,268,-66,50)))
c+=''.join(lente(x,340+R.uniform(-14,30),R.uniform(-5,5),R.uniform(34,60),7) for x in range(30,1010,46))
fig('mundo',1024,400,b,c)
# ---------------- ninho com ovos e cauda do ovo raro
b=el(192,150,176,62)+el(192,128,150,40)+''.join(lente(192+math.cos(a)*166,142+math.sin(a)*46,math.degrees(a)+90+R.uniform(-40,40),84,9).replace('<path','<path fill="#fff"') for a in [k*.33 for k in range(19)])
c=''.join(lente(192+math.cos(a)*R.uniform(90,150),158+math.sin(a)*R.uniform(24,42),R.uniform(-24,24),R.uniform(40,74),7) for a in [k*.21+.1 for k in range(15)])
fig('ninho',384,224,b,c)
b=''.join(lente(256+R.uniform(-30,60),30+k*17,R.uniform(-2,2),430-abs(k-3)*70,9).replace('<path','<path fill="#fff"') for k in range(7))
fig('cauda',512,164,b,tremor=3)
b=''.join(f'<path d="M{128+100*math.cos(a):.0f} {128+100*math.sin(a):.0f} L{128+38*math.cos(a+.628):.0f} {128+38*math.sin(a+.628):.0f}"/>' for a in ())
st=' '.join(f'{128+(112 if i%2==0 else 46)*math.cos(i*math.pi/5-math.pi/2):.0f},{128+(112 if i%2==0 else 46)*math.sin(i*math.pi/5-math.pi/2):.0f}' for i in range(10))
fig('estrela',256,256,f'<polygon points="{st}"/>',leque(128,132,14,60,-90,198,5,9),f'<polygon points="{st}" fill="{OURO}"/>')
# ---------------- título
def letra(t,y,fs,rot): return f'<text x="512" y="{y}" font-family="Rye" font-size="{fs}" text-anchor="middle" transform="rotate({rot} 512 {y})" letter-spacing="6">{t}</text>'
b=letra('SOCO',214,236,-3)+letra('NO NINHO',408,166,2)
c=''.join(lente(R.uniform(150,880),R.uniform(60,400),R.uniform(-8,8),R.uniform(20,46),4) for _ in range(70))
fig('titulo',1024,470,b,c,f'<g fill="{VERM}" transform="translate(11 12)">{b}</g>')
os.makedirs('svg',exist_ok=True)
for n,(w,h,s) in out.items(): open(f'svg/{n}.svg','w').write(s)
json.dump({n:[w,h] for n,(w,h,_) in out.items()},open('svg/lista.json','w'))
