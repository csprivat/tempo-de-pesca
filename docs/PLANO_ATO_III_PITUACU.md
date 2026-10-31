# Plano de desenvolvimento — ATO III: Pituaçu

Status: desenvolvimento autorizado por Cristian após aprovação do elenco e escolha de uma breve comemoração. Primeira versão funcional implementada; o blockout redesenhado e sua diferenciação espacial em relação a Itacimirim foram aprovados. Arthur aos 12 anos e Cristian tiveram amostras aprovadas, estados finais produzidos e integração concluída em 2026-09-19. Traíra e tainha finais foram produzidas como arquétipos dos nomes populares, sem atribuição taxonômica específica, e o tucunaré aprovado foi reutilizado. A arte ambiental em cinco camadas foi produzida a partir das referências do parque, integrada com parallax e validada sem alterar a composição aprovada. Ver `ATO_III_DESENVOLVIMENTO.md` para arquivos, testes e continuidade.

## 1. Direção definida por Cristian

- Arthur tem 12 anos.
- Local: Parque Metropolitano de Pituaçu, Salvador.
- Arthur pesca acompanhado do pai, Cristian, que atua como NPC em segundo plano.
- Aleatoriamente, Cristian arremessa e prende a isca em um galho, criando alívio cômico.
- Reutilizar as mecânicas validadas e preservar a identidade visual do jogo.
- Condição de progressão confirmada: capturar um peixe troféu para concluir o ATO III e liberar a próxima fase, seguindo o modelo do ATO II.
- Elenco aprovado por Cristian: traíra, tucunaré e tainha. A traíra da classe troféu é o objetivo de conclusão; tucunaré e tainha são capturas regulares.
- Encerramento escolhido: breve comemoração entre Arthur e Cristian em formato de cutscene. Duração proposta de 6–10 segundos, com opção de continuar, mantendo a conclusão salva independentemente da apresentação.
- Esclarecimentos devem ser feitos uma pergunta por vez.

As cinco referências visuais foram recebidas e analisadas na conversa. Originais em `D:/Tempo de Pesca/Matriz/Assets/Referências/Pituaçu/`. Elas orientam a composição e a ambientação; não determinam espécies, profundidade real ou regras de gameplay. As escolhas de composição abaixo são propostas de adaptação ao jogo.

## 2. Proposta de experiência

Um momento de convivência entre pai e filho, com Arthur mais velho e visualmente reconhecível. A evolução de idade aparece na apresentação, postura e diálogo; não implica alterar força, dificuldade ou regras de pesca automaticamente.

Proposta inicial de encenação: Arthur pesca na margem em primeiro plano; Cristian permanece em um ponto próximo, mas recuado na composição. Uma árvore próxima ao pai fornece o galho do evento. A câmera mantém a leitura de Arthur, da linha e da água como prioridade.

O jogador mantém o ciclo de exploração, preparação, arremesso, espera, fisgada, luta e captura já existente. A companhia do pai acrescenta personalidade e narrativa, sem introduzir uma obrigação de resgatá-lo ou uma nova mecânica de enrosco para Arthur.

As referências sustentam a proposta de pesca na margem e movimentação lateral. Adaptar a perspectiva fotográfica à câmera e à apresentação de pesca existentes. Não incluir barco controlável, novos controles ou novos sistemas nesta primeira entrega sem uma decisão de design.

## 3. Preservação visual

- Usar cenas e artes aprovadas dos atos anteriores como referência de acabamento, proporções, contornos, animação, interface e legibilidade.
- Paleta proposta a partir das fotografias: verdes de vegetação e gramado, água azul-esverdeada com reflexos escuros, terra em tons quentes, céu azul e nuvens claras. Converter essas relações de cor ao tratamento visual aprovado do jogo, sem copiar o acabamento fotográfico.
- Representar Arthur aos 12 anos mantendo seus traços reconhecíveis. Não resolver o envelhecimento apenas ampliando o sprite antigo.
- Separar personagem, vara, linha e isca conforme os contratos visuais existentes; recalibrar âncoras das mãos e ponta da vara para as futuras proporções.
- Manter Cristian legível em segundo plano, com escala e contraste subordinados à ação de Arthur.
- Reservar uma área clara para galho e isca presa, sem sobrepor o HUD ou confundir as duas linhas.
- Planejar camadas de fundo, vegetação distante, margem, água, personagens e primeiro plano. Validar a composição antes de produzir as camadas finais.

Inventário visual concluído para esta etapa: Arthur aos 12 anos nos estados já usados pelo jogo; Cristian esperando, arremessando, reagindo, recuperando a isca e comemorando; traíra e tainha com animações mínimas de nado; tucunaré aprovado reutilizado; cenário em cinco camadas panorâmicas com parallax. Personagens, peixes, equipamentos e mapa permanecem separados. Eventuais efeitos mínimos de água ou ambiente ficam para refinamento posterior, se necessários.

### Leitura das referências recebidas

| Imagem / arquivo | Elementos observados | Aplicação proposta |
| --- | --- | --- |
| 1 — `Parque-Metropolitano-de-Pituacu-Uma-Experiencia-Ecologica-em-Salvador.jpg` | Margem curva gramada, palmeiras, vegetação densa e pedalinhos claros ao fundo | Silhueta das margens e ambientação de parque |
| 2 — `p-sa-parquepituacu_r.jpg` | Água aberta, margem oposta arborizada, árvore baixa próxima e palmeira lateral | Equilíbrio entre área de água legível e moldura vegetal |
| 3 — `rio-para-vista-pesca.jpg` | Troncos laterais, galhos sobre a água, faixa clara de solo, gramado e sombras | Referência principal para o ponto de pesca e a árvore de Cristian |
| 4 — `003_140.jpg` | Gramado sombreado, palmeiras, bicicletas e pedalinhos | Detalhes opcionais de lazer, subordinados à pesca |
| 5 — `lagoa-principal.jpg` | Lagoa ampla, céu com nuvens, vegetação contínua, pedalinhos de cisne e edifícios distantes | Profundidade do panorama e detalhes reconhecíveis do fundo |

### Composição proposta para o mapa

1. Fundo distante: céu e margem oposta arborizada, com poucos detalhes urbanos discretos inspirados na imagem 5.
2. Lagoa: área visual aberta, com reflexos simplificados. Pedalinhos podem aparecer pequenos e distantes como decoração, sem colisão ou interação; sua inclusão é opcional.
3. Margem jogável: faixa de terra clara e gramado inspirada na imagem 3, traduzida para a geometria lateral já utilizada pelo jogo. Manter um corredor contínuo para caminhada e acesso à água.
4. Arthur: posição principal de pesca com espaço livre acima da vara e na trajetória do arremesso.
5. Cristian: pequena faixa de margem recuada, deslocada lateralmente de Arthur, junto à árvore. O galho avança sobre o espaço do pai e oferece uma silhueta clara para a isca presa.
6. Primeiro plano: troncos e folhas nas extremidades e no alto. Reduzir a densidade da copa em relação à fotografia 3 para preservar a visão da ação e do HUD.

As duas linhas devem permanecer distinguíveis. No evento, destacar a isca do pai contra uma região de fundo simples; não posicionar o enrosco no corredor de arremesso de Arthur. A composição deve funcionar na câmera normal, sem exigir zoom para entender a piada.

Refinamento implementado em 2026-09-19: durante a pesca, a porção submersa ocupa aproximadamente 48% da altura da tela, preservando Arthur e Cristian inteiros no enquadramento. O diagnóstico exige no mínimo 40% de área submersa e verifica os retângulos completos dos dois personagens. A câmera de navegação e a composição aprovada não foram alteradas.

Proposta de iluminação: dia claro com sombras suaves sob a árvore, aproveitando a sensação de sombra da imagem 3 e a abertura de céu das demais. Horário exato permanece uma escolha artística, não uma decisão já confirmada.

As fotos não mostram o fundo subaquático. Planejar essa região com a linguagem visual já aprovada e geometria adequada às mecânicas compartilhadas; sedimentos, plantas e profundidades específicos ainda não estão definidos. Água aparentemente escura nas fotos não deve comprometer a visibilidade necessária aos peixes e à isca no jogo.

## 4. Reutilização obrigatória

A autoridade é a diretriz `DIRETRIZ_REUSO_MECANICAS.md` e a revisão aprovada `REVISAO_REUSO_MECANICAS_2026-09-16.md`, posterior às auditorias de agosto.

| Responsabilidade | Base a consumir no ATO III |
| --- | --- |
| Mira, carga, prévia e arremesso | `FishingCastModel` e apresentação existente |
| Isca, descida e recolhimento | `FishingWaitBaitMotionModel` e `FishingRetrieveModel` |
| Linha | `FishingLineSimulation` |
| Peixes, nado e população | `Fish.tscn`, `FishAI` e `FishPopulationLifecycle` |
| Seleção de mordida e fisgada | `FishBiteCandidateSelector` e `FishingHookRules` |
| Movimento, tensão, stamina e captura | `FishingFightMotionModel` e `FishingFightRules` |
| Registro da captura | `FishingCatchTransaction` |
| Inventário, equipamento e persistência | `GameState`, `EquipmentRegistry` e `SaveManager` |
| Mapa e interface | `MapRegistry`, `SharedRuntimeUI` e `FishingFightHUD` |

Reaproveitar `ArthurGroundController` e os contratos da fundação de pesca terrestre onde forem compatíveis. Antes de integrar, identificar dependências explícitas de Itacimirim e do visual do ATO II. Extrair apenas os contratos necessários para reutilização, preservando o comportamento existente; não copiar o controlador inteiro para criar uma versão Pituaçu.

Conteúdo local permitido: geometria da margem, superfície e limites aquáticos, profundidades, pontos de captura, espécies e parâmetros, câmera, cenário e narrativa. O alvo de captura deve continuar alcançável dentro da água; a animação de desembarque não substitui a regra compartilhada de captura.

Configuração final de Pituaçu: população 3:1:1 (tainha, tucunaré, traíra); tainhas em slots pequeno, médio e grande por meio das classes já existentes do `FishAI`; três centros horizontais espaçados ao longo da área; tainhas na camada superior, tucunaré na intermediária e traíra troféu isolada no terço mais profundo. O domínio local de população chega a y 1500 e o limite jogável a y 1460. Distribuição, reposição, escala por tamanho, projeção na faixa e contenção continuam nos componentes compartilhados. Limites e slots estáveis são opt-in de Pituaçu e não alteram o sorteio nem a geometria aprovada dos atos anteriores.

## 5. NPC Cristian e evento do galho

Rotina proposta: esperar → preparar arremesso → arremessar → pescar normalmente ou prender a isca → perceber → reagir/tentar soltar → recuperar → voltar a esperar.

- Cristian é ambientação narrativa nesta versão. Não disputa os peixes de Arthur, não concede itens e não modifica o inventário.
- Se o arremesso do NPC precisar de trajetória física, consumir o modelo compartilhado com parâmetros próprios; não escrever outra física de pesca.
- O enrosco é uma sequência de apresentação com um ponto de ancoragem no galho. Não introduz uma regra global de colisão da linha com árvores.
- Isca e linha do pai pertencem ao NPC e permanecem separadas dos objetos de Arthur.
- A piada se apoia numa pausa de percepção, olhar para o galho e reação discreta; texto e som são opcionais e posteriores.
- Arthur mantém o controle. Não abrir diálogo obrigatório nem deslocar a câmera para forçar a piada.
- Sortear o evento apenas quando Cristian estiver visível e o jogador estiver em situação tranquila. Adiar durante fisgada, luta, captura, menus e narrativa.
- Se Arthur entrar em uma fase crítica durante a gag, suprimir fala/som de destaque e concluir a recuperação discretamente.
- Pausar os temporizadores com o jogo e cancelar a sequência ao sair do mapa.

Configuração implementada e aprovada para o ciclo autônomo: primeira oportunidade após 8–16 segundos elegíveis; novas oportunidades a cada 12–24 segundos; isca na água por 2–4 segundos; o próximo enrosco é sorteado para ocorrer dentro de 2–5 arremessos, com intervalo mínimo adicional de 45 segundos. Um único agendador impede sobreposição e os testes mantêm disparos determinísticos. A rotina não depende de interação do jogador.

A gag não deve ser requisito de conclusão, pois sua ocorrência é aleatória. Decidir depois se a primeira ocorrência merece uma fala exclusiva persistida; o ciclo comum pode reiniciar ao visitar o mapa.

## 6. Progressão confirmada e conteúdo pendente

Decisão de Cristian: seguir o modelo do ATO II, capturando um peixe troféu para liberar a próxima fase.

Fluxo aprovado: pesca com as mecânicas compartilhadas → encontro com a traíra troféu do ato → fisgada e luta pelas regras validadas → captura confirmada → registro da conclusão e liberação da próxima fase. Cristian aceitou a seleção e a recomendação da pesquisa. A captura deve passar pela transação compartilhada; apenas avistar, fisgar ou esgotar o peixe não conclui o ato.

Reutilizar o suporte existente à classe de tamanho troféu e ao registro de progressão. Se a orquestração necessária ainda estiver acoplada ao ATO II, extrair somente o trecho reutilizável, com configuração por ato, sem duplicar regras. Não transportar automaticamente conteúdo exclusivo de Itacimirim, como espécie, recompensa ou cutscene.

Persistir conclusão e desbloqueio sem duplicação ao recarregar o jogo ou capturar outro troféu. Em caso de fuga ou quebra, manter a possibilidade de uma nova tentativa. A gag de Cristian continua independente da progressão. Identidade e destino da próxima fase permanecem em aberto; registrar o desbloqueio sem tentar carregar uma cena inexistente.

Proposta de ligação: disponibilizar Pituaçu após a conclusão do ATO II, preservando equipamentos e inventário. Confirmar a intenção narrativa antes de implementar esse desbloqueio.

Definir posteriormente, uma pergunta por vez: eventual preparação para o encontro; recompensa adicional, se houver; aparência/figurino de Cristian e Arthur; duração desejada. O elenco, a traíra troféu e a breve comemoração já estão definidos. O protótipo disponibiliza o troféu sem requisito adicional de capturas, pois essa condição não foi solicitada. Não presumir nova vara ou aumento de dificuldade.

Quando a progressão estiver definida, registrar `act_3` e um identificador estável para o mapa, integrar o desbloqueio e testar saves anteriores. Qualquer campo novo deve ter padrão seguro e impedir recompensa ou conclusão duplicada. Não registrar uma rota pública para uma cena ainda inexistente.

## 7. Etapas de desenvolvimento

| Etapa | Trabalho | Critério de saída |
| --- | --- | --- |
| 1. Fechar direção | Referências recebidas, elenco e troféu aprovados; consolidar enquadramento e apresentação do encerramento | Brief visual e narrativo coerente com as decisões de Cristian |
| 2. Protótipo de composição | Margem, água, posições, câmera e galho com formas simples e recursos provisórios existentes | Arthur, pai, linha e peixes legíveis; captura geometricamente alcançável |
| 3. Integrar pesca | Consumir núcleo compartilhado e adaptar apenas geometria/apresentação | Ciclo completo no mapa; nenhuma cópia de regra validada |
| 4. Integrar NPC | Rotina ambiente e gag configurável usando apresentação provisória | Aleatoriedade controlada, recuperação, pausa e ausência de interferência |
| 5. Conteúdo e progressão | Espécies escolhidas, falas, objetivo, desbloqueio, conclusão e save | Ato jogável do início ao fim e retomada consistente |
| 6. Produção visual dos personagens | Concluída: Arthur e Cristian finais após aprovação das amostras | Identidade preservada, estados mínimos completos e âncoras locais integradas |
| 6B. Produção visual dos peixes | Concluída: traíra e tainha finais por nome popular; tucunaré aprovado reutilizado | Três espécies legíveis, animações mínimas, alfa e âncoras de boca integrados |
| 6C. Produção visual do mapa | Concluída: cinco camadas panorâmicas a partir das referências do parque | Paisagem limpa, parallax, margem fixa e coluna d'água legível |
| 7. Validação final | Integração, regressão dos atos anteriores e avaliação humana | Critérios técnicos atendidos e ritmo/visual avaliados por Cristian |

O protótipo foi desenvolvido sem depender dos sprites finais. Após as aprovações visuais, os substitutos antigos de personagens e peixes foram removidos de Pituaçu sem alterar as mecânicas. O blockout permanece oculto como referência geométrica, e o cenário final em camadas consome essa mesma composição com parallax próprio.

## 8. Verificação e riscos

Verificar o ciclo completo pelos métodos de produção: arremesso, entrada na água, WAIT, aproximação/mordida, fisgada, luta, esgotamento, captura e salvamento. Cobrir falha de fisgada, fuga/quebra, troca de equipamentos e retorno ao mapa. Revalidar os atos I e II quando houver adaptação de componentes compartilhados.

Verificar a gag com sorteio controlado: ocorrência e ausência, intervalo mínimo, NPC fora da câmera, pausa, saída do mapa, entrada de Arthur em luta durante o evento, retorno da isca e ausência de efeitos no inventário/população. Usar saves isolados para migração e retomada.

Verificar progressão: captura comum não conclui o ato; captura do troféu designado conclui e libera a próxima fase; fuga/quebra permite nova tentativa; conclusão e desbloqueio sobrevivem ao reinício; repetição da captura não duplica conclusão ou eventuais recompensas.

Inspecionar a apresentação em movimento: proporções e âncoras, contraste das duas linhas, leitura dos peixes, margens da câmera, HUD e custo do NPC. Compilação e testes isolados não comprovam equivalência de gameplay; a conclusão exige integração e avaliação visual. O humor e a frequência exigem uma sessão jogada por Cristian.

Riscos principais: acoplamento terrestre a Itacimirim; galho competir com o arremesso de Arthur; repetição cansativa da gag; novas proporções desalinharem o equipamento; layout tornar a captura inalcançável. Resolver primeiro com contratos mínimos, composição e parâmetros, sem redesenhar as mecânicas aprovadas.

## 9. Pesquisa de peixes da Lagoa de Pituaçu

A pesquisa das espécies é responsabilidade do planejamento. Cristian solicitou a seleção de três a quatro peixes com ocorrência no local. Foram selecionados três nomes populares com registros explicitamente relacionados à Lagoa de Pituaçu, evitando completar a lista por mera distribuição regional.

| Peixe selecionado | Evidência de ocorrência | Papel aprovado no jogo |
| --- | --- | --- |
| Traíra | Plano de manejo do Parque, INEMA/SEMA, página impressa 12: menciona traíras presentes na lagoa e as caracteriza como nativas persistentes | Peixe de destaque; exemplar da classe troféu conclui o ato |
| Tucunaré | Reportagem de 12/03/2013 do Correio, reproduzida pelo iBahia: o trecho dedicado a Pituaçu menciona tucunarés na lagoa | Captura regular de maior desafio, sem liberar a fase |
| Tainha | Mesma reportagem, no mesmo trecho específico de Pituaçu, registra tainhas | Captura regular para variar o elenco |

Fontes consultadas:

- [Plano de manejo do Parque Metropolitano de Pituaçu — INEMA/SEMA, p. 12](https://www.ba.gov.br/inema/sites/site-inema/files/migracao_2024/arquivos/wp-content/files/Resolucao_5.091___Aprova_Plano_de_Manejo_do_Pituau.pdf#page=13).
- [Alta temperatura e falta de chuva baixam nível das lagoas — iBahia/Correio, 12/03/2013, seção Pituaçu](https://www.ibahia.com/salvador/alta-temperatura-e-falta-de-chuva-baixam-nivel-das-lagoas).

Limite da evidência: são registros documentais de ocorrência por nome popular, não um inventário taxonômico recente. Não permitem fixar os nomes científicos exatos das populações locais, sua abundância atual, peso máximo ou tamanho de troféu. Para não bloquear a apresentação, Cristian aprovou representar traíra e tainha por arquétipos visuais genéricos dos nomes populares e reutilizar o tucunaré já aprovado, sem acrescentar nomes científicos. Não assumir automaticamente tucunaré-amarelo/azul, uma espécie particular de tainha ou Hoplias malabaricus para a traíra local.

Decisão de design aprovada por Cristian com a resposta “sugestão aceita”: elenco de traíra, tucunaré e tainha, com a traíra troféu liberando a próxima fase. A escolha do troféu se apoia na documentação oficial de sua ligação com a lagoa; os papéis de dificuldade são decisões de jogo. Força, stamina, frequência e dimensões serão configuradas dentro dos contratos existentes, sem criar novas mecânicas ou atribuir esses valores aos registros ecológicos. A aprovação do elenco não resolve as limitações de identificação taxonômica descritas acima.

A tilápia apareceu em referências complementares, mas não é necessária para completar o escopo de três a quatro peixes. Não usar anúncio de futuro repovoamento como comprovação de introdução realizada. Registros da bacia do Rio das Pedras, do Dique ou do Rio Joanes não devem ser tratados como registros específicos desta lagoa.

Na etapa de pesquisa nenhum sprite ou cadastro foi criado ou modificado. A produção posterior, registrada em `ATO_III_DESENVOLVIMENTO.md`, seguiu a limitação acima e não transformou os nomes populares em identificação taxonômica.
