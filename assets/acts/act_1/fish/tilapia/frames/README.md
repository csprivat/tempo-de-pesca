# Tilápia — ciclo de nado horizontal corrigido

Este pacote substitui integralmente o ciclo anterior com cauda vertical.

## Quadros

Direita:

- `tilapia_swim_01_tail_center_right.png`
- `tilapia_swim_02_tail_near_right.png`
- `tilapia_swim_03_tail_far_right.png`

Esquerda:

- `tilapia_swim_01_tail_center_left.png`
- `tilapia_swim_02_tail_near_left.png`
- `tilapia_swim_03_tail_far_left.png`

Todas as imagens têm 1369 × 723 px, transparência real e o mesmo pivô.

## Representação do movimento

Em vista lateral, a cauda oscila no plano horizontal, aproximando-se e afastando-se da câmera. Por isso, os quadros `tail_near` e `tail_far` apresentam a cauda comprimida por foreshortening, sem deslocamento vertical. A dorsal e a anal flexionam horizontalmente em sentidos alternados, com as bases fixas ao corpo.

## Loop

Sequência recomendada:

1. `tail_center`
2. `tail_near`
3. `tail_center`
4. `tail_far`

Configuração inicial: 8 fps, loop ativado. Cada peixe pode iniciar em uma fase aleatória e receber `speed_scale` entre 0.85 e 1.15 uma única vez no surgimento.

## Tamanhos

| Classe | Escala uniforme | Relação aproximada com o barco |
| --- | ---: | ---: |
| Pequeno | 0.0220 | 13% |
| Médio | 0.0314 | 19% |
| Grande | 0.0440 | 26% |
| Troféu | 0.0597 | 35% |

O tamanho deve continuar vinculado ao peso já atribuído ao peixe.
