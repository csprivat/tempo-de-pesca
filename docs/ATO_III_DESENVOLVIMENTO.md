# ATO III — primeira versão funcional

## Escopo e estado

Cristian autorizou iniciar o desenvolvimento inicialmente com sprites adiados e depois aprovou o blockout e a identidade espacial de Pituaçu. Em 2026-09-19 autorizou a produção dos personagens finais e aprovou as amostras de Arthur aos 12 anos e de Cristian após uma revisão de proporção corporal. Na mesma data aprovou produzir traíra e tainha como arquétipos visuais dos nomes populares, sem atribuição taxonômica específica, e reutilizar o tucunaré já aprovado. A arte ambiental em camadas também foi produzida a partir das referências do parque e integrada sem substituir a composição aprovada. Composição, mecânicas, progressão, personagens, peixes e cenário estão integrados.

## Implementado

- `scenes/Pituacu.tscn`: cena acessível pelo menu de mapas após concluir o ATO II, com Arthur identificado aos 12 anos, câmera e pesca terrestre existentes.
- `PituacuBlockout`: preserva a geometria aprovada de lagoa, margem, caminho e árvore como base oculta de referência. A apresentação visível usa cinco camadas finais de arte ambiental e mantém a identidade própria de Pituaçu: lagoa ampla, caminho de parque, margem oposta arborizada, pedalinhos discretos, árvore lateral e área submersa aberta. O corredor local continua em x 820–3220, com a superfície compartilhada em 860 e o domínio subaquático a partir de 1080.
- `ShoreFishingEncounter`: extração do fluxo anteriormente localizado em `ItacimirimCarapicuEncounter`. O ATO II mantém um adaptador de compatibilidade e os mesmos valores padrão. Pituaçu configura população, faixas de profundidade, identidade do troféu e callback de progressão. Arremesso, WAIT, linha, FishAI, fisgada, luta, desembarque e captura continuam nas implementações compartilhadas.
- Elenco: tainha, tucunaré e traíra. Tucunaré reutiliza o cadastro e a arte aprovados do Dique; apenas a âncora de boca é fornecida localmente. Traíra e tainha usam seus conjuntos finais próprios, produzidos como representações pelos nomes populares e sem nome científico presumido. Pesos, comprimentos e parâmetros de jogo continuam sendo valores de design, não dados biológicos certificados.
- `CristianFishingNPC`: usa os cinco estados finais de Cristian — espera, arremesso, reação ao enrosco, recuperação e comemoração — em uma rotina ambiental autônoma. Arremessa para pontos aleatórios da água, mantém a isca brevemente visível, recolhe e sorteia após quantos arremessos ocorrerá o próximo enrosco no galho. Suspende em menus/pausa/cutscene; só inicia eventos quando está visível em NAVIGATE ou WAIT. Uma sequência iniciada termina discretamente caso Arthur entre em luta. Não interfere nos peixes nem no inventário.
- Traíra narrativa da classe troféu: captura confirma `act_3` dentro da transação compartilhada, antes do salvamento. A próxima fase é representada por `GameState.is_act_unlocked("act_4")`; nenhum mapa ou destino fictício foi criado.
- Comemoração breve: poses finais próprias de Arthur e Cristian, aproximação leve da câmera, texto e indicação de conclusão durante oito segundos, com botão Continuar. O peixe permanece como entidade separada e não foi incorporado ao sprite dos personagens.
- Save v2: campo opcional `pending_pituacu_celebration` com padrão falso para saves anteriores. Retoma uma comemoração interrompida; pular/finalizar não repete captura nem conclusão. Falha de salvamento preserva o estado pendente em memória conforme o contrato compartilhado.

## Verificação realizada

Executor: `tests/RunAct3.ps1`, usando o executável Godot **console** 4.7.1. Usa APPDATA e LOCALAPPDATA isolados em `.validation/act3/test-profile`; saves normais não foram usados.

- Importação e inicialização do mapa sem erros de script.
- Três ciclos completos em Pituaçu e quatro em Itacimirim: arremesso, entrada na água, aproximação/mordida de FishAI, entrada de fisgada, luta real até esgotamento, elegibilidade, desembarque, captura e save.
- O teste controla tempo, sorteio e localização inicial do encontro para ser determinístico; não injeta mordida, sucesso de fisgada, stamina zerada ou autorização de captura. Exercita direita e esquerda entre os casos, não cada espécie em ambas as direções.
- Capturas regulares não concluem o ATO III; a traíra troféu conclui. Progressão repetida não duplica a conclusão.
- Novo jogo e conclusão apenas do ATO I não liberam Pituaçu. Conclusão do ATO II libera, com idade 12 na seleção e retomada.
- Save v2 anterior sem o campo novo continua válido.
- Testes do NPC: bloqueio de início em situação inelegível, enrosco, pausa, recuperação e prevenção de repetição pelo intervalo mínimo.
- Segundo processo: retoma a comemoração pendente sem adicionar outro peixe e finaliza pelo botão/método Continuar.
- Terceiro processo: confirma a conclusão, o desbloqueio lógico do ATO IV e a ausência de repetição da comemoração.
- ATO II continua disparando a narrativa Maré Mansa após seu troféu. ATO I teve inicialização verificada; seu ciclo completo não foi repetido nesta etapa, pois sua implementação não foi alterada.

Todos os três processos terminaram com `ACT3_INTEGRATION_OK`. Logs: `.validation/act3/main.log`, `resume.log`, `finished.log`.

## Validação em execução e correções — 2026-09-16

Foi adicionada a cena de diagnóstico `tests/Act3VisualProbe.tscn`, executada no Godot com APPDATA e LOCALAPPDATA isolados em `.validation/act3/visual-profile-*`. Ela usa os nós e processos de produção do mapa e verifica movimento, retorno sem deriva, população, arremesso até WAIT, linha e terminal visíveis, enrosco determinístico de Cristian, comemoração, acionamento real do botão Continuar e limpeza persistida do estado pendente.

A inspeção foi limitada a duas imagens-chave, sobrescritas a cada execução:

- `.validation/act3/visual/pituacu_wait_and_snag.png`: câmera de pesca, Arthur, linha, isca, cinco peixes ativos e evento do galho no mesmo enquadramento.
- `.validation/act3/visual/pituacu_celebration.png`: pose de comemoração, Cristian, texto e botão Continuar.

Problemas encontrados e corrigidos:

- Cristian estava alto demais para a geometria provisória e parecia flutuar sobre a lagoa. Sua posição vertical foi ajustada para apoiar os pés na faixa de margem, mantendo-o menor e recuado em relação a Arthur.
- A linha e a isca cenográficas de Cristian eram desenhadas também em `WAITING`, o que deixava uma linha sem função no cenário e durante a comemoração. Agora aparecem durante arremesso, espera da isca na água, enrosco e recuperação; a vara permanece visível em espera.
- O enrosco dependia de uma linha fina e de uma isca pequena. A linha recebeu contraste/espessura local, a isca presa ficou maior e uma indicação curta, `A isca prendeu no galho!`, aparece somente durante `SNAGGED`. Ela é suprimida com a apresentação quando o NPC é suspenso e não invade a comemoração.

Resultado visual: Arthur, sua vara, linha e terminal permanecem distinguíveis do conjunto de Cristian; a área subaquática mantém contraste suficiente para os peixes; o galho, a isca presa e a reação são entendidos na câmera normal. A comemoração não conserva a linha cenográfica do pai, mostra a pose CATCH de Arthur e mantém o botão Continuar legível.

Após as correções, `tests/Act3VisualProbe.tscn` terminou com `ACT3_VISUAL_PROBE_OK`. `tests/RunAct3.ps1` também foi repetido integralmente e os três processos terminaram novamente com `ACT3_INTEGRATION_OK`, cobrindo o ciclo completo das três espécies de Pituaçu, a captura da traíra troféu, conclusão/desbloqueio, retomada, persistência e os quatro ciclos de regressão do ATO II.

Esta etapa constitui inspeção visual automatizada do jogo em execução, não uma sessão humana de balanceamento. Ainda não se declara aprovação de dificuldade/ritmo nem desempenho de exportação.

## Produção e integração dos personagens finais — 2026-09-19

### Direção aprovada

- Arthur mantém pele morena quente, cabelo escuro cacheado, expressão reconhecível e sandálias azuis, agora com proporções próprias de um menino de 12 anos: mais alto e esguio, sem ampliar mecanicamente o sprite do ATO II. Figurino: camisa UV azul-petróleo de manga longa e bermuda cáqui.
- Cristian foi produzido a partir das quatro fotografias fornecidas e da amostra aprovada: cabelo curto escuro com grisalho, barba cheia escura e grisalha, óculos de grau azuis, corpo adulto robusto, camisa UV branca de manga longa, bermuda preta e sapatilha fechada de pesca. A primeira amostra foi rejeitada por cabeça grande; a segunda corrigiu a proporção para aproximadamente sete cabeças de altura e foi aprovada antes das folhas de estados.
- Personagem, vara, linha, isca e peixe permanecem em camadas separadas. Nenhum quadro final incorpora equipamento, evitando duplicação e preservando os controladores compartilhados.

### Arquivos produzidos

- `assets/acts/act_3/characters/arthur/frames/`: 15 PNGs — idle, oito fases de caminhada, aim, cast, wait, hook, fight e catch.
- `assets/acts/act_3/characters/arthur/resources/arthur_ato3_sprite_frames.tres` e `scenes/ArthurAct3Visual.tscn`: montagem dos mesmos oito estados consumidos pela implementação existente.
- `assets/acts/act_3/characters/cristian/frames/`: cinco PNGs — waiting, casting, snagged, recovering e celebrating.
- `assets/acts/act_3/characters/cristian/resources/cristian_ato3_sprite_frames.tres`: estados visuais ligados à máquina ambiental existente.
- `tools/ConvertChromaSprite.ps1`: pós-processamento técnico determinístico autorizado para transformar somente o fundo magenta de produção em alfa real e normalizar a amostra transparente; não redesenha nem recompõe os personagens.

Todos os 20 PNGs finais têm canvas 1024×1536, canal alfa e exterior transparente. A geração foi feita em modo de edição com a amostra aprovada como referência de identidade; os quadros do ATO II foram usados apenas como referência de fase corporal/posição das mãos. Os prompts mantiveram figurino e proporções aprovados, corpo inteiro, perspectiva do jogo, ausência de equipamento e fundo de cor-chave uniforme. Não foram criadas variantes sem uso previsto.

### Integração e preservação do reuso

- `ArthurAct2Visual.gd` recebeu offsets de solo opcionais por estado. O array vazio conserva exatamente a compensação histórica de 40 px do ATO II; somente `ArthurAct3Visual.tscn` fornece a calibração própria dos novos desenhos.
- `ArthurAct2EquipmentRig.gd` recebeu âncoras de mão opcionais e locais. Os valores padrão continuam sendo os aprovados do ATO II; Pituaçu habilita seus cinco valores próprios na cena, sem alterar vara, linha, terminal ou regras de pesca.
- Os pés dos estados de Arthur foram alinhados à linha de solo já usada pelo gameplay. A caminhada tolera apenas a pequena variação interna entre os oito desenhos, sem escala por quadro.
- Cristian usa o mesmo `CristianFishingNPC`: cada transição existente seleciona a animação correspondente, enquanto vara, linha e isca continuam desenhadas separadamente. O sprite é espelhado localmente para olhar para o galho e Arthur; o estado `celebrating` apenas muda a apresentação e oculta o equipamento ambiental.
- `PituacuEnvironment.gd` ativa a pose de comemoração do pai junto da pose CATCH de Arthur e a limpa ao continuar. Botão, retomada pendente, salvamento, idempotência da conclusão e desbloqueio lógico permanecem inalterados.
- O texto de status do mapa identificava corretamente cenário e peixes como provisórios nesta etapa; após a produção dos peixes, passou a indicar somente o cenário provisório.

### Verificação após integração

- Importação dos 20 PNGs concluída pelo Godot 4.7.1 sem erro de recurso ou script.
- Validação automatizada de dimensões/transparência: 20/20 arquivos em 1024×1536, formato ARGB e cantos com alfa zero.
- `tests/RunAct3.ps1`: três processos concluídos com `ACT3_INTEGRATION_OK`. Foram repetidos os ciclos completos de tainha, tucunaré e traíra troféu em Pituaçu, os quatro ciclos do ATO II, a inicialização do ATO I, a conclusão, o desbloqueio, o save pendente, a retomada e a finalização. O teste agora também confirma a folha final de oito passos de Arthur, o estado de comemoração de Cristian e que o ATO II continua apontando para seu próprio sprite aprovado.
- `tests/Act3VisualProbe.tscn`: `ACT3_VISUAL_PROBE_OK` com perfil isolado em `.validation/act3/visual-profile-final-art`. Foram mantidas somente as duas capturas existentes: enrosco/espera e comemoração.
- Inspeção das duas capturas: Arthur é o foco, vara/linha/terminal permanecem legíveis, Cristian fica menor e recuado junto à árvore, a isca presa e a reação apontam para o galho, e a comemoração mostra os dois personagens sem equipamento duplicado, com `Continuar` legível.

## Produção e integração dos peixes finais — 2026-09-19

### Direção e arquivos

- Direção aprovada: representar traíra e tainha pelos arquétipos visuais reconhecíveis dos nomes populares, sem declarar uma espécie científica que as fontes de Pituaçu não sustentam. O tucunaré aprovado do Dique foi reutilizado sem gerar uma variante redundante.
- Traíra: `assets/acts/act_3/fish/traira/`, com três PNGs (`tail_center`, `tail_near` e `tail_far`) e `traira_swim.tres`.
- Tainha: `assets/acts/act_3/fish/tainha/`, com os mesmos três estados de cauda e `tainha_swim.tres`.
- Os dois recursos reproduzem o contrato existente de quatro quadros: centro → cauda próxima → centro → cauda afastada, a 8 FPS. Cada PNG mede 1536×1024, usa ARGB e tem exterior transparente.
- A geração usou a ferramenta integrada de imagens, com o tucunaré aprovado como referência de linguagem visual. Primeiro foi fixado um quadro central de identidade para cada peixe; os dois quadros seguintes editaram apenas o terço traseiro/cauda. O fundo magenta uniforme foi convertido em alfa real pelo pós-processamento determinístico já autorizado em `tools/ConvertChromaSprite.ps1`.
- A traíra recebeu corpo alongado oliva/castanho, manchas, cabeça larga e boca grande, sem barbilhões. A tainha recebeu corpo fusiforme prateado, cabeça romba, boca pequena, cauda bifurcada e dorsais separadas. Não foram produzidas variantes sem uso.

### Integração e âncoras

- `assets/data/fish.json` aponta traíra e tainha para os novos `SpriteFrames` e registra `mouth_anchor_source_offset` `[740.0, 9.0]`, medido no contato frontal da boca. As descrições deixam explícita a representação por nome popular; nenhum campo de nome científico foi inventado.
- A escala continua derivada do comprimento visual pelo `FishAI`, e personagem, peixe, vara, linha e isca permanecem objetos separados. Nenhuma regra de mordida, fisgada, luta ou captura foi duplicada.
- `assets/data/pituacu_fish_encounters.json` mantém a proporção local 3:1:1 — três tainhas, um tucunaré e uma traíra. A reconciliação continua a cargo de `FishPopulationLifecycle`, inclusive cobertura de espécies, reposição e pesos de excedentes.
- Pituaçu ativa slots estáveis opcionais do `ShoreFishingEncounter`. Os três slots de tainha reutilizam `FishAI.force_size_class` nas classes pequena, média e grande, garantindo variação visual dentro da espécie sem criar outra regra de tamanho. O recurso é opt-in; Itacimirim e os demais mapas conservam o sorteio anterior, como confirmado pela regressão.
- As faixas de profundidade locais são tainha `[0.12, 0.40]`, tucunaré `[0.30, 0.56]` e traíra troféu `[0.82, 0.92]`. A faixa do troféu não se sobrepõe às faixas regulares; tainha e tucunaré ainda podem compartilhar parte da coluna d'água. A projeção e a contenção continuam sendo as compartilhadas; isso garante que o troféu ocupe a maior profundidade enquanto está na população, mas permite sua aproximação válida da isca durante o encontro.
- `tests/Act3Integration.gd` agora confirma os quatro quadros finais de cada novo conjunto e que o tucunaré continua apontando para o recurso aprovado. O lançamento controlado da traíra foi trazido para dentro da faixa útil: junto à borda direita, o corpo completo do troféu final não cabia para alinhar a boca, e a contenção compartilhada recusava corretamente a sobreposição. Nenhuma tolerância ou regra de pesca foi relaxada.
- O rótulo de Pituaçu agora informa apenas `cenário provisório`.

### Verificação

- Importação dos seis PNGs concluída pelo Godot 4.7.1 sem erro. Validação técnica: 6/6 arquivos em 1536×1024, ARGB, com alfa zero nos cantos.
- `tests/RunAct3.ps1`: os três processos isolados terminaram com `ACT3_INTEGRATION_OK`. Além dos ciclos completos, o teste afirma contagem 3:1:1, diferença visual mínima de 20 unidades entre a menor e a maior tainha e posição vertical da traíra troféu abaixo de todos os peixes regulares. Conclusão, desbloqueio lógico, comemoração, retomada e persistência passaram; os quatro ciclos do ATO II e a inicialização do ATO I também passaram.
- `tests/Act3VisualProbe.tscn`: `ACT3_VISUAL_PROBE_OK` com o perfil isolado `.validation/act3/visual-profile-final-fish-distribution`. A única imagem inspecionada para esta alteração foi `.validation/act3/visual/pituacu_wait_and_snag.png`; ela confirmou os três portes de tainha, a proporção entre espécies, a traíra na maior profundidade, transparência, escala, linha/isca de Arthur e o evento do galho no enquadramento normal. A captura de comemoração foi apenas sobrescrita pelo diagnóstico existente, sem nova análise visual por não haver mudança nessa apresentação.

## Ampliação da área submersa na câmera de pesca — 2026-09-19

- O enquadramento de pesca de Pituaçu foi deslocado para baixo, de `fishing_offset.y = -55` para `80`, e o limite inferior local da câmera passou de `1400` para `1600`. A câmera de navegação, o mundo, os personagens e a geometria aquática não foram movidos.
- A linha da área submersa passou a aparecer aproximadamente no meio da tela; na captura de validação, a porção submersa ocupa cerca de 48% da altura, contra aproximadamente 31% no enquadramento anterior.
- Arthur e Cristian continuam inteiramente dentro do viewport. O diagnóstico agora verifica automaticamente área submersa mínima de 40% e o retângulo completo dos dois sprites dentro da tela durante `WAIT`.
- Com o novo enquadramento, a mensagem do enrosco foi deslocada 45 px para baixo no espaço local de Cristian, evitando a faixa de instruções e permanecendo entre o galho e o NPC.
- `tests/Act3VisualProbe.tscn` terminou com `ACT3_VISUAL_PROBE_OK` no perfil isolado `.validation/act3/visual-profile-water-ratio-final`. Depois da alteração de câmera, `tests/RunAct3.ps1` voltou a terminar com `ACT3_INTEGRATION_OK` nos três processos, incluindo todos os ciclos de Pituaçu e a regressão dos atos anteriores.

## Redistribuição dos peixes na área submersa ampliada — 2026-09-19

- `ShoreFishingEncounter` recebeu limites inferiores opcionais para população e gameplay. Os padrões continuam em 1360 e 1220, preservando Itacimirim; somente Pituaçu configura população até y 1500 e faixa jogável até y 1460.
- O `FishableWaterDomain` de Pituaçu foi estendido de y 1360 para y 1500. A água visual já terminava em y 1600, portanto nenhuma camada gráfica ou composição de margem foi redesenhada.
- As três tainhas usam centros horizontais separados por 650 unidades para cada lado do centro, totalizando pelo menos 1200 unidades entre os extremos, e raio horizontal reduzido para 150. Elas ocupam a camada superior `[0.12, 0.38]` nos portes pequeno, médio e grande.
- O tucunaré ocupa a camada intermediária `[0.45, 0.64]`, com área de deslocamento própria. A traíra troféu ocupa `[0.82, 0.92]`, sem sobreposição vertical com as espécies regulares, e permanece no terço visível mais profundo enquanto nada livremente.
- Aproximação da isca, fisgada, luta e desembarque continuam no controlador compartilhado. O limite jogável mais profundo permite alcançar os peixes na nova área sem relaxar contato de boca, contenção do corpo ou elegibilidade de captura.
- `tests/Act3Integration.gd` passou a verificar separação horizontal dos slots de tainha, ordenação vertical das espécies e presença do maior peixe no terço profundo. `tests/RunAct3.ps1` terminou novamente com `ACT3_INTEGRATION_OK` nos três processos, incluindo os ciclos completos e a regressão dos atos I e II.
- `tests/Act3VisualProbe.tscn` terminou com `ACT3_VISUAL_PROBE_OK` no perfil isolado `.validation/act3/visual-profile-fish-redistribution`. A única captura inspecionada confirmou o uso das camadas superior, intermediária e profunda, mantendo Arthur, Cristian, linha e isca visíveis.

## Produção e integração da arte ambiental — 2026-09-19

### Direção, referências e arquivos

- As cinco fotografias de referência em `D:/Tempo de Pesca/Matriz/Assets/Referências/Pituaçu/` orientaram lagoa aberta, margem oposta arborizada, palmeiras, caminho claro, árvore de sombra e pedalinhos distantes. A composição permaneceu limpa: não foram adicionados ciclistas, mobiliário repetido, multidões ou decoração interativa.
- A geração foi feita pela ferramenta integrada de imagens, em modo de geração, com um prompt por camada. O conjunto de prompts pediu ilustração digital panorâmica coerente com os personagens aprovados, câmera lateral, dia claro, ausência de texto/personagens/equipamento e separação compatível com parallax. As camadas transparentes usaram fundo magenta uniforme convertido tecnicamente em alfa real.
- Arquivos finais, todos em 3840×1080: `assets/acts/act_3/landscape/pituacu/parallax/pituacu_far_lagoon_v1.png`, `pituacu_mid_opposite_shore_v1.png`, `pituacu_playable_bank_tree_v1.png`, `pituacu_underwater_far_v1.png` e `pituacu_underwater_bed_v1.png`.
- O solo do asset submerso foi revisado após a avaliação de Cristian: sedimento e plantas ocupam no máximo os 10% inferiores da imagem, deixando a coluna d'água livre e o maior peixe legível na profundidade aprovada.
- A árvore/margem jogável foi mantida em camada própria, com copa compacta e tronco lateral. Personagens, vara, linha, isca, peixes e textos continuam separados da arte do mapa.

### Integração e parallax

- Transição margem/subaquático: `pituacu_water_edge.gdshader` aplica sobreposição com mistura suave e contorno irregular em coordenadas do mundo. A água distante cobre desde y=1020, ocultando a antiga emenda reta em y=1080; o tom da água recebe a mesma máscara. Domínios de pesca e contato dos personagens não foram deslocados. Captura `pituacu_wait_and_snag.png` inspecionada; `ACT3_VISUAL_PROBE_OK`.

- Revisão dos recortes: `pituacu_buildings_v2.png` substitui a extração parcial por fachadas completas geradas com a ferramenta integrada de imagens, a partir do recorte original dos edifícios. A camada está em (3390,470), escala 0,18, atrás da floresta; preserva o acompanhamento de câmera em 25%. Fragmentos desconectados foram removidos da máscara da paisagem. Capturas em x=2700 e x=3000 inspecionadas; `ACT3_VISUAL_PROBE_OK`.
- Prompt da versão v2: “Only the distant blue-gray and ivory apartment building cluster from the reference, on transparent background. Preserve relative roof heights, spacing, perspective and painted daylight colors. Reconstruct complete uninterrupted facades below the occluding trees. Remove all vegetation, sky, clouds and water; no holes in facades.” Refinamento: “Preserve the buildings; remove all glow, haze and background outside crisp architectural silhouettes; keep solid facades and narrow antialiased edges.”

- Edifícios separados em `pituacu_buildings_v1.png` e no nó `SurfaceArt/Buildings`, atrás da vegetação distante. A camada acompanha 25% do deslocamento da câmera, entre o céu (55%) e a paisagem. Os prédios foram removidos da textura da paisagem para evitar duplicação. O teste visual verifica movimento independente dos três planos.

- Revisão de bugtrack: o céu foi separado do panorama que continha céu, árvores e lagoa. `pituacu_far_landscape_cutout_v1.png` preserva a paisagem original com recorte transparente; `pituacu_sky_parallax_v1.png` fornece o céu independente, acompanhando 55% do deslocamento horizontal da câmera. A margem jogável continua fixa. O recorte é reproduzível com `tools/split_pituacu_landscape.py`.
- O céu foi criado com a ferramenta integrada de imagens a partir do panorama original. Prompt: “Create only its independent background sky for a 2D game parallax layer. Remove the lake, trees, buildings and shore and reconstruct continuous blue daylight sky and soft white clouds behind them. Preserve the original sky colors, lighting and painted illustration style. Wide panoramic composition, no horizon, no land, no water, no objects, no text. Avoid stretched clouds.”
- Validação da revisão: `ACT3_VISUAL_PROBE_OK` verificou o movimento independente e a cobertura nas extremidades; capturas de navegação e deslocamento foram inspecionadas. `tests/RunAct3.ps1` passou nos três processos.

- `scenes/Pituacu.tscn` carrega as cinco texturas. O desenho provisório de `PituacuBlockout` foi apenas ocultado, não removido; assim a geometria aprovada e os pontos de referência continuam disponíveis sem aparecer por cima da arte.
- `PituacuEnvironment.gd` aplica deslocamentos horizontais distintos a lagoa distante (`0,012`), margem oposta (`0,026`), água submersa distante (`0,008`) e leito (`0,034`). A margem jogável permanece fixa para não deslocar os pés de Arthur e Cristian nem as âncoras do equipamento.
- A água lógica, os domínios dos peixes, a superfície de arremesso e as câmeras não foram recriados. A arte consome a geometria e as mecânicas compartilhadas já validadas.
- O rótulo temporário `Protótipo · cenário provisório` foi substituído por `Parque Metropolitano de Pituaçu`.

### Verificação

- Importação concluída no Godot 4.7.1 sem erro de recurso ou script. As cinco imagens medem 3840×1080; margem oposta, margem jogável e leito preservam exterior transparente.
- `tests/Act3VisualProbe.tscn` terminou com `ACT3_VISUAL_PROBE_OK` usando save/perfil isolado em `.validation/act3/visual-profile-final-map-art-tree`. O diagnóstico confirma velocidades distintas de parallax, margem jogável fixa, área submersa mínima, personagens inteiros, população, linha/isca, evento do galho, comemoração e Continuar. Foi inspecionada somente `.validation/act3/visual/pituacu_wait_and_snag.png`.
- `tests/RunAct3.ps1` terminou novamente com `ACT3_INTEGRATION_OK` nos três processos isolados. Passaram os ciclos completos, a traíra troféu, conclusão, retomada e persistência, além dos quatro ciclos de regressão do ATO II e da inicialização do ATO I.

### Correção de exibição do leito — 2026-09-20

- Após a redução aprovada da altura do solo, a parte opaca do asset passou a começar somente na faixa inferior da imagem, mas o `Sprite2D` continuou centralizado em y 1620. Com isso, seus primeiros pixels visíveis começavam perto de y 1860, abaixo do viewport e do domínio aquático.
- `Underwater/NearBed` foi reposicionado para y 1060. A borda inferior do asset agora coincide com y 1600, e sedimentos/plantas aparecem entre aproximadamente y 1300 e y 1600 sem aumentar novamente a altura do solo.
- `tests/Act3VisualProbe.gd` passou a calcular o retângulo realmente usado pela textura e falha se o leito não intersectar a parte inferior do domínio de pesca. A correção altera somente apresentação; profundidades, distribuição dos peixes, câmera e mecânicas permanecem iguais.

### Limpeza da interface e posições na margem — 2026-09-20

- Os rótulos `LocationLabel`, `PrototypeLabel` e `ObjectiveLabel` foram ocultados. Isso remove do canto superior esquerdo o título, o subtítulo do parque e o objetivo/conclusão, sem afetar instruções contextuais, loja, pausa, HUD de luta ou o painel da comemoração.
- Arthur passou da linha de caminhada y 953 para y 1015, reduzindo de 127 para 65 unidades a distância entre seus pés e o início da água em y 1080. Posição inicial e `navigation_baseline_y` foram alteradas juntas; o corredor horizontal e a superfície de arremesso permanecem iguais.
- A primeira correção da vara ambiental apenas estendeu o cabo atrás do personagem e foi reprovada por Cristian: a parte visível continuou suspensa na pose de espera. A correção seguinte recalibrou o ângulo dessa pose pelos dois contatos reais das mãos (`-42, -162` e `-26, -147`), reposicionando cabo e ponta sobre a diagonal correta. Os demais estados conservaram suas âncoras existentes e não são considerados visualmente aprovados por esta correção.
- Como a nova linha de caminhada aproxima também a câmera da água, a mensagem do enrosco foi compensada 60 px para baixo no espaço local de Cristian, preservando sua separação das instruções centrais.
- A sonda visual passou a verificar os três rótulos ocultos, a nova distância de Arthur para a margem e a interseção geométrica entre vara e empunhadura de Cristian.
- `tests/Act3VisualProbe.tscn` terminou com `ACT3_VISUAL_PROBE_OK` no perfil isolado `.validation/act3/visual-profile-layout-cleanup-final`. Foram conferidas apenas a navegação e a cena do enrosco. `tests/RunAct3.ps1` terminou com `ACT3_INTEGRATION_OK` nos três processos, incluindo as três espécies de Pituaçu, a traíra troféu, persistência e os quatro ciclos de regressão do ATO II.
- Após a reprovação da primeira correção da vara, a pose de espera foi novamente conferida em `.validation/act3/visual/pituacu_navigation_layout.png`; a sonda terminou com `ACT3_VISUAL_PROBE_OK` no perfil isolado `.validation/act3/visual-profile-cristian-rod-contact` e agora exige contato da vara com as duas âncoras de mão.

### Arremessos ambientais autônomos de Cristian — 2026-09-20

- A máquina de apresentação ganhou o estado local `FISHING`, que reutiliza a pose de espera aprovada. O ciclo agora é `WAITING → CASTING → FISHING → RECOVERING → WAITING`; ele não cria captura, mordida, população ou inventário paralelos.
- O primeiro arremesso ocorre após 8–16 segundos elegíveis e os seguintes após 12–24 segundos. Cada arremesso comum escolhe um ponto diferente à esquerda de Cristian dentro da água (`x -300..-140`, `y 190..235` no espaço local), descreve uma curva curta, mantém a isca por 2–4 segundos com oscilação mínima e recolhe.
- Em vez de uma chance sem garantia, o controlador sorteia entre 2 e 5 arremessos para o próximo enrosco. Quando a contagem termina, a trajetória usa o ponto aprovado do galho à esquerda, exibe a reação e só volta ao ciclo após recuperar a isca. Um intervalo mínimo de 45 segundos impede eventos especiais excessivamente próximos.
- A rotina inicia sozinha enquanto Cristian está visível e Arthur está em navegação ou espera; não depende de botão, proximidade, diálogo ou outra interação. Pausa, menus, comemoração e situações críticas continuam respeitando a elegibilidade já existente.
- `tests/Act3VisualProbe.tscn` terminou com `ACT3_VISUAL_PROBE_OK` no perfil isolado `.validation/act3/visual-profile-cristian-autonomous-casts`; a única captura nova inspecionada foi `.validation/act3/visual/pituacu_cristian_water_cast.png`. `tests/RunAct3.ps1` terminou com `ACT3_INTEGRATION_OK` nos três processos e agora cobre alvo aquático aleatório, espera da isca, recolhimento e enrosco garantido no intervalo sorteado, além das regressões dos atos anteriores.

## Reorganização dos arquivos gráficos do projeto — 2026-09-20

- O inventário encontrou 167 recursos gráficos/`SpriteFrames` divididos entre `assets/art`, `arthur_act2`, `arthur_act3`, `ato2`, `ato3` e `cristian_act3`. A estrutura foi consolidada em `assets/acts/act_1`, `act_2` e `act_3`; no nível superior de `assets` permanecem somente `acts`, `audio`, `data` e o documento do padrão.
- Cada ato passou a usar `characters/<nome>`, `fish/<especie>` e `landscape/<local>`. ATO II também possui `equipment` e `cutscenes`. Diretórios de espécies com espaços foram normalizados para `snake_case`.
- Frames e recursos de Arthur foram agrupados por ato. Cristian ficou em `act_3/characters/cristian`; Fábio em `act_2/characters/fabio`. Previews e duplicatas históricas foram preservados em `reference`, sem apagar fontes.
- O tucunaré permanece canônico em `act_1/fish/tucunare`, pois é a arte aprovada originalmente no Dique; Pituaçu continua reutilizando esse mesmo recurso em vez de manter uma cópia no ATO III.
- Todas as referências em cenas, scripts, JSON, recursos `.tres`, arquivos `.import`, testes e documentação foram atualizadas. A varredura posterior encontrou zero referências `res://assets/...` ausentes e nenhuma ocorrência dos antigos prefixos.
- O padrão permanente foi registrado em `assets/README.md`, incluindo propriedade, nomes, diretórios opcionais, regra para recursos compartilhados e verificações obrigatórias após movimentos.
- Reimportação isolada do Godot 4.7.1 concluiu 151 imagens sem erro. `tests/RunAct3.ps1` terminou com `ACT3_INTEGRATION_OK` nos três processos: ATO III completo, quatro ciclos do ATO II e inicialização/população do ATO I. `tests/Act3VisualProbe.tscn` terminou com `ACT3_VISUAL_PROBE_OK` no perfil isolado `.validation/asset-reorg-visual-profile`.

## Higiene de arquivos e reconstrução do cache — 2026-09-22

- A revisão separou arquivos de execução, fontes de arte, configuração de importação e ferramentas de desenvolvimento dos artefatos realmente descartáveis. Não foram encontrados arquivos `.tmp`, `.bak`, `.old`, `.orig`, `.rej`, logs ou arquivos de tamanho zero fora de `.godot` e `.validation`.
- A inspeção inicial encontrou 153 arquivos `.import`, todos com fonte correspondente. Oito sidecars pertenciam exclusivamente a imagens históricas em diretórios `reference`/`preview`; esses diretórios receberam `.gdignore` e os sidecars dispensáveis foram removidos. Os 145 arquivos `.import` ativos foram preservados porque guardam parâmetros necessários para uma reimportação determinística. `tests` e `tools` também foram mantidos; não são carregados por `project.godot`, cenas ou scripts de produção, e os testes continuam sendo a proteção de regressão dos atos I–III.
- Foram removidos aproximadamente 251 MB acumulados: cerca de 181 MB de cache regenerável em `.godot` e 70 MB de saves isolados, logs, capturas e perfis antigos em `.validation`. O cache foi então reconstruído do zero pelo Godot 4.7.1, importando 145 recursos ativos sem dependências ausentes. A pasta `.validation` voltou a conter somente `.gdignore` depois das verificações.
- `.gitignore` passou a excluir `.validation`, logs, temporários, backups usuais e resíduos de Windows/macOS, além de `.godot`, evitando que novas saídas locais sejam incorporadas ao projeto por engano.
- A varredura confirmou que `project.godot`, as cenas, os scripts e os shaders de produção não referenciam `.validation`, `tests`, `tools`, perfis de teste ou logs. Todos os 145 sidecars de importação ativos apontam para fontes existentes; materiais preservados como referência ou preview não são mais importados pelo motor.
- Após a limpeza, `tests/RunAct3.ps1` terminou com `ACT3_INTEGRATION_OK` nos três processos e saves isolados: ciclo do ATO III, troféu, conclusão/persistência e regressões dos atos I e II. A cena principal também iniciou em modo headless com perfil isolado e terminou sem erro. Isso confirma que nenhum arquivo removido era necessário para executar o jogo.

## Revisão de identidade após teste de Cristian — 2026-09-16

Cristian testou a versão e apontou que Pituaçu parecia uma cópia idêntica de Itacimirim. O diagnóstico confirmou a causa: apesar do conteúdo novo, a primeira versão havia preservado exatamente a posição inicial x 1920, corredor x 1000–2840, offsets/zoom da câmera e silhueta lateral herdados do ATO II. A reutilização técnica havia ultrapassado o limite e carregado também a composição do mapa.

Correções aplicadas sem alterar as mecânicas compartilhadas:

- novo desenho local de lagoa/parque com margem curva, faixa de caminhada orgânica, margem oposta, abertura de céu, pedalinhos e elementos de parque provisórios;
- corredor de Pituaçu ampliado para x 820–3220 e domínio de população correspondente, sem modificar Itacimirim;
- Arthur passa a iniciar em x 2040, enquanto Cristian e a árvore formam um núcleo próprio à esquerda;
- câmera de navegação própria: offset `(-120, -365)`, zoom `0.92` e visão mais aberta do parque;
- câmera de pesca própria: offset `(-140, -55)`, zoom `1.04`, favorecendo a composição assimétrica entre Arthur, Cristian, galho e área de arremesso;
- transição de câmera local ajustada para 0,8 s.

A primeira tentativa com Arthur mais à direita revelou, no teste integrado, que arremessos naturais podiam posicionar a boca da traíra e da tainha além da faixa segura do corpo do peixe. O ponto inicial foi corrigido para x 2040; o teste não foi relaxado nem a contenção compartilhada foi alterada.

Depois do ajuste, o diagnóstico visual voltou a terminar com `ACT3_VISUAL_PROBE_OK`. `tests/RunAct3.ps1` terminou novamente com `ACT3_INTEGRATION_OK` nos três processos, incluindo tainha, tucunaré, traíra troféu, conclusão, comemoração, persistência e os ciclos de regressão do ATO II.

Cristian aprovou o blockout redesenhado e a nova identidade espacial de Pituaçu. A aprovação cobre composição, diferenciação em relação a Itacimirim e direção provisória do mapa; não converte os recursos temporários em arte final nem antecipa a produção dos sprites adiados.

## Continuidade

### Refinamento funcional após aprovação do blockout

Corrigida a indicação textual do enrosco de Cristian: agora depende também da elegibilidade da apresentação. Ao entrar em fisgada/luta ou retirar Cristian do enquadramento, a mensagem deixa de aparecer, enquanto a sequência já iniciada continua até recuperar a isca. Menus e comemoração continuam suspendendo o NPC. A composição aprovada foi preservada; os parâmetros de frequência foram posteriormente substituídos pelo ciclo autônomo registrado acima.

O teste integrado passou a verificar a mensagem durante a situação tranquila, sua supressão durante situação crítica/fora da câmera, continuidade da recuperação, pausa e bloqueio de novo evento enquanto inelegível. `tests/RunAct3.ps1` passou nos três processos, incluindo os sete ciclos de captura de Pituaçu/Itacimirim e a persistência da comemoração. Nenhuma captura de tela ou sprite foi gerado nesta etapa.

1. Fazer uma sessão humana curta em movimento para avaliar apenas cadência da caminhada, frequência/ritmo do enrosco e leitura das âncoras em diferentes resoluções; os testes automatizados já cobrem geometria e estados.
2. Manter traíra e tainha identificadas apenas pelo nome popular até surgir evidência taxonômica suficiente; a arte final atual assume deliberadamente arquétipos genéricos. Não substituir o tucunaré aprovado sem uma nova decisão visual.
3. Manter a arte ambiental integrada sobre o blockout aprovado; ajustes futuros devem ser locais e não substituir a composição, a geometria ou os contratos de parallax.
4. Ajustar apenas parâmetros locais de Pituaçu se a sessão humana apontar excesso de espera, dificuldade ou repetição, preservando as regras compartilhadas.
5. Definir destino do ATO IV em planejamento próprio. Atualmente apenas seu desbloqueio lógico está implementado; o ATO IV não foi iniciado.

Para continuidade com Sol Médio, partir deste documento e de `PLANO_ATO_III_PITUACU.md`; não refazer a pesquisa nem duplicar os componentes de pesca.

## Rastreabilidade

Os backups, perfis, capturas e logs temporários que existiam em `.validation` foram removidos na revisão de higiene de 2026-09-22; eram resultados regeneráveis e não faziam parte do jogo. O diretório `.validation` permanece protegido por `.gdignore` e ignorado pelo Git. O diretório `.git` atual não é reconhecido como repositório pelo Git; nenhuma tentativa de reparo nem commit foi feita.
