# Escultor dos Trecos

Gera os Trecos e a cabeça do gambá como malha lisa (formas que se fundem como argila) com o rosto pintado
numa textura 1024. Entrada: `chars.py` (um desenho por Treco, em studs, base em y = 0, cara para −Z).
Saída: `out/<id>.glb` + `out/<id>.png` + `out/info_*.json` (tamanho e centro de cada peça).

Dependências (Python 3): numpy, scipy, scikit-image, trimesh, xatlas, fast-simplification, Pillow.
Para as fotos: node + playwright (`shootglb.js`, `preview.html`, na pasta do renderizador).

1. `python3 chars.py [ids...]` esculpe (cerca de 1 a 5 min por peça).
2. `python3 look2.py foto.png [3q] ids...` tira foto em grade para conferir.
3. `python3 upload.py` envia cada .glb (Model) e .png (Decal) para a conta dona do jogo. A chave precisa do
   sistema **Assets** com leitura e escrita. Os ids ficam em `ids.json`.
4. `python3 gen_luau.py` escreve `src/server/World/TrecoMeshIds.luau`. Sem ids, o jogo usa os Trecos de peças.

Teste feito: 16 Trecos + 6 peças animadas + cabeça do gambá esculpidos e fotografados
(`docs/fotos/esculpidos_previa.png`).
