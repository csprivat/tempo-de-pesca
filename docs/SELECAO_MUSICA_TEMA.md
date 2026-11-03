# Música tema aprovada — Tempo de Pesca

Data: 22/10/2026. Status: Growing Up, de Scott Buckley, escolhida pelo usuário e integrada à tela inicial.

## Objetivo

Usar Growing Up como música tema para a tela inicial e a identidade afetiva do jogo, presente de pai para filho. A escolha do tema não determina automaticamente a música contínua de todos os mapas.

A pesquisa inicial foi baseada nas descrições publicadas pelos autores e nas licenças das páginas individuais. O usuário escolheu explicitamente Growing Up após a apresentação das candidatas. A faixa oficial foi integrada ao jogo; os testes automatizados verificaram reprodução, volume e transições. O equilíbrio perceptivo ainda pode ser ajustado após ouvir no jogo.

## 1. Growing Up — Scott Buckley

Faixa aprovada. O compositor descreve um solo de piano simples, reflexivo e íntimo. Escolhida pelo usuário para representar o tema do jogo.

- [Página oficial e licença](https://www.scottbuckley.com.au/library/growing-up/).
- [Ouvir o MP3 oficial](https://www.scottbuckley.com.au/library/wp-content/uploads/2018/05/sb_growingup.mp3).
- Licença declarada na página atual: CC BY 4.0; uso gratuito com atribuição.
- Crédito indicado pelo autor: 'Growing Up' by Scott Buckley - released under CC-BY 4.0. www.scottbuckley.com.au

## Alternativa arquivada: Childhood — Scott Buckley

Alternativa voltada à infância. O compositor descreve piano e cordas simples evocando a ingenuidade da infância. Comparar com a primeira candidata para decidir se essa abordagem representa melhor o presente e a abertura do jogo.

- [Página oficial e licença](https://www.scottbuckley.com.au/library/childhood/).
- [Ouvir o MP3 oficial](https://www.scottbuckley.com.au/library/wp-content/uploads/2019/01/sb_childhood.mp3).
- Licença declarada na página atual: CC BY 4.0; uso gratuito com atribuição.
- Crédito indicado pelo autor: 'Childhood' by Scott Buckley - released under CC-BY 4.0. www.scottbuckley.com.au

## Alternativa arquivada: Sunset Plains — Yoiyami

Alternativa com foco na natureza. A página descreve violão suave, camadas ambientes e melodias tranquilas, associadas a paisagens abertas. Comparar caso o usuário prefira dar mais destaque à tranquilidade da pesca.

- [Página de origem, reprodução e arquivo](https://opengameart.org/content/sunset-plains).
- [Arquivo WAV original](https://opengameart.org/sites/default/files/sunset_plains.wav).
- Licença declarada: CC0, sem atribuição obrigatória. Manter o nome do autor no registro de origem.

## Avaliação e continuidade

A escolha do tema de abertura está concluída: Growing Up. Em 03/11/2026, o usuário escolheu Childhood separadamente para o encerramento de Pituaçu, mantendo Growing Up na abertura. Sunset Plains permanece somente como histórico da seleção.

A faixa oficial está em `assets/audio/music/growing_up_scott_buckley.mp3`, com origem e licença registradas em `assets/audio/CREDITS.md`. A tela inicial reproduz a faixa completa (115,20 segundos), com volume de base em -12 dB, entrada gradual de 2,5 segundos e saída gradual de 0,8 segundo ao sair do menu. O final original é preservado, sem loop abrupto. Abrir opções ou seleção de mapas não reinicia a música; voltar à tela inicial após sair dela inicia uma nova reprodução. Nenhuma música foi adicionada aos mapas nesta etapa.

Validação: importação do Godot concluída; `TitleMusicProbe` passou sem falhas, cobrindo decodificação da faixa, controle de volume, crédito no espaço reservado, transição para introdução, retorno ao menu, cancelamento de saída gradual anterior e reprodução durante a pausa da transição. `UIFinalReview` passou nos modos de escrita e leitura de preferências em processos separados. Testes executados em modo sem janela, com perfis de dados isolados em `.validation/title_music`; não representam uma avaliação auditiva humana ou inspeção visual renderizada, nem validação de pacote exportado.

Ao editar uma faixa com CC BY, registrar também as alterações e o link da licença nos créditos. Se houver publicação de vídeo com música de Scott Buckley, seguir também a orientação do autor sobre crédito na descrição do vídeo.
