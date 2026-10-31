# Tempo de Pesca — Kit visual do Dique do Tororó

Kit aprovado para a primeira fase. Os arquivos usam arte digital pintada, sem pixel art e sem aparência fotográfica.

## Conteúdo

- `l1_sky.png`: céu opaco para `SkyParallax`.
- `l2_city.png`: cidade, Arena Fonte Nova e torre, com transparência.
- `l3_shore.png`: margem e vegetação tropical, com transparência.
- `statues/`: oito estátuas e uma fonte em PNGs independentes, incluindo reflexos.
- `l4_hero_complete_reference.png`: referência da ordem e paleta do hero layer; não precisa ser usada no jogo.
- `l5_foreground.png`: árvore e vegetação esparsa de primeiro plano, com transparência.
- `water_base.png`: plano subaquático opaco.
- `statues_sheet.png`: folha de conferência; não precisa ser importada no jogo.

## Organização sugerida no projeto

Copiar os assets consumidos pelo jogo para:

`assets/acts/act_1/landscape/dique/`

Manter os sprites de estátuas em:

`assets/acts/act_1/landscape/dique/statues/`

## Mapeamento de cena

| Asset | Nó | `scroll_scale.x` |
|---|---|---:|
| `l1_sky.png` | `SkyParallax` | 0.10 |
| `l2_city.png` | `CityParallax` | 0.25 |
| `l3_shore.png` | `ShoreParallax` | 0.50 |
| `statues/*.png` | `StatuesParallax` | 0.75 |
| `l5_foreground.png` | novo `ForegroundParallax` | 1.10 |
| `water_base.png` | plano normal do mundo | 1.00 |

O barco continua como objeto móvel do mundo e não deve ser filho do `ForegroundParallax`.

## Posicionamento inicial sugerido

- Superfície mundial: `y = 540`.
- Base da margem do L3 alinhada à superfície.
- Estátuas distribuídas ao longo dos 3840 pixels, preservando a ordem numérica.
- Distribuição inicial de X: `360, 760, 1160, 1560, 2280, 2680, 3080, 3480`.
- Fonte central: `x = 1920`.
- Ajustar o Y de cada estátua para que o início do reflexo coincida com `y = 540`.
- L5 deve enquadrar a cena sem cobrir o barco, instruções ou área central de pesca.

Os valores são pontos de partida. O enquadramento final deve ser verificado nas câmeras de navegação e pesca.

## Regras de integração

- Substituir os polígonos provisórios; não os manter visíveis atrás das texturas.
- Preservar as velocidades de parallax já validadas.
- Não esticar as estátuas individualmente.
- É permitido escalar uniformemente cada estátua para harmonizar o conjunto.
- Cidade e margem podem usar duplicação espelhada ou overscan discreto para cobrir o deslocamento horizontal.
- Não repetir Arena Fonte Nova ou a torre de modo perceptível.
- Usar filtragem de textura para a arte pintada.
- Não implementar shader de caustics neste incremento.
- Não alterar mecânicas, câmera, save, loja ou conclusão do Ato 1.

## Validação visual mínima

- Navegação nos limites esquerdo, central e direito.
- Transição para a câmera de pesca nos três pontos.
- Ausência de lacunas entre as camadas.
- Oito estátuas presentes uma única vez no mundo.
- Reflexos alinhados à superfície.
- Barco, linha, anzol, peixes e HUD legíveis.
- L5 sem ocultar o espaço de ação.

