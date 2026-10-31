# Capturas, recompensas e diálogos — etapa 4

21/10/2026. Continuação da integração visual aprovada.

## Aplicação

O novo `CaptureCard` recebe a espécie e o peso da transação de captura existente nos três atos. Nos atos II/III, também apresenta o comprimento individual já calculado pelo jogo. O cartão fica centralizado no alto, sem capturar o ponteiro, com fundo verde a 48% de opacidade. Desaparece após três segundos e não acrescenta espera à lógica de captura/retorno: os tempos existentes dos atos permanecem iguais.

A animação `ui_capture_highlight_v1.tres`, produzida no AutoSprite, toca uma única vez a 20 fps, enquanto o texto permanece disponível pelo restante dos três segundos. O cartão não concede itens, dinheiro, troféus ou recordes; apenas apresenta o resultado de uma captura já registrada. O aviso antigo de captura fica oculto nos atos II/III e foi substituído no ato I; outros avisos de falha permanecem com suas funções.

O painel de conclusão do ato I recebe o tema comum, título Grenze, ações Signika, escurecimento do cenário e a animação de recompensa. As duas ações anteriores — continuar pescando e voltar ao menu — são preservadas.

A celebração de Pituaçu recebe painel translúcido, título de conclusão, texto e botão dentro da área segura inferior. Esse painel aparece durante a celebração, quando a pescaria está bloqueada. A animação de recompensa é disparada no início da celebração pendente, sem repetição automática nem alteração do tempo de oito segundos/avanço manual já existente.

Na entrega da Maré Mansa, as falas usam o mesmo tema, cor dourada para o interlocutor e texto claro alinhado à esquerda. O cartão da vara fica no alto para não sobrepor a caixa de diálogo. Usa “Presente de Fábio”, sem antecipar confirmação de salvamento. O efeito de recompensa toca na terceira tomada. A concessão da vara e a persistência continuam ocorrendo pela rotina transacional original, com restauração do estado em caso de falha.

Os novos textos e as falas foram incluídos no CSV PT/EN. As artes narrativas e as animações ambientais existentes foram preservadas. Não houve geração adicional nem consumo de créditos no AutoSprite. A boia animada permanece reservada para carregamento/transição pertinente; não foi acrescentada como decoração na área de pesca.

## Verificação

- Godot 4.7.1: importação e scripts verificados.
- `RunAct3.ps1`: modos main/resume/finished aprovados. O teste de captura real dos atos II/III agora verifica também a exibição do cartão e a animação `capture` após o registro da captura.
- `UIResultsProbe.tscn`: aprovado em 1920×1080 e 1280×720. Verifica expiração do cartão sem alterações no inventário, localização acima da área de pesca, retorno da conclusão do ato I, celebração pendente do ato III, avanço das três tomadas da Maré Mansa, concessão da vara, salvamento e retomada do jogo.
- Capturas do renderizador inspecionadas nas duas resoluções. As capturas do cartão na galeria usam valores de diagnóstico (tilápia 1,25 kg e tainha 2,43 kg/48,5 cm) para revisão visual. São imagens das cenas em execução, sem documentar uma sessão completa de pesca; a integração com capturas reais é verificada separadamente pelo teste de regressão.
- Perfis isolados em `.validation/ui_results` e `.validation/act3`; nenhum teste utiliza o progresso normal do usuário.

Galeria: `art_review/ui/results_v1/index.html`. As imagens da galeria são estáticas; os efeitos tocam dentro do Godot. As animações originais podem ser inspecionadas em `art_review/ui/animation_autosprite_v1/preview.html`.

## Continuidade

Esta passagem cobre captura, conclusão dos atos e os diálogos da Maré Mansa. A introdução inicial e as transições gerais ainda podem receber uma passagem própria. Outras proporções de monitor e controle físico conectado não foram ensaiados nesta etapa.
