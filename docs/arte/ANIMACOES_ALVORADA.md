# Aventureiro da Alvorada — lote de animações v1

Modelo-base Tripo aprovado por André, otimizado a 20.000 triângulos, rig de 25 ossos e mapas PBR 2K. O arquivo game-ready é `assets/Alvorada_Mobile.glb`.

## Fonte e licença

Quaternius Universal Animation Library — Standard, CC0 1.0.
https://quaternius.com/packs/universalanimationlibrary.html

Transferência das rotações dos ossos considerando a pose de repouso, adaptação das proporções de quadril, animações in-place; sem novas gerações Tripo.

| Clipe Godot | Clipe fonte | Uso |
|---|---|---|
| Idle | Idle_Loop | Repouso |
| Run | Jog_Fwd_Loop | Corrida aprovada |
| Strike | Sword_Attack | Ataque experimental, 0,46 s no jogo |
| Dash | Roll | Esquiva visual, 0,50 s |
| Hit | Hit_Chest | Dano, 0,29 s |
| Death | Death01 | Queda, 1,55 s |

Reproduzir com Blender 4.3.2:
`blender -b -t 6 --python docs/arte/referencias/heroi-alvorada/pipeline/retarget_quaternius.py -- VEILFALL_Aventureiro_Alvorada_Rig.blend UAL.glb pasta_de_saida`

O .blend de origem é checkpoint privado; UAL.glb é o arquivo Godot do pacote Standard. Não versionar originais pesados no repositório. A animação de ataque ainda precisa de variações específicas para machado e cajado; as armas/capas/escudo anteriores são provisórios, montados nos ossos do novo corpo. As regras de dano, deslocamento e cooldown não foram alteradas. O seletor do menu preserva Guardião anterior e modelo procedural para comparação.

Validação local Godot 4.8: self-test e horde benchmark self-test PASS; inspeção de poses renderizadas dos seis clipes. FPS real no celular e encaixes em movimento ainda precisam de validação visual na demo.

## Correção após teste de André — encaixes modulares

O clipe Strike (Quaternius) movimenta o osso Hand_L do rig Alvorada no golpe principal: em 0,767 s a mão Hand_L está à frente da Hand_R por 0,52 unidade. Os rótulos dos ossos do Alvorada seguem a convenção espacial do protótipo, não os lados anatômicos. WeaponSocket agora acompanha Hand_L; ShieldSocket acompanha Forearm_R; BackSocket acompanha Chest. O Guardião anterior mantém Hand_R/Forearm_L. Os três sockets têm um nó Mount com transform e escala locais para futuros modelos de equipamento; não é necessário alterar ou reexportar o GLB do corpo. Durante a esquiva o ataque automático não força a rotação visual. Nenhum crédito Tripo consumido.
