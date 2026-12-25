# Todo som chamado pelo jogo existe em alguma fita? E qual som se repete em momentos demais? Uso: python3 sons_usados.py <src>
import re,glob,sys,collections
J=sys.argv[1].rstrip('/')+'/'; tem=set()
for f in glob.glob(J+'shared/Fita*.luau'): tem|=set(re.findall(r'^\t([A-Za-z_0-9]+) = \{',open(f).read(),re.M))
tem|=set(re.findall(r'^\t([A-Za-z_0-9]+) = "rbxassetid',open(J+'shared/Sounds.luau').read(),re.M))
tem|={re.sub(r'\d+$','',n) for n in tem}
falta=[]; onde=collections.defaultdict(set); n=0
for f in glob.glob(J+'client/**/*.luau',recursive=True):
    for i,l in enumerate(open(f),1):
        for m in re.finditer(r'(?:Audio\.(?:play|at|on)|Ui\.sfx)\((.*)',l):
            a=re.split(r',',m[1])[0]
            for s in re.findall(r'(?<!== )(?<!\[)"([A-Za-z_0-9]+)"(?!\])',a):
                n+=1; onde[s].add(f.split('/')[-1][:-5])
                if s not in tem and not s.endswith('_'): falta.append((f.split('/')[-1],i,s))
fx=open(J+'client/Controllers/Fx.luau').read(); b=fx[fx.index('local LASCA'):]; b=b[:b.index('\n}')]
for g in re.findall(r'^\t([a-z]+) = ',b,re.M):
    for p in ('lv_','lvf_'):
        if p+g not in tem: falta.append(('luva',0,p+g))
print(n,'chamadas; sem som:',falta); print('mais usados:',[(k,len(v)) for k,v in sorted(onde.items(),key=lambda x:-len(x[1]))[:8]])
