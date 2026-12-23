# Passagem — SOCO NO NINHO

Jogo para Roblox, jogado no celular. Etapa 2 de 6 (primeira prova). Substitui o "Toma Meu Lugar",
que ficou guardado em `arquivo/toma-meu-lugar-v24/`. Ideia, regras e origem de cada pedaço: `jogo/docs/projeto.md`.
Para outra IA continuar: `PROMPT-CONTINUAR.md` (instruções completas).

## O que existe
- Experiência privada: universo 10773597787, lugar 137970458750917. Última versão publicada: 67 (falta confirmar no celular). O teste remoto roda com permissão especial e NÃO acusa isso: antes de publicar, rode ferramentas-teste/permissoes.luau + permissoes.py.
- Código em `jogo/src` (Rojo 7.4.4 + Luau estrito): servidor, cliente (controladores) e comum.
- Mundo: continente único de 2.240 studs com 8 regiões em volta do quintal; céu com hora, chuva, temporal, raio, arco-íris
  com prêmio nas pontas e ovos que só brotam em cada evento (shared/Ceu, server/Eventos, client/Clima).
- Servidor: quintal, Chocadeira que atira ovos, 8 ninhos, chocar Trecos, cofrinho, roubo,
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
- Cliente: tela limpa (foto v67_tela_nova): placar numa linha, tarefa recolhida, mapinha com relógio (Mapa), "+" com o resto.
  Sons próprios (Audio + Fita), passos por tipo de chão (Passos). Música: a nova, "Cantigas do Quintal", espera o ouvido
  da pessoa; no jogo ainda toca a antiga. Não ligar música sem aprovação.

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
1. Portais, companheiro que segue a pessoa, casas com porão, chefões, baús e roleta com fichas ganhas jogando.
2. Etapa 3: alguém de fora joga no celular. Só com autorização: Robux e abrir ao público.
