# Passagem — SOCO NO NINHO

Jogo para Roblox, jogado no celular. Etapa 2 de 6 (primeira prova). Substitui o "Toma Meu Lugar",
que ficou guardado em `arquivo/toma-meu-lugar-v24/`. Ideia, regras e origem de cada pedaço: `jogo/docs/projeto.md`.
Para outra IA continuar: `PROMPT-CONTINUAR.md` (instruções completas).

## O que existe
- Experiência privada: universo 10773597787, lugar 137970458750917. Última versão publicada: 58 (o mapa não montava no servidor real: script escrevia propriedade proibida; falta confirmar no celular). O teste remoto roda com permissão especial e NÃO acusa isso: antes de publicar, rode ferramentas-teste/permissoes.luau + permissoes.py.
- Código em `jogo/src` (Rojo 7.4.4 + Luau estrito): servidor, cliente (13 controladores) e comum.
- Servidor: quintal flutuante, Chocadeira que atira ovos, 8 ninhos, chocar Trecos, cofrinho, roubo,
  gambás ladrões, soco com corpo mole e Cruzado, Força e Pique, missões, presente do dia, loja, renascer, álbum.
- Visual: placas esmaltadas (Oswald + Montserrat), ilha de terreno, muro, casa da Dona Chica, Chocadeira de
  geladeira velha, ninhos de terra batida, mangueira, varal, caixa d'água, laje, horta, ipês amarelo e roxo.
- Personagens (v51–54, foto em jogo/docs/fotos/v54_elenco.png): refeitos no jeito "brinquedo de vinil" dos
  bichinhos mais jogados do Roblox. v56: Trecos e cabeça do gambá ESCULPIDOS (malha lisa + rosto pintado),
  enviados à conta e ligados no jogo (foto v56_esculpidos; refazer: ferramentas-teste/esculpir/LEIA.md).
- Rei da Bacia (v48–50): bacia de alumínio gigante flutuando sobre o pátio, fundo de sabão. A cada 5 min o
  sino chama; quem pula na cama elástica (ou aperta ENTRAR perto dela) vai pra bacia. Quem cai está fora;
  o último de pé ganha moedas, Força e a coroa de tampinhas. Faltando gente, entram espantalhos de pano.
- Quadro-negro de recordes no pátio: mais fortes do servidor e reis da bacia, escrito a giz.
- Cliente: placar, missões, SOCO/PEGAR/ROUBAR, bússola, loja, álbum, presente, renascer, bilhete do
  tutorial, cartões flutuantes, placa do Rei da Bacia, efeitos e a música própria "Forró do Quintal".

## Como conferir
- Tipos: `luau-lsp analyze` sem erros.
- Testes no servidor do Roblox (Luau Execution) e fotos pelo renderizador em `jogo/ferramentas-teste/`.
  O ringue foi testado com espantalhos: derrubada conta para quem bateu, vence o último, bacia esvazia.
  Fotos em `jogo/docs/fotos/` (v47_trecos, v48_bacia, v49_espantalhos, v50_recordes).
- Limite: o teste não tem jogador, física, partículas nem ViewportFrame. O voo dentro da bacia, andar,
  câmera, som e toque na tela só se confirmam jogando de verdade no celular.

## Publicar uma versão
`rojo build -o build/jogo.rbxlx` e POST em
`apis.roblox.com/universes/v1/{universo}/places/{lugar}/versions?versionType=Published`.
A chave fica no ambiente e nunca vai para arquivo nem para o chat.

## Próximo passo
1. Etapa 3: alguém de fora joga no celular (link privado) e conta o que achou; ajustar o voo na bacia.
2. Só com autorização: Robux (passes e produtos), envio de imagens e abrir ao público.
