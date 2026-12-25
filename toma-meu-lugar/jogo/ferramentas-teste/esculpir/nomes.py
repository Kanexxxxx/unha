# peças já refeitas (refaz.txt) -> nomes dos arquivos
import re
for l in open('refaz.txt'):
    m = re.search(r"\{'(\w+)'", l)
    if m: print(m.group(1))
    elif l.strip() and not l.startswith('FIM') and len(l.split()) == 1: print(l.strip())
