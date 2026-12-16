# VEILFALL — Especificação do herói modular (marco 0.5)

**Revisão 01 • 16/12/2026**

Objetivo: provar, antes de produzir assets em escala, que um **cavaleiro 3D cartoon** (estilo de [DIRECAO_ARTISTICA.md](DIRECAO_ARTISTICA.md)) funciona dentro do Godot com **peças de equipamento trocáveis**, animado, na câmera real do jogo e a 60 FPS no iPhone.

Decisões do André (16/12/2026): o herói é um cavaleiro; não precisa copiar o da prancha 01, só seguir o estilo. Geração 3D pela **Tripo** via API, com créditos gastos só com aprovação. Animações escolhidas pelo Claude.

## 1. O que a prova precisa entregar

- 1 corpo-base (cavaleiro sem armadura, com roupa simples por baixo).
- **Conjunto A — inicial:** couro e ferro, peças simples.
- **Conjunto B — lendário:** placas ornamentadas douradas, capa longa, asas opcionais.
- Cada peça equipável sozinha, misturando A e B.
- 1 espada, 1 escudo (2 versões cada: A e B).
- Animações: parado, correr, 2 ataques, esquiva, dano, morte, vitória.
- Capa e asas com balanço físico.
- Cena **Provador** + teste na arena com inimigos do benchmark.

## 2. Encaixes (slots)

| Slot | Tipo | Esconde no corpo |
|---|---|---|
| Cabeça / capacete | rígido no osso `Head` (ou deformável, se cobrir o pescoço) | cabelo (opcional: cabeça inteira) |
| Peitoral | deformável (pesos do corpo) | tronco |
| Ombreiras | rígido nos ossos `UpperArm_L/R` | — |
| Luvas / braçadeiras | deformável | mãos, antebraços |
| Calças + botas | deformável | pernas, pés |
| Arma principal | rígido no osso `Hand_R` | — |
| Escudo / secundária | rígido no osso `LowerArm_L` ou `Hand_L` | — |
| Costas (capa / asas) | ossos próprios com física (`SpringBoneSimulator3D`) presos em `Chest` | — |

- **Peças deformáveis** recebem os pesos do corpo por transferência no Blender, assim dobram junto nas articulações.
- **Peças rígidas** ficam em `BoneAttachment3D`.
- O corpo-base é dividido em regiões (cabeça, cabelo, tronco, braços, mãos, pernas, pés); a região coberta é **escondida**, eliminando pele atravessando a armadura e economizando triângulos.

## 3. Esqueleto e animações

- Esqueleto humanoide padrão, compatível com o perfil `SkeletonProfileHumanoid` do Godot (retargeting).
- Animações: **Universal Animation Library do Quaternius (CC0)**, retargetadas para o esqueleto do herói. A mesma base serve a todos os humanoides (goblins, cavaleiros, esqueletos).
- Ataques específicos de arma podem ser ajustados no Blender.
- Pose de referência: A-pose (braços a ~45°), escala 1 unidade = 1 m, herói com ~1,8 m.

## 4. Orçamento mobile (herói completo)

| Item | Limite |
|---|---|
| Triângulos | 20–25 mil com tudo equipado |
| Texturas | até 1024 px por peça (cor; normal só se melhorar de verdade), compressão ETC2/ASTC |
| Materiais / draw calls | ~1 por peça, ~10 no total |
| Ossos | ≤ 60 (corpo) + ossos de capa/asas |

Renderizador Compatibility (Safari). Parte do acabamento premium vem de textura pintada e de shader próprio (luz de contorno e gradiente), não de efeitos de pós-processamento.

## 5. Fluxo de produção

1. **Conceito** de cada peça (imagem de frente/lado/costas, fundo neutro), com os prompts de DIRECAO_ARTISTICA.md §6.
2. **Tripo** (API): imagem → modelo 3D; checagem gratuita de rig antes de gastar créditos.
3. **Blender** (por script, no ambiente do Claude): reduzir triângulos, corrigir escala/orientação, rig no esqueleto padrão, transferir pesos, separar regiões do corpo, exportar glTF.
4. **Godot**: importar, montar slots, animações, física da capa.
5. **Verificação automática**: capturas reais do Godot (8 ângulos × poses) e teste de atravessamento de peças em todas as combinações e quadros de animação.
6. **iPhone**: André testa pela versão web.

## 6. Critérios de aprovação

- O cavaleiro tem a aparência cartoon premium do guia (sem low-poly grosseiro, sem chibi, sem plástico).
- Conjunto A e B são distinguíveis **na câmera do jogo**, pela forma e não só pela cor.
- Nenhuma peça atravessa o corpo em nenhuma animação.
- Trocar uma peça é instantâneo.
- 60 FPS com o herói completo + 150 inimigos do benchmark no iPhone.
- O teste automático (`--self-test`) e o benchmark continuam passando.

## 7. Riscos conhecidos

- Geradores 3D tendem a fundir peças, gerar malha bagunçada e "pintar" sombra na textura. Encaixar armadura gerada num corpo gerado é a parte mais difícil — é justamente o que este marco testa.
- Se a qualidade não for alcançada, alternativa: artista 3D para o corpo-base e um conjunto; a IA produz o restante.
