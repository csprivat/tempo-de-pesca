# Som de captura — Win sound effect

Data: 22/10/2026. Status: Win sound effect escolhido explicitamente pelo usuário, integrado nos três atos e aprovado pelo usuário no jogo.

Escolha atual: **Win sound effect**, de Listener, publicado sob CC0 em https://opengameart.org/content/win-sound-effect . Substitui a proposta anterior de `point_normal.wav` do Fisheefects, que permanece somente na pasta de revisão.

- Download: https://opengameart.org/sites/default/files/Win%20sound.wav
- Original preservado sem alterações como `assets/audio/sfx/fish_capture_win.wav`.
- WAV estéreo PCM de 16 bits/44,1 kHz, aproximadamente 4,446 segundos. A medição identifica uma cauda abaixo de -55 dB a partir de aproximadamente 2,28 segundos; não foi necessário cortar o arquivo.
- Reprodução em -6 dB no canal SFX, respeitando o controle de efeitos e a pausa.
- Licença, autoria, URL e hash registrados em `assets/audio/CREDITS.md`.

O áudio pertence ao `CaptureCard`, compartilhado nos três mapas. Toca uma vez junto da apresentação do cartão, que os controladores existentes acionam somente depois de o inventário aceitar a captura. Não dispara por uma tentativa de fisgada, fuga ou inventário recusado e não representa confirmação de salvamento em disco. Não altera os avisos de mordida ou as regras de pesca. A saída do mapa interrompe e libera o reprodutor; ocultar o cartão não reinicia o áudio.

`CaptureAudioProbe` exercita a confirmação real de captura nos três mapas, verifica a inclusão no inventário e captura a saída misturada do canal SFX, além de pausa, volume zero/restauração, fim sem repetição e liberação na saída. Os testes passaram sem falhas; o usuário aprovou posteriormente o resultado no jogo.
