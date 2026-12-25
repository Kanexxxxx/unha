# Passagem — SOCO NO NINHO

Jogo para Roblox, jogado no celular. Etapa 2 de 6 (primeira prova). Substitui o "Toma Meu Lugar",
que ficou guardado em `arquivo/toma-meu-lugar-v24/`. Ideia, regras e origem de cada pedaço: `jogo/docs/projeto.md`.
Para outra IA continuar: `PROMPT-CONTINUAR.md` (instruções completas).

## O que existe
- v254 (25/12/2026, no ar, privado): 14 casas refeitas com frente e costas próprias, dono que responde ao soco (Peca.casa, esculpir/casario*.py, tests/casario). Rascunho v256: 141 inquilinos pendurados nas árvores, 2 tipos por região (Pendura.luau `INQUILINOS`, esculpir/inquilinos.py, tests/inquilinos). v252: cada vão do quintal com dono próprio (Yard.luau GRANDES/PEQUENOS, malhas em esculpir/quintal9.py), futebol de bola de meia (Achados `jogada`), luvas de voo por região (Arquipelago `LANCA`), placa com moldura, costas da Chocadeira com gato no motor. v247: 65 bichos refeitos (rosto pintado que pisca e sorri; ferramentas-teste/esculpir), aura com palco de energia (client/Lib/Fulgor + ferramentas-teste/emblema, foto com palco.sh), 65 documentos, álbum de até 8 por página, aberturas pintadas (ferramentas-teste/abertura). Ordem fixa: poros.py e DEPOIS gen_juntas.py. v222: chefe Bicho-Papelão toda noite, oito lugares estranhos com brincadeira própria (shared/Marcos) e a Gruta do Eco (shared/Gruta). v186: o Roblox desenha o chão 2 studs acima da ocupação do cubo; `Terreno.MEIA` corrige e `tests/chao.luau` mede (antes tudo ficava enterrado). Terreiro das casas moldado no terreno, raízes, pombo novo, telas revistas (`tests/telas.luau`). v176: conta do Roblox liberada (recurso aceito). Chão novo sem tinta dupla, água e areia na mesma célula (WriteVoxelChannels), lagoa refeita, miudezas, poças, calombos do quintal retirados. Antes de enviar textura: `esculpir/verpele.py` e anotar como revisada.
- Experiência privada: universo 10773597787, lugar 137970458750917. Pendências, uma por uma: `jogo/docs/PENDENCIAS.md`. O teste remoto roda com permissão especial e NÃO acusa isso: antes de publicar, rode ferramentas-teste/permissoes.luau + permissoes.py.
- Código em `jogo/src` (Rojo 7.4.4 + Luau estrito): servidor, cliente (controladores) e comum.
- Mundo: continente único de 2.240 studs com 8 regiões em volta do quintal; céu com hora, chuva, temporal, raio, arco-íris
  com prêmio nas pontas e ovos que só brotam em cada evento (shared/Ceu, server/Eventos, client/Clima).
- Servidor: quintal, Chocadeira que atira ovos, 8 ninhos, chocar Trecos, cofrinho, roubo,
  gambás ladrões, soco com corpo mole e Cruzado, Força e Pique, missões, presente do dia, loja, renascer, álbum.
- Visual: placas esmaltadas (Oswald + Montserrat), ilha de terreno, muro, casa da Dona Chica, Chocadeira de
  geladeira velha, ninhos de terra batida, mangueira, varal, caixa d'água, laje, horta, ipês amarelo e roxo.
- Personagens: 65 Trecos esculpidos em 607 pedaços articulados (v133: shared/Juntas + client/Lib/Jeitos; rabo, mandíbula, asa, roda), enviados à conta (refazer: ferramentas-teste/esculpir/LEIA.md).
- Rei da Bacia (v48–50): bacia de alumínio gigante flutuando sobre o pátio, fundo de sabão. A cada 5 min o
  sino chama; quem pula na cama elástica (ou aperta ENTRAR perto dela) vai pra bacia. Quem cai está fora;
  o último de pé ganha moedas, Força e a coroa de tampinhas. Faltando gente, entram espantalhos de pano.
- Casas em que se entra (shared/Casas, World/Casinhas, foto v81_casas): jaca, peixe, iglu, chapéu e bule, cada uma com porão e canastra do dia.
- v158: abertura refeita dentro do mundo de verdade (client/Filme + Lib/Historia, 30 s, foto v158_abertura, "FILMINHO" no botão "+"). v124: 21 achados que se usam (shared/Usos, client/Usos, client/Cesta; comprado e achado são contas separadas). v120: nascimento com cenário por bicho e filme dos raros; 12 moradores; álbum em livro (página cheia = fichas e +5%, shared/Paginas), estante e ficha no cenário do bicho; sacola, pombo, ninho em 7 níveis com cena de obra (client/Reforma), Venda da Dona Chica (client/Shop, foto v169_venda; a aba Robux só aparece com id de verdade, hoje todos 0). Testes: tests/mochila (41), tests/paginas (40), usos (91), usos_cliente (54).
- Quadro-negro de recordes no pátio, a giz. Quermesse: ovos por moedas; duas rodas (Tacho da Sorte, grátis a cada 4 h, e Boi Estrela, a cada 2 h para quem renasceu; shared/Quermesse, client/Roleta, Lib/Rodas, foto v162_rodas) e moringas por fichas que SÓ se ganham jogando, nunca por Robux; chances na tela.
- Cliente: tela limpa (foto v67_tela_nova): placar numa linha, tarefa recolhida, mapinha com relógio (Mapa), "+" com o resto.
  Sons próprios (Audio + Fita), passos por chão (Passos). Portas entre regiões (Portas) e Treco que segue a pessoa (Companheiro). Música: trocando a antiga por faixas calmas, uma por região.

## Como conferir
- Tipos: `luau-lsp analyze` sem erros.
- Testes no servidor do Roblox (Luau Execution) e fotos pelo renderizador em `jogo/ferramentas-teste/`.
  O ringue foi testado com espantalhos: derrubada conta para quem bateu, vence o último, bacia esvazia. Fotos: `jogo/docs/fotos/`.
- Limite: o teste não tem jogador, física, partículas nem ViewportFrame. O voo dentro da bacia, andar,
  câmera, som e toque na tela só se confirmam jogando de verdade no celular.

## Publicar uma versão
`rojo build -o build/jogo.rbxlx` e POST em
`apis.roblox.com/universes/v1/{universo}/places/{lugar}/versions?versionType=Published`.
A chave fica no ambiente e nunca vai para arquivo nem para o chat.
## Próximo passo
1. Seguir `jogo/docs/PENDENCIAS.md`: telas (55, X17), defeitos P22, régua dos três olhares (P35) em telas, efeitos e sons; mais Trecos (65 de 250), mais chefes.
2. Etapa 3: alguém de fora joga no celular. Só com autorização: Robux e abrir ao público.
