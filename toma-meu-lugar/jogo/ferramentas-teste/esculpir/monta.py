# monta cada boneco e calcula a cor em poucos pontos: pega erro de medida em segundos, antes de assar
import base4, sys, traceback, numpy as np, chars7
P = np.random.default_rng(0).uniform(-3, 7, (300, 3))
D = {f.__name__: f for f in vars(chars7).values() if callable(f) and getattr(f, '__module__', '') == 'chars7'}
for n in sys.argv[1:]:
    try: S = D[n](); S.sdf(P); S.color(P); print('ok', n)
    except Exception as e: print('ERRO', n, repr(e)[:160]); print(''.join(traceback.format_exc().splitlines(True)[-6:])[:900])
