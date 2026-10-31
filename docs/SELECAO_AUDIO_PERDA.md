# Peixe perdido / oportunidade de fisgada perdida — candidato

Data: 22/10/2026. Status: amostra aprovada pelo usuário e integrada nos três atos. Equilíbrio durante a gameplay disponível para avaliação no jogo.

Proposta: um único efeito curto para a oportunidade de fisgada encerrada e a fuga do peixe na luta, sem disparar em cancelamento voluntário ou simples recolhimento da isca. As regras existentes de cada ato permanecem responsáveis por determinar esses resultados.

## Candidato: Error — EZduzziteh

- Página: https://opengameart.org/content/error
- Arquivo vinculado pela página: https://opengameart.org/sites/default/files/error_0.ogg
- Licença: CC0 — https://creativecommons.org/publicdomain/zero/1.0/
- O autor descreve um efeito negativo para quando algo não funciona, criado para Belt Skipper/GMTK 2020. A adequação ao clima calmo da pesca depende da avaliação auditiva do usuário.
- Original preservado em `art_review/audio/fishing_loss/sources/error_original.ogg`, estéreo/44,1 kHz, aproximadamente 3,196 segundos.
- SHA-256 do original: `64D9464C9223E100014DB916F8BF28279DE67D4824625FCDA8E2251DC1DC79F6`.
- Análise: conteúdo acima de -55 dB até aproximadamente 0,399 segundo, seguido de silêncio no restante do arquivo.
- Prévia: primeiros 0,45 segundo, redução de 8 dB, entrada de 3 ms e saída de 70 ms a partir de 0,38 segundo; WAV estéreo PCM de 16 bits/44,1 kHz.
- Arquivo para audição: `art_review/audio/fishing_loss/fish_lost_preview.wav`.

A pasta de revisão possui `.gdignore`. A fonte foi selecionada de banco livre, sem geração de áudio. Os efeitos anteriormente aprovados foram preservados.

## Integração após aprovação

O arquivo aprovado foi copiado integralmente para `assets/audio/sfx/fish_lost.wav`. A redução de 8 dB já está aplicada no WAV; o reprodutor não acrescenta outra redução. SHA-256 do arquivo utilizado: `48AC116B71DFA76CD650C84B6FABE79E9E8A7F03585E31B94B29F7C4046C5AE5`.

`FishingLossAudio`, componente local compartilhado por `FishingSpot` e `ArthurFishingFoundation`, reproduz uma vez no canal SFX quando as regras existentes confirmam `miss`, fuga durante a luta ou quebra de linha. O disparo ocorre nesses resultados explícitos, sem usar um retorno genérico à navegação: cancelar, recolher a isca, iniciar a mordida ou fisgar com sucesso não dispara o efeito. Um peixe ausente no controlador terrestre também não produz um aviso artificial de perda.

O som termina naturalmente, pausa com a árvore de gameplay, respeita o controle de efeitos e é interrompido/liberado ao sair do mapa. Nenhuma janela de fisgada, tensão, resistência ou probabilidade foi alterada.

`LossAudioProbe` testa os três resultados nos três mapas, captura a saída efetivamente misturada do canal SFX e verifica silêncio no cancelamento e na fisgada bem-sucedida, término sem repetição, pausa, volume zero e liberação ao sair. A sonda aguarda a instalação do capturador no mixer antes de disparar o efeito curto.
