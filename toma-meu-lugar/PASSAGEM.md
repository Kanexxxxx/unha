# Passagem — Toma Meu Lugar (nome provisório)

Tipo: jogo para Roblox, feito para jogar no celular. Etapa 2 de 6 (primeira prova), versão completa.

## O que existe
- Experiência privada no Roblox: universo 10773597787, lugar 137970458750917 (na conta Roblox da pessoa).
- Código em `jogo/` (Rojo + Luau estrito). O servidor fica em `src/server`, o celular em `src/client`
  e o que é comum aos dois em `src/shared`.
- Regra central: quem cai vira **Eco** e controla as armadilhas. Se a armadilha dele derrubar alguém em até 4 s,
  o Eco volta para a pista no ponto de retorno da vítima, e a vítima vira Eco.
- Bots completam até 6 corredores. 5 armadilhas: pêndulos, ladrilhos, vento, pistões e varredor.
- Progresso salvo com trava de sessão. Faíscas, nível, prêmio diário de 7 dias, loja de rastros e cores de Eco,
  ranking no saguão, Passe e pacotes em Robux (os IDs ainda estão em 0, então a loja mostra "EM BREVE").

## Como conferir
- Tipos: `luau-lsp analyze` com zero erros.
- Servidor: teste por Luau Execution (Open Cloud) na versão 6. A rodada completa passou, e também chegada,
  atalho e velocidade impossível que não contam, queda e as 5 armadilhas acertando.
- Cliente: revisão independente (roblox-reviewer) feita; achados de trava de salvamento, câmera e vento corrigidos.
- Limite: a sessão de teste do Roblox não simula física nem abre a tela de um jogador. O andar dos bots e a
  interface só se confirmam jogando de verdade.

## Publicar uma versão
`rojo build -o build/jogo.rbxlx`, depois um POST em
`apis.roblox.com/universes/v1/{universo}/places/{lugar}/versions?versionType=Published`.
A chave fica guardada no ambiente e nunca vai para arquivo nem para o chat.

## Próximo passo
1. A pessoa joga no celular e conta o que travou ou cansou.
2. Corrigir isso. Depois criar o Passe e os pacotes no Creator Hub (com autorização) e colocar os IDs em
   `src/shared/Catalog.luau`.
3. Escolher o nome final e o ícone. Abrir para o público só com autorização.
