# Introdução e transições — etapa 5

21/10/2026. Continuação da identidade visual aplicada ao Godot.

Atualização da etapa 6: o caminho de carregamento foi ajustado e o aviso de recursos não reapareceu nos testes finais. As preferências de idioma e volume agora persistem. Consulte `docs/REVISAO_FINAL_INTERFACE_ETAPA_6.md`; as observações abaixo registram o estado da etapa 5.

## Introdução

A abertura narrativa agora reutiliza o fundo anônimo de água e reflexos da tela inicial, com sobreposição escura e o símbolo estático da identidade. Não acrescenta uma vista do mapa à tela inicial.

Quatro passagens usam os textos que já estavam no CSV (`intro_1` a `intro_4`), incluindo as duas passagens antes não utilizadas. Nenhuma nova ilustração ou fala foi gerada. A introdução menciona Salvador, o avô e o Dique conforme os textos anteriores; a restrição de não mostrar o mapa continua aplicada à arte da abertura.

Texto Signika de 36 px, centralizado, sem placa verde. Botões Continuar/Começar a pescar e Pular; indicação discreta 1/4–4/4. O primeiro acionamento de Continuar revela a passagem inteira; o seguinte avança. A progressão automática permanece disponível: no mínimo seis segundos por passagem e tempo suficiente para a escrita a 30 caracteres/segundo mais três segundos de leitura. Pular leva ao destino do estado atual.

O estado inicial é salvo antes de solicitar entrada na pesca. Em caso de falha de salvamento ou entrada, o jogador pode tentar novamente. Cliques repetidos durante a troca não disparam novas solicitações.

## Transições e carregamento

`SceneTransition` é um CanvasLayer global com estados de cobertura, carregamento, troca, revelação e recuperação. A cobertura e a revelação duram 0,18 segundo cada. O carregamento de PackedScene usa ResourceLoader em segundo plano; não há duração mínima de exibição para a tela de carregamento.

A boia `ui_float_idle_v1.tres`, já produzida no AutoSprite, aparece somente se o recurso continuar pendente por pelo menos 350 ms depois da cobertura. É ocultada assim que o recurso fica pronto. Nenhum percentual fictício ou atraso para exibir o asset foi acrescentado. A instanciação final da cena continua no fluxo principal do Godot; não foi prometida eliminação de toda possível pausa de instanciação.

Durante a cobertura, os comandos são bloqueados e o mundo de origem fica pausado. A cena de destino pode iniciar uma narrativa pendente e pausar o jogo; essa decisão é preservada durante a revelação. Uma falha tardia exibe uma ação Voltar e devolve o controle à origem. A troca de mapas pela pausa restaura estado anterior e interação quando essa recuperação é necessária.

Aplicação: Novo jogo → introdução; introdução → pesca; Continuar → destino salvo; seleção de mapas nos menus; conclusão do ato I → menu principal. As transições internas de câmera e as tomadas narrativas existentes permanecem com seus próprios controladores.

Com o serviço global presente, `MapRegistry.route_to_map()` retorna OK quando a solicitação foi aceita. A conclusão é emitida por `transition_finished`; falhas tardias usam o callback opcional de recuperação. O fallback sem esse autoload mantém o roteamento síncrono anterior.

## Verificação

- Importação e análise de scripts no Godot 4.7.1.
- `UIFlowProbe`: aprovado em 1920×1080 e 1280×720. Exercita Novo jogo, quatro passagens, revelação manual, avanço automático, Pular, entrada na pesca, save inicial, volta ao menu, Continuar, troca para os atos II/III e preservação da pausa da Maré Mansa pendente.
- Verificados pedido duplicado, caminho inexistente e retorno de um estado de erro injetado pelo teste. A exibição condicional da boia é verificada com estados controlados de carregamento; não foi introduzida lentidão artificial no fluxo de produção.
- `RunAct3.ps1`: main/resume/finished aprovados, cobrindo captura, progressão, narrativa e persistência dos atos existentes.
- Capturas do renderizador inspecionadas nas duas resoluções; perfis isolados em `.validation/ui_flow` e `.validation/act3`. A galeria mostra imagens estáticas do percurso e exemplos de recuperação, não um vídeo das transições.
- O teste de muitas trocas seguidas registra, ao encerrar, um aviso do Godot sobre oito instâncias RefCounted sem liberação. Os testes funcionais passam; a causa desse aviso não foi isolada nesta etapa. Não há evidência suficiente para atribuí-lo a um componente específico ou declarar a revisão de memória concluída.

Galeria: `art_review/ui/flow_v1/index.html`. Sem nova geração e sem consumo de créditos do AutoSprite.

## Limites e acabamento posterior

Não houve teste físico com controle conectado nem verificação de todas as proporções de monitor. Permanece uma passagem final de acabamento do produto, incluindo investigação do aviso de encerramento acima e persistência das preferências de áudio/idioma, que ainda são de sessão.
