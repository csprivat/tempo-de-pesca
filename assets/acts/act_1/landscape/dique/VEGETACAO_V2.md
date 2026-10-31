# Margem do Dique — vegetação esparsa, sem bananeiras

## Estado atual: rollback para v2 estática

A animação AutoSprite v3 foi desativada por perda de definição. A folha 2560 × 2560 tem células de apenas 512 × 512; a largura por quadro representa 27,8% dos 1844 pixels do sprite estático, exigindo ampliação horizontal de aproximadamente 3,8 vezes no mundo. A correção de proporção também requeria escala não uniforme. Filtragem ou aumento artificial da resolução não recuperam os detalhes ausentes.

`FishingSpot.tscn` voltou a usar `l3_shore_sparse_v2.png` em Sprite2D, escala uniforme 1,05, posições originais. A vegetação reduzida e a remoção das bananeiras foram preservadas. Os arquivos v3 continuam guardados, sem referência pela cena ativa. O histórico abaixo descreve a integração anterior, não uma aprovação atual de qualidade.

Uma nova exportação deve preservar a proporção panorâmica e oferecer cerca de 1844 × 853 pixels por quadro. Preferir PNGs individuais para evitar limites de resolução total da sprite sheet.

## Atualização animada AutoSprite

A versão ativa passou a ser `l3_shore_sparse_v3_frames.tres`, com 25 quadros PNG em `shore_sparse_frames_v3/`, extraídos sem alteração de pixels da folha fornecida em `D:/Tempo de Pesca/Matriz/Sprites/ATO I/l3_shore_sparse_v2-spritesheet.png`. A folha tem grade 5 × 5 e células de 512 × 512, diferentemente da sugestão inicial de 32 quadros. Reprodução a 6,25 FPS mantém o loop de quatro segundos. Manifesto: `l3_shore_sparse_v3_manifest.json`.

Os nós `ShoreLeft` e `ShoreRight` agora são AnimatedSprite2D sincronizados. Escala X/Y compensa a normalização do panorama para células quadradas; offset constante preserva a base do muro. Todos os quadros têm base alpha em y=449. Não foi aplicado alinhamento individual por bounding box.

Importação e captura em Godot 4.7.1 aprovadas. `DiqueVegetationProbe` verificou reprodução dos 25 quadros e sincronismo entre as duas metades; captura final inspecionada. A resolução por quadro fornecida é menor que a imagem estática anterior. A imagem estática v2 permanece preservada.

Arquivo ativo: `l3_shore_sparse_v2.png`, RGBA, 1844 × 853, alpha 0–255.
Referência editada: `l3_shore.png`, preservada para histórico.
Integração: `scenes/FishingSpot.tscn`, recurso `4_shore`, nós `StableBackground/ShoreLeft` e `ShoreRight`. Escala, posição e espelhamento preservados. A camada `l2_city.png` e a árvore de primeiro plano `l5_foreground.png` não foram alteradas.

Gerado pela ferramenta integrada de imagens. Prompt aplicado:

> Edit target: provided transparent game background shoreline vegetation layer l3_shore.png (1844x853). Recreate this production sprite layer with dramatically reduced vegetation density (about 70% less foliage), like an open maintained urban lakeside park at Dique do Tororó, Salvador. REMOVE EVERY BANANA PLANT AND ALL BANANA LEAVES: no bananeira, no broad paddle-shaped tropical leaves. Keep only 3-4 widely spaced small/medium broad-canopy shade trees and a few slender palms, short mown grass, very sparse low shrubs, and large OPEN TRANSPARENT gaps between the trees so the existing city background will show through. No jungle wall, no dense understory. Preserve hand-painted illustrative game art, muted olive/sage greens, light and perspective from input. Preserve exact full-width narrow low stone retaining wall and continuous low grassy ground strip in its existing position near y=700, with no water added below. Preserve transparent canvas above and below and between all trees; entire layout stays within the original 1844x853 canvas, no clipping. This is only a standalone scenery parallax sprite, NOT a complete scene: do not add sky, buildings, characters, statues, text, UI or water. Keep stone wall alignment and base width compatible with source; highest trees may be lower than original. Genuine RGBA alpha transparency, no black background or checkerboard.

Inspeção visual: asset e captura renderizada em 1280 × 720 conferidos. Sem bananeiras; árvores espaçadas, palmeiras e arbustos baixos; cidade visível nos intervalos. A indicação de 70% é direção artística do prompt, não medição de cobertura.

Godot 4.7.1 Compatibility/OpenGL: importação concluída; `tests/DiqueVegetationProbe.tscn` terminou com `DIQUE_VEGETATION_PROBE_OK`. Captura: `.validation/dique_vegetation/navigation.png`. Não foi realizada uma reconstrução geográfica documental; a mudança responde à direção visual fornecida pelo usuário.
