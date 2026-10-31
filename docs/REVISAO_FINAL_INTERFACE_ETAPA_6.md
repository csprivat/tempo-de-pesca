# Revisão final da interface — etapa 6

21/10/2026. Encerramento desta passagem de acabamento.

## Resultado

Os controles de música e efeitos foram mantidos conforme orientação final do usuário. O jogo ainda não possui áudio integrado; esta entrega prepara e persiste os valores, sem acrescentar trilhas ou sons. O idioma PT/EN também persiste entre execuções.

As preferências são armazenadas em `user://preferences.cfg`, separado dos salvamentos de progresso. Alterar idioma preserva os volumes e alterar volume preserva idioma. Reiniciar o progresso não apaga essas preferências. Na abertura, tipos inválidos são ignorados, volumes numéricos finitos são limitados ao intervalo 0–1 e idiomas desconhecidos usam português. Valor zero silencia os barramentos; aumentar novamente retira o silêncio. Efeitos abrangem os barramentos SFX, Water, Fish e UI, preparados para a integração futura de áudio.

O menu de mapas recebeu o mesmo tema dos outros painéis, título traduzido e retorno por Esc também quando aberto pela tela inicial. Nomes próprios permanecem originais; a indicação ATO/ACT e o estado Atual/Current acompanham o idioma. O foco retorna à ação principal ao fechar opções ou mapas.

Corrigido Esc na loja: como essa tecla também está associada à ação pausar, o tratamento anterior não fechava o modal SHOP. O fechamento agora funciona nos três atos. Conferidos os atalhos E/L, retorno dos equipamentos e retomada por espaço, sem iniciar um arremesso acidental.

## Aviso de recursos

O teste mínimo `ResourceLifecycleProbe` comparou criação direta de telas, troca nativa e carregamento em segundo plano. O aviso foi reproduzido usando `load_threaded_request/get` mesmo sem SceneTransition: seis carregamentos alternados de Main/Intro registraram cinco RefCounted pendentes ao encerrar. A comparação com carga síncrona não registrou o aviso. Essa evidência local identifica o caminho que dispara o problema, sem afirmar uma causa interna específica do motor.

SceneTransition passou a usar um Thread dedicado para `ResourceLoader.load`. Somente o recurso é carregado no trabalhador; a instanciação de nós e a troca de cena continuam no fluxo principal. O trabalhador é aguardado e liberado explicitamente, inclusive ao encerrar o serviço. O indicador da boia continua condicionado ao trabalho pendente; não foi acrescentado tempo mínimo de carregamento.

O teste mínimo do serviço real e o percurso completo `UIFlowProbe` passaram após a alteração, sem o aviso de RefCounted. O motor Godot não foi atualizado e não houve mudança nas artes ou na lógica de pesca.

## Validação

- `UIFinalReview`: aprovado em 1920×1080 e 1280×720. Controles de música/efeitos presentes; persistência exercitada pelos próprios controles e pelo seletor de idioma.
- Reabertura em processos separados: confirmados idioma inglês e volumes 0,37/0,62, preservação do progresso isolado de 71 moedas e manutenção das preferências ao apagar o save de teste. Zero/silêncio e restauração de volume também verificados.
- Eventos de teclado enviados ao viewport: Esc nas opções, mapas, pausa, equipamentos e loja; espaço para retomar; E/L para abrir equipamentos/loja. Conferidas as três cenas reais e ocultação dos medidores fora da luta.
- `UIFlowProbe`: aprovado com o carregamento corrigido, incluindo narrativa pendente e recuperação de falha.
- `RunAct3.ps1`: main/resume/finished aprovados, sem erros de script ou aviso de recursos nos logs finais.
- Capturas do renderizador inspecionadas nas duas resoluções. As imagens do HUD usam o idioma inglês de teste e o conjunto inicial; não alteram os dados do jogador.
- Todos os perfis e logs ficam em `.validation`. Nenhum teste utilizou o progresso normal do usuário.

Galeria: `art_review/ui/final_review_v1/index.html`.

## Limites

Não houve teste auditivo, pois o conteúdo sonoro ainda será integrado. O controle físico conectado e outras proporções de monitor continuam sem ensaio nesta passagem. A ausência do aviso nos testes cobre os percursos executados; não constitui garantia de ausência de qualquer vazamento em todo o jogo.

Nenhuma arte ou animação foi gerada, e nenhum crédito do AutoSprite foi consumido.
