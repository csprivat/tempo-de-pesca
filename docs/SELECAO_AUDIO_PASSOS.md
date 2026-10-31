# Passos nos atos terrestres — amostras para audição

Data: 22/10/2026. Status: passos de Itacimirim e Pituaçu aprovados pelo usuário no jogo, com volume bem suave. A sincronia de Pituaçu foi corrigida após o relato do usuário e posteriormente aprovada.

## Itacimirim — areia

**Fantozzi's Footsteps (Grass/Sand & Stone)**, Fantozzi, recortes publicados por qubodup. Fonte: https://opengameart.org/content/fantozzis-footsteps-grasssand-stone . Licença CC0: https://creativecommons.org/publicdomain/zero/1.0/ . Pacote: https://opengameart.org/sites/default/files/Fantozzi-footsteps.7z . A página descreve passos individuais de areia/grama e pedra; usar somente os seis de areia.

Arquivos: `Fantozzi-SandL1.flac`, `Fantozzi-SandR1.flac`, `Fantozzi-SandL2.flac`, `Fantozzi-SandR2.flac`, `Fantozzi-SandL3.flac`, `Fantozzi-SandR3.flac`. Originais preservados em `art_review/audio/footsteps/sources/Fantozzi-footsteps/flac`.

Prévia: `art_review/audio/footsteps/itacimirim_sand_preview.wav`.

## Pituaçu — grama

**Nature Sounds Pack**, Antoinemax/Antoine, fonte https://opengameart.org/content/nature-sounds-pack . Licença CC BY 4.0: https://creativecommons.org/licenses/by/4.0/ . Pacote já usado no ambiente do Dique, preservado em `.validation/dique_audio/sources/nature_sounds_pack.7z`. A aprovação do ambiente não aprova automaticamente estes novos passos.

Arquivos: `FootstepGrass01.wav`, `FootstepGrass02.wav`, `FootstepGrass03.wav`, extraídos sem alterações em `art_review/audio/footsteps/sources/Nature Sounds Pack/Footstep` junto das outras seis variações disponíveis. Prévia usa a ordem 01, 02, 03, 02, 01, 03.

Prévia: `art_review/audio/footsteps/pituacu_grass_preview.wav`.

## Preparação e aplicação proposta

Cada prévia contém seis passos em 4 segundos, separados por 0,5 segundo, começando em 0,35 segundo. Conversão para WAV mono PCM de 16 bits/44,1 kHz. Ganho individual visando RMS de -32 dBFS, limitado para que o pico de cada passo não ultrapasse -14 dBFS; bordas suavizadas em 3 ms na entrada e 10 ms na saída. Não foram gerados sons novos.

As sequências servem apenas para comparação de timbre e volume. Após aprovação, integrar passos individuais com variações, ligados ao deslocamento real e à apresentação do caminhar, nunca a uma sequência contínua de quatro segundos. Parado, na pesca, em menus e na pausa, não disparar passos. Não adicionar ao barco do ato I. Manter o controle de efeitos e interromper/liberar ao sair do mapa.

Os originais e as prévias ficam fora do catálogo de runtime, em pasta com `.gdignore`.

## Integração após aprovação

`GroundFootstepAudio`, filho local de `ArthurGroundController`, usa seis variações de areia em Itacimirim e três de grama em Pituaçu. A superfície é configurada na cena; o barco do ato I não recebe o componente. Cada WAV individual preserva o processamento da prévia aprovada, com reprodução adicional em **-10 dB no canal SFX**, conforme o pedido de volume bem suave. Os picos medidos na saída dos testes ficaram próximos de -24 dBFS com efeitos em 100%, abaixo dos avisos de pesca medidos anteriormente.

Em Itacimirim, os disparos mantêm o ajuste aprovado de quadro 0 e metade do ciclo. Em Pituaçu, acompanham os apoios específicos da folha de 25 quadros: **0, 5, 10, 15 e 20** (índices a partir de zero). Ambas as superfícies exigem deslocamento horizontal real observado depois da física, em navegação e sobre o chão/margem fixa. Personagem parado, contra o limite, em pesca ou em pausa não produz passos. Teleportes não contam como caminhada. A variação usa gerador próprio, sem repetição imediata e sem interferir no sorteio dos peixes. O som para quando o movimento acaba; pausa interrompe imediatamente e a saída da cena libera o reprodutor. O controle de efeitos continua válido.

Correção de sincronia de Pituaçu: a inspeção da folha de caminhada mostrou vários apoios ao longo dos 25 quadros; o gatilho genérico em somente dois pontos não acompanhava essa sequência. A cena agora configura `footstep_contact_frames` explicitamente. As três gravações de grama também possuem um início suave anterior ao impacto: reprodução começa em 0,035, 0,052 e 0,112 segundo, respectivamente, compensando esse trecho sem editar os arquivos aprovados nem elevar o volume. O início acima de 15% do pico fica aproximadamente 8–9 ms após o disparo nas três variantes, em vez de 43–121 ms. O sincronismo continua ligado à animação quando sua velocidade muda.

Arquivos: `assets/audio/sfx/footsteps/step_sand_01.wav` a `step_sand_06.wav` e `step_grass_01.wav` a `step_grass_03.wav`. Mapeamento de fontes, ganho de preparação e SHA-256 de cada WAV em `assets/audio/sfx/footsteps/manifest.json`; atribuição em `assets/audio/CREDITS.md`.

`FootstepAudioProbe` passou sem falhas nos dois mapas: movimento e animação reais, superfície correta, áudio misturado com picos suaves, parada, limite do mapa, pesca, pausa/retomada, volume zero/restauração, liberação e ausência no ato I. Após a correção, verifica também vários disparos reais nos apoios de Pituaçu, observando os quadros 5, 10, 15 e 20 durante a caminhada de teste, e a preservação da configuração aprovada de Itacimirim. Os testes técnicos não substituem a avaliação auditiva do usuário durante a gameplay.
