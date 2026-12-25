# Onde ficam os olhos desenhados de cada bicho (o suspense do nascimento acende eles; a lágrima da nuvem sai dali).
# Uso: python3 olhos2.py -> src/shared/Olhos.luau
import base4, json, re, sys, numpy as np, olhar, lista
from sculpt import frame
I = json.load(open('../render/olhos/out/info.json')) if __import__('os').path.exists('../render/olhos/out/info.json') else json.load(open('../render/olhos/info.json'))
src = '/home/user/unha/toma-meu-lugar/jogo/src/shared/Olhos.luau'; velho = __import__('subprocess').run(['git', '-C', '/home/user/unha', 'show', 'HEAD:toma-meu-lugar/jogo/src/shared/Olhos.luau'], capture_output=True, text=True).stdout
v = lambda a: 'Vector3.new(%s)' % ', '.join('%.3f' % x for x in a)
def um(id):
    r = lista.T[id](); S = r['body'] if isinstance(r, dict) else r; it = []
    for nome, p, n, L, S_ in olhar.olhos_de(S, [q for k, q in r.items() if k != 'body'] if isinstance(r, dict) else []):
        w = np.array(I[nome]['volta']); c = np.clip(olhar.pele(S_, p, n, L), 0, 1) * .93
        it.append('{ p = %s, n = %s, w = %.3f, h = %.3f, c = Color3.new(%s) }' % (v(p), v(n), np.ptp(w[:, 0]) / 1024 * L, np.ptp(w[:, 1]) / 1024 * L, ', '.join('%.3f' % x for x in c)))
    return '\t%s = { %s },' % (id, ', '.join(it)), len(it), id
if __name__ == '__main__':
    from multiprocessing import Pool
    with Pool(3) as q: R = [x for x in q.map(um, list(lista.T)) if x[1]]
    cab = velho[:velho.index('local O')].replace('olhos.py', 'olhos2.py'); g = re.search(r'^\tgamba_head = .*$', velho, re.M).group(0)
    open(src, 'w').write(cab + 'local O: { [string]: { Olho } } = {\n' + '\n'.join(x[0] for x in R) + '\n' + g + '\n}\n\nreturn O\n'); print(len(R), [(x[2], x[1]) for x in R if x[1] != 2])
