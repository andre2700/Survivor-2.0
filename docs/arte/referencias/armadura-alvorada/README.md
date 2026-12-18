# Traje da Alvorada — conceito para validação
Prancha produzida com geração de imagem integrada ao ChatGPT, referência do corpo 3D aprovado e da opção A do primeiro conceito de herói. Não é modelo 3D ou render do jogo.
- Estética: aço escuro estilizado, bronze envelhecido, couro marrom, tecido verde, símbolo de sol nascente.
- Peitoral e costas em uma peça vestível, par de ombreiras, braçadeiras, cinto/tabardo, perneiras de proteção sobre as botas existentes, manto curto, espada e escudo; sem capacete para preservar o rosto.
- Modularidade: geometria vestível independente, reutilizar o corpo e os 25 ossos. Espada/escudo/back seguem sockets já integrados; ombros, antebraços, torso, cintura e pernas terão encaixes próprios. Validar clipping em Idle, Run, Strike e Dash; evitar rig/geração de corpo adicional.
- A prancha ilustra frente e costas do MESMO peitoral, não dois itens. Os encaixes dos acessórios e a proporção final serão adaptados ao corpo real.
- Primeiro protótipo recomendado: peitoral independente (uma única geração, mediante autorização específica de créditos), testar fitting e deformação antes de gerar o restante em lote. Não gerar personagem completo novamente.
Prompt usado (resumo): prancha técnica 3D cartoon premium do Aventureiro aprovado, manter identidade, proporções e roupa-base, armadura A verde/bronze/aço/couro, duas vistas em A-pose e peças isoladas vestíveis.

## Peitoral de teste — 18/12/2026
- Conceito aprovado por André. Tripo Studio H3.5 Multiview, frente e costas, geometria padrão, PBR 2K, asset privado. Geração única autorizada: 45 créditos (3.090 → 3.045). Exportação GLB sem créditos adicionais.
- Fonte: https://studio.tripo3d.ai/3d-model/a5c7f457-a59b-4f62-af8c-8b57a2cab1ac ; checkpoint original `VEILFALL_Peitoral_Alvorada_Base_H35.glb` (11.866 triângulos, 4,89 MB).
- Fitting no Blender: dimensões 0,258 × profundidade inicial 0,204 × altura 0,246; expansão progressiva do peito para evitar interseção com o tronco; 7.999 triângulos. Pesos Pelvis/Spine/Chest no rig de 25 ossos já aprovado. Texturas finais 1K (basecolor, normal renormalizado, roughness/metallic); GLB 1,61 MB.
- `assets/Peitoral_Alvorada.glb` é uma malha de equipamento separada, não um substituto do corpo. `equip_torso(piece)` em `hero.gd` transfere a malha para o Skeleton3D original e valida as matrizes de repouso de todos os ossos. A malha pode ser removida/recolocada sem novo corpo ou nova animação. Mantém os modelos anteriores sem peitoral. Não altera regras de atributos ou dano.
- Ajuste e inspeção em poses Idle, Run e Strike. Interseções pontuais em ombros/colar podem precisar de revisão na gameplay; ausência total de clipping ainda não validada. As peças de arma, escudo, capa e demais armaduras permanecem provisórias.
- Reproduzir: `blender -b -t 6 --python pipeline/fit_peitoral.py -- Alvorada_Mobile.glb VEILFALL_Peitoral_Alvorada_Base_H35.glb saida .258 .204 .508 .754 .013 0` e `python pipeline/compact_glb_textures.py saida/Peitoral_Alvorada.glb Peitoral_Alvorada.glb 1024`. Preview no Blender; Godot headless self-test e horde benchmark.
