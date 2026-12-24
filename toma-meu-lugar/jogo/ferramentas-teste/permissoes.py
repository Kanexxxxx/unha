"""Acusa no código o que o Roblox não deixa script de jogo fazer.
Entrada: a saída de permissoes.luau rodado no servidor (run_luau.py). Uso: python3 permissoes.py saida.txt pasta_src
Sai com erro 1 se achar algo."""
import glob, re, sys
bad = {}
for l in open(sys.argv[1]):
    if l[:2] in ('W|', 'R|', 'C|'): bad[l[0]] = set(l.strip().split('|')[1:])
assert set(bad) == {'W', 'R', 'C'}, 'saida de permissoes.luau incompleta'
fs = glob.glob(sys.argv[2] + '/**/*.luau', recursive=True)
own = {m for f in fs for m in re.findall(r'function [\w.]+[:.](\w+)', open(f).read())}
own |= {m for f in fs for m in re.findall(r'^(?:local )?(?:\w+\.)?(\w+) = ', open(f).read(), re.M)} | {'State', 'Disconnect', 'Enable', 'Disable'}  # nomes nossos; Disconnect é da conexão; Enable e Disable são do módulo de controles do jogador
n = 0
for f in fs:
    for i, l in enumerate(open(f), 1):
        c = l.split('--')[0]
        found = [('escreve', x) for x in re.findall(r'(?:\.|[{,(]\s*|^\s+)([A-Z]\w+)\s*[-+*/.]*=(?!=)', c) if x in bad['W'] and x not in own]
        found += [('chama', x) for x in re.findall(r':(\w+)\(', c) if x in bad['C'] and x not in own]
        found += [('le', x) for x in re.findall(r'\.([A-Z]\w+)', c) if x in bad['R'] and x not in own]
        for k, x in found: n += 1; print(k, x, f'{f}:{i}', l.strip()[:90])
print(n, 'uso(s) proibido(s)'); sys.exit(1 if n else 0)
