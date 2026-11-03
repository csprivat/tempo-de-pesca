# Encerramento de Pituaçu

Cena: `res://scenes/PituacuCutscene.tscn`.
Prévia independente: abrir `res://tests/PituacuCutscenePreview.tscn` e executar com F6. A prévia não altera o progresso salvo.

Fontes fornecidas pelo usuário: `D:/Tempo de Pesca/Matriz/Sprites/ATO III/Cutscene`, arquivos `quadro1.png`, `quadro2.png`, `quadro3.png` e `ATO III - cutscene.mp4`. Cópias utilizadas pelo jogo ficam na subpasta `media`. O vídeo em uso é `caminhada_hq.ogv`: conversão local FFmpeg para Theora, qualidade 10, todos os frames independentes (`-g 1`), cor yuv444p, resolução original 1280×720 e sem faixa de áudio. Comparação SSIM com o MP4: 0,993888; decodificação completa sem erros e validação da reprodução no Godot. A conversão anterior `caminhada.ogv` apresentou erros `unpack_block_qpis` no decodificador e não é usada pela cena. Nenhuma geração externa foi utilizada.

Recursos nativos utilizados:

- `VideoStreamPlayer` e `VideoStreamTheora`: início da caminhada até 2 s, pausa durante os quadros 1 → 2 → 3 consecutivos, retomada do restante da caminhada e fade de encerramento. Não há trecho do vídeo entre os diálogos. Filtro linear para ampliar o vídeo suavemente.
- `Tween`: fade de saída de 0,22 s e entrada de 0,32 s entre planos; aproximação de apenas 1,8% em 9 s na arte, mantendo moldura e balões fixos.
- `Control`, `TextureRect`, `AtlasTexture`: arte recortada para remover a moldura embutida, dentro de uma moldura fixa; composição em 1920×1080 ajustada proporcionalmente à janela.
- `Panel` com desenho nativo em `ComicSpeechBubble.gd` e `Label`: balões circulares claros com contorno suavizado e ponta integrada, texto centralizado progressivo, sem sobrepor os rostos. Primeiro confirmar revela a frase, próximo confirmar avança. Botões aceitam mouse; Enter/Espaço e controle usam `ui_accept`.
- `CanvasLayer` e `PROCESS_MODE_ALWAYS`: cutscene independente da câmera e pausa temporária da gameplay, restaurando a pausa anterior ao terminar, pular ou remover a cena.
- Música **Childhood — Scott Buckley**, escolhida pelo usuário em 03/11/2026, no barramento Music em -16 dB, com entrada de 2,5 segundos e saída de 0,6 segundo. A gravação completa segue continuamente entre os quadros, sem reiniciar nas falas e sem loop automático. AudioManager processa durante a pausa narrativa; o fade de saída continua após pular/liberar a cena, sem atrasar a retomada da gameplay. Remoção inesperada interrompe a música da apresentação.
- Ambiência existente de água e vento no barramento SFX, reduzida para -20 dB para acompanhar a música, respeitando o volume configurado. A música respeita o controle separado de Music.

MP3 oficial preservado em `assets/audio/music/childhood_scott_buckley.mp3`. Licença CC BY 4.0, fonte, crédito e hash em `assets/audio/CREDITS.md`. Growing Up permanece como tema da tela inicial; a música do encerramento é independente dessa escolha.

A comemoração existente abre esta cena após quatro segundos ou pelo botão Continuar. A apresentação pendente só é encerrada no salvamento ao concluir/pular. A animação dos quadros é de apresentação; as imagens não têm camadas para animação facial ou sincronização labial.

Validação: `tests/PituacuCutsceneProbe.tscn` com perfil isolado em `.validation`, sequência real do vídeo, leitura, movimento, balões, conclusão e retomada da gameplay; capturas em `.validation/act3/cutscene`. Regressão `tests/RunAct3.ps1` (main/resume/finished).

Documentação oficial consultada:

- https://docs.godotengine.org/en/stable/classes/class_videostreamplayer.html
- https://docs.godotengine.org/en/stable/classes/class_tween.html
- https://docs.godotengine.org/en/stable/classes/class_label.html
