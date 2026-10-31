# Recolhimento com molinete

Integração em 22/10/2026, após autorização para prosseguir com `reel.wav`, do pacote Fisheefects indicado pelo usuário. A primeira integração foi reprovada porque o áudio não tocou nos atos II e III. Após corrigir a condição de equipamento, o usuário aprovou o resultado no jogo.

## Aplicação

O ato I não possui vara com molinete e permanece sem esse som. Nos atos II e III, `FishingRetrieveAudio` acompanha o equipamento efetivamente apresentado por `ArthurAct2EquipmentRig.has_active_reel()`: as três varas por nível e a Maré Mansa possuem molinete nas imagens usadas pelo jogo.

A falha anterior era consultar somente a classificação de `equipped_rod_id`. Antes do presente de Fábio, esse identificador pode estar vazio e o jogo apresenta a vara padrão por nível. A Maré Mansa só é concedida na conclusão do ato II; condicionar todo o áudio a ela deixava a pesca anterior silenciosa. A correção observa a apresentação existente, sem conceder ou equipar itens e sem alterar saves.

O som acompanha o comando de recolher durante o movimento de recolhimento da isca e durante a luta com um peixe fisgado. Para ao soltar o comando, afundar a isca quando essa ação suspende o recolhimento, cancelar a pesca, sair dessas fases ou trocar para equipamento incompatível. Permanece silencioso no lançamento e na oportunidade de fisgar. A pausa interrompe imediatamente a reprodução; a saída do mapa libera o reprodutor.

## Preparação e volume

- Fonte: `reel.wav`, Memoraphile @ You're Perfect Studio, Fisheefects, alternativa CC0.
- Original: aproximadamente 8,972 segundos. Adaptação: Ogg Vorbis mono de 8,75 segundos, com emenda de 0,15 segundo entre as extremidades.
- Reprodução em -10 dB no canal SFX, respeitando o controle de efeitos.
- Entrada de 0,08 segundo e saída de 0,12 segundo. Ao retomar, continua da posição anterior para evitar repetir sempre o início da gravação.
- Arquivo: `assets/audio/sfx/fishing_retrieve_reel_loop.ogg`. Origem, licença e hashes em `assets/audio/CREDITS.md`.

O componente observa as fases e o equipamento existentes, sem alterar regras de pesca, velocidade da linha, dificuldade ou inventário.

## Verificação

`RetrieveAudioProbe` foi corrigido para começar sem a Maré Mansa e sem identificador equipado, cobrindo as três varas padrão por nível em ambos os mapas. Além do estado do reprodutor, captura a saída realmente misturada no canal SFX: pico aproximado de -20,5 dB nos dois mapas durante o recolhimento com a vara padrão. Também cobre Maré Mansa, soltura, afundamento, pausa, luta, transição da repetição, volume zero, cancelamento, liberação ao sair do mapa e ausência do componente no ato I. Os testes automatizados não avaliam o timbre nem o equilíbrio ouvido pelo jogador.
