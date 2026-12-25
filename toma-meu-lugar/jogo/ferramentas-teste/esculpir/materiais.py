# De que cada bicho é feito: (material principal, [(cor, material daquela cor)…])
PELO = 'capivara caramelo gatochoque loboguara oncapreta lobisomem mapinguari morcego sagui preguica tamandua quati jegue mula saci curupira cabriola ursoisopor boifitas'.split()
PENA = 'galinha tucano arara maritaca queroquero urubu rasgamortalha galotempo pintolixo coruja'.split()
COURO = 'calango jacare boiuna boitata tatubola tartaruga teju sapo piranha boto polvo anta jabuti peixeboi arraia'.split()
MASSA = 'coxinha pastel paodequeijo'.split(); METAL = 'panela calhambeque ventilador feijoada orelhao'.split()
M = {}
for n, l in (('pelo', PELO), ('pena', PENA), ('couro', COURO), ('massa', MASSA), ('metal', METAL)):
    for i in l: M[i] = n
M.update(brigadeiro='massa', chinelo='pano', joaninha='liso', barata='madeira', picole='gelo', melancia='fruta', vagalume='liso', galocha='liso', mandacaru='fruta', frevo='pano', mariposa='pelo', tanajura='liso', caixadagua='metal', potefeijao='liso', sanfona='madeira', lua='pedra', nuvem='pelo', morsa='liso', porcoespiga='liso')
def de(id): return M.get(id.split('__')[0], None)
