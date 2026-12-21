---
atualizado: 2026-12-21
projeto: Tempo de Pesca
status: documentação consolidada
---

# Histórico, fontes e decisões

## Cronologia consolidada

| Período | Marco e evidência |
|---|---|
| Julho/2026 | Pré-projeto e experimentos de composição; notas anteriores preservadas |
| Agosto/2026 | GDD pós-ATO I e ADD de Itacimirim; contratos detalhados de pesca e persistência |
| Setembro/2026 | Desenvolvimento de Pituaçu, diferenciação de composição, personagens, espécies e NPC; docs/ATO_III_DESENVOLVIMENTO.md |
| Outubro/2026 | Interface compartilhada, transições, preferências, áudio, economia e varas; documentos específicos em docs |
| 31/10/2026 | Auditoria/limpeza e marco inicial do histórico Git atual; relatórios descrevem estados anteriores e posteriores distintos |
| 02/11/2026 | Ambientes subaquáticos e dinâmica da pesca; commit 2a8d209 |
| 03/11/2026 | Encerramento de Pituaçu, Childhood, licença, créditos pessoais e retorno ao menu; commits 970f047, f15189c, c609530, 2008264 e e6b98c7 |
| 04/11/2026 | Mapa regional, Como Jogar, fisgada no controle, arte v3 e rosa dos ventos; commits 8eb68c8 e 05dc197 |
| 04/11/2026, nesta conversa | Bateria de economia/equipamentos/integração aprovada; avaliação de melhorias; ports de Switch Lite/Xbox One X cancelados; atualização do Obsidian |

## Precedência e rastreabilidade

Decisões explícitas mais recentes de Cristian determinam escopo. Código/cenas/dados atuais determinam configuração concreta. Testes e logs identificam o que foi exercitado. Aprovações humanas só são atribuídas onde há registro. Documentos antigos são evidência histórica e podem conter especificações substituídas.

Fontes locais consultadas: README.md, LICENSE.md, project.godot, export_presets.cfg; GameState, SaveManager, FishData, Localization, UISkin, HowToPlay, MapRegistry, FishingFightRules e consumidores, ItacimirimEnvironment, PituacuEnvironment, PituacuCutscene e FinalCredits; cenas e dados de população; docs/ECONOMIA.md, BALANCEAMENTO_BRIGA.md, ATO_III_DESENVOLVIMENTO.md, PLANO_SOUND_DESIGN.md, revisões de interface, MAPA_REGIONAL_INTERFACE.md, EXPORTACAO_WINDOWS.md; assets/audio/CREDITS.md; logs referenciados em [[11 - Validação e Entrega Windows]].

## Divergências que esta revisão corrige ou expõe

- MVP de um ato → três atos funcionais.
- Seis espécies previstas no Dique → quatro ativas: tilápia, carpa, tambaqui, tucunaré.
- Controle e áudio futuros → implementados, sem certificar toda a experiência física/auditiva.
- Iscas consumíveis/upgrade de anzol/alcance → não descrevem a loja atual.
- save.json → act_1_save.json com schema 2 e recuperação.
- assets/art como estrutura principal → assets/acts e assets/shared.
- CSV convertido automaticamente → leitura direta por Localization.
- Estamina monotônica universal → recuperação limitada nos atos de margem antes da exaustão.
- Cadência fixa universal → comportamento variável por captura no código atual.
- Arte de Pituaçu adiada → arte e personagens integrados.
- Git ausente em relatórios antigos → repositório atual utilizável, com histórico de 31/10 a 04/11.
- Idades dos documentos de agosto → substituídas pelas do jogo atual por decisão de Cristian: oito no início e doze em Pituaçu; Itacimirim preserva a idade corrente.
- PT/EN → sistema disponível, cobertura textual ainda incompleta no encerramento.
- Próxima fase liberada → não há quarto mapa implementado.

## Preservação

Antes de gravar, a revisão cria cópia byte a byte das 18 notas originais em Histórico documental/Antes da atualização de 2026-11-04, preservando subpastas. Um manifesto registra hashes e a lista de arquivos atualizados. Os documentos técnicos antigos dos atos I/II permanecem acessíveis com aviso de alcance e atualização de estado. Seu conteúdo não deve prevalecer sobre os deltas atuais.

## Revisão contínua por commit — decisão de 15/11/2026

Por solicitação de Cristian, cada commit deve ser precedido de revisão e atualização da documentação em docs/obsidian. Registrar comportamento final, mudanças relevantes, evidências efetivamente executadas e limitações; incluir as notas no mesmo commit. A regra operacional está em AGENTS.md na raiz. As cópias em Histórico documental permanecem como registros históricos, sem reescrita a cada revisão.

Marcos posteriores à consolidação de 04/11:

- e1aa1cc: apresentação ilustrada dentro do repositório privado, preservando a surpresa do presente; não é GitHub Pages público.
- c0c2232: melhorias de contato com a água, sombras e ambiente de Pituaçu.
- f692429: atualização do pacote Windows via Git LFS, baseada em c0c2232.
- 64a4b13: movimento da água nos três mapas, folhagem de Pituaçu, loja do Gerson e temperamento dos peixes.
- Preparação de 15/11/2026: céu e nuvens separados em Itacimirim, deriva das nuvens, máscara das rochas e ajuste do mar à resolução do panorama; documentação alinhada ao estado atual.

## Entrega Windows atualizada — 15/11/2026

Pacote gerado com código de 5a938df, entregue em D:\Tempo de Pesca e incluído neste commit em distributions via Git LFS, por solicitação de Cristian. A atualização contém o mesmo ZIP local validado (752.762.722 bytes), checksum e registro dos testes em [[11 - Validação e Entrega Windows]]. Mantidos os avisos conhecidos de encerramento e a pendência de partida humana integral. Nenhuma arte experimental ou cache integra a entrega.

## 18/11/2026 — Referência visual

Criado fixture reproduzível dos três mapas e da loja nas duas resoluções, com perfis isolados. Oito imagens idênticas entre duas execuções; parâmetros, evidências e limitações registrados em [[11 - Validação e Entrega Windows]] e tests/VisualReference.md. Apenas instrumentação de teste e documentação; nenhuma alteração em produção, nova exportação ou commit nesta etapa.

## 18/11/2026 — Personagens na noite de Itacimirim

Shader local de exposição, saturação e sombras frias em Arthur e Fábio; sombras de contato ajustadas. Comparação nas duas resoluções, alfa renderizado e regressões técnicas registrados nas notas do ATO II e de validação. Sem commit, publicação ou novo pacote Windows; aguardando avaliação visual.

## Menu e transições — 18/11/2026

O menu inicial recebeu uma lista de comandos sobre a água, com gradiente de contraste e foco em terracota. A logo e os ícones foram preservados. Cristian orientou manter a tela inicial sem os locais do jogo. A composição continua usando o enquadramento de água existente. Transitions.dev serviu de referência para o ritmo das interações, implementadas com os recursos do Godot. Ver [[06 - UI-UX]] e [[11 - Validação e Entrega Windows]].

### Telas secundárias e mapa

A paleta do menu inicial foi estendida às telas secundárias. Cristian pediu que o mapa seguisse diretamente a aparência do menu inicial. O botão Voltar passou a reutilizar o estilo dos comandos da abertura, e títulos e textos do mapa adotaram a mesma fonte. Os destinos do mapa agora reagem ao ponteiro e ao foco com destaque e movimento curto, inspirado em Learn more hover da biblioteca Transitions.dev e implementado com Tween nativo. Os estados de progresso, a ilustração e os símbolos foram preservados. Ver [[06 - UI-UX]] e [[11 - Validação e Entrega Windows]].

A referência visual do botão Voltar em Opções passou a definir o acabamento dos botões do mapa, com texto centralizado e contorno terracota completo no foco.

A tela compartilhada de Mapas recebeu ondulações suaves de luminosidade no oceano, com máscara da arte v3 e suporte a movimento reduzido. Ver [[06 - UI-UX]] e [[11 - Validação e Entrega Windows]].

Em resposta à baixa visibilidade do efeito no mapa, as ondas receberam cristas com mais contraste e filetes suaves de espuma.

A referência [Creating a Stylized 3D Water Shader](https://gameidea.org/2026/02/01/creating-a-stylized-3d-water-shader/) orientou a revisão da ondulação e da espuma do mapa. O projeto usa uma implementação própria em 2D.

### Consolidação das melhorias de 18/11/2026

O commit reúne a iluminação noturna de Itacimirim, o contato dos pedalinhos com a lagoa de Pituaçu, o tratamento visual da loja e a interface revisada. Menu inicial e pausa acessam a mesma tela de mapa. A animação do oceano com espuma foi aprovada por Cristian. Na data deste commit de código, o pacote Windows distribuído ainda se baseava em 5a938df.

### Pacote Windows com as melhorias de 18/11/2026

O ZIP baseado em 1b97e4d substitui o pacote anterior no link de distribuição do repositório privado via Git LFS. O executável e os recursos foram conferidos e o checksum acompanha a entrega. Ver [[11 - Validação e Entrega Windows]].

### Partida limpa em cada exportação Windows — 19/11/2026

O jogador passou a iniciar uma partida do zero ao abrir uma nova exportação Windows mesmo quando há progresso salvo de outra versão no computador. O progresso é isolado por exportação e continua disponível ao reabrir a mesma versão. A correção foi validada com duas exportações. A entrega local de 19/11/2026 também substitui o ZIP de distribuição no GitHub, no mesmo endereço. Ver [[11 - Validação e Entrega Windows]].

## 19/11/2026 — Catálogo unificado da Loja do Gerson

Cristian pediu que o catálogo da Loja do Gerson exibisse todos os equipamentos, concentrasse a compra e a equipagem e usasse paginação para manter o visual limpo. A tela de Equipamentos saiu do jogo. A loja lista as sete iscas e as três varas, com até três itens por página e rótulos para itens bloqueados. Camarão e Sardinha foram disponibilizados ao liberar Itacimirim por 90 e 120 moedas, respectivamente. Maré Mansa aparece no catálogo e pode ser equipada após o presente de Fábio. Ver [[06 - UI-UX]], [[10 - Economia e Equipamentos]] e [[11 - Validação e Entrega Windows]].

## 20/11/2026 — Animação de repouso de Gerson

A loja passou a animar o sprite original por shader. O ciclo de oito segundos inclui respiração, inclinação da cabeça e duas piscadas, com as mãos apoiadas no balcão. A animação respeita a opção de reduzir movimentos. A importação e os testes UIMotionProbe e GersonShopProbe passaram no Godot 4.7.1 headless. A conferência de quadros em OpenGL Compatibility, em 1280×720 e 1920×1080, verificou a pose da piscada, a respiração, a posição das mãos e a emenda do ciclo. O pacote Windows distribuído pertence a uma revisão anterior.

## 20/11/2026 — Saudações de Gerson e transição de diálogo

Gerson recebe o jogador com uma saudação escrita por visita, com oito variações em português do Brasil e equivalentes em inglês. A legenda sobre o balcão começa a desaparecer aos sete segundos. O efeito Texts reveal foi adaptado ao Godot nas falas de Gerson, Maré Mansa e Pituaçu. Ver [[06 - UI-UX]] e a [referência de Texts reveal](https://github.com/Jakubantalik/transitions.dev/blob/main/skills/transitions-dev/18-texts-reveal.md).

No Godot 4.7.1, passaram GersonShopProbe, UIMotionProbe, PituacuCutsceneProbe e UIResultsProbe em modo headless. GersonShopProbe verificou abertura, sorteio, permanência ao mudar de aba e expiração com a loja aberta. A composição e os quadros da entrada de texto da loja foram conferidos em OpenGL Compatibility a 1280×720 e 1920×1080. A mudança está no projeto local.

## 20/11/2026 — Cantos da interface de jogo

Botões e caixas de texto passaram a usar raio de 4 px no tema compartilhado e nos estilos próprios. A caixa de fala de Pituaçu ganhou corpo retangular de 4 px e conserva a cauda. Passaram UIFinalReview, UIIdentityProbe, GersonShopProbe e UIResultsProbe em modo headless. A introdução e o encerramento de Pituaçu passaram em OpenGL Compatibility. A validação se refere ao projeto local.

O raio dos botões e das caixas de texto foi ampliado de 4 px para 6 px a pedido de Cristian.

## 20/11/2026 — Revisão de pesca, economia e interface

O catálogo unificado reúne compra e equipagem. Gerson ganhou animação de repouso e saudações temporárias. Os diálogos usam Texts reveal, e botões e caixas de texto adotam 6 px. O comprimento e o peso de captura passaram a derivar da escala visual do espécime, e o preço de venda considera espécie, peso e raridade. As arrancadas e a exaustão ganharam ajustes de resistência e apresentação. A profundidade subaquática afeta a apresentação da linha, dos apetrechos e dos peixes nos três atos. Ver [[03 - Mecânica de Pesca]], [[06 - UI-UX]] e [[10 - Economia e Equipamentos]].

## 20/11/2026 — Entrega Windows

O pacote da revisão 26c662f reúne as melhorias de pesca, loja e diálogos. A pasta jogável de 20/11 e o ZIP foram entregues em D:\Tempo de Pesca. O mesmo ZIP substitui o pacote de distribuição via Git LFS. Ver [[11 - Validação e Entrega Windows]].

## 20/11/2026 - Descida da Isca de fundo

A Isca de fundo ganhou desaceleração progressiva em descida livre para dar à Traíra mais tempo de alcançar a isca em Pituaçu. O comando de afundar permite chegar mais fundo. O preço permanece em 450 moedas no código de trabalho. Ver [[10 - Economia e Equipamentos]] e [[11 - Validação e Entrega Windows]].

Na revisão seguinte, a Isca de fundo passou a alcançar o mesmo limite inferior em descida livre e com o comando de afundar. A descida livre conserva uma velocidade mínima. O limite usa a folga do plug, incluindo sua oscilação, para aproximar a isca do fundo pescável de Pituaçu.

Em Itacimirim, o domínio da isca foi ampliado de Y=1360 a Y=1500 para alinhar a descida ao leito visível. A margem inferior considera o tamanho do conjunto natural ou do plug equipado. Ver [[11 - Validação e Entrega Windows]].

## 20/11/2026 - Proporções do equipamento de pesca

O anzol do Dique serviu de referência para padronizar os apetrechos nos três atos. Minhoca, massa, chumbada e plugs ganharam proporções comuns entre os mapas, com ajuste no encaixe da isca e nas folgas junto ao fundo. A Maré Mansa foi ajustada ao comprimento útil das demais varas de margem. Ver [[04 - Direção de Arte]].

## 20/11/2026 - Ponto de mordida

A boca do peixe passou a procurar e a prender o ponto da isca no anzol natural ou a garateia inferior do plug. A amarração da linha se mantém no ponto próprio do equipamento durante a espera, a mordida e a luta. Ver [[03 - Mecânica de Pesca]].

## 20/11/2026 - Física da linha em Itacimirim

O teste jogável da linha foi aprovado e integrado à cena normal de Itacimirim. A linha ganhou curvatura durante o voo e folga na entrada na água. A isca cruza a superfície antes de assentar e a descida livre deixa de puxá-la em direção à vara. Ver [[03 - Mecânica de Pesca]].

## 20/11/2026 - Comprimento dos peixes por espécie

Os três atos passaram a usar as faixas de comprimento cadastradas por espécie e uma conversão visual comum. O Tucunaré não ganha tamanho ao mudar de mapa. A Traíra narrativa continua na categoria troféu, dentro da nova faixa da espécie. O ajuste também recuperou a aproximação da mordida com o novo tamanho do corpo. Ver [[03 - Mecânica de Pesca]] e [[10 - Economia e Equipamentos]].

## 20/11/2026 - Pose de espera de Arthur em Itacimirim

A pose de espera voltou a usar o primeiro quadro da arte, com a vara firme na mão. O teste dos sprites reproduziu a falha antes da correção e passou depois. O teste de integração verificou a espera após o arremesso, o recolhimento e a fisgada. Ver [[03 - Mecânica de Pesca]].

## 20/11/2026 - Empunhadura durante o arremesso em Itacimirim

O teste de regressão encontrou nove quadros em que o ponto da empunhadura caía fora da silhueta após a soltura da linha. Os pontos foram recalibrados na arte existente. A integração verificou os 25 quadros nos dois sentidos e a ponta da vara na origem do arremesso. A conferência em janela usou a vara padrão e a Maré Mansa. Ver [[04 - Direção de Arte]].

## 23/11/2026 - Respingo da isca em Itacimirim

Um emissor CPUParticles2D marca a entrada da isca na água com nove gotas. Usa o ponto de cruzamento com a superfície calculado pelo arremesso. A integração verificou a origem e a posição fixa do emissor durante a descida. Capturas em OpenGL Compatibility a 1280 × 720 mostraram o efeito em arremessos para os dois lados. Ver [[03 - Mecânica de Pesca]].

Na revisão seguinte, o respingo passou a usar o cruzamento da isca com a borda superior da área pescável, abaixo da praia. As gotas se dispersam em direção à água. A integração conferiu a posição na borda e capturas a 1280 × 720 mostraram o respingo na área pescável em arremessos para os dois lados.

O efeito passou a ser compartilhado pelos três atos. No Dique, a emissão usa o contato do arremesso com a superfície. Em Pituaçu, usa o cruzamento com a borda da área pescável da lagoa. Act3Integration passou nos três mapas, com conferência visual dos dois novos pontos de emissão em OpenGL Compatibility a 1280 × 720.

O som da entrada da isca passou a usar o mesmo cruzamento que dispara o respingo em Pituaçu e Itacimirim. CastAudioProbe reproduziu o disparo antecipado com uma borda de teste em Pituaçu e passou após a correção nos três mapas.

## 23/11/2026 - Vibração do controle na pesca

A mordida aciona um pulso de 90 ms e a ruptura da linha, um pulso mais forte de 230 ms. Opções permite ajustar ou desligar a vibração, com valor inicial de 70%. O teste em janela com um dispositivo XInput conectado confirmou o envio nos três atos, junto da indicação de mordida e do áudio. A verificação leu a intensidade e a duração no Godot. Cristian validou a vibração em jogo. UIFinalReview confirmou o ajuste e sua restauração em outro processo. Ver [[03 - Mecânica de Pesca]] e [[06 - UI-UX]].

## 23/11/2026 - Transição da câmera em Itacimirim

A câmera passou a interpolar posição, zoom e limite inferior entre praia, mira e pesca. As fases do arremesso à captura compartilham o enquadramento de pesca. Act2CameraProbe passou em 1280 × 720 e 1920 × 1080 no OpenGL Compatibility. As medições usaram o centro efetivo da Camera2D e deixaram de 83 a 88 px de jogo abaixo da isca junto ao leito. A minhoca e o Plug costeiro foram conferidos nas capturas. Act3Integration passou em modo headless. Ver [[04 - Direção de Arte]].

## 24/11/2026 - Transições de câmera no Dique e em Pituaçu

Após a aprovação de Itacimirim, Pituaçu recebeu a transição entre margem, mira e pesca com os limites próprios da lagoa. O Dique recebeu suavização do zoom e da posição do enquadramento do barco. A troca de fase durante uma aproximação mantém a transição em curso. Act2CameraProbe passou nos dois mapas em 1280 × 720 e 1920 × 1080. Junto ao limite de profundidade, a isca teve aproximadamente 81 px de jogo de folga abaixo no Dique e 104 px em Pituaçu, medidos a partir do centro efetivo da Camera2D. Act3Integration passou em modo headless.

## 20/11/2026 — Segunda entrega Windows do dia

A física da linha, a empunhadura de Arthur e a escala por espécie chegaram à exportação Windows. A pasta jogável desta entrega tem o sufixo r2. O ZIP atualizado ocupa o endereço de distribuição habitual. Ver [[11 - Validação e Entrega Windows]].

## 24/11/2026 — Entrega Windows

A versão desta data reúne o respingo e o som de entrada da isca, a vibração ajustável na mordida e na ruptura da linha e as transições de câmera nos três atos. A pasta jogável é TempoDePesca-Windows-20261124. Ver [[11 - Validação e Entrega Windows]].

## 28/11/2026 — Ambientação subaquática e tela cheia

Os três locais de pesca receberam bolhas com densidade própria. A abertura do jogo passou para tela cheia, e o teste de referência visual solicita uma janela com dimensões explícitas. Ver [[04 - Direção de Arte]], [[06 - UI-UX]] e [[11 - Validação e Entrega Windows]].

## 28/11/2026 — Salvaguarda do projeto

A revisão de referência é b88e0b1. O índice do cofre, o GDD e a arquitetura passaram a apontar para [[13 - Reconstrução e Salvaguarda]]. O manual identifica os insumos originais, a ferramenta e o template, as etapas de recuperação do pacote publicado e de exportação pelos fontes, os testes de aceite e o procedimento de cópia privada independente. A comprovação do ensaio está em [[11 - Validação e Entrega Windows]].

## 29/11/2026 — Entrega Windows e referência de recuperação

O jogo recebeu ícones de navegação e loja, ajustes nos painéis e vento na folhagem do Dique. A referência windows-2026-11-29 identifica em conjunto os fontes, o pacote LFS e o manual desta entrega. [[13 - Reconstrução e Salvaguarda]] usa essa referência para recuperar a edição mesmo depois de novos commits.

## 29/11/2026 — Segunda entrega e interface de luta

Os três atos passaram a usar os indicadores Linha e Peixe, um marcador de tensão alta e uma área comum para a dica inicial, o aviso de tensão e o estado de exaustão. O texto foi atualizado em português e inglês. A referência windows-2026-11-29-r2 reúne o pacote, os fontes e a documentação desta edição. Ver [[03 - Mecânica de Pesca]], [[06 - UI-UX]] e [[13 - Reconstrução e Salvaguarda]].

## 01/12/2026 — Empunhadura e apresentação das varas

Os mapas de margem usam o mesmo tratamento para mostrar o cabo atrás da mão de Arthur e a parte dianteira da vara à frente. Os manifestos e os importadores registram as poses e os pontos de empunhadura. A revisão inclui o teste de todas as combinações de mapa e vara. O preset Windows também exclui o complemento local godot_ai e a pasta de materiais exports. A referência de recuperação é windows-2026-12-01. Ver [[04 - Direção de Arte]], [[11 - Validação e Entrega Windows]] e [[13 - Reconstrução e Salvaguarda]].

## 10/12/2026 — Proteção do repositório privado

O fluxo de manutenção passa a usar branch, PR e revisão de Cristian. O plano do GitHub impediu a imposição da regra no servidor. O teste em repositório descartável confirmou bloqueios locais de commit em main, envio direto, exclusão, reescrita, conteúdo sensível preparado e arquivo de nome sensível. Um commit limpo e um envio de branch passaram. O instalador foi executado duas vezes e o hook anterior recebeu as referências do envio. A consulta ao GitHub confirmou as permissões padrão de leitura do Actions e a opção de criação/aprovação de PRs desabilitada. Ver [[13 - Reconstrução e Salvaguarda]].

## 10/12/2026 — Feedback de pesca, inventário e loja

O HUD compartilhado destaca tensão crítica e peixe cansado junto aos respectivos medidores. O cartão de captura abre a ficha da espécie quando Arthur está livre para navegar. A loja separa compra de equipamento e oferece um estado fixo para o item equipado. As dicas da pesca acompanham teclado/mouse e controle.

No código local, as verificações headless UIFlowProbe, GersonShopProbe, RodProgressionProbe e FightBalanceProbe passaram no Godot 4.7.1. UIFlowProbe reportou um recurso ainda em uso no encerramento. Ficam pendentes a conferência visual em 720p e 1080p e a validação com controle físico.

Na preparação da entrega corrigimos a inicialização do ícone do peixe ao abrir os mapas de margem. O teste de economia passou a verificar compra e equipagem em etapas distintas. Os resultados do executável e os dados de recuperação estão em [[11 - Validação e Entrega Windows]] e [[13 - Reconstrução e Salvaguarda]].


## 10/12/2026 — Segunda edição Windows

A revisão inclui a sequência do envelope de Pituaçu, ajustes nos balões e nas interfaces do mapa e da pesca, além das ilustrações de iscas. A base Git da edição é a integração da PR #2 (781443e).

## 14/12/2026 — Revisão da migração para Godot 4.8

A revisão partiu dos fontes já importados e preservou a cópia 4.7. Os executores de teste agora verificam a série 4.8. Os testes passaram a usar as dimensões corretas de janela, a sequência de quadros de Arthur de cada ato, a compra separada da equipagem, o painel de opções atual, o tempo do cartão de captura e as regras vigentes de áudio e fisgada. As capturas da introdução ficam na pasta local de validação. Nenhum ajuste de mecânica, arte ou preço foi aplicado nesta revisão. Resultados e pendências em [[11 - Validação e Entrega Windows]].

## 14/12/2026 — Limpeza de recursos sem uso, fase 1

Foram retirados 17 arquivos de versões anteriores do barco, de Itacimirim, de Pituaçu e do mapa, além de 16 metadados de importação e identificação. A arte antiga da vara Maré Mansa era idêntica à cópia usada pelo jogo. O panorama original de Itacimirim ficou preservado na cópia local de recuperação. O efeito atual das folhas usa pituacu_leaf_group_wind.gdshader. A mecânica do jogo permanece igual.

No Godot 4.8 RC1, passaram WorldMapProbe, Act1BoatIdleProbe, PituacuTreeWindProbe, RodMapMatrixProbe e UIFlowProbe. A importação em cópia isolada sem cache terminou com código 0. Nela, 128 recursos de cenas, scripts e shaders carregaram sem erro, e os testes de mapa e das 12 combinações de vara e local passaram novamente. As seis capturas dos mapas e a da loja em 1080p foram idênticas antes e depois. Na loja em 720p, a diferença ficou na região da saudação variável de Gerson. O verificador de caminhos literais indicou apenas windows_save_profile.id, gerado pelo plugin na exportação Windows. Nenhum pacote foi gerado.

## 14/12/2026 — Arquivamento das artes de produção, fase 2

Foram transferidos 59 materiais de produção, 8 poses de caminhada e 17 referências artísticas, além de 78 arquivos de importação, para arquivo/Matriz no repositório. Como a pasta Matriz externa estava sem acesso de escrita, foi mantida uma cópia local organizada pelos caminhos originais, isolada por .gdignore. Os 162 arquivos foram comparados por SHA-256 com os originais e com o ZIP de transferência. A ferramenta de separação das camadas de Pituaçu conseguiu ler o panorama arquivado com 3840 × 1080. O manifesto do Ato II aponta para a folha de arremesso arquivada.

No Godot 4.8 RC1, passaram Act1BoatIdleProbe, DiqueParallaxProbe, PituacuTreeWindProbe, ArthurAct2SheetsProbe, RodMapMatrixProbe e UIFlowProbe. As 12 combinações de mapa e vara cobriram 2.056 quadros. As oito comparações em 720p e 1080p mantiveram o enquadramento. Sete capturas foram idênticas e a diferença da loja em 720p ficou restrita à saudação variável. A checagem de 503 caminhos indicou apenas windows_save_profile.id, gerado durante a exportação. Não houve nova exportação ou medição do tamanho de um pacote Windows.

## 14/12/2026 — Preparação da edição Windows

A entrega reúne a migração para Godot 4.8 e a limpeza revisada de recursos. Em arquivo/Matriz, o commit inclui somente a folha citada no manifesto do Ato II e o panorama necessário à ferramenta de Pituaçu. As demais matrizes arquivadas continuam na cópia local de produção. O pacote e seus testes constam em [[11 - Validação e Entrega Windows]].

## 21/12/2026 — Vídeo no encerramento de Pituaçu

O envelope da caminhada final abre a mensagem em vídeo, pausa a caminhada e o áudio da cena e retoma o mesmo ponto ao fechar. A mensagem recomeça ao reabrir o envelope. A nota do Ato III registra os controles e a nota de entrega Windows reúne a validação e o checksum.
