import json,struct,numpy as np
def V_(n):
    b=open(f'out/ilha_{n}.glb','rb').read(); l=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+l]); bi=20+l+8; o=[]
    for m in j['meshes']:
        for p in m['primitives']:
            a=j['accessors'][p['attributes']['POSITION']]; v=j['bufferViews'][a['bufferView']]; o.append(np.frombuffer(b,'<f4',a['count']*3,bi+v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,3))
    return np.concatenate(o)
K=dict(mangueira=(3.2,4.6),cajueiro=(2.9,4),jaqueira=(2.9,4.2),jatobao=(3.9,6.2),cacaueiro=(2.9,3.8),iperoxo=(3.2,4.4),pessegueiro=(2.9,4),ipeamarelo=(3.2,4.4),geladinheira=(3,4.6),coxinheira=(2.9,4.2),umbuzeiro=(3,4.4),abacateiro=(3,4.4),pipoqueira=(3,4.4),laranjeira=(2.9,3.9),loureiro=(3,4.6))
for n,(k0,k1) in K.items():
    v=V_(n); r=np.hypot(v[:,0],v[:,2]); a=np.arctan2(v[:,2],v[:,0]); best=[]
    R=np.percentile(r[v[:,1]>v[:,1].max()*.5],95)
    for f in (.5,.6,.7):
        for i in range(12):
            t=i*np.pi/6; c=np.array([np.cos(t),np.sin(t)])*R*f
            d=np.hypot(v[:,0]-c[0],v[:,2]-c[1])<.32; y=v[d,1]; y=y[y>.6]
            if len(y)<12: continue
            d2=np.hypot(v[:,0]-c[0],v[:,2]-c[1])<.75; yy=v[d2,1]; yy=yy[yy>.6]
            best.append((round(float(np.percentile(y,8)),2),round(float(yy.min()),2),round(float(y.max()),2),round(c[0],2),round(c[1],2)))
    best.sort(key=lambda b:-b[1]); print(n,'alt',round(float(v[:,1].max()),1),'R',round(float(R),1),best[:4],'y0 studs',[round(best[0][0]*k,1) for k in (k0,k1)] if best else '')
