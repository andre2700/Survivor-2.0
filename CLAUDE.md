# VEILFALL — instruções de continuidade

Projeto original mobile 3D de sobrevivência com hordas (Godot 4.8). O usuário André definiu a preferência artística em colaboração com o ChatGPT. **Leia integralmente [docs/arte/DIRECAO_ARTISTICA.md](docs/arte/DIRECAO_ARTISTICA.md) e abra a imagem [01-cartoon-escolhido.jpg](docs/arte/referencias/01-cartoon-escolhido.jpg) antes de criar, aprovar ou alterar assets.** As imagens em `docs/arte/referencias/` são referências conceituais; não são capturas da engine nem modelos 3D prontos.

- Direção preferida: **cartoon 3D de alto acabamento, fantasia épica, expressivo e acessível a todas as idades, sem aparência de jogo destinado a crianças**. Não buscar fotorrealismo nem reduzir o estilo a primitivas geométricas ou low-poly grosseiro.
- Um único estilo visual para todo o universo; biomas, cores, iluminação, inimigos e equipamentos evoluem de fase para fase. Início leve, progressão mais sombria e/ou épica conforme o avanço.
- Priorizar o aspecto **real dentro da gameplay mobile**, não apenas renders promocionais. A câmera é oblíqua superior; silhuetas, efeitos e contraste precisam funcionar na tela pequena.
- O herói deve poder equipar visualmente peças independentes (capacete, peitoral, ombreiras, luvas, botas, armas, capas, asas), com esqueleto/encaixes reaproveitáveis. A malha do protótipo 0.3 ainda é fundida; ela não é a solução modular definitiva.
- O benchmark 0.4 já foi validado pelo André no iPhone, via navegador. Preserve o modo de teste e a demo existente ao fazer mudanças. Almeje 60 FPS; 100–250 inimigos ativos já são uma escala expressiva; não há exigência de milhares simultâneos.
- Não compre assinaturas ou consuma créditos pagos sem consentimento. Propostas de conteúdo, nomes, biomas e quantidades não aprovadas são sugestões, não decisões rígidas. Solicite validação mostrando conceitos comparáveis, em vez de mudar a linguagem visual arbitrariamente.
- Sempre que possível, entregue uma cena jogável que mostre a arte na mesma câmera do jogo e reporte desempenho real. Não apresente arte conceitual como screenshot real ou promessa de gráfico final.
- Execute a integração existente (`godot --headless --path . -- --self-test`) e o benchmark (`godot --headless --path . benchmark.tscn -- --benchmark-test`) ao modificar código. Documentação artística está isolada em `docs/` por `.gdignore` e não entra no build.

Este arquivo faz a ponte de contexto para o Claude; é independente da implementação técnica.
