# Créditos e origem dos recursos

## Sons e músicas

Todos vêm da Creator Store e têm uso livre em experiências do Roblox. Há três origens:

- a própria conta **Roblox** (criador "Roblox", id 1);
- **APMOfficial**, a biblioteca de música que o Roblox licenciou para os jogos da plataforma;
- **ProSoundEffects**, a biblioteca de efeitos que o Roblox licenciou da mesma forma.

A origem foi conferida na busca da Creator Store (`toolbox-service/v1/marketplace/Audio`, com
`includeOnlyVerifiedCreators=true`) e nos detalhes de cada item. Todos os IDs carregaram dentro do próprio Roblox,
num teste da versão 20. A lista usada pelo código fica em `src/shared/Sounds.luau`.

| Uso no jogo | Nome na Creator Store | Criador | ID |
|---|---|---|---|
| música do saguão | Game Show | APMOfficial | 1842174239 |
| música da corrida | Double Time Clock | APMOfficial | 1839998100 |
| música da Cabine dos Ecos | Suspense Bed Drones and Synths | APMOfficial | 1839997418 |
| você chegou | Correct Answer 1 | APMOfficial | 1839997916 |
| você caiu | Wrong Answer 3 | APMOfficial | 1839997989 |
| antes do pódio | Roll Reveal | APMOfficial | 1839997904 |
| largada ("VALENDO") | Organ Fanfare | APMOfficial | 1839997889 |
| fim do programa | Game Show End | APMOfficial | 1845411909 |
| últimos 10 segundos | Time Is Running Tension Bed (sting) | APMOfficial | 1839997767 |
| (reserva) campainha | Laser Buzzer | APMOfficial | 1839997944 |
| aplausos da plateia | Applause Tight 4 | ProSoundEffects | 9113138035 |
| plateia rindo de quem cai | Crowd Laugh Reverberant Interior 1 | ProSoundEffects | 9114011832 |
| clique | Roblox_UI_Bright_Click | Roblox | 15675059323 |
| passar o dedo | RBLX UI Hover 01 | Roblox | 10066931761 |
| abrir janela | Roblox_UI_Whoosh_02 | Roblox | 15675028888 |
| fechar janela | Roblox_UI_Whoosh_04 | Roblox | 15675012262 |
| compra | RBLX UI Purchase | Roblox | 10066947742 |
| prêmio | Roblox_UI_Cute_Pop | Roblox | 15675055424 |
| moeda | CoinTransfer_01 | Roblox | 127645268874265 |
| lugar tomado e nível | Roblox_UI_Tonal_Stinger | Roblox | 15675043410 |
| contagem | electronicpingshort.wav | Roblox | 12221990 |
| pódio (1º lugar) | victory.wav | Roblox | 12222253 |
| aviso de armadilha | Pinball_Startup_Mechanical_01 | Roblox | 16480551414 |
| pêndulo | Rocket whoosh 01 | Roblox | 12222095 |
| golpe | hit.wav | Roblox | 12222046 |
| estouro | Cannon_Explode | Roblox | 3149249837 |
| ladrilho quebrando | glassbreak.wav | Roblox | 12222005 |
| vento | Roblox_UI_Loop_Air_Whooshes | Roblox | 15675021174 |
| claquete | Pinball_Bumper_Mecanical_Air_02 | Roblox | 16480569302 |
| varredor | Pinball_Bumper_Full_01 | Roblox | 16480574637 |
| troca de lugar | UFO Beam | Roblox | 162670130 |
| mola | Short spring sound | Roblox | 12222124 |
| aviso curto | Roblox_UI_Indicator | Roblox | 15675085146 |

## Visual

Não há imagens, modelos nem texturas de terceiros. O estúdio de TV, o apresentador TELÃO, a plateia de manequins,
a interface e os efeitos são feitos no código. Usam só peças, materiais, fontes e partículas que já vêm no Roblox:
as fontes FredokaOne, Gotham e PermanentMarker e a textura de partícula `sparkles_main`.
