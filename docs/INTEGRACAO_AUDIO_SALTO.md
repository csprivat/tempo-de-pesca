# Som do salto do tucunaré — ato I

Data: 24/10/2026. Status: integrado e aprovado pelo usuário no jogo.

## Fonte e volume

`splash.wav`, do pacote Fisheefects já escolhido para outros efeitos, por Memoraphile @ You're Perfect Studio. Fonte: https://opengameart.org/content/fisheefects . Alternativa de licença utilizada: CC0.

O trecho útil foi preparado como `assets/audio/sfx/fish_jump_splash.wav`, mono PCM de 16 bits/48 kHz e 0,95 segundo. O restante do original é majoritariamente silêncio. Reprodução discreta em **-14 dB no canal Water**, subordinada ao controle de efeitos. Origem, preparação e hashes em `assets/audio/CREDITS.md`.

## Sincronia com a mecânica existente

`FishAI.advance_fight_jump` mantém as regras e o sorteio do salto. Após atualizar a posição visual existente, emite `fight_jump_water_exit` quando o centro do sprite passa acima da superfície. Um marcador local impede repetir o evento enquanto o peixe permanece no ar; o marcador é reiniciado junto do próximo salto e no reset existente. Não há novo som no retorno à água.

O spawner de `FishingSpot` conecta esse evento para todos os seus peixes; o controlador aceita o disparo somente durante FIGHT e para o exemplar atualmente fisgado. O efeito pertence ao componente local `FishingJumpAudio`. Trocar de fase encerra a reprodução, a pausa acompanha a árvore do jogo e sair do mapa libera o reprodutor. Não foi adicionado áudio de salto aos atos II e III, nem uma nova mecânica de salto para outras espécies.

Não foram alterados a chance, a altura, a duração ou o intervalo dos saltos, a posição lógica/habitat, o cálculo de tensão, a resistência do peixe ou a janela de captura. A alteração em `FishAI` acrescenta somente o evento de apresentação e seu controle de disparo único.

## Verificação

- `JumpAudioProbe`: passou sem falhas. Usa o spawner real do ato I e o salto existente com gerador de teste determinístico; confirma silêncio antes da saída da superfície, evento durante a saída visível, um disparo por salto, ausência de repetição no ar/aterrissagem, novo disparo em salto posterior, silêncio para outras espécies e peixe profundo, pausa, volume zero/restauração, término natural, encerramento ao sair da luta e liberação ao sair do mapa.
- Captura da saída efetivamente misturada no canal Water: pico aproximado de **-20,3 dBFS**, com efeitos em 100% no perfil isolado.
- `FishFightRandomProbe`: `FISH_FIGHT_RANDOM_OK`.
- `FightBalanceProbe`: `FIGHT_BALANCE_OK`, incluindo 150 combinações verificadas pelas regras existentes.

Fontes baixadas, perfis e logs desta execução foram mantidos fora da raiz do projeto, no diretório de trabalho de visualizações do chat, para não recriar as pastas de revisão/validação removidas na limpeza. Apenas o WAV necessário, o componente, a integração, o teste e a documentação foram adicionados ao projeto. Os testes não substituem a avaliação auditiva humana do timbre no jogo.
