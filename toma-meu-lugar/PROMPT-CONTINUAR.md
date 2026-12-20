# Prompt para outra IA continuar o SOCO NO NINHO

> Copie tudo abaixo da linha e cole como primeira mensagem para a IA que vai continuar.
> Funciona melhor numa IA que tenha terminal e acesso ao repositório (Claude Code, Codex, Gemini CLI, Cursor…).
> Se a IA só tiver chat, ela ainda consegue ler os arquivos pelo link do GitHub, mas não consegue publicar nem testar.

---

Você vai continuar um jogo de Roblox que já está bem adiantado. Leia este texto inteiro antes de agir.

## 1. Quem é a pessoa e como falar com ela

- A pessoa fala português do Brasil e usa **só o iPhone**. Ela não programa e não joga muito Roblox.
  Não cite comandos que ela teria de rodar. Ela não tem terminal.
- Ela pediu, com estas palavras: **"Não me pergunte nada porque eu não vou saber responder."**
  Então decida sozinho o que é técnico e de estilo, e conte em uma ou duas frases o que decidiu.
  Só pergunte antes do que exige autorização (veja a seção 7).
- Ela pediu qualidade acima de pressa: *"Tudo isso eu quero bem complexo mesmo, bem detalhado… Cada etapa
  que você fizer tem que ser bem feita. Não quero nada genérico."* Ela aceita que leve muitas horas.
- Ela odeia coisa genérica. Antes de entregar qualquer parte, pergunte-se: "daria para colar isto em outro jogo
  sem ninguém notar?" Se sim, refaça a partir da identidade do jogo (seção 3).
- Mande atualizações curtas, em português simples, **com fotos** do que mudou. Diga a etapa: hoje é
  **"etapa 2 de 6"** (primeira prova). Sem jargão (nada de "deploy", "pipeline", "MVP" sem explicar).
- Siga as regras do repositório: `toma-meu-lugar/AGENTS.md` e `toma-meu-lugar/CLAUDE.md` (se o assunto for
  conversa com a pessoa, as regras de lá valem; a regra de "uma pergunta por vez" continua valendo quando
  for preciso perguntar algo).

## 2. Onde está tudo

- Repositório: `Kanexxxxx/unha`, branch de trabalho **`claude/epic-feynman-4vycsh`**. Faça commit e push
  só nesse branch. Não abra pull request sem a pessoa pedir.
- Pasta do jogo: `toma-meu-lugar/jogo/` (projeto Rojo). Leia primeiro:
  1. `toma-meu-lugar/PASSAGEM.md` — resumo de onde parou;
  2. `toma-meu-lugar/jogo/docs/projeto.md` — a ideia, as regras e de qual gênero vem cada pedaço;
  3. `toma-meu-lugar/jogo/docs/fotos/` — fotos reais do estado atual (placar, palavras de soco, alarme,
     cartões nos ninhos, ovos, loja, revelação do Treco, facho do ovo lendário).
- O jogo anterior ("Toma Meu Lugar") está guardado em `toma-meu-lugar/arquivo/toma-meu-lugar-v24/`.
  **Não mexa nele.**
- Experiência no Roblox (privada): universo **10773597787**, lugar **137970458750917**. Última versão
  publicada: **35**. **Nunca** toque nos universos 10773596275 nem 4069551874.

## 3. O jogo (identidade — não perca isto)

**SOCO NO NINHO**, no **Quintal da Dona Chica**: um quintal brasileiro que flutua no céu (varal, bandeirinhas,
caixa-d'água azul, mangueira, laje com cadeira de praia, horta, espantalho).
- No meio fica **a Chocadeira**: uma geladeira antiga turquesa com um canhão de lata que atira ovos pelo quintal.
- Você **pega um ovo** e leva ao **seu ninho**. Lá ele **choca um Treco**: objetos do dia a dia brasileiro que
  ganharam olhos (Coxinha, Chinelo, Ventilador, Saci, Tucano DJ…). São 16 Trecos em 5 raridades:
  comum, raro, épico, lendário e mítico. Cada um rende moedas no **cofrinho** do ninho.
- **Força** cresce +1/s (com multiplicador). **Pique** é velocidade e cresce andando.
- **Soco**: joga o outro longe com o corpo mole. O voo depende da diferença de Força e da luva. O 3º soco
  seguido, dentro de 1,1 s, é o **Cruzado**, que voa mais. Quem leva soco solta o que carregava.
- Dá para **roubar** de ninho destrancado, **trancar** o próprio ninho e **vender** Treco.
  **Gambás ladrões** sobem pela borda da ilha para levar ovos. Também há renascer, missões, presente do dia,
  loja (luvas e tênis) e álbum.
- Estilo visual da interface: **"adesivo em papel de caderno"**: papel creme, contorno roxo-noite (nunca preto
  puro), sombra dura, leve inclinação, fita adesiva.
  Fontes: FredokaOne (títulos), Bangers (palavras de quadrinho), Gotham (texto), PermanentMarker (escrita à mão).
  Paleta em `src/shared/Config.luau` (`Config.Colors`).
- Música própria: **"Forró do Quintal"**, um baião a 112 BPM tocado nota a nota com sons liberados do Roblox.
  Fica em `src/client/Controllers/Music.luau` e tem camadas calma e de ação.
- Os textos do jogo são em português, com o humor da Dona Chica (ex.: "LADRÃO NO SEU NINHO!", bilhete da Dona Chica).

## 4. Arquitetura (Luau estrito, `--!strict` em todo arquivo)

- `src/shared/`: Config, Trecos, Catalog, Missions, Types (ProfileView), Formula, Net (lista de remotes),
  Signal, Levels, Sounds.
- `src/server/init.server.luau` é a única Script. Os sistemas ficam em `src/server/Systems/` e fazem
  `init()` e depois `start()`:
  - PlayerData (salvamento com sessão), Economy, Monetization, World, Nests, Combat, Thieves e Body
    (luvas, tênis e amostragem de velocidade);
  - `src/server/World/` (Kit, Yard, Chocadeira, NestModel, TrecoModels) monta o cenário em código;
  - `src/server/Lib/` tem Ragdoll e Util (`Util.allow` faz o limite de chamadas por jogador).
- `src/client/init.client.luau` é a única LocalScript. Ela inicia os controladores nesta ordem:
  State, Audio, Music, Hud, Animate, Combat, Cards, Shop, Album, Daily, Tutorial, Fx.
  `src/client/Lib/` tem Ui (biblioteca do estilo adesivo) e Shake.
- Comunicação: o cliente só **pede** (Punch, Pick, Drop, Collect, Lock, Sell, Rebirth, BuyItem, EquipItem,
  ClaimDaily, TutorialDone, RequestProfile, JoinRing). O servidor decide e valida tudo: tipo, faixa, NaN,
  distância e limite por segundo.
  - O servidor responde com `Profile`, `Notify`, `Ragdoll` e `Fx`.
  - `Fx` manda para todos o tipo do efeito e os dados: launch, land, punch, hatch, alarm, pick, place, sell…
  - Alguns `Fx` vão só para um jogador: coins, force, mission, bought.
  - A lista completa está nos comentários de `Net.luau` e nos handlers de `Fx.luau`.
- Atributos que o cliente lê:
  - Ninhos `Ninho<i>` em `workspace.Quintal`: Owner, NestIndex, LockedUntil, LockReadyAt.
    Peças do ninho: Deck, PiggyBody (Stored, Income), LockButton, Bag.
  - Itens em `workspace.Itens`: Kind, Id, Rarity, State, Nest, Slot, HatchAt, HatchTotal.
  - Personagem: Carrying, Ragdolled, GraceUntil. Jogador: Speed.

## 5. O que já foi conferido (e o que não dá para conferir)

- Tipos sem nenhum erro (`luau-lsp analyze`, versão 1.71.0, com `globalTypes.d.luau` do Roblox).
- Regras do servidor rodadas no servidor real do Roblox pela Open Cloud **Luau Execution**.
- Fotos de cena 3D e de cada tela, exportadas do próprio Roblox e desenhadas por um renderizador local.
- Corrigido nesta última sessão:
  - o bilhete do tutorial nunca aparecia (o código mostrava a moldura errada);
  - o título "TAREFAS DO QUINTAL" vazava do papel;
  - a vinheta do alarme estava forte demais;
  - os ovos ficavam meio enterrados (agora têm uma base "Core");
  - quem soltava um ovo destruído continuava "carregando".
- **Limites do teste:** a sessão de teste não tem LocalPlayer, física, partículas nem ViewportFrame.
  Por isso os controladores do cliente têm proteções `RunService:IsClient()` e `Fx.testUserId`.
  Andar, câmera, som, toque na tela e o tamanho real das coisas no celular **só se confirmam jogando**.
  Diga isso com honestidade; não afirme que algo funciona sem ter visto.

## 6. Ferramentas de teste (em `toma-meu-lugar/jogo/ferramentas-teste/`)

1. **Instale os programas** em `ferramentas-teste/tools/`, uma pasta que o git ignora:
   - Rojo 7.4.4;
   - luau-lsp;
   - `globalTypes.d.luau` (o arquivo de tipos do Roblox que acompanha o luau-lsp).
2. **Confira os tipos:**
   `rojo sourcemap default.project.json -o sourcemap.json && luau-lsp analyze --definitions=globalTypes.d.luau --sourcemap=sourcemap.json src`
3. **Publique** com `rojo build -o build/jogo.rbxlx`, depois um POST do arquivo em
   `https://apis.roblox.com/universes/v1/10773597787/places/137970458750917/versions?versionType=Published`
   (`Content-Type: application/xml`).
   - **A chave da Open Cloud nunca vai para arquivo, commit nem chat.** Neste ambiente ela era colocada pelo
     proxy de rede; os scripts mandam `x-api-key: proxy-injected` só como marcador.
   - Se você não tiver a chave configurada como segredo do ambiente, peça à pessoa que a cadastre pela tela
     segura do seu ambiente. Nunca peça para colar no chat.
4. **Rode um teste no servidor:**
   `tests/run_luau.py <versão> <script.luau> 300s`.
   - O script de teste recebe antes o conteúdo de `tests/lib_export.luau`, que define `exportScene` e `guiRoot`.
   - `cycle.sh` publica, roda e grava a cena 3D em JSON.
   - `ui_cycle.sh` faz o mesmo para telas de interface e grava `render/ui_<nome>.json`.
   - A cena sai com luz de interior. Troque para a luz de dia:
     `{'indoor':False,'fog':['bfe3ff',400,1400],'sky':'8ccfff','sunColor':'fff1dc','sunPower':2.6,'sunPos':[-220,380,160]}`
5. **Tire as fotos:** `cd render && npm install`. Usa Playwright com Chromium.
   - Cena 3D: `node shoot.js cena.json '{"nome":[px,py,pz,olhaX,olhaY,olhaZ,fov]}' pastaSaida 1280 720`.
   - Tela: `node shootui.js ui_x.json saida.png "" 1`.
   - Exemplos de testes: `scene_cards.luau`, `scene_fx.luau`, `ui_soco.luau` e `ui_fx.luau`.
   - Truque já usado: no servidor, BillboardGui com tamanho em escala sai com tamanho zero. Para fotografar,
     mova o conteúdo para um SurfaceGui (veja `ui_fx.luau`).
6. **Sempre olhe a foto antes de dizer que ficou bom.** Compare com o estilo adesivo da seção 3. Ajuste o que
   vazar, se sobrepuser ou parecer genérico, e tire a foto de novo.

## 7. O que exige autorização da pessoa (pergunte antes, uma coisa por vez)

- Abrir o jogo ao público.
- Criar passes ou produtos em Robux. Os IDs em `src/shared/Catalog.luau` ficam em 0, e a loja mostra
  "em breve" até lá.
- Enviar imagens, sons ou modelos para o Roblox (upload de asset).
- Comprar algo, criar conta ou instalar programa fora da pasta do projeto.

Publicar nova versão **no lugar privado** já está autorizado.

**Nunca:**
- coloque chave, token, e-mail ou nome de conta da pessoa em arquivo ou commit (nos testes use "Ana_Lua" e "Beto");
- comite `.agente-local/`;
- use áudio fora das fontes liberadas no Roblox (conta Roblox, APMOfficial, ProSoundEffects), e registre
  cada som em `jogo/docs/creditos.md`;
- copie marca, personagem ou visual de jogo existente. Inspiração de gênero, sim; cópia, não.

## 8. O que fazer agora (em ordem)

**A. Ringue "Rei da Bacia".** Já existe `Config.Ring` (Every 300, JoinSeconds 15, FightSeconds 60,
MinFighters 2, Fill 6, FallY -30), o remote `JoinRing` e `World.ringPad` (no pátio). O ringue em si ainda não
existe. Desenho combinado:
- **Lugar:** uma **bacia de alumínio gigante** flutuando acima do quintal, perto da Chocadeira. O fundo é
  escorregadio de sabão (atrito baixo), com bolhas e uma barra de sabão enorme de enfeite. A borda é baixa,
  para quem levar soco voar por cima. Monte em código num `src/server/World/Bacia.luau`, usando o `Kit`.
- **Como entrar:** uma **cama elástica** no `ringPad`. Quem pisa nela durante a chamada é levado para dentro da
  bacia com um "BOING". O servidor teleporta com `PivotTo`; o cliente faz o efeito.
- **Rodada** (`src/server/Systems/Ring.luau`):
  - a cada 5 min abre a chamada de 15 s, depois a luta de 60 s;
  - quem cai abaixo da bacia está fora;
  - ganha o último que sobrar; se o tempo acabar, ganha quem derrubou mais, e no empate, quem tem mais Força.
  - Prêmio: moedas e Força pelo `Economy`, e uma **coroa de tampinha de garrafa** (atributo no jogador, que o
    `Body` desenha) até a próxima rodada.
  - No fim, quem ainda está na bacia volta ao pátio.
- **Bots:** quando faltar gente, entram **espantalhos** vivos (o quintal já tem espantalho), até `Fill`.
  - Use a mesma receita de corpo do gambá em `Thieves.build`, com chapéu de palha e roupa de espantalho.
  - IA simples: andar até o lutador mais perto e socar com intervalo, com voo moderado.
  - Põe na pasta `World.npcs` com atributo `Espantalho`. No `Combat`, um espantalho que leva soco chama
    `Ring.punched` em vez de `Thieves.punched`.
- **Estado para o cliente:** atributos em `ReplicatedStorage` (RingPhase, RingUntil, RingCount, RingKing).
  Novos `Fx`: ringCall, ringJump, ringOut ("FORA!"), ringWin.
- **Cliente:** um adesivo de cronômetro no topo:
  - antes da rodada: "REI DA BACIA em 0:42";
  - na chamada: "ENTRE NA BACIA! 12s", com seta para a cama elástica;
  - na luta: "NA BACIA: 5 · 0:38".
  - Faixa de vitória com confete e a música animando (`Music.excite`).
  - Sons de sino e de "boing" só de fontes liberadas.
- **Teste:** rode no servidor com bots: chamada → luta → alguém cai → vencedor → prêmio → volta ao pátio.
  Valide o remote (tipo, distância, limite por segundo).

**B. Ranking.** Um **quadro de recordes** no próprio quintal (um quadro-negro de madeira perto do pátio) com os
mais fortes do servidor e os reis da bacia. Missão nova "Vença 1 Rei da Bacia" em `src/shared/Missions.luau`.

**C. Enfeitar a ilha.** Hoje ela está plana e vazia demais. Acrescente morrinhos, ipês amarelos e roxos,
moitas, um laguinho com sapo. As touceiras de grama hoje parecem palitos escuros: deixe-as mais claras e cheias.
Cuide do desempenho: poucas peças, `CanCollide`/`CanQuery` desligados no enfeite.

**D. Créditos e revisão.**
- Confira se todo som de `src/shared/Sounds.luau` está em `jogo/docs/creditos.md`.
- Peça uma revisão independente do código: segurança dos remotes, salvamento, vazamento de conexões e tipos.
- Corrija o que for real.

**E. Fechar a etapa 2.**
- Publique no lugar privado.
- Tire as fotos finais e mande à pessoa com um resumo curto.
- Atualize `PASSAGEM.md` em até 40 linhas.
- Faça commit e push no branch.
- Depois ajude a pessoa na **etapa 3**: escolher alguém de fora para jogar e escrever com ela a mensagem do convite.

## 9. Jeito de trabalhar

- Um pedaço por vez, inteiro: código → tipos sem erro → teste no servidor → foto → olhar a foto → corrigir.
- Leia o arquivo antes de editar e preserve o que funciona. Não recrie do zero o que já existe.
- O servidor é a autoridade. O cliente só desenha e pede. Toda entrada do cliente é suspeita.
- Commits em português, explicando o porquê.
- Se algo não puder ser testado aqui, diga exatamente o quê e por quê.
