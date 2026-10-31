# Arthur — contrato de animação do sprint

## Decisão vigente

O ciclo de caminhada permanece com oito quadros. O problema a corrigir não é a
quantidade de imagens, mas a ausência de alternância anatômica legível entre as
duas metades da passada.

O guia canônico está em
`assets/shared/characters/arthur/reference/arthur_walk_cycle_8_pose_guide.svg`.
Magenta identifica os membros A e verde identifica os membros B somente para
diagnóstico. A arte final conserva o figurino normal de Arthur.

O blockout executável está em `tests/ArthurWalkCycleBlockout.tscn` e consome
`arthur_walk_cycle_8_pose_blockout_png.tres`, montado a partir dos oito PNGs
transparentes em `reference/blockout_frames/`. A fonte vetorial e seu atlas
continuam preservados para exportações reproduzíveis. A sonda
`tests/ArthurWalkCycleBlockoutProbe.tscn` confirma oito regiões, loop e cadência
nominal de 8 FPS antes de qualquer substituição da arte de produção.

## Ordem obrigatória

| Quadro | Fase | Contrato |
| --- | --- | --- |
| 01 | contact A | A à frente e apoiada; B atrás |
| 02 | down A | peso comprimido sobre A; B inicia avanço |
| 03 | passing A | B cruza a perna A de apoio |
| 04 | up A | B avança para o próximo contato |
| 05 | contact B | B à frente e apoiada; A atrás |
| 06 | down B | peso comprimido sobre B; A inicia avanço |
| 07 | passing B | A cruza a perna B de apoio |
| 08 | up B | A avança e prepara o retorno ao quadro 01 |

## Critérios de rejeição

Um conjunto deve ser rejeitado quando qualquer condição abaixo ocorrer:

- quadros 01 e 05 mantêm a mesma perna anatômica à frente;
- somente os braços alternam;
- a sobreposição das coxas não inverte nos quadros 03 e 07;
- o pé de apoio e o calcanhar elevado não trocam de perna;
- cabeça, tronco, rosto, roupa ou escala mudam entre quadros;
- os pés deixam a linha de solo fora da elevação prevista;
- primeiro e último quadros causam salto ao fechar o loop.

## Integração

- ATO II mantém os nomes `contact_right`, `down_right`, `passing_right`,
  `up_right`, `contact_left`, `down_left`, `passing_left`, `up_left`.
- ATO III mantém a ordem numérica `01` a `08` e deve respeitar o mesmo contrato.
- O lado esquerdo continua sendo obtido por `flip_h`; não produzir duplicatas.
- Equipamento permanece separado do corpo.
- A cadência nominal continua centralizada em `ArthurAct2Visual` e acompanha a
  velocidade horizontal real informada por `ArthurGroundController`.

## Gate artístico

Antes de acabamento, exportar uma folha de silhuetas com os oito quadros. O
trabalho só avança quando contato A, contato B, passagem A e passagem B forem
inequivocamente diferentes. Intermediários não devem ser produzidos antes da
aprovação dessas quatro poses-chave.

## Contrato das ações

| Estado | Faixa prevista | Marco visual emitido |
| --- | ---: | --- |
| aim | 3–4 quadros | pose final sustenta a mira |
| cast | 6–8 quadros | `cast_release` em aproximadamente 40% |
| wait | 4–6 quadros | loop discreto sem alterar a física da isca |
| hook | 5–6 quadros | `hook_pull` no pico central |
| fight | 6–8 quadros | `fight_contact` no início de cada ciclo |
| catch | 6–8 quadros | `catch_hold` no último quadro |

Os marcos acima são eventos de apresentação. A autoridade de estado, trajetória,
fisgada, luta e captura continua nos componentes compartilhados da pesca. Cada
quadro de `aim`, `cast`, `wait`, `hook` e `fight` pode fornecer sua própria
âncora de empunhadura; arrays vazios preservam as âncoras históricas.

`Act3Integration.gd` exercita esse contrato com sequências sintéticas
multiquadro antes da chegada dos PNGs finais.
