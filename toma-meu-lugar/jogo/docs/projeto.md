# SOCO NO NINHO — documento do jogo

> Pedido (19/12/2026): juntar os estilos dos jogos que a pessoa joga e gosta (Corredor de Hiper, +1 Nível de
> Assassino, MMA Ragdoll, Ragdoll Técnico, Roube um ovo, Arena de Revólveres, Jogo de Lulas X, Voleibol,
> Sobreviva às suas ideias, Blox Fruits, Brookhaven, clãs) num jogo novo, original, que dê dinheiro.
> A pessoa pediu para não ser perguntada: as decisões abaixo são da IA e podem ser trocadas depois.
> O jogo anterior ("Toma Meu Lugar") está guardado em `../arquivo/toma-meu-lugar-v24/`.

## A ideia em uma frase
Você fica mais forte a cada segundo, pega os ovos que a Chocadeira atira pelo quintal, choca Trecos que rendem
moedas no seu ninho e sai no soco com quem tenta roubar (e rouba dos outros).

## De onde vem cada pedaço (gênero, não cópia)
| Jogo de referência | O que entra | Como fica aqui |
|---|---|---|
| +1 Nível de Assassino | crescer sozinho com "+1" na tela | Força +1 por segundo, números pulando do corpo |
| Corredor de Hiper | cada passo deixa mais rápido | Pique: andar enche a velocidade, rastro mais forte |
| MMA Ragdoll / Ragdoll Técnico | pancada com corpo mole | soco joga o outro longe, corpo mole, voo proporcional à diferença de Força |
| Roube um ovo | base própria e roubo | ninho com vagas; pegar ovo/Treco de outro ninho e levar ao seu |
| Jogo de Lulas X | rodada de eliminação | Ringue abre de tempos em tempos: quem cai do ringue sai, o último ganha ovo raro |
| Arena de Revólveres | missões com prêmio na tela | quadro de 3 missões que trocam |
| Blox Fruits | raridade e poder | Trecos comuns até míticos, cada um com cara e renda própria |
| Brookhaven / clãs | lugar para ficar e mostrar | ninho com placa do dono, ninho dourado VIP, ranking |

## Identidade (o que não é genérico)
- Cenário: **o Quintal da Dona Chica**, um quintal brasileiro que flutua: varal com roupa, bandeirinhas,
  caixa-d'água azul, mangueira, muro de chapisco com caco de azulejo, laje com cadeira de praia.
- **A Chocadeira**: uma geladeira antiga turquesa transformada em chocadeira, com cúpula de vidro, termômetro de
  ponteiro e um canhão de lata em cima que dispara ovos pelo quintal com um "PUF".
- **Trecos**: coisas do dia a dia brasileiro que nasceram de ovo e ganharam olhos. Ex.: Chinelo Voador, Coxinha
  Brava, Pão de Queijo, Orelhão, Ventilador de Teto, Panela de Pressão, Fusquinha, Capivara de Óculos,
  Galinha de Botina, Tucano DJ, Saci de Pijama, Boto de Boné, Mula de Chinelo (nomes próprios, nada de marca).
- **Gambás ladrões**: de máscara e saco nas costas, entram nos ninhos para roubar. Dão o que fazer quando o
  servidor está vazio.
- Cores: céu forte, verde-grama vivo, turquesa da Chocadeira, laranja-telha, amarelo-ovo. Sol das 14h.

## Números iniciais (ajustar em `src/shared/Config.luau`)
- Força: +1/s × multiplicadores. Soco em gambá ou saco de pancada: +2.
- Pique: +1 a cada 4 studs andados; velocidade = 16 + mín(Pique/60, 26).
- Soco: alcance 7, recarga 0,45 s. Voo = base × diferença de Força (limitado). Corpo mole 1,2 a 2,6 s.
  Quem leva soco carregando algo solta.
- Ovos: a Chocadeira atira 1 a cada 3–5 s, no máximo 14 no chão; somem em 60 s.
  Raridade: Comum 60, Raro 25, Épico 10, Lendário 4, Mítico 1.
- Ninho: 4 vagas (+1 por renascer até 8; VIP +2). Chocar: 15/30/45/70/90 s por raridade.
- Renda do Treco por segundo: comum 1–3, raro 6–10, épico 25–40, lendário 100–150, mítico 400–600.
- Cadeado do ninho: fecha 35 s, recarga 90 s.
- Renascer: custa 5.000 × 3^n moedas; zera moedas e Força; +0,5× nos multiplicadores e +1 vaga.
- Ringue: a cada 5 min, 60 s. Último de pé (ou quem sobrar) ganha Ovo Lendário.

## Dinheiro (proposta; criar no Creator Hub só com autorização)
Passes: Luva de Ouro (Força ×2), Tênis Turbo (Pique ×2), Ninho VIP (+2 vagas, ninho dourado),
Cadeado Reforçado (fecha 70 s). Produtos: Ovo Lendário, Chuva de Ovos (para o servidor todo), Cadeado Já.

## Ordem de construção
1. Núcleo: quintal, ninhos, Chocadeira, ovos, chocar, renda, cofrinho, Força/Pique, soco com corpo mole,
   roubo, gambás, perfil salvo.
2. Ringue, missões, renascer, loja, passes.
3. Visual dos Trecos e do quintal, sons, fotos, revisão, publicar.
