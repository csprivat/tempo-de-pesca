20-07-2026 - Tempo de Pesca — Direção de Arte

Versão: 1.1.0 | Autor: Cristian
Ecosystem: Game Dev | Estado: direção visual aprovada para experimentação controlada
Hashtags: #game-dev #arte #direcao-arte #dall-e #parallax

## Estilo

**Arte digital pintada** (não pixel art). Cenários ricos gerados via DALL-E 3 (ChatGPT Pro). Sprites de peixes e personagem também via DALL-E 3.

Os assets devem preservar o acabamento pintado e a identidade local. A profundidade não será obtida apenas com blur: nitidez, saturação, contraste, luminosidade e perspectiva atmosférica devem atuar em conjunto.

## Paleta Geral

- **Complementar**: tons quentes (terra, outono tropical) vs tons frios (água, céu)
- **Accent**: cores locais controladas; elementos cenográficos não devem superar o jogador em atenção
- **Dique do Tororó**: verde-acinzentado turvo (não azul tropical) + estátuas coloridas

## Composição

### Visão de Paisagem (navegação de barco)

Planos visuais (fundo → frente):

| Layer              | Conteúdo                                                           | Velocidade   |
| ------------------ | ------------------------------------------------------------------ | ------------ |
| L1 Céu             | Céu pálido difuso tropical, stratocumulus                          | Muito lenta  |
| L2 Far bg          | Arena Fonte Nova + torre + morro favela                            | Lenta        |
| L3 Mid bg          | Linha de árvores tropicais + palmeiras + muro baixo                | Média        |
| L4 Statues + water | 8 estátuas orixás em arco + fonte + água com reflexos | Rápida       |
| L5 Foreground      | Margem: árvore grande, grama, barco                                | Muito rápida |

### Visão Split (pesca)

- Top 20%: superfície da água + margem/abarque
- Bottom 80%: subaquático (gradiente azul, peixes, anzol, linha)
- Linha diagonal de pesca como leading line
- Caustics de luz subaquática (shader Godot)

## Hierarquia visual aprovada

| Prioridade | Elementos | Diretriz |
|---:|---|---|
| 1 | Garoto, barco, linha, anzol e peixes | Foco principal; totalmente nítidos; cores e contraste preservados |
| 2 | Água e margem | Plano funcional e legível, sem competir com a gameplay |
| 3 | Estátuas, fonte e vegetação | Cenografia secundária |
| 4 | Cidade | Plano distante, menos saturado, menos contrastado e, se necessário, discretamente mais frio |
| 5 | Árvores laterais de primeiro plano | Moldura nítida, um pouco mais escura e com contraste controlado |

O teste de leitura primária é temporal: em até dois segundos, o olhar deve encontrar primeiro o barco e o garoto.

## Faixas iniciais de tratamento

Os valores abaixo são pontos de partida, não metas rígidas. Cada grupo deve ser ajustado e validado isoladamente.

| Grupo | Blur | Saturação | Contraste | Observação |
|---|---:|---:|---:|---|
| Cidade | 1.5 | redução de 20% a 30% | redução de 15% a 25% | Tonalidade ligeiramente fria apenas se necessária |
| Vegetação e margem | nenhum ou mínimo | redução de 10% a 15% | redução de 5% a 10% | Deve fazer a transição entre cidade e água |
| Estátuas e fonte | 0.75 | redução de 5% a 10% | redução leve | Preservar reflexos |
| Barco, garoto, linha e peixes | nenhum | sem redução | sem redução | Não receber tratamento de fundo |
| Primeiro plano | nenhum | preservar | controlar | Luminosidade um pouco menor, sem ocluir gameplay |

## Regras técnicas do passe visual

- Não utilizar pós-processamento de tela inteira.
- Não editar os PNGs originais de forma destrutiva.
- Utilizar shader parametrizável e materiais independentes por grupo de profundidade.
- Preservar o cálculo de cor ponderado por alpha e a transparência das texturas.
- Evitar halos, recortes e vazamentos nas bordas transparentes.
- Não alterar posições, escalas, parallax, scripts, câmera ou mecânicas durante o passe.
- Não aplicar tratamento de fundo ao garoto, barco, linha, anzol, peixes ou HUD.
- Manter os ajustes cromáticos reversíveis pelo Inspector para comparação.
- Não aumentar o blur como solução geral para excesso de detalhe.

## Estado dos assets e efeitos

- Garoto e barco aprovados.
- Estados visuais `idle`, `aim`, `cast`, `wait` e `hook` integrados.
- Origem e atualização da linha corrigidas.
- Animação horizontal e movimento de nadadeiras dos peixes corrigidos.
- Escala visual dos peixes corrigida no `AnimatedSprite2D`.
- Cidade com blur 1.5.
- Estátuas e fonte com blur 0.75 e reflexos preservados.

## Prompt Seed DALL-E 3

```
Painterly digital illustration, side-view 2.5D game background, Dique do Tororó lagoon in Salvador Bahia Brazil. Eight large colorful statues of Candomblé orixás standing on square concrete bases in murky grey-green calm water, arranged in a loose arc: a white-robed central figure, a crowned male in navy with gold stars holding a staff, bell-skirted female deities in red, gold, green, and blue-grey. A tall water fountain sprays among them. Broken reflections of the statues shimmer in the still water. Far bank lined with lush tropical trees and palms. Behind the trees: the white ribbed dome of Arena Fonte Nova stadium, a communications tower, and a steep hillside favela of pastel and red-brick houses. Soft overcast tropical sky, diffuse light, muted natural greens and greys contrasting vivid statue colors. serene spiritual urban-park mood, broad brush strokes, concept art, no pixel art.
```

## Atmosfera

- **Dia**: Sereno, espiritual, urbano-park. Tons naturais mutes fazem cores das estátuas saltar — esse contraste É a identidade visual.
- **Golden hour**: Luz âmbar bate no estádio e morro; água vai bronze-verde; estátuas brilham.
- **Evitar**: Água azul cristalina, palmeiras de deserto, downtown de vidro, neve, vibe caribenha.

## Workflow de Arte (Cristian)

1. Gerar imagem no ChatGPT Pro com prompt seed (acima)
2. Remover fundo (ferramenta online ou Photoshop Express)
3. Salvar PNG transparente por layer
4. Importar no Godot como texture em ParallaxLayer

## Wikilinks

[[DALL-E 3]] | [[Godot 4]] | [[ParallaxBackground]] | [[Dique do Tororó]]
