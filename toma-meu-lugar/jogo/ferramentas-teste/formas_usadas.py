# formas_usadas.py <src>: todo desenho pedido pelo nome existe? (senão o jogo mostra brasa ou sol no lugar)
import re,sys,glob
src=sys.argv[1] if len(sys.argv)>1 else 'src'
f=open(src+'/shared/Formas.luau').read()
T=set(re.findall(r'^\t(\w+) = "rbxassetid',f[:f.index('local Formas = {}')],re.M)); P=set(re.findall(r'^\t(\w+) = "rbxassetid',f[f.index('local P:'):f.index('Formas.icons = P')],re.M))
ruim=[]
for a in glob.glob(src+'/**/*.luau',recursive=True):
    for i,l in enumerate(open(a),1):
        for m in re.finditer(r'Fx\.shapes\(',l):
            for n in re.findall(r'"(\w+)"',l[m.end():].split('Color3')[0]):
                if n not in T: ruim.append((a,i,n))
        for n in re.findall(r'Formas\.get\("(\w+)"\)',l):
            if n not in T: ruim.append((a,i,n))
        for n in re.findall(r'Formas\.icon\("(\w+)"\)',l):
            if n not in P: ruim.append((a,i,n))
for r in ruim: print('SEM DESENHO',*r)
print('desenhos',len(T),'icones',len(P),'pedidos errados',len(ruim)); sys.exit(bool(ruim))
