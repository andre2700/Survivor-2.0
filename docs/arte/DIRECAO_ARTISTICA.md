# VEILFALL — Direção artística e passagem de bastão

**Revisão 01 • 16/12/2026 • Preferência artística atual do André**

Este guia consolida as decisões da conversa de criação entre André e ChatGPT. O projeto seguirá no mesmo repositório, com possibilidade de execução pelo Claude. A direção prioritária está definida; identidade dos personagens, nomes dos biomas, progressão detalhada e assets finais ainda serão refinados. O material não constitui uma garantia de classificação indicativa nem de desempenho futuro.

## 1. Referência principal — cartoon 3D premium

![Direção preferida: heróis, criaturas e dois biomas](referencias/01-cartoon-escolhido.jpg)

A última imagem cartoon foi a **mais apreciada**. Ela combina personagens com personalidade, proporções expressivas, armaduras ornamentadas, criaturas reconhecíveis e cenas que variam de luz e vegetação a ruínas mais sombrias.

O usuário comentou: “Acho que gostei mais do cartoon. No móbile quando tentamos aplicar realismo, começa a parecer jogo genérico daqueles que as fotos na Store na hora de baixar são incríveis, aí o jogo abre e não tem nada a ver.”

**Princípio central: o jogo precisa ter uma aparência própria, bonita e consistente com a experiência real da partida.** Não é uma alegação de que cartoon garante sucesso comercial: é uma escolha de marca, coesão, expressividade e viabilidade mobile.

## 2. O aspecto desejado

| Elemento | Buscar | Evitar |
|---|---|---|
| Heróis | Corpo heroico ligeiramente caricaturado, rosto expressivo, silhueta forte, mãos e botas um pouco maiores, postura confiante | Humano fotorrealista genérico; chibi/bebê; aparência de brinquedo; expressões infantis constantes |
| Inimigos | Anatomias, tamanhos e silhuetas diferentes; personalidade, gestos e materiais próprios | Mesma criatura recolorida indiscriminadamente; todos iguais; excesso de geometria rudimentar e formas básicas empilhadas |
| Armadura | Plaquetas curvas e volumosas, ornamentos bem construídos, contraste claro entre metal, couro e tecido; qualidade mesmo no menu de um herói | Textura que tenta imitar realismo fotográfico; visual excessivamente brilhante de plástico; decoração sem legibilidade |
| Cenário | Formas artesanais, vegetação expressiva, iluminação atmosférica, rochas/ruínas com acabamento e variedade; área de combate clara | Fundo vazio ou decorado aleatoriamente; excesso de ruído; detalhes que escondem o jogador |
| Magia | Formas gráficas claras, cores por elemento/funcionalidade, brilhos controlados e impacto visual | Clarão permanente, partículas que escondem ataques importantes, saturação artificial e paleta infantil indiscriminada |
| Tom e público | Fantasia grandiosa, mistério, humor moderado, aventura e perigo sugerido, acessível a todas as idades | Horror gráfico, violência explícita/gore, ou aparência de produto destinado exclusivamente a crianças |
| Interface (a validar) | Legível no iPhone, alta hierarquia, acabamento consistente, elementos visuais de fantasia sem excesso de enfeites | Barra e texto minúsculos, excesso de ícones e menus, UI que cobre a arena |

O visual cartoon não é sinônimo de gráficos simples. Buscar modelagem profissional com formas esculpidas, materiais expressivos, proporções intencionais, acabamento de bordas, boa luz e cores planejadas. Não precisa reproduzir o herói específico da prancha: ela representa o **estilo**, não um design obrigatório do protagonista.

## 3. Progressão entre fases, não entre estilos

A primeira rodada de comparativos foi interpretada pelo usuário como fases diferentes de um mesmo jogo. Ele prefere que cada fase tenha ambientação e inimigos próprios, começando mais leve e fraca, tornando-se mais sombria e/ou épica conforme a progressão.

Manter tratamento de volumes, anatomias estilizadas, materiais, câmera, linguagem da interface e legibilidade dos efeitos. Variar biomas, paleta, arquitetura, monstros, tempo do dia, música e escala dos desafios.

Possibilidades para visualizar a progressão (sugestões, não conteúdo fechado):
- **Alvorada**: clareira verde, ruínas cobertas por musgo, luz solar, inimigos de natureza e goblins.
- **Floresta ancestral**: vegetação exuberante, criaturas de madeira e magia, atmosferas mais misteriosas.
- **Reino esquecido**: ruínas de castelos, cavaleiros e guardiões encantados, iluminação violeta/azulada.
- **Outros biomas futuros**: montanhas, cavernas, territórios vulcânicos, santuários celestiais ou dimensões mágicas. Alternar esperança, perigo e grandiosidade — não exigir que toda nova fase seja igualmente escura.

A referência preferida demonstra duas dessas atmosferas dentro da mesma linguagem artística. Não tornar o início infantil para posteriormente torná-lo "adulto": a aparência é coesa do começo ao fim.

## 4. Heróis e equipamentos visíveis

Requisito original do André: personagens equiparem itens que realmente aparecem no herói, incluindo partes de armadura, armas, capas, asas e outros acessórios.

Arquitetura recomendada:
1. Personagem-base sem armadura fundida, com anatomia estilizada e esqueleto padronizado para humanoides compatíveis.
2. Modelos independentes para cabeça/capacete, peitoral, ombreiras, luvas, pernas/botas, arma principal e secundária/escudo, costas (capa/asas). Definir encaixes, escalas, poses de referência e regras de ocultação de pele sob peças.
3. Validar no personagem-base uma armadura simples e outra elaborada antes de gerar um acervo grande. Peças devem aparecer corretamente de todos os lados, acompanhar animações e não atravessar o corpo.
4. Diferenciar visualmente equipamento inicial e lendário por ornamentação, formas, materiais e efeitos; equipar peças realmente diferentes, não apenas trocar cor do personagem.
5. Animações esqueléticas reaproveitáveis quando compatíveis: caminhada/corrida, ataque, parada, esquiva, impacto, morte, idle, transições, capa e asas; animações específicas para armas/monstros quando necessário.

A malha Tripo H2.5 do protótipo 0.3 demonstrou reconstrução 3D verdadeira e foi reduzida de 276.802 para 20.000 triângulos no Blender, com 19 ossos e três clipes experimentais. Ela ainda tem armadura fundida e não representa a estética cartoon escolhida. Sua finalidade é prova de viabilidade, não referência estética definitiva.

## 5. Alternativas e aprendizados (o que não repetir)

### Híbrido B/C — alternativa útil, não a escolha prioritária

![Proposta B/C](referencias/02-hibrido-b-c-alternativo.jpg)

O André gostou dessa proposta, mas preferiu a versão cartoon completa por sentir mais personalidade. O híbrido pode servir como referência secundária de seriedade, sem retornar à anatomia quase realista em todos os personagens.

### Comparativo controlado A/B/C — a preferência foi C

![Comparação dos três estilos com mesmo tema](referencias/03-comparacao-realista-fantasia-cartoon.jpg)

- **A — realista**: muito bonito, porém remete a qualidade esperada de PS5 e causa preocupação de aparência genérica/propaganda visual distante da gameplay mobile. Não usar como objetivo.
- **B — fantasia estilizada**: apreciado, mas o usuário ficou entre B e C.
- **C — cartoon**: mais personagem, mais identidade; principal preocupação inicial era que parecesse "para crianças". O último conceito mostrou que cartoon pode continuar épico e foi preferido.

### Dois comparativos anteriores — não são direções alternativas válidas

![Comparativo em que o realismo parece simplesmente ter mais qualidade](referencias/04-comparacao-detalhe-rejeitada.jpg)

Rejeitado como ferramenta de decisão: parecia um jogo com gráficos progressivamente reduzidos. **Comparar estilos mantendo acabamento equivalente**, não uma imagem rica versus outra low-poly.

![Três ambientações que pareciam pertencer ao mesmo universo](referencias/05-biomas-nao-estilos.jpg)

A primeira prancha confundia estilo artístico com paleta, personagens e cenário. André observou que as três poderiam ser fases do mesmo jogo. Aprendizado: quando pedir escolha, mostrar o **mesmo objeto, mesma câmera, personagens, armaduras, cenário e ação** com a variável artística em teste alterada. Usar diversidade de biomas para mostrar progresso, não como uma opção excludente.

## 6. Prioridades para produção de assets

Não há gerador pago contratado no momento desta documentação. Foi testado Tripo H2.5 gratuito; Meshy, Tripo e Hi3D foram discutidos, mas nenhuma ferramenta foi selecionada definitivamente. Se for preciso escolher, comparar o mesmo conceito cartoon em configurações equivalentes, medindo qualidade da geometria, textura, separação em peças, rigging, exportação, licença e custo real por asset final.

O gerador produz matéria-prima. Blender/Godot ainda precisam de importação, revisão visual a partir de múltiplos ângulos, redução de triângulos, textura adequada, esqueleto, pesos, colisor simplificado, animação e integração. A identidade visual não deve ser deixada inteiramente a cargo do gerador.

### Prompt-base para conceito visual de herói
Use as referências preferidas como imagem de estilo, não como personagem a copiar. Exemplo para adaptar:
```
Original premium 3D cartoon fantasy RPG character, expressive and memorable,
all-ages adventurous tone without looking like a children's game; heroic slightly
exaggerated proportions, clear strong silhouette, sculpted rounded and angular
forms, detailed artisanal armor, expressive face, carefully painted material
accents, controlled metallic highlights, mature vibrant color harmony. Full-body
front three-quarter or orthographic turnaround, neutral backdrop, consistent
scale, even lighting. Game-ready design intended for mobile top-down camera.
No photorealism, cheap low-poly primitives, chibi/baby proportions, toy-plastic
finish, graphic gore, brand names, logos or existing game characters.
```

### Prompt-base para equipamento modular
```
Original detachable [equipment type] for an expressive premium 3D cartoon fantasy
hero, consistent with the approved Veilfall art reference. Independent complete
piece, not fused to a body or other gear; visible clear edge, coherent material
and proportions, readable silhouette from overhead, ornate but controlled detail.
Front/side/back reference views with unchanged geometry, neutral background,
consistent scale and lighting. No hands, mannequin, text or unrelated items.
```

### Prompt-base para inimigo ou criatura
```
Original [creature] from [biome], premium 3D cartoon fantasy RPG, recognizable
unique silhouette from an elevated mobile camera, bold shapes, expressive face
or body language, intentional asymmetry where useful, high-quality sculpted
materials with stylized painted accents. Clear anatomy suitable for rigging and
attack motion; consistent shared design language, all-ages fantasy adversity,
not infantile, no graphic gore, no existing game likeness. Neutral lighting and
full body turnaround for modeling.
```

### Prompt-base para cena de gameplay
```
VEILFALL original premium 3D cartoon fantasy mobile survivor gameplay concept,
high oblique top-down game camera at realistic playable distance, small but clearly
distinguishable hero, many distinct enemies, readable attack arcs and effects,
[biome] environment, handcrafted stylized surfaces, unobstructed playable ground,
coherent lighting and palette, meaningful visual hierarchy, all-ages adventurous
tone. Depict attainable real-time 3D gameplay, not an impossible cinematic or
advertisement. No screenshots of existing games, no existing characters, no gore.
```

Para produção real, avaliar modelos com render na mesma câmera, luz e escala da engine; referências acima são imagens geradas por IA e não garantem a estética ou qualidade de uma malha reconstruída.

## 7. Benchmark e meta mobile

Teste funcional 0.4 executado no iPhone do usuário em navegador (16/12/2026, combate ativo, teste automático de 75 segundos, 5 cargas; dados do print do usuário). Versão jogável: https://andre2700.github.io/Survivor-2.0/?v=04

| Inimigos ativos | Média FPS | P95 frame (ms) | 1% baixo (FPS) |
|---:|---:|---:|---:|
| 100 | 60,0 | 17,0 | 56 |
| 250 | 59,9 | 17,0 | 59 |
| 500 | 53,3 | 22,0 | 43 |
| 1.000 | 39,9 | 29,0 | 33 |
| 2.000 | 29,9 | 36,0 | 26 |

**Resultado:** Android/iOS nativo ainda não testado. O 3D recebeu validação técnica inicial; o número de milhares foi modo de falar, não meta obrigatória. O André considerou bom o teste. O objetivo é preservar a sensação de intensidade e qualidade sem sacrificar fluidez.

Limitações: horda com duas versões simplificadas de 1.200/320 triângulos, animações aproximadas por shader, textura compartilhada, instancing, sem sombras individuais, efeitos de teste. Não é o jogo definitivo com modelos únicos, texturas completas, rigging e efeitos de produção. Não extrapolar estes FPS como garantia. Definir orçamento de renderização a partir de testes representativos após cada alteração.

Sugestão inicial não vinculante: cenas moderadas de 100–200 inimigos, picos de 200–300, meta 60 FPS, qualidade adaptável; testar picos/efeitos prolongados, estabilidade e aquecimento no iPhone. Reutilizar MultiMesh, LOD, redução de trabalho por inimigo, grade espacial, pools de efeitos. Evitar otimizar apenas quantidade enquanto a arte final ainda não é representativa.

## 8. Próximo marco para o Claude

Manter o protótipo e benchmark como referência técnica, sem precisar conservar sua estética. Primeiro produzir um conjunto real reduzido coerente com a prancha cartoon:
- Um herói-base compatível com equipamentos visíveis, duas peças alternativas verificadas na mesma malha/esqueleto, uma arma e uma animação reutilizável.
- Um inimigo comum com personalidade e movimentação e um inimigo de elite legível.
- Um pequeno trecho de cenário inicial iluminado com vegetação/ruínas e a câmera final aproximada.
- Efeitos de ataque, som e interface básicos suficientes para demonstrar a experiência verdadeira.

Mostrar o resultado na engine pelo iPhone, revisar com André e só então ampliar o acervo. A demo profissional é vertical slice, não uma tentativa de produzir o jogo inteiro de uma vez. Decisões adicionais de arte devem ser adicionadas a este guia com a data e as imagens correspondentes.

**Nota de origem:** a prancha principal e as quatro comparativas são conceitos originais gerados pelo ChatGPT para o projeto. As cópias JPEG preservam resolução 1536 × 1024 e foram comprimidas para armazenamento; os PNG originais estão na biblioteca do ChatGPT do usuário. As referências não são screenshots da engine, não possuem garantia de reconstrução idêntica e não autorizam usos de modelos gerados por terceiros fora das respectivas licenças.
