# Integração da interface — etapa 3

21/10/2026. Aplicação no Godot das composições aprovadas da etapa 2.

## Aplicação entregue

- Main usa a arte própria de água e vegetação, o logotipo v2, Grenze/Signika e a frase “Uma jornada sobre memórias”. Não utiliza mapas como fundo. “Versão alpha” aparece sem placa verde.
- Com progresso salvo, Continuar recebe prioridade. Sem progresso, Continuar e Mapas ficam ocultos. Novo jogo solicita confirmação antes de substituir um salvamento existente.
- O HUD compartilhado dos três atos mantém apenas isca e Menu no canto superior direito: fonte de 18 px e fundo com alfa 0,42. Loja e equipamentos ficam acessíveis no menu de pausa, além dos atalhos existentes.
- Tensão e resistência usam o canto superior esquerdo, fundo com alfa 0,45 e barras compactas sem percentuais. O componente inicia oculto e os fluxos existentes o exibem somente durante a luta. A sequência de retirada do peixe da água também o oculta.
- As dicas ficam no alto, com alfa 0,48, duração limitada e memória dos estados já apresentados durante a permanência naquela cena. No ato I, preservado o tempo existente; nos atos II/III, quatro segundos. Reentrar no mapa reinicia essa memória de apresentação, sem criar novos campos de salvamento.
- Loja mostra as três iscas do comércio existente e o inventário real. Mantidos preços de 30/150 moedas e cálculo de venda por FishData. O indicador da isca acompanha compra e seleção.
- Equipamentos usa cartões com imagens canônicas, disponibilidade real e resumo do conjunto. As varas sem nome/arte definida recebem identificação genérica e cadeado; camarão e sardinha continuam no catálogo, com sua disponibilidade existente, sem novos produtos na loja.
- Opções oferece música, efeitos e idioma PT/EN durante a sessão. Volume de efeitos abrange SFX, Water, Fish e UI. Esses ajustes ainda não são persistidos entre execuções.

## Estrutura

`scripts/UISkin.gd` centraliza tema, cores, painéis, enquadramento pelo alfa das imagens e posicionamento das dicas. A arte original não é recortada ou regravada: AtlasTexture limita apenas a região apresentada.

Aplicação nas cenas/scripts Main, EquipmentPanel, SharedRuntimeUI, FishingFightHUD, FishingSpot e ArthurFishingFoundation. Traduções adicionadas ao CSV existente. Roteamento, registros de equipamento, preços, combate e progressão continuam usando seus componentes anteriores.

## Verificação

- Importação e análise dos scripts pelo Godot 4.7.1.
- `tests/RunAct3.ps1`: os três modos main/resume/finished concluíram com `ACT3_INTEGRATION_OK`, sem erros de script. O teste cobre capturas dos atos II/III, retomada, celebração e verificações de regressão da cena do ato I.
- `tests/UIIdentityProbe.tscn`: concluído com `UI_IDENTITY_OK`, em 1920×1080 e 1280×720. Verifica estados da abertura, proteção do save, troca de idioma, pausa/retorno, acesso à loja/equipamentos, compra sem cobrança duplicada, atualização da isca, expiração de dicas e entrada/saída do componente de medidores.
- Capturas do renderizador do Godot, inspecionadas visualmente. As capturas dos três cenários em navegação confirmam a apresentação do HUD sobre a arte real. A captura de apresentação dos medidores usa valores 64/38 configurados pela API do componente: não documenta uma luta completa em andamento.
- Perfis de teste em `.validation`, isolados do progresso normal do usuário. Logs em `.validation/ui_identity` e `.validation/act3`.
- Teclado: foco inicial, retorno e contorno mantidos nos controles. Não houve ensaio físico com controle conectado, nem validação de todas as proporções de monitor.

## Revisão e continuidade

Galeria de capturas: `art_review/ui/runtime_v1/index.html`. A galeria apresenta imagens do jogo; os botões servem apenas para escolher a captura.

Esta entrega aplica abertura, HUD, pausa, equipamentos e loja. Captura, conclusão de ato, diálogos e introdução ainda requerem a próxima passagem visual. As três animações AutoSprite continuam disponíveis como SpriteFrames; não foram sobrepostas à área de pesca ou acionadas artificialmente nesta etapa. Nenhum crédito adicional foi consumido.
