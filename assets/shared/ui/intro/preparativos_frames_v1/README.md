# Introdução — Preparativos

Origem: `D:/Tempo de Pesca/Matriz/intro_01_preparativos_v3.mp4` (864 × 480, 49 quadros a 24 fps).

Ampliação 2× por Lanczos com nitidez leve, sem reconstrução por IA. Resultado: 1728 × 960, 49 quadros opacos, ciclo de 2,0417 segundos, em sete atlas com bordas de proteção e compressão BPTC de alta qualidade. A proporção é preservada ao preencher a tela, com pequeno recorte conforme a janela.

Reprodução: `scripts/IntroAnimatedBackground.gd`, usado por `scripts/Intro.gd` no fluxo Novo Jogo. Os quatro parágrafos aprovados são agrupados em dois momentos: abertura e infância (preparativos); significado da lembrança e convite à jornada (Arthur, em `../arthur_frames_v1/`). O tempo automático acompanha o comprimento do texto. Continuar e Pular mantêm o fluxo existente.

Prévia: `art_review/ui/intro_preparativos_v1/index.html`.

Conversão: `tools/BuildTitleWaterFrames.py --source art_review/ui/intro_preparativos_v1/intro_preparativos_upscale_2x.mp4 --output assets/shared/ui/intro/preparativos_frames_v1 --resource-name preparativos_frames.tres --atlas-prefix preparativos_atlas --animation-name preparativos --vram`.
