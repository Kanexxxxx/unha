# Face da Roda do Boi Estrela: fatias de tamanho igual à chance, em entalhe de cordel sobre a madeira (o que falta de tinta mostra a prancha)
import json, subprocess, os, math, numpy as np
src=open('roda.py').read(); src=src[:src.index("W=[(")].replace("eggs=['ovo_comum','ovo_raro','ovo_epico']","eggs=['ovo_raro','ovo_epico','ovo_lendario']"); exec(src)
FAT=[(24,'1d1822',lambda s:moeda(s,3),'800'),(16,'f6e6c4',lambda s:ovo('ovo_raro',s),''),(14,'c8322a',lambda s:luva(s,2),'+400'),(7,'f6e6c4',lambda s:moeda(s,6),'5000'),(9,'1d1822',lambda s:ovo('ovo_epico',s),''),(18,'1f7a70',lambda s:moeda(s,6),'2000'),(10,'f6e6c4',lambda s:ficha(s,2),'3'),(2,'f2b42c',lambda s:ovo('ovo_lendario',s),'')]
yy,xx=np.mgrid[0:Z,0:Z]; rr=np.hypot(xx-c,yy-c)/Q; an=(np.degrees(np.arctan2(xx-c,c-yy))+360)%360  # 0 = alto, sentido do relógio
rng=np.random.default_rng(6); nz=lambda k,s:np.asarray(Image.fromarray(rng.normal(0,1,(k,k)).astype(np.float32)).resize((Z,Z),Image.BICUBIC))*s
g1,g2=nz(64,1),nz(420,1); out=np.zeros((Z,Z,4)); ini=-FAT[0][0]*1.8; ang0=[]
for w,cor,_,_ in FAT:
    W_=w*3.6; rel=(an-ini)%360; dentro=rel<W_; k=np.array(hx(cor)[:3]); borda=np.minimum(rel,W_-rel)*np.pi/180*rr*Q
    tinta=dentro&(rr<.985); f=np.where(tinta,1.,0.)
    # goivadas: riscos que abrem do meio para a borda e deixam a madeira à vista
    risco=np.sin(rel*np.pi/180*rr*Q/15+g1*2.4); cava=(risco>.80+.35*np.clip((rr-.62)/.3,0,1)-.16*np.clip((.5-rr)/.2,0,1))&(g2>-.9)&(borda>26)
    f=np.where(cava,0.12,f); f=np.where((borda<8)&tinta,0,f)
    out[dentro,:3]=k; out[...,3]=np.where(dentro,f*255*.97,out[...,3]); ang0.append(ini+W_/2); ini+=W_
# barrado de dente de serra
serra=(np.abs((an%7.2)-3.6)/3.6)*.05; faixa=(rr>.905)&(rr<.985); out[faixa]=[29,24,34,250]; dente=faixa&(rr>.925)&(rr<.93+serra); out[dente]=[246,230,196,255]
im=Image.fromarray(np.clip(out,0,255).astype(np.uint8)); D=ImageDraw.Draw(im)
for (w,cor,fn,txt),a in zip(FAT,ang0):
    fino=w<5; s=140 if fino else 250 if w<8 else (400 if not txt else 320) if w>12 else 300; o=Image.new('RGBA',(700,900),(0,0,0,0)); y0=125 if fino else 135; o.alpha_composite(fn(s),((700-s)//2,y0))
    if txt:
        d=ImageDraw.Draw(o); f=F(92 if w<8 else 118); b=d.textbbox((0,0),txt,font=f,stroke_width=12); d.text((350-(b[2]+b[0])/2,y0+s+(6 if w<8 else 10)),txt,font=f,fill=hx('fff6e2'),stroke_width=13,stroke_fill=INK)
    if fino:
        d=ImageDraw.Draw(o)
        for j in range(3): r=16-3*j; p=[(350+math.cos(-math.pi/2+t*math.pi/5)*(r if t%2==0 else r*.45),330+j*62+math.sin(-math.pi/2+t*math.pi/5)*(r if t%2==0 else r*.45)) for t in range(10)]; d.polygon(p,fill=INK)
    L=Image.new('RGBA',(Z,Z),(0,0,0,0)); L.alpha_composite(o,(int(c-350),int(c-Q+20))); im.alpha_composite(L.rotate(-a,resample=Image.BICUBIC,center=(c,c)))
D=ImageDraw.Draw(im); D.ellipse((c-270,c-270,c+270,c+270),fill=INK); D.ellipse((c-246,c-246,c+246,c+246),outline=hx('f2b42c'),width=14)
st=lambda R,r,n=5:[(c+math.sin(t*math.pi/n)*(R if t%2==0 else r),c-math.cos(t*math.pi/n)*(R if t%2==0 else r)) for t in range(2*n)]
D.polygon(st(215,98),fill=hx('f2b42c')); D.polygon(st(165,74),fill=hx('fff6e2')); D.ellipse((c-34,c-34,c+34,c+34),fill=hx('c8322a'),outline=INK,width=9)
im.resize((1024,1024),Image.LANCZOS).save('out/ui_rodaboi.png')
t=Image.new('RGBA',(1024,1024),(176,126,78,255)); t.alpha_composite(Image.open('out/ui_rodaboi.png')); t.convert('RGB').resize((760,760)).save('../render/shots5/rodaboi.png'); print('ok')
