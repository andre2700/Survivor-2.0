# VEILFALL — O Último Santuário

> **Direção artística preferida (16/12/2026): cartoon 3D premium.** Antes de criar novos assets, consulte o [guia visual e as referências](docs/arte/DIRECAO_ARTISTICA.md) e as [instruções de continuidade para o Claude](CLAUDE.md). O benchmark 0.4 foi testado no iPhone; a arte definitiva ainda está em produção.

## Demonstração técnica 0.1 | Godot 4.8

### Testar pelo iPhone
A compilação Web é publicada pelo workflow **Web / GitHub Pages** em GitHub Actions. Acesse https://andre2700.github.io/Survivor-2.0/ após uma publicação bem-sucedida. O renderizador Compatibility e a exportação sem multithreading foram escolhidos para Safari. O funcionamento no iPhone precisa ser confirmado no aparelho.

Um projeto original de survival ARPG 3D estilizado, criado do zero. O Survivor anterior foi utilizado somente como referência de gênero e design; nenhum de seus scripts ou sprites foi copiado e o repositório original não foi modificado.

### Como executar no Windows, Linux ou macOS
1. Instale o **Godot Engine 4.8** (edição Standard, sem .NET): https://godotengine.org/download/
2. Extraia todo o arquivo ZIP para uma pasta comum.
3. No Project Manager do Godot, clique em **Importar** e selecione `Veilfall_Demo/project.godot` da pasta extraída.
4. Abra o projeto, aguarde a primeira importação de fontes e sons e pressione **F6** com a cena principal aberta, ou **F5** para iniciar o jogo.
5. Na tela de arsenal, toque/clique em cada item para trocar o equipamento. São 27 combinações de três armaduras, três armas e três acessórios. Clique em **Entrar no Santuário**.

### Controles
- **WASD / setas**: mover o herói, ou pressione e arraste o cursor/toque na tela em uma direção.
- **Espaço** ou botão **Esquiva**: movimento rápido e proteção breve.
- **Esc**: pausa/continuar.
- **1 / 2 / 3**: escolher uma bênção na tela de ascensão, ou clique/toque.
- Ataque automático. Colete cristais de experiência e orbes de cura.
- Após 110 segundos surge o Devorador do Véu. Derrote-o antes de 180 segundos.

### Conteúdo
- 1 herói modular 3D com três armaduras, espada, machado e cajado, duas capas e asas.
- Equipamento visual independente com parâmetros de combate de demonstração.
- Animações contínuas de corrida, ataque, idle, capa e asas geradas por transformações articuladas.
- Uma arena de ruínas e floresta fantástica, três arquétipos de inimigo e um chefe.
- Progressão durante a partida, seis bênçãos possíveis, dano, esquiva, coleta, cura, três ataques exclusivos, pulso de energia e efeitos.
- Menu/arsenal, HUD, seleção de bênção, pausa, vitória e derrota em português; layout retrato com controles de teclado e toque.
- Sons e ambiente sonoro sintetizados originalmente.
- Reuso de malhas e materiais, pool de inimigos por arquétipo, vizinhança por grade espacial, limites de inimigos/projéteis/efeitos/pickups, renderizador Compatibility.

### Estrutura
- `project.godot` — configurações e cena principal.
- `main.tscn` — ponto de entrada.
- `game.gd` — ciclo, combate, progressão, entradas e testes.
- `hero.gd` — personagem e encaixes modulares.
- `enemy.gd` — três inimigos, chefe e animações.
- `arena.gd` — cenário, shader de terreno e obstáculos.
- `art.gd` — malhas, materiais, construção de objetos 3D.
- `ui.gd` — telas e HUD responsivo em proporção retrato.
- `audio/` — áudio original.
- `fonts/` — Inter e Playfair Display e seus avisos de licença OFL.

### Verificação e limitações
- A importação e os testes automatizados foram executados no Godot 4.8 em modo headless.
- Teste de integração: combinação de equipamento, ataque/dano, coleta, evolução, vitória após derrotar chefe, retorno ao menu.
- Simulação de balanceamento: cajado + asas, escolhas programadas e movimentação automática, vitória em aproximadamente 117,8 s, 524 abates e nível 14, seed controlada. Não equivale a um teste humano.
- Execute `godot --headless --path . -- --self-test` ou `godot --headless --path . -- --balance-test` na pasta do projeto para repetir. Use o caminho do seu executável local do Godot no Windows.
- Neste ambiente não há display gráfico funcional nem GPU móvel; a renderização em tempo real, FPS, interface no dispositivo e sensação de controle ainda não foram validadas. As prévias PNG foram renderizadas no Blender com os modelos exportados do próprio jogo, e **não são capturas do gameplay**; luz/material de chão foram aproximados para a visualização.
- Os personagens são modelos procedurais estilizados de demonstração, com juntas rígidas articuladas por hierarquia de Node3D, não uma malha final esculpida com skinning. A próxima etapa deve refinar silhueta, alta qualidade de materiais/texturas, rigging deformável e animações de produção.
- Este ZIP não inclui APK, executável Windows ou instalador: são necessários templates de exportação do Godot e, para Android, SDK/JDK/configuração de assinatura. O projeto pode ser aberto e jogado no próprio Godot sem exportar.
- Não há monetização, salvamento persistente nem conexão de rede nesta versão inicial.

### Direção para a próxima iteração
1. Validar a aparência e a fluidez da demo no seu PC e celular.
2. Aprovar identidade artística com uma prancha de personagem de nível final.
3. Refazer o herói com geometria mais refinada, malha esquelética e acessórios compatíveis.
4. Instrumentar FPS/memória e definir um orçamento real com testes em celulares.
5. Evoluir HUD, feedback de combate, telegráficos, balanceamento, arte e conteúdo.

## 0.2 — teste de direção de arte 3D
- Herói redesenhado com couraça esculpida em malha, visor, ornamentos, armas distintas e capa ondulada; cotovelos e joelhos articulados.
- Três famílias de criaturas redesenhadas e chefe com silhuetas diferentes; Thornback, Hollow e cavaleiro corrompido.
- Arena com textura original de laje gerada por imagem, detalhes de ruínas e brasas, novos shaders de efeitos translúcidos, números de dano e impacto.
- Malhas opacas agrupadas por material e peças de animação, geometria reutilizada por família de inimigo; ajustes de câmera e interface mobile.
- A imagem de textura é gerada por IA e não é um modelo 3D. Os modelos, animações e FX são autorais e construídos no Godot; esta versão continua sendo uma demonstração, não um jogo final.

## 0.3 — prova de conceito de personagem com IA 3D
- O Guardião novo usa uma malha real esculpida por reconstrução de uma referência original criada no ChatGPT. O modelo de origem foi gerado por Tripo AI (H2.5, plano gratuito), com 276.802 triângulos. A versão no jogo foi otimizada no Blender para 20.000 triângulos (redução de 92,8%), com um material PBR e mapas de cor, normal e rugosidade/metálico de 2048 × 2048 pixels.
- Modelo rigado e animado no Blender, com 19 ossos, skinning e três clipes de teste (Idle, Run e Strike). Acessórios do protótipo anterior presos ao esqueleto do novo modelo; armas e acessórios continuam intercambiáveis. As três opções de armadura nesta malha alteram a cor, **não** separam placas. A separação futura requer malhas independentes para cada peça.
- No arsenal, use **NOVO MODELO • COMPARAR** para alternar entre o modelo novo e o anterior. O combate, arena, inimigos, regras e progressão continuam iguais para permitir comparação visual.
- O modelo de origem pertence à Tripo AI nos termos do plano gratuito; atribuição: **Tripo AI**, https://www.tripo3d.ai/. Esta é uma demonstração técnica; para um lançamento profissional, revisar os direitos de uso e obter modelos com licença apropriada. Não foi feita publicação no Creator Hub da Tripo.
- Importação no Godot 4.8 e teste automatizado de integração executados. O aspecto dos modelos foi avaliado em renderizações Blender. Teste real de renderização, performance e sensação das animações no iPhone continua pendente; a movimentação e as poses são experimentais e ainda precisam de refinamento artístico.

## 0.4 — benchmark de hordas 3D
- No menu, **TESTE DE HORDA • ATÉ 2.000** abre uma cena independente. O arsenal e a demo 0.3 continuam disponíveis.
- Cinco cargas fixas (100, 250, 500, 1.000 e 2.000 inimigos ativos), teste automático de 75 s (3 s de aquecimento e 12 s de medição por carga), ou seleção manual. O herói segue uma rota automática; arraste na arena ou use WASD para controlar. A opção COMBATE permite repetir uma carga sem ataques.
- O HUD exibe FPS atual, P95 do tempo de frame, inimigos ativos, instâncias submetidas à renderização, projéteis, partículas e abates. O resultado exibe FPS médio, P95 e FPS equivalente ao percentil 99 de tempo de frame (indicador de 1% baixo). Tempo de frame medido com relógio monotônico; pausas acima de 2 s não são incluídas.
- Reutilização do Guardião Tripo AI por meio de malhas decimadas com UV (1.200 triângulos perto / 320 longe) e textura de cor compartilhada. São substitutos de inimigos, não personagens finais. Animação aproximada em shader, sem esqueletos individuais; cada unidade tem posição, orientação, vida, dano recebido e respawn independentes. Heroi permanece rigado. Colisão por grade espacial com busca limitada; pool de 144 projéteis, 600 fragmentos e 14 anéis. Instancing com MultiMesh; descarte por margem de câmera e LOD por distância do herói. Horda sem sombras individuais. A densidade e a qualidade gráfica do jogo completo ainda precisam ser validadas.
- O teste de integração headless atingiu as cinco cargas, confirmou os LODs e verificou acertos, abates/efeitos e integridade dos buffers. Não é um benchmark de FPS: esse dado depende do dispositivo e do navegador. Faça o teste real no iPhone, preferencialmente sem outros apps em primeiro plano.
- Modelo original atribuído a Tripo AI, https://www.tripo3d.ai/; nenhuma geração paga adicional foi utilizada.
