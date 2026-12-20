# Passagem — SOCO NO NINHO

Jogo para Roblox, jogado no celular. Etapa 2 de 6 (primeira prova). Substitui o "Toma Meu Lugar",
que ficou guardado em `arquivo/toma-meu-lugar-v24/`. Ideia, regras e origem de cada pedaço: `jogo/docs/projeto.md`.
Para outra IA continuar: `PROMPT-CONTINUAR.md` (instruções completas).

## O que existe
- Experiência privada: universo 10773597787, lugar 137970458750917. Última versão publicada: 35.
- Código em `jogo/src` (Rojo 7.4.4 + Luau estrito): servidor, cliente (12 controladores) e comum.
- Servidor pronto: quintal flutuante, Chocadeira que atira ovos, 8 ninhos, chocar Trecos, cofrinho, roubo,
  gambás ladrões, soco com corpo mole e Cruzado, Força e Pique, missões, presente do dia, loja, renascer, álbum.
- Cliente pronto: placar em adesivos, missões, botões SOCO/PEGAR/ROUBAR, bússola, avisos, loja, álbum,
  presente, renascer, bilhete do tutorial, cartões flutuantes, efeitos de soco/ovo/chocar/alarme,
  animações feitas em código e a música própria "Forró do Quintal" (baião).

## Como conferir
- Tipos: `luau-lsp analyze` sem erros (20/12/2026).
- Testes no servidor do Roblox (Luau Execution) e fotos pelo renderizador em `jogo/ferramentas-teste/`.
  Fotos de referência em `jogo/docs/fotos/`.
- Limite: o teste não tem jogador, física, partículas nem ViewportFrame. Andar, câmera, som e toque
  na tela só se confirmam jogando de verdade no celular.

## Publicar uma versão
`rojo build -o build/jogo.rbxlx` e POST em
`apis.roblox.com/universes/v1/{universo}/places/{lugar}/versions?versionType=Published`.
A chave fica no ambiente e nunca vai para arquivo nem para o chat.

## Próximo passo
1. Ringue "Rei da Bacia" (rodada a cada 5 min), ranking e missão do ringue.
2. Enfeitar a ilha (morros, ipês, moitas, lago); conferir os sons em `jogo/docs/creditos.md`.
3. Revisão independente do código, publicar privado e mandar o link para alguém de fora jogar (etapa 3).
4. Só com autorização: Robux (passes e produtos), envio de imagens e abrir ao público.
