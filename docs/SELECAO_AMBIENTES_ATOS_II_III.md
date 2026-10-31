# Ambientes dos atos II e III — seleção para audição

Data: 22/10/2026. Status: ambientes de Itacimirim e Pituaçu integrados e aprovados pelo usuário. Primeira opção de Pituaçu reprovada por excesso de pássaros; substituída pela combinação de água e vento escolhida e posteriormente aprovada no jogo.

## Itacimirim: Calm ocean waves — SamsterBirdies

- Fonte: https://freesound.org/people/SamsterBirdies/sounds/578524/
- Licença declarada na página: CC0, https://creativecommons.org/publicdomain/zero/1.0/
- O autor descreve ondas calmas gravadas em Whidbey Island, Washington, com Zoom H1n, com repetição preparada. Original publicado como FLAC estéreo de aproximadamente 2min59,710s; não é uma gravação de Itacimirim.
- O download do original exige login. Para esta avaliação foi utilizada a amostra pública MP3 de alta qualidade da própria página: https://cdn.freesound.org/previews/578/578524_5487341-hq.mp3 . Não confundir essa amostra com o FLAC original.
- Amostra local de trabalho: `art_review/audio/shore_ambience/sources/calm_ocean_waves_hq_preview.mp3`.
- Prévia para audição: `art_review/audio/shore_ambience/itacimirim_ocean_preview.ogg`.
- Preparação da prévia: primeiros 30 segundos, redução de 2 dB, entrada de 2 segundos e saída de 3 segundos, Ogg Vorbis estéreo.
- SHA-256 da amostra MP3 baixada: `FD505DBD43CB1C3508F884279BF5D3E060BB14F2BC3D9B4CCE334EB7A75B5D7F`.

Integração aprovada: gravação completa convertida para Ogg Vorbis estéreo em `assets/audio/ambience/itacimirim_calm_ocean.ogg`, sem redução de ganho no arquivo. `IntermittentAmbience`, filho local do mapa, reproduz em -8 dB no canal SFX, com entrada de 3 segundos e saída de 4 segundos. Trechos de 30–60 segundos seguidos de 45–75 segundos de silêncio, com duração sorteada por gerador independente da pesca. A posição avança pela gravação longa; não repete a prévia curta. Ao chegar ao fim, volta ao começo durante uma nova entrada suave. Pausa congela áudio e intervalo; saída do mapa libera o reprodutor.

`OceanAmbienceProbe` passou sem falhas: saída misturada de áudio confirmada, gravação completa, duração e silêncio, progressão de posição, pausa, volume zero/restauração, retorno ao início e liberação na saída. O componente não é adicionado ao Dique nem a Pituaçu.

## Pituaçu: Park ambiences, faixa de aves — Thimras

**Reprovado pelo usuário por excesso de pássaros. Não integrar.**

- Fonte: https://opengameart.org/content/park-ambiences
- Download: https://opengameart.org/sites/default/files/park_ambience_birds.wav
- Licença declarada na página: CC0, https://creativecommons.org/publicdomain/zero/1.0/
- O autor descreve aves perto de um grupo de árvores antes da chuva, em um parque de Adelaide, Austrália. É uma proposta para a vegetação da margem, sem pretender reproduzir as espécies de Pituaçu. Não é uma gravação da lagoa e não inclui uma camada nova de água.
- Original baixado: WAV estéreo PCM de 16 bits/48 kHz, aproximadamente 7min28,9s, preservado em `art_review/audio/shore_ambience/sources/park_ambience_birds.wav`.
- SHA-256 do WAV: `DC1A5AC34B89CAB7F8F261B53A23DA7C1C5E3CC895AAE4CB6FB4A1A04001B2AF`.
- Prévia: primeiros 30 segundos, ganho de 20 dB para compensar a gravação baixa, entrada de 2 segundos e saída de 3 segundos, Ogg Vorbis estéreo. Arquivo `art_review/audio/shore_ambience/pituacu_birds_preview.ogg`.

## Novas opções de Pituaçu

1. **Água — Sea and river wave sounds / VistulaShort, RandomMind.** Fonte: https://opengameart.org/content/sea-and-river-wave-sounds . CC0. Download: https://opengameart.org/sites/default/files/VistulaShort_0.mp3 . O autor descreve ondas no rio Vístula, não uma gravação de Pituaçu. Gravação de aproximadamente 5 minutos; opção centrada na água, sem adicionar faixa de pássaros. Prévia dos primeiros 30 segundos com redução de 11 dB, entrada de 2 segundos e saída de 3 segundos: `art_review/audio/shore_ambience/pituacu_water_preview.ogg`. Original preservado em `sources/vistula_short.mp3`; SHA-256 `8C24607E41EDD6F018EC3582A07E5A8DBC57347276339CB68440951A0FB4CFB1`.

2. **Vento — Soft Wind Trees Moving Ambience.wav, jordir.** Fonte: https://freesound.org/people/jordir/sounds/360568/ . CC0. O autor identifica vento e árvores, gravados na Flórida. Original de aproximadamente 1min18s exige login; amostra pública MP3 usada: https://cdn.freesound.org/previews/360/360568_501389-hq.mp3 . Prévia dos primeiros 30 segundos em `art_review/audio/shore_ambience/pituacu_wind_preview.ogg`: ganho de 7 dB, limitador em amplitude 0,3 sem ganho automático, entrada de 2 segundos e saída de 3 segundos. Amostra MP3 preservada em `sources/soft_wind_trees_hq_preview.mp3`; SHA-256 `A4A66822B724B7369512CA1E9529C981F1B88B95CF23AD0EA2DE62626C758D97`.

Estas descrições identificam o foco declarado pelos autores; não garantem ausência de aves incidentais ou outros ruídos. O usuário deve avaliar ouvindo as prévias. Nenhuma camada extra de pássaros foi adicionada.

## Combinação escolhida e integrada em Pituaçu

O usuário determinou a combinação das duas alternativas. Arquivo integrado: `assets/audio/ambience/pituacu_water_wind.ogg`, Ogg Vorbis estéreo de 5 minutos/48 kHz. Água em -11 dB e vento em +7 dB em relação às fontes, compensando seus níveis diferentes; picos do vento limitados em amplitude 0,3 sem ganho automático. A soma recebe redução de 2 dB. A água fica como base e o vento ligeiramente abaixo, sem uma camada nova de pássaros.

A água mantém os 5 minutos; o vento foi preparado em trecho circular de 76 segundos, unindo as extremidades dos primeiros 78 segundos com sobreposição de 2 segundos. Esse trecho acompanha a água ao longo da mistura. A medição da mistura final decodificada apresentou média de -28,5 dBFS e pico de -8,9 dBFS, sem saturação detectada.

`LagoonAmbience`, filho local de Pituaçu, reutiliza `IntermittentAmbience` com volume de -6 dB no canal SFX: trechos de 30–60 segundos, entrada de 3 segundos e saída de 4 segundos, seguidos de 45–75 segundos de silêncio. A reprodução avança pela gravação de 5 minutos. Respeita pausa e volume de efeitos e libera o reprodutor ao sair. A amostra de 30 segundos com a atenuação de reprodução e transições está em `art_review/audio/shore_ambience/pituacu_combined_preview.ogg`.

`OceanAmbienceProbe --lagoon` verifica a mistura correta no mapa, saída efetiva de áudio, volume configurado, duração dos trechos e silêncios, pausa, progressão da gravação, volume zero/restauração e liberação na saída. Os testes passaram; o usuário aprovou posteriormente o equilíbrio do ambiente no jogo.

Os originais de trabalho e as prévias permanecem fora do catálogo de runtime, em uma pasta com `.gdignore`. Somente os ambientes escolhidos foram integrados.
