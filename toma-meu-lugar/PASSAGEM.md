# Passagem — Toma Meu Lugar (nome provisório)

Jogo para Roblox, feito para jogar no celular. Etapa 2 de 6 (primeira prova). Versão 2, com o tema "Show de TV sinistro".

## O que existe
- Experiência privada no Roblox: universo 10773597787, lugar 137970458750917.
- Código em `jogo/` (Rojo + Luau estrito): `src/server` (servidor), `src/client` (celular), `src/shared` (comum aos dois).
- Regra central: quem cai vira **Eco** e controla as armadilhas da Cabine dos Ecos. Se a armadilha dele derrubar
  alguém em até 4 s, o Eco toma o lugar da vítima na pista. Bots completam até 6 corredores.
- O estúdio: percurso em 8 quadros, do ESCADARIA PASTEL até A ROLETA. Tem plateia de manequins que vira a cabeça
  para você e o apresentador TELÃO, uma TV num trilho do teto que muda de cara. A cortina abre na largada.
  Os concorrentes usam crachá numerado.
- A interface imita uma transmissão: placar AO VIVO, crachá, tarjas, CAMARIM (a loja, com espelho) e Carta do Dia.
  A moeda se chama **Aplausos**; no código o campo ainda é `faiscas`, para não perder o que já foi salvo.
- Músicas e sons vêm só de fontes liberadas no Roblox (conta Roblox, APM e ProSoundEffects). A lista está em `jogo/docs/creditos.md`.
- O Passe VIP e os pacotes em Robux têm IDs em 0, então a loja mostra "EM BREVE".

## Como conferir
- Tipos: `luau-lsp analyze` com zero erros.
- Regras no servidor (Luau Execution, versão 23) passaram: largada, chegada, atalho e velocidade impossível não
  contam, queda e as 5 armadilhas acertando.
- Fotos: o renderizador local (three.js) desenha a cena e as 8 telas exportadas do próprio Roblox. As telas foram
  conferidas e corrigidas (textos que vazavam, sobreposições).
- Limite: a sessão de teste não simula física nem a tela de um jogador. Andar, câmera e som só se confirmam
  jogando de verdade.
- Revisão independente (roblox-reviewer) feita. Corrigido: botão de música, armadilha que podia travar,
  parede invisível na 1ª rodada, custo por quadro das animações e avatar R6. Em aberto: as claquetes se
  movem pelo servidor e podem parecer aos trancos no celular. Se incomodar, passar a animação para o cliente.

## Publicar uma versão
`rojo build -o build/jogo.rbxlx`, depois um POST em
`apis.roblox.com/universes/v1/{universo}/places/{lugar}/versions?versionType=Published`.
A chave fica guardada no ambiente e nunca vai para arquivo nem para o chat.

## Próximo passo
1. v24 (feito): plateia elimina; armadilhas sem Eco sorteiam ritmo, aviso e fintas. Falta da crítica da v2:
   percurso maior e com curvas, plateia e bonecos melhores, aura de velocidade, escorregador, vantagens.
2. Corrigir o resto. Depois, com autorização, criar o Passe e os pacotes no Creator Hub e pôr os IDs em `src/shared/Catalog.luau`.
3. Escolher o nome final e o ícone. Abrir ao público só com autorização.
