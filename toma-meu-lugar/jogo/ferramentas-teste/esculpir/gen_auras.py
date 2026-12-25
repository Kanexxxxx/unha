# Gera shared/Auras.luau a partir de ids_img.json (só troca os números das folhas)
import json,re
p='/home/user/unha/toma-meu-lugar/jogo/src/shared/Auras.luau'; ids=json.load(open('ids_img.json')); s=open(p).read()
def f(m): n=m[1]; return f'\t{n} = {{ t = "rbxassetid://{ids["au_"+n+"_t"]}", f = "rbxassetid://{ids["au_"+n+"_f"]}", fps = {m[2]} }},'
s,n=re.subn(r'\t(\w+) = \{ t = "[^"]+", f = "[^"]+", fps = (\d+) \},',f,s); open(p,'w').write(s); print(n,'auras')
import os; S='/tmp/claude-0/s/139897283381/scratchpad/'; m=json.load(open(S+'render/imgs.json'))
for k,v in ids.items():
    if k.startswith('au_'): m[str(v)]=f'../../aura/out/{k}.png'
json.dump(m,open(S+'render/imgs.json','w'))
