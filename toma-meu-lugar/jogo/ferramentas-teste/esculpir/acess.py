# Acessórios dos bichos. Medida: cabeça de raio 1; y = 0 é onde assenta; cara para -Z.
# Uso: python3 acess.py palha laco bone oculos panela flor antena cangaceiro coroa
from props import *
C.clear()
@reg
def palha():  # chapéu de palha de caipira: copa amassada, aba desfiada, fita de chita
    S = Sculpt('palha'); P1, P2 = 'e8c064', 'c99438'
    S.add(lambda P: d_cyl(P - np.stack([0*P[:,0], .10*np.cos(2*ang(P))*rad(P), 0*P[:,0]],1), V(0,.06,0), 1.75, .055, .05), P1, 0)
    S.ell((0,.42,0),(.93,.66,.93), P1, k=.12); S.carve(lambda P: d_ell(P, V(0,1.2,-.1), V(.62,.3,.34)), P1, k=.12)
    S.paint(lambda P: np.sin(rad(P)*34)*np.sin(ang(P)*46+np.floor(rad(P)*10.8)*1.57)-.25, P2, soft=.3)
    S.torus((0,.2,0), .92, .1, 'd83a3f', k=.02); S.paint(lambda P: np.maximum(np.hypot(((ang(P)*12/TAU)%1-.5)*.5, P[:,1]-.2)-.055, np.abs(rad(P)-.98)-.1), 'fff3e0')
    r = np.random.default_rng(3)
    for i in range(26): a=i*TAU/26+r.uniform(-.08,.08); y=.06+.10*np.cos(2*a)*1.7; S.cap((np.cos(a)*1.68,y,np.sin(a)*1.68),(np.cos(a+.05)*r.uniform(1.86,2.02),y-.05,np.sin(a+.05)*r.uniform(1.86,2.02)),.032,[P1,P2][i%2],rb=.012,k=.01)
    return S
@reg
def laco():  # laço de chita florida
    S = Sculpt('laco'); R='e2356a'
    for s in (1,-1):
        S.ell((s*.62,.42,0),(.6,.42,.26),R,k=.06,R=rotm(rz=s*.32)); S.carve(lambda P,s=s: d_ell(P,V(s*.74,.46,-.02),V(.3,.17,.4)),'9c1c46',k=.05)
        S.cap((s*.12,.26,.02),(s*.62,-.42,.0),.15,R,rb=.2,k=.05); S.carve(lambda P,s=s: d_ell(P,V(s*.68,-.66,0),V(.13,.16,.4)),R,k=.02)
    S.ell((0,.38,-.03),(.23,.27,.27),'f7c93a',k=.02)
    r=np.random.default_rng(8)
    for i in range(16):
        x,y,q=r.uniform(-1.1,1.1),r.uniform(-.4,.8),r.uniform(.7,1.1)
        S.paint(lambda P,x=x,y=y,q=q: np.maximum(np.hypot(P[:,0]-x,P[:,1]-y)-q*(.075+.035*np.cos(5*np.arctan2(P[:,1]-y,P[:,0]-x))),.25-np.abs(P[:,0])),'fff3e0')
        S.paint(lambda P,x=x,y=y: np.maximum(np.hypot(P[:,0]-x,P[:,1]-y)-.03,.25-np.abs(P[:,0])),'ffd23f')
    return S
@reg
def bone():  # boné de aba reta virado de leve, com galo bordado
    S = Sculpt('bone'); B='2f6fb0'
    S.add(lambda P: smax(d_ell(P,V(0,.05,.05),V(1.06,.98,1.08)),-P[:,1],.05),B,0)
    S.add(lambda P: smax(d_cyl(P,V(0,.09,-1.05),.98,.05,.04),P[:,2]+.55,.05),'f2c22e',.04)
    S.paint(lambda P: np.maximum(np.minimum(np.abs(P[:,0])-.02,np.abs(np.abs(P[:,0])-.04-.62*np.cos(P[:,1]*1.3))-.018),.12-P[:,1]),'20507f')
    S.ell((0,1.05,.05),(.13,.09,.13),'f2c22e',k=.01); S.torus((0,.05,.05),1.05,.045,'20507f',k=.02)
    d=lambda P: np.where(P[:,2]<-.4,0,9)
    S.paint(lambda P: np.maximum(np.hypot((P[:,0])/1.05,P[:,1]-.52)-.29,d(P)),'fff6e4')
    S.paint(lambda P: np.maximum(np.minimum(np.hypot(P[:,0]-.05,(P[:,1]-.46)*1.1)-.14,np.hypot(P[:,0]+.08,P[:,1]-.6)-.085),d(P)),'d83a2f')
    S.paint(lambda P: np.maximum(np.hypot(P[:,0]+.19,(P[:,1]-.59)*1.6)-.045,d(P)),'f29a1f'); S.paint(lambda P: np.maximum(np.hypot(P[:,0]+.09,P[:,1]-.62)-.02,d(P)),'1c1a22')
    S.paint(lambda P: np.maximum(np.hypot(P[:,0]-.2,P[:,1]-.6)-.075,d(P)),'2f8f4a'); return S
@reg
def oculos():  # óculos de feira: armação amarela torta, lente espelhada com pôr do sol (centro = olhos)
    S = Sculpt('oculos'); A='ffcf2e'; Rz=rotm(rx=1.5708)
    for s,q in ((1,.5),(-1,.46)):
        S.torus((s*.56,s*.03,-.03),q,.095,A,k=0,R=Rz); S.ell((s*.56,s*.03,-.03),(q,q,.09),'ff7a4a',k=0)
        S.paint(lambda P,s=s,q=q: np.maximum(np.hypot(P[:,0]-s*.56,P[:,1]-s*.03)-(q-.075),np.maximum(P[:,1]-(s*.03-.06),P[:,2]*4)),'5a2f8a')
        S.paint(lambda P,s=s,q=q: np.maximum(np.hypot(P[:,0]-s*.56,P[:,1]-s*.03)-(q-.075),np.maximum(np.abs(P[:,1]-(s*.03+.1+.4*(P[:,0]-s*.56)))-.05,P[:,2]*4)),'fff3d0')
        S.cap((s*1.02,s*.06,0),(s*1.12,.08,.85),.06,A,k=.03)
    S.cap((-.12,.06,-.03),(.12,.08,-.03),.07,A,k=.03); S.rbox((.12,.1,-.09),(.1,.045,.04),.03,'fff6e4',k=0,R=rotm(rz=.5)); return S
@reg
def panela():  # panela de alumínio de ponta-cabeça, amassada, com cabo
    S = Sculpt('panela'); S.cyl((0,.52,0),1.02,1.06,'c3c9d2',rad=.14,k=0); S.torus((0,.04,0),1.05,.085,'e2e6ec',k=.04)
    S.carve(lambda P: d_ell(P,V(.75,.8,-.75),V(.3,.26,.22)),'aab1bb',k=.14); S.carve(lambda P: d_ell(P,V(-.95,.45,-.5),V(.16,.2,.2)),'b2b9c3',k=.1)
    S.paint(lambda P: np.abs(np.sin(P[:,1]*26))-.12,'aeb5bf',soft=.2); S.paint(lambda P: np.maximum(np.sin(rad(P)*16)-.6,1.05-P[:,1]),'98a0ab',soft=.2)
    S.cap((.95,.42,.25),(1.95,.5,.5),.11,'23222a',rb=.14,k=.03); S.ell((2.0,.5,.51),(.06,.09,.09),'c3c9d2',k=.0)
    for z in (.1,.36): S.ell((1.03,.42,z),(.06,.06,.06),'8a919c',k=0)
    return S
@reg
def flor():  # flor de ipê grande, de lado, com botão e duas folhas
    S = Sculpt('flor'); [S.ell((np.cos(a)*.42,.3+np.sin(a)*.42,-.04),(.34,.26,.13),['ffd21f','ffc107'][i%2],k=.03,R=rotm(rz=a)) for i,a in enumerate(np.arange(5)*TAU/5+.3)]
    S.paint(lambda P: np.maximum(np.abs(np.sin(2.5*(np.arctan2(P[:,1]-.3,P[:,0])-.3)))-.09,np.hypot(P[:,0],P[:,1]-.3)-.62),'e8960c',soft=.1)
    S.ell((0,.3,-.14),(.17,.17,.12),'c8521a',k=.03); [S.ell((np.cos(a)*.1,.3+np.sin(a)*.1,-.27),(.035,.035,.05),'fff0a0',k=0) for a in np.arange(5)*TAU/5]
    S.ell((.62,-.12,.0),(.15,.24,.14),'f0a818',k=.02,R=rotm(rz=.8)); leafblade(S,(-.3,.05,.05),(-1,-.35,0),.75,.17,'3f9a4c',.5,seg=4); leafblade(S,(.1,.0,.05),(.3,-1,0),.6,.15,'57b05a',.4,seg=4); return S
@reg
def antena():  # duas hastes com Bombril na ponta e base de TV velha
    S = Sculpt('antena'); S.rbox((0,.1,0),(.34,.12,.24),.08,'3a3038',k=0); S.ell((0,.2,0),(.16,.12,.16),'6a5a66',k=.02)
    S.cap((-.06,.24,0),(-.78,1.75,.06),.045,'d8dce4',k=.01); S.cap((.06,.24,0),(.86,1.5,-.04),.045,'d8dce4',k=.01)
    r=np.random.default_rng(6)
    for x,y,z,q in ((-.8,1.78,.06,.24),(.9,1.52,-.04,.28)):
        S.ell((x,y,z),(q,q*.86,q),'8d949c',k=0)
        for i in range(22):
            n=r.normal(size=3); n/=np.linalg.norm(n); p=V(x,y,z)+n*q*.86; t=np.cross(n,r.normal(size=3)); t/=np.linalg.norm(t); S.cap(p-t*.14,p+t*.14+n*.05,.022,['aeb6be','c9d0d6','767d86'][i%3],k=.0)
    S.ell((.18,.13,-.2),(.05,.05,.04),'ff4a3a',k=0); return S
@reg
def cangaceiro():  # chapéu de couro de aba erguida, com estrela, moedas e testeira
    S = Sculpt('cangaceiro'); L='9a5a2c'; D='6e3c1c'
    S.add(lambda P: smax(d_ell(P,V(0,.05,0),V(1.02,.82,1.0)),-P[:,1],.04),L,0)
    # aba virada para cima, na frente e atrás: meia-lua
    for s in (1,-1): S.add(lambda P,s=s: smax(np.maximum(np.hypot(P[:,0]/1.62,(P[:,1]-.0)/1.32)-1,-P[:,1])*.9,np.abs(P[:,2]*s-(.98+.10*P[:,1]-.16*P[:,0]**2))-.055,.03),L,.03)
    f=lambda P: np.where(P[:,2]<-.55,0,9)
    S.paint(lambda P: np.maximum(np.abs(np.hypot(P[:,0]/1.62,P[:,1]/1.32)-.93)-.025,f(P)),'f0d49a')
    for x,y,q in ((0,.72,.3),(-.82,.42,.2),(.82,.42,.2)):
        S.paint(lambda P,x=x,y=y,q=q: np.maximum(np.hypot(P[:,0]-x,P[:,1]-y)-q*(.72+.34*np.cos(5*(np.arctan2(P[:,1]-y,P[:,0]-x)-1.571))),f(P)),'ffe08a'); S.paint(lambda P,x=x,y=y,q=q: np.maximum(np.hypot(P[:,0]-x,P[:,1]-y)-q*.24,f(P)),'c23a2a')
    for i in range(7): x=(i-3)*.27; S.paint(lambda P,x=x: np.maximum(np.hypot(P[:,0]-x,P[:,1]-.17)-.105,f(P)),['f2c23a','dfe3ea'][i%2]); S.paint(lambda P,x=x: np.maximum(np.abs(np.hypot(P[:,0]-x,P[:,1]-.17)-.07)-.012,f(P)),'8a5a1c')
    S.paint(lambda P: np.maximum(np.abs(P[:,1]-.02)-.05,rad(P)-1.06),D); return S
@reg
def coroa():  # coroa de tampinhas de garrafa presas em arame dourado
    S = Sculpt('coroa'); S.torus((0,.1,0),.92,.07,'d9a62a',k=0); S.torus((0,.3,0),.94,.045,'f2c850',k=0)
    cs=['c8322c','f0b428','2f8a4a','2f62ac','f3efe4']
    for i in range(10):
        a=i*TAU/10; u=V(np.sin(a),0,-np.cos(a)); up=.5+.3*(i%2); p=u*.96+V(0,up,0); R=rotm(ry=-a)@rotm(rx=1.5708)
        S.cap(u*.93+V(0,.1,0),u*.95+V(0,up,0),.045,'f2c850',k=.02)
        S.add(lambda P,p=p,R=R: (lambda Q: np.maximum(np.hypot(Q[:,0],Q[:,2])-(.225+.018*np.cos(14*np.arctan2(Q[:,2],Q[:,0]))),np.abs(Q[:,1])-.05)-.02)((P-p)@R),cs[i%5],0)
        S.paint(lambda P,p=p,u=u: np.maximum(np.linalg.norm(P-p,axis=1)-.13,.97-(P@u)),cs[(i+2)%5])
    return S
if __name__ == '__main__':
    for nm in sys.argv[1:]:
        S = C[nm](); out = {'ac_' + nm: S.build('out/ac_' + nm, step=float(os.environ.get('STEP', .03)), faces=int(os.environ.get('FACES', 3000)), tex=int(os.environ.get('TEX', 512)))}
        json.dump(out, open('out/info_ac_%s.json' % nm, 'w')); print(nm, out, flush=True)
