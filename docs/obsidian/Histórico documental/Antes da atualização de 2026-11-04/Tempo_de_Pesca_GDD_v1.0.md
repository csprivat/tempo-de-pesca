# Tempo de Pesca — Game Design Document (GDD)

**Versão:** 1.0 — Consolidação pós-ATO I  
**Data:** 18 de agosto de 2026  
**Engine de referência:** Godot 4.7.1 — OpenGL Compatibility  
**Plataforma-alvo:** Windows x64  
**Resolução-base:** 1920×1080  
**Estado de referência:** ATO I concluído e validado; este documento consolida a visão pré-projeto com o comportamento efetivamente aprovado no primeiro ato.

## 1. Finalidade deste GDD

Este documento define a visão de produto, as regras de design e os contratos de gameplay de **Tempo de Pesca** a partir de duas fontes:

1. a documentação pré-projeto, que estabeleceu conceito, direção artística, arquitetura desejada, UI/UX, áudio e uma primeira proposta de mecânica de pesca;
2. o ATO I efetivamente desenvolvido e validado, que transformou várias dessas ideias em sistemas concretos e corrigiu hipóteses que não funcionaram bem em runtime.

A finalidade do GDD não é congelar a implementação atual nem duplicar documentação técnica. Ele deve servir como **fonte de intenção de design** para os próximos atos e, principalmente, impedir que sistemas já validados sejam reescritos desnecessariamente.

### 1.1 Regra de precedência

Quando houver divergência entre a concepção antiga e o produto validado, prevalece a seguinte ordem:

1. comportamento aprovado em execução;
2. contratos consolidados na documentação técnica do ATO I;
3. código e recursos vigentes do projeto para valores concretos não registrados no GDD;
4. documentação pré-projeto apenas como referência histórica de intenção.

Uma ideia do pré-projeto que foi substituída não deve reaparecer em atos futuros apenas porque está documentada em uma versão antiga.

### 1.2 Estados usados neste documento

| Estado | Significado |
| --- | --- |
| **CANÔNICO / VALIDADO** | Comportamento comprovado no ATO I e que deve ser preservado ou reutilizado. |
| **DIRETRIZ** | Decisão de design válida para o jogo, mas que pode exigir implementação ou polimento futuro. |
| **ESPECÍFICO DO MAPA/ATO** | Pode variar por cenário sem alterar o núcleo. |
| **SUBSTITUÍDO** | Ideia pré-projeto que não representa mais o design atual. |
| **ADIADO** | Ideia ainda compatível com a visão, mas fora do marco validado do ATO I. |

## 2. Visão do jogo

**Tempo de Pesca** é um jogo 2.5D de pesca em visão lateral, ambientado em locais reconhecíveis da Bahia e estruturado como uma história de crescimento contada através da pesca.

O primeiro ato apresenta Arthur aos seis anos no Dique do Tororó, em Salvador. A pesca é o centro da experiência: navegar, escolher posição e isca, arremessar, esperar, fisgar, administrar a luta e finalmente capturar um peixe. A narrativa deve apoiar esse loop, não substituí-lo.

O produto prioriza uma experiência curta, estável, visualmente bonita e com mecânica madura. Sempre que houver conflito entre quantidade de conteúdo e qualidade, **reduzir conteúdo é preferível a degradar o núcleo jogável**.

## 3. Pilares de design

### 3.1 Pesca ativa, não automática

O jogador participa fisicamente do arremesso, da fisgada e da luta. O sucesso não deve depender apenas de seleção em menu, rolagem aleatória ou QTE isolado.

### 3.2 Leitura visual imediata

Personagem, vara, linha, anzol e peixe devem ser compreendidos rapidamente. Cenário e efeitos enriquecem a cena, mas não podem competir com os elementos de gameplay.

### 3.3 Bahia como identidade, não apenas decoração

Cada mapa deve ser reconhecível por paisagem, paleta, vegetação, arquitetura, água, fauna e atmosfera. O Dique do Tororó estabelece esse padrão com as esculturas dos orixás, a Fonte Nova, a encosta urbana e a água cinza-esverdeada.

### 3.4 Progressão por descoberta

Capturar espécies novas é mais importante do que acumular pontuação. O inventário representa espécimes; a descoberta representa memória/progresso permanente.

### 3.5 Sistemas reutilizáveis, conteúdo configurável

Novos atos devem reutilizar o núcleo validado de pesca. O comportamento deve variar por dados e configuração — espécie, tamanho, habitat, resistência, isca, população e mapa — e não pela criação de uma nova versão do mesmo sistema para cada cenário.

### 3.6 Escopo controlado e validação incremental

Mudanças devem ser pequenas, reversíveis e testadas no contexto real. Uma nova feature não justifica regressão em um bloco já aprovado.

## 4. Público, plataforma e experiência desejada

### 4.1 Perfil de experiência

- jogo single-player;
- ritmo contemplativo entre momentos de tensão;
- controles acessíveis, com profundidade suficiente para tornar peixes diferentes perceptíveis;
- narrativa emocional leve;
- sessões curtas ou médias;
- dificuldade baseada em leitura e gestão de risco, não em punição arbitrária.

### 4.2 Plataforma

- Windows x64 como alvo principal;
- teclado e mouse como baseline validado;
- suporte a gamepad permanece uma expansão possível;
- Godot 4.7.1 e renderer OpenGL Compatibility como baseline técnico do projeto.

## 5. Estrutura narrativa e de atos

A visão original previa múltiplos atos acompanhando o crescimento do protagonista. O pré-projeto apresentava idades conflitantes para o primeiro ato (6 e 8 anos) e uma progressão 8→10→12→14. O ATO I resolveu essa ambiguidade: **Arthur tem seis anos no primeiro ato**.

O GDD adota a seguinte regra:

- a idade, local, objetivo narrativo e equipamentos de cada ato são dados de conteúdo;
- o núcleo da pesca deve permanecer reconhecível entre atos;
- cada ato introduz variações suficientes para criar novidade sem recomeçar o jogo tecnicamente;
- a história deve ser contada por cenas breves, ambiente, progressão e recompensa, preservando o tempo de gameplay.

O número final de atos e as idades posteriores podem evoluir, desde que o primeiro ato permaneça canônico e a expansão não force reescrita do núcleo.

## 6. Loop principal

O ciclo canônico estabelecido no ATO I é:

**NAVEGAR → MIRAR → ARREMESSAR → ESPERAR → FISGAR → LUTAR → CAPTURAR → REGISTRAR/ARMAZENAR → VOLTAR A NAVEGAR**

Em paralelo, o jogador pode acessar a economia/progressão quando o estado permite.

### 6.1 Máquina de estados canônica

| Estado | Papel de design |
| --- | --- |
| `NAVIGATE` | Exploração/posicionamento, escolha de contexto, acesso à loja. |
| `AIM` | Definição da intenção do arremesso. |
| `CAST` | Trajetória do anzol/linha até a água. |
| `WAIT` | Leitura do ambiente, encontro e mordida de peixe elegível. |
| `HOOK` | Confirmação única da fisgada e transição para a luta. |
| `FIGHT` | Gestão de tensão, estamina, distância e comportamento do peixe. |
| `CATCH` | Consolidação do espécime, feedback, progresso e persistência. |

### 6.2 Regra de retomada

Tentativas de pesca são transitórias. Ao reiniciar o jogo, o jogador retorna a um estado seguro de exploração (`NAVIGATE` ou equivalente do mapa), sem restaurar uma luta incompleta.

## 7. Política obrigatória de reutilização de sistemas

Esta seção é uma regra de produção do jogo, não uma sugestão.

### 7.1 Princípio

**Todo sistema validado no ATO I deve ser reutilizado, parametrizado, extraído ou adaptado antes de se considerar uma reimplementação.**

Não é aceitável criar uma segunda mecânica de distribuição, uma segunda física de linha ou uma segunda luta apenas porque o novo ato usa outro cenário.

### 7.2 O que deve ser compartilhado

| Sistema | Contrato reutilizável |
| --- | --- |
| Máquina de estados de pesca | Mesma sequência conceitual e regras de transição, com extensões apenas quando necessárias. |
| Arremesso | Pré-visualização, trajetória, entrada na água e transição para espera. |
| Linha | Atualização contínua e sincronizada com a ponta da vara e o endpoint do anzol/peixe. |
| População de peixes | Reconcile local, entrada pelas bordas, reposição, aposentadoria e preservação após captura. |
| Nado/AI base | Movimento contínuo, orientação, entrada/saída e comportamento comum. |
| Encontro/mordida | Elegibilidade por peixe real, isca e contexto; reserva única. |
| Luta | Tensão, estamina, distância, comportamento e risco de ruptura. |
| Captura | Predicado autoritativo de exaustão + proximidade. |
| Classes de tamanho | Geração de tamanho/raridade e escala visual comum. |
| Espécime | Criação de uma captura individual com ID, espécie, peso e valor. |
| Inventário/progresso | Separação entre espécimes vendáveis e descoberta permanente. |
| Economia | Transação atômica de venda e leitura do estado autoritativo. |
| Persistência | Snapshot validado, save atômico, backup e recuperação. |

### 7.3 O que pode variar por mapa/ato

- arte e parallax;
- limites de navegação/exploração;
- composição de câmera;
- espécies disponíveis;
- profundidades e habitats;
- quantidade alvo de peixes;
- pesos de distribuição;
- iscas disponíveis;
- parâmetros de resistência por espécie/tamanho;
- objetivos narrativos;
- condição específica de conclusão do ato;
- equipamentos introduzidos.

### 7.4 Proibição de forks silenciosos

Se um sistema comum ainda estiver implementado dentro de um script específico do Dique, isso **não autoriza copiar o bloco para outro mapa**. A preferência é:

1. identificar o menor contrato validado;
2. extrair ou expor esse contrato sem alterar comportamento;
3. manter o ATO I como caso de regressão;
4. fornecer ao novo mapa apenas dados/configuração próprios.

Uma refatoração só é válida se preservar o comportamento aprovado. “Arquitetura mais limpa” não é motivo suficiente para reescrever um sistema funcional.

## 8. Mundo e câmera — ATO I

### 8.1 Espaço do Dique

| Propriedade | Baseline validado |
| --- | ---: |
| Mundo | `3840 × 1080` |
| Faixa horizontal do barco | `x = 120–3720` |
| Posição-base de referência | `(960, 530)` |

### 8.2 Composição de câmera

| Contexto | Y de referência | Zoom |
| --- | ---: | ---: |
| Navegação | `540` | `1.0` |
| Pesca | `720` | `1.8` |

A transição dura aproximadamente `0,45 s`.

O pré-projeto descrevia uma visão split rígida de 20% acima/80% abaixo da água. O produto final adotou uma composição de câmera dinâmica específica do Dique. Portanto, a regra canônica não é “split 20/80”; é **mudar a composição para tornar arremesso, linha e peixe legíveis**.

### 8.3 Regra de coordenadas

Distâncias de gameplay devem ser calculadas em um espaço consistente. Peixe, vara e limiar de captura não podem ser comparados misturando coordenadas locais e globais.

## 9. Distribuição e população de peixes

A concepção inicial usava “zonas de peixes” indicadas por sparkles e randomizadas por sessão. Essa abordagem foi substituída por uma população dinâmica local à câmera, que se mostrou mais adequada à navegação lateral.

### 9.1 Contrato validado

O gerenciador de população deve:

1. determinar a área útil ao redor do jogador/câmera;
2. reconciliar a população com uma quantidade alvo;
3. criar novos peixes nas duas bordas da área útil;
4. manter natação contínua;
5. aposentar peixes que saem da área relevante;
6. repor a população à medida que o jogador se desloca;
7. preservar os peixes restantes quando um indivíduo é fisgado ou capturado;
8. nunca exigir persistência das instâncias individuais entre sessões.

### 9.2 Baseline de distribuição do ATO I

O Dique trabalha com população local de aproximadamente **4–5 peixes ativos**. A regra de cobertura garante oportunidade de encontro com as quatro espécies do ato, evitando que o progresso dependa de longas sequências de azar.

Para o slot excedente, o baseline de peso relativo é:

| Espécie | Peso relativo do slot extra |
| --- | ---: |
| Tilápia | 100 |
| Carpa | 30 |
| Tambaqui | 8 |
| Tucunaré | 2 |

Esse modelo deve ser reutilizado como **algoritmo**, não necessariamente com os mesmos números. Novos mapas podem fornecer seus próprios alvos, espécies obrigatórias de cobertura e pesos extras.

### 9.3 Objetivo de design

A distribuição deve conciliar três metas:

- comunicar ecologia/raridade;
- evitar frustração de progressão;
- manter a cena viva durante deslocamento.

Raridade não deve significar ausência indefinida de uma espécie necessária para concluir um ato.

## 10. Nado e AI dos peixes

### 10.1 Núcleo reutilizável

O comportamento base validado inclui:

- entrada pelas duas bordas;
- orientação coerente com a direção;
- nado horizontal contínuo;
- animação de corpo/nadadeiras integrada ao movimento;
- manutenção de atividade enquanto não fisgado;
- reposição dinâmica conforme deslocamento da câmera;
- escala aplicada ao visual, não ao nó lógico inteiro.

### 10.2 Especialização por dados

Espécies futuras devem preferencialmente variar por:

- velocidade mínima/máxima;
- faixa de profundidade/habitat;
- interesse por iscas;
- frequência de mudança de direção;
- resistência na luta;
- tamanho/peso;
- raridade/distribuição.

Evitar condicionais dispersas como `if species == X` quando o mesmo resultado puder ser descrito em um registro de dados.

### 10.3 Transição para fisgada

Quando um peixe é reservado para encontro/fisgada:

- a referência precisa apontar para uma instância real e elegível;
- não pode haver duas reservas do mesmo peixe;
- os demais indivíduos continuam normalmente;
- a transição para `FIGHT` ocorre uma única vez.

## 11. Tamanhos, raridade e escala

O ATO I usa quatro classes globais de tamanho:

| Classe | Faixa probabilística de referência | Escala visual aprovada |
| --- | ---: | ---: |
| Pequeno | 45% | `0.0220` |
| Médio | 35% | `0.0314` |
| Grande | 16% | `0.0440` |
| Troféu | 4% | `0.0597` |

As probabilidades podem ser ajustadas por conteúdo futuro, mas a estrutura de classes deve ser reaproveitada quando possível.

### 11.1 Regras

- espécie e classe são conceitos separados;
- peso real é gerado dentro da faixa da espécie e deve ser coerente com a classe;
- escala é aplicada ao `AnimatedSprite2D`/visual, preservando o espaço lógico;
- qualquer alteração de escala precisa ser validada em nado, fisgada, luta e apresentação da captura.

## 12. Mira e arremesso

### 12.1 Pré-visualização

A mira usa uma curva de Bézier para antecipar a trajetória. Ela deve refletir lado, direção e potência de forma legível.

### 12.2 Trajetória validada do ATO I

| Parâmetro | Referência |
| --- | ---: |
| Velocidade inicial | `280–720 px/s` |
| Gravidade | `900 px/s²` |
| Arrasto | `0.12` |
| Restituição | `0.12` |
| Retenção na água | `0.32` |
| Duração | `0.35–0.75 s` |
| Altura de arco | `90–220 px` |

Esses valores são baseline do Dique. Um novo ato pode precisar de ajustes de escala espacial, mas deve reutilizar o modelo e alterar parâmetros, não trocar o sistema sem necessidade.

## 13. Linha, vara e anzol

### 13.1 Linha

A linha deve ser uma representação dinâmica atualizada durante a animação e o movimento. O ATO I eliminou três regressões que não podem retornar:

- linha rígida;
- origem atrasada ou fora da ponta da vara;
- linha estática durante mudança de pose.

### 13.2 Endpoint autoritativo

O endpoint visual e lógico precisa permanecer sincronizado com o anzol e, quando houver peixe fisgado, com o ponto de ligação definido pelo sistema de pesca.

### 13.3 Referências de ponta da vara no ATO I

| Estado | Offset aproximado |
| --- | --- |
| Espera | `(±128, −11)` |
| Mordida | `(±126, 5)` |
| Reação | `(±112, −38)` |

Esses offsets pertencem ao conjunto visual do ATO I e não devem ser copiados cegamente para uma nova vara. O **contrato de calibração** é reutilizável; os offsets são dados do asset/equipamento.

## 14. Mordida e fisgada

A ideia pré-projeto de uma janela fixa de aproximadamente 500 ms não é tratada como valor canônico. O comportamento final deve respeitar a implementação validada e o balanceamento vigente.

Uma mordida válida exige:

- peixe real presente;
- espécie/estado elegível;
- compatibilidade com a isca/regra de encontro;
- ausência de reserva duplicada;
- transição única para fisgada.

O feedback pode combinar movimento da linha, pose e áudio, mas o feedback não é fonte autoritativa da regra.

## 15. Luta com o peixe

A luta é o principal sistema de habilidade do jogo.

### 15.1 Grandezas autoritativas

- tensão atual da linha;
- resistência máxima da linha/equipamento;
- estamina atual e máxima do peixe;
- distância peixe–vara;
- estado comportamental do peixe;
- input de recolhimento/liberação;
- modificadores de espécie, tamanho e equipamento.

### 15.2 Estados comportamentais

O ATO I usa dois estados gerais:

- `OPPORTUNITY`: janela mais favorável ao recolhimento;
- `RESISTING`: peixe oferece resistência maior e aumenta o risco.

Esse par deve ser tratado como mecanismo base. Espécies futuras podem ajustar frequência, intensidade e duração sem criar uma luta inteiramente separada.

### 15.3 Contrato de estamina — CANÔNICO

A estamina do peixe:

- é inicializada uma vez ao entrar na luta;
- permanece estável ou diminui;
- **não se regenera quando o jogador solta o recolhimento**;
- é limitada ao intervalo válido;
- ao atingir a exaustão, permanece em zero até o final da luta.

A tentativa antiga em que soltar a linha restaurava estamina foi uma regressão real e não deve ser reintroduzida.

### 15.4 Contrato de tensão — CANÔNICO

- recolher aumenta tensão/risco;
- soltar reduz a tensão;
- insistir em recolher de forma incorreta pode romper a linha;
- a passagem de uma região segura para ruptura deve dar tempo humano de reação;
- HUD e regra de ruptura devem usar a mesma grandeza e o mesmo máximo.

### 15.5 Convergência — CANÔNICO

Uma estratégia correta de alternar recolher e aliviar precisa gerar progresso líquido positivo. O jogo não pode produzir um estado em que o peixe esteja esgotado, mas seja matematicamente impossível aproximá-lo.

A Carpa serviu como caso crítico de validação no ATO I. O balanceamento final do código, e não valores intermediários de testes, é a referência.

## 16. Regra de captura

O ATO I consolidou um único predicado autoritativo:

**captura = estamina esgotada E distância até a vara ≤ 150 px**

### 16.1 Invariantes

- estamina zero a mais de 150 px não captura;
- proximidade de até 150 px com estamina positiva não captura;
- a condição é reavaliada após o movimento final do frame;
- quando ambas as condições se tornam verdadeiras, `CATCH` ocorre imediatamente;
- a captura só pode ser consolidada uma vez.

Esse predicado é um dos principais blocos a reutilizar nos atos seguintes. Se um futuro modo exigir outra regra, a mudança deve ser deliberada e documentada como nova modalidade, não uma duplicação acidental.

## 17. HUD da luta

O HUD representa o estado autoritativo; não controla a mecânica.

### 17.1 Tensão

Mostra o risco atual de ruptura e deve corresponder à mesma variável usada na regra.

### 17.2 Progresso/estado da captura

O indicador precisa combinar o trabalho restante de forma coerente com estamina e aproximação.

Regras validadas:

- só retrocede quando existe perda posicional real;
- continua avançando após exaustão enquanto o peixe é aproximado;
- só atinge terminal quando o predicado completo de captura é verdadeiro;
- não pode ficar artificialmente preso em 1%;
- se atingir o terminal, `CATCH` deve ocorrer no mesmo ciclo.

## 18. Conteúdo do ATO I

### 18.1 Local

**Dique do Tororó — Salvador, Bahia.**

Elementos de identidade:

- água cinza-esverdeada;
- oito esculturas dos orixás;
- fonte;
- vegetação tropical;
- Arena Fonte Nova;
- encosta urbana;
- atmosfera tropical difusa.

### 18.2 Espécies canônicas

A proposta pré-projeto previa seis espécies. O ATO I foi reduzido para quatro, em linha com o princípio de escopo pequeno e polido.

| Espécie | Papel | Peso aprovado |
| --- | --- | ---: |
| Tilápia | Introdução e espécie dominante | `0.5–1.5 kg` |
| Carpa | Exige controle de luta | `1.0–2.5 kg` |
| Tambaqui | Mais pesado/resistente | `3.0–8.0 kg` |
| Tucunaré | Atlético e captura marcante | `5.0–12.0 kg` |

Foram retirados do primeiro ato: Cará, Tainha e Surubim. Tambaqui foi incorporado no lugar de parte do conteúdo inicialmente proposto.

### 18.3 Regra de conteúdo data-driven

O núcleo não deve conter exceções específicas por espécie quando o efeito puder ser descrito por dados. O registro de espécie deve concentrar, conforme aplicável:

- ID canônico;
- nome/localização;
- faixa de peso;
- parâmetros de luta;
- habitat/profundidade;
- velocidade de nado;
- iscas aceitas;
- raridade/peso de distribuição;
- arte/animação;
- valor econômico.

## 19. Iscas

A proposta inicial previa minhoca, camarão e artificial. O ATO I consolidou:

- **minhoca**;
- **massa**;
- **artificial (plug)**.

### 19.1 Modelo canônico do ATO I

As iscas são desbloqueios permanentes, não um estoque consumível por arremesso.

Regras:

- posse/desbloqueio persiste;
- isca selecionada persiste;
- a seleção precisa apontar para um ID canônico e desbloqueado;
- IDs desconhecidos em save são rejeitados/normalizados com segurança;
- compatibilidade é definida em dados, não pela UI.

O camarão permanece compatível com expansão futura, mas não faz parte do baseline do ATO I.

## 20. Equipamento

O pré-projeto imaginava compra de upgrades de vara e anzol já no MVP. O ATO I entregue não depende desses upgrades para seu ciclo completo.

Portanto:

- upgrades de equipamento são **ADIADOS/EXPANSÍVEIS**;
- qualquer equipamento futuro deve modificar parâmetros do mesmo sistema de arremesso/luta;
- uma nova vara não deve criar um novo minigame;
- offsets de grip/tip e aparência são dados do equipamento;
- resistência, potência e outros atributos devem entrar como modificadores explícitos de sistemas compartilhados.

## 21. Inventário de espécimes

Cada captura gera um espécime individual.

O registro precisa preservar, no mínimo:

- ID único;
- espécie;
- classe/tamanho;
- peso;
- dados de apresentação necessários;
- valor de venda aplicável.

### 21.1 Identidade monotônica

`next_catch_id` deve ser sempre maior que o maior ID restaurado do inventário. Se um save trouxer contador desatualizado, o carregamento corrige o próximo ID.

### 21.2 Espécime ≠ descoberta

| Conceito | Vendável? | Permanente? |
| --- | --- | --- |
| Espécime capturado | Sim | Até ser vendido |
| Espécie descoberta | Não | Sim |
| Conclusão do ato | Não | Sim |

Essa separação é fundamental para todos os atos.

## 22. Economia e loja

### 22.1 Modelo do ATO I

- moedas vêm da venda de peixes;
- vender remove o espécime;
- receita é adicionada ao saldo autoritativo;
- iscas permanentes podem ser desbloqueadas;
- a UI sempre lê o `GameState`.

### 22.2 Venda como transação única

1. calcular receita;
2. atualizar saldo;
3. remover os espécimes vendidos;
4. atualizar UI a partir do novo estado;
5. salvar imediatamente.

Saldo e inventário precisam pertencer ao mesmo snapshot. Isso evita duplicação de valor ou perda de moedas.

### 22.3 Acesso

No ATO I, a loja é aberta em `NAVIGATE` pela tecla `L`. Essa tecla é específica do controle atual; o contrato de design é **não abrir a loja durante uma tentativa ativa de pesca**.

## 23. Progressão do ATO I

O ATO I termina quando o jogador descobre as quatro espécies canônicas:

**Tilápia + Carpa + Tambaqui + Tucunaré.**

Regras:

- ordem não importa;
- duplicatas não duplicam progresso;
- vender peixes não remove descoberta;
- a quarta espécie inédita conclui o ato;
- conclusão é idempotente;
- depois de verdadeira, não regride em gameplay normal;
- conclusão é salva imediatamente.

O encerramento validado apresenta o marco “Um dia para lembrar”.

## 24. Persistência

A persistência é parte do design porque protege o valor percebido das capturas.

### 24.1 Estado permanente

- moedas;
- inventário;
- próximo ID de captura;
- iscas desbloqueadas;
- isca atual;
- espécies descobertas;
- conclusão do ato.

### 24.2 Estado transitório que não deve ser salvo

- estado atual da máquina de pesca;
- arremesso/luta ativa;
- tensão e estamina;
- peixes instanciados;
- timers/tweens;
- reservas de encontro;
- posição momentânea do barco/câmera;
- loja aberta;
- animações temporárias.

### 24.3 Save robusto — CANÔNICO

O `SaveManager` deve:

- validar esquema e tipos;
- validar IDs contra registros canônicos;
- rejeitar/normalizar entradas inválidas;
- reparar `next_catch_id`;
- produzir snapshot coerente;
- gravar primeiro em temporário;
- validar o temporário;
- preservar backup válido;
- promover com segurança para arquivo ativo;
- validar o ativo após promoção;
- usar ordem determinística de recuperação: ativo válido → backup válido → padrões.

### 24.4 Evolução do esquema

Mudanças futuras de save exigem versão e migração. Não renomear/remover campos persistentes sem estratégia explícita.

## 25. Direção de arte

### 25.1 Estilo

- ilustração digital pintada;
- sem pixel art;
- visão lateral 2.5D;
- riqueza cenográfica com leitura de gameplay preservada;
- contraste entre tons quentes de terra/arquitetura e frios de água/céu;
- identidade local forte.

### 25.2 Hierarquia visual canônica

1. personagem, barco/vara, linha, anzol e peixes;
2. água e margem funcional;
3. estátuas, fonte e vegetação;
4. cidade distante;
5. elementos de primeiro plano como moldura.

O olhar deve encontrar o personagem e a ação antes do fundo.

### 25.3 Tratamento final aprovado no ATO I

| Grupo | Saturação | Gamma | Exposição | Blur |
| --- | ---: | ---: | ---: | ---: |
| Céu/cidade | `0.86` | `0.84` | `1.05` | `0.65` |
| Margens | `0.84` | `0.78` | `1.08` | `0.30` |
| Estátuas | `0.88` | `0.88` | `1.03` | `0.20` |

O pré-projeto usava blur muito mais forte como ponto de partida (cidade 1.5, estátuas 0.75). O passe final demonstrou que profundidade funciona melhor pela combinação de blur discreto, saturação, gamma e exposição.

### 25.4 Regras de produção visual

- preservar PNGs originais;
- evitar edição destrutiva;
- preferir materiais/shaders parametrizados;
- preservar alpha;
- não aplicar tratamento de fundo a elementos de gameplay;
- validar assets no tamanho e zoom reais de jogo;
- não usar mais blur como solução automática para excesso de detalhe.

## 26. Personagem no ATO I

Arthur tem **seis anos**.

No Dique, o personagem aparece integrado ao barco em `BoatVisual`, com estados:

- `idle`;
- `aim`;
- `cast`;
- `wait`;
- `hook`;
- `fight`;
- `catch`.

A escala aprovada do `BoatVisual` é `0.18`.

A reação de esforço usa deslocamento/inclinação discreta e não deve receber transformações concorrentes que causem tremor ou desalinhamento da linha.

## 27. UI/UX

### 27.1 Princípio

UI minimalista durante gameplay. A interface informa o necessário sem cobrir a paisagem ou disputar atenção com o peixe e a linha.

### 27.2 Elementos essenciais

- instrução contextual de controles;
- mira/preview durante `AIM`;
- feedback de mordida;
- tensão durante `FIGHT`;
- progresso/estado da captura;
- feedback de captura;
- inventário/loja fora da ação imediata;
- menu de pausa.

### 27.3 Autoridade

Rótulos, barras e painéis nunca são fonte de dados. Devem refletir `GameState` ou o estado autoritativo da tentativa.

### 27.4 Localização

O projeto prevê PT-BR e inglês. As instruções contextuais do ATO I foram tratadas de forma bilíngue. Expansões de interface devem evitar texto hardcoded quando houver chave de localização adequada.

### 27.5 Itens do pré-projeto ainda não canônicos

Fonte ajustável, alto contraste, tela completa de configurações e inventário em formato de coleção são diretrizes desejáveis, mas não fazem parte da matriz funcional validada do ATO I. Devem ser tratados como melhorias, não como dependências do núcleo.

## 28. Áudio

A documentação pré-projeto define uma direção consistente, mas o conjunto técnico do ATO I não registra o áudio como marco de validação equivalente à pesca, economia e persistência. Assim, esta seção é **DIRETRIZ**.

### 28.1 Princípios

- ambiente natural/diegético em primeiro plano;
- música discreta;
- quase silêncio durante espera, quando apropriado;
- intensificação sonora na luta;
- feedback sonoro para arremesso, splash, mordida, ruptura, captura e transação;
- volumes de música e SFX separados.

### 28.2 Buses desejados

`Master → Music / SFX / Voice`, com subgrupos de SFX quando útil.

## 29. Acessibilidade

Diretrizes de evolução:

- mordida comunicada por mais de um canal quando possível;
- fontes e contrastes legíveis;
- controles apresentados de forma contextual;
- evitar depender exclusivamente de cor para estados críticos;
- futuras opções de tamanho de fonte/alto contraste devem respeitar a composição do HUD.

Essas metas não devem ser confundidas com funcionalidades já validadas no ATO I.

## 30. Falhas e recuperação de tentativa

Uma tentativa pode falhar, principalmente por ruptura da linha.

Ao falhar:

- limpar apenas estado transitório;
- manter moedas, inventário, descobertas e conclusão;
- preservar a população restante sempre que aplicável;
- retornar o jogador a um estado seguro do loop;
- não gravar tensão, estamina ou referência do peixe como progresso.

## 31. Contrato para novos atos e mapas

Um novo ato deve ser construído como uma combinação de **núcleo compartilhado + configuração + conteúdo**.

### 31.1 Checklist de design para um novo mapa

- qual é a identidade visual/local?
- qual forma de deslocamento/exploração muda?
- quais espécies existem?
- quais faixas de profundidade/habitat?
- qual política de população e cobertura?
- quais iscas/equipamentos são introduzidos?
- quais parâmetros diferenciam as lutas?
- qual é a condição de conclusão?
- qual é a recompensa narrativa?
- quais sistemas existentes serão reutilizados sem alteração?
- quais sistemas exigem apenas parametrização?
- existe alguma necessidade real de estender a máquina de estados?

### 31.2 Regra de evolução

Um novo mapa **não** deve começar pela cópia de `FishingSpot.gd`. Deve começar por um inventário do que já existe e pela definição dos dados específicos do mapa.

### 31.3 Dados preferíveis a código duplicado

Exemplos de parâmetros que devem ser dados/configuração:

- população alvo;
- pesos de spawn;
- espécies obrigatórias de cobertura;
- faixas de profundidade;
- velocidade de nado;
- peso/tamanho;
- estamina/resistência;
- compatibilidade de iscas;
- preço/valor;
- assets de peixe;
- câmera/limites quando possível;
- condição de conclusão.

## 32. Critérios de validação e regressão

### 32.1 Regra geral

Validações devem ser focadas no sistema alterado. Não é necessário executar toda a suíte para cada ajuste, mas qualquer mudança no núcleo precisa proteger os contratos relacionados.

### 32.2 Baseline funcional herdado do ATO I

- iniciar em estado seguro;
- navegar pela faixa útil;
- câmera acompanhar e mudar para composição de pesca;
- mirar/arremessar com linha coerente;
- população entrar pelos dois lados e se repor;
- captura não apagar os demais peixes;
- quatro classes de tamanho permanecerem legíveis;
- fisgada reservar um único peixe;
- estamina não regenerar;
- tensão permitir alívio e ruptura;
- peixe exausto convergir até a zona de captura;
- captura exigir estamina zero + ≤150 px;
- inventário gerar IDs sem colisão;
- venda atualizar inventário e moedas;
- moedas e iscas persistirem;
- descoberta sobreviver à venda;
- conclusão ser monotônica e persistente.

### 32.3 Mudanças seguras no core

Qualquer alteração posterior no núcleo deve:

1. declarar o contrato afetado;
2. preservar sistemas não relacionados;
3. criar backup antes da edição;
4. evitar reformatação ampla;
5. executar verificação estática/importação;
6. executar runtime focado;
7. repetir somente regressões pertinentes;
8. registrar parâmetros antes/depois quando houver balanceamento.

## 33. Escopo adiado / não canônico após o ATO I

Os itens abaixo não devem ser presumidos como já existentes só porque apareceram no pré-projeto:

- seis espécies no Dique;
- sparkles/zona fixa de peixe;
- visão split rígida 20/80;
- isca camarão no ATO I;
- iscas consumíveis por quantidade;
- upgrades de vara/anzol obrigatórios no ATO I;
- gamepad;
- clima dinâmico;
- ciclo dia/noite completo;
- conquistas;
- múltiplos slots/perfis;
- cloud save;
- criptografia do save;
- coleção completa em `FishMenu`;
- opções avançadas de acessibilidade;
- áudio completo como marco de validação do primeiro ato.

Esses elementos podem ser retomados futuramente, mas precisam ser reavaliados contra o estado atual do jogo.

# Apêndice A — Comparação: pré-projeto × ATO I desenvolvido

| Tema | Pré-projeto | ATO I validado | Decisão canônica do GDD |
| --- | --- | --- | --- |
| Idade de Arthur | Documentos conflitavam entre 6 e 8 anos | 6 anos | 6 anos no ATO I |
| Escopo | MVP com 6 espécies | 4 espécies | Escopo reduzido e polido |
| Espécies | Tilápia, Cará, Tainha, Carpa, Surubim, Tucunaré | Tilápia, Carpa, Tambaqui, Tucunaré | Lista do ATO I prevalece |
| Distribuição | Zonas/sparkles randomizados | População local dinâmica, reconcile e cobertura | Reutilizar população dinâmica |
| Spawn | Não especificava persistência após captura | Duas bordas; reposição; população restante preservada | Contrato obrigatório |
| Nado | “Swim path + atração” conceitual | Nado contínuo, direção, animação e escala corrigidos | Reutilizar AI base |
| Câmera de pesca | Split 20/80 | Camera2D muda Y/zoom | Composição adaptativa por mapa |
| Mira | Linha pontilhada/potência | Bézier + parâmetros físicos validados | Reutilizar modelo atual |
| Linha | Conceito simples | Curva atualizada por frame e pela pose | Reutilizar endpoint/origem sincronizados |
| Mordida | Janela ~500 ms | Encontro elegível + transição única; timing concreto no código | Não congelar 500 ms antigo |
| Luta | Tug-of-war genérico | Tensão + estamina + distância + estados | Contrato final prevalece |
| Estamina | Cansaço diminui ao puxar | Nunca regenera ao soltar | Monotônica durante luta |
| Captura | “quando cansaço chega a 0” | Estamina 0 **e** distância ≤150 px | Predicado final obrigatório |
| Tamanhos | Sem distribuição consolidada | 4 classes e escalas globais | Reutilizar classes |
| Iscas | Minhoca, camarão, artificial | Minhoca, massa, artificial | ATO I final prevalece |
| Modelo de isca | Compra/quantidade sugerida | Desbloqueio permanente | Permanente no ATO I |
| Equipamento | Upgrades de vara/anzol no MVP | Não necessários ao ciclo concluído | Adiado; expandir por parâmetros |
| Loja | Vender + comprar isca + upgrades | Venda + desbloqueio/seleção de isca | Baseline do ATO I |
| Progresso | Não formalizado | Descoberta das 4 espécies | Descoberta separada do inventário |
| Save | JSON simples | Validação, temporário, backup e recuperação | Robustez final obrigatória |
| Visual | Blur forte por profundidade | Blur discreto + saturação/gamma/exposição | Tratamento final prevalece |
| Personagem | Menino em barco, idade ambígua | Arthur 6, animações completas do loop | Identidade do ATO I |
| UI | Vários elementos planejados | HUD contextual e loja integrados | Separar validado de desejável |
| Áudio | Plano detalhado | Não aparece como marco funcional consolidado | Diretriz futura, não pressuposto |
| Validação | Incremental | Matriz funcional e regressões reais | Manter testes focados |

# Apêndice B — Catálogo de blocos reutilizáveis

| Bloco | Fonte de referência atual | Reutilização desejada | Não fazer |
| --- | --- | --- | --- |
| Orquestração do loop | `FishingSpot.gd` | Extrair/usar contratos de estados | Copiar script inteiro por mapa |
| AI/nado | `FishAI.gd` | Base comum + dados de espécie | Criar AI paralela sem necessidade |
| Dados de peixe | `FishData.gd` / recursos de dados | Expandir registros | Hardcode por espécie em vários scripts |
| Estado permanente | `GameState.gd` | Única autoridade | Duplicar saldo/progresso em UI/mapa |
| Save | `SaveManager.gd` | Evoluir por schema/migração | Gravar save independente por cena |
| Linha/arremesso | núcleo atual de `FishingSpot.gd` | Transformar em módulo/adaptador quando necessário | Recriar física por ato |
| População | núcleo atual de `FishingSpot.gd` + `FishAI.gd` | Parametrizar target/coverage/pesos | Spawn fixo ou reset total após captura |
| Luta | regras atuais de `FIGHT` | Compartilhar equações/contratos | Restaurar estamina ao aliviar |
| Captura | predicado stamina + distância | Função/regra única | Usar HUD como gatilho |
| Inventário | `GameState.gd` | Mesmo modelo de espécime | Confundir venda com descoberta |
| Loja/economia | fluxo atual | Reusar transação | Salvar saldo e inventário separadamente |
| Escala de tamanho | inicialização visual dos peixes | Reusar categorias | Escalar nó lógico inteiro |

# Apêndice C — Baselines numéricos do ATO I

Os números abaixo são referências consolidadas. Para taxas de luta não listadas, o código atual é a fonte de verdade.

| Item | Valor |
| --- | --- |
| Mundo | `3840×1080` |
| Barco — faixa X | `120–3720` |
| Câmera navegação | `Y 540`, zoom `1.0` |
| Câmera pesca | `Y 720`, zoom `1.8` |
| Tween câmera | `~0,45 s` |
| Velocidade de arremesso | `280–720 px/s` |
| Gravidade | `900 px/s²` |
| Arrasto | `0.12` |
| Restituição | `0.12` |
| Retenção na água | `0.32` |
| Duração do arremesso | `0.35–0.75 s` |
| Arco | `90–220 px` |
| Distância de captura | `≤150 px` com estamina zero |
| Escala pequeno | `0.0220` |
| Escala médio | `0.0314` |
| Escala grande | `0.0440` |
| Escala troféu | `0.0597` |
| Distribuição tamanho — referência | 45% / 35% / 16% / 4% |
| População local — referência | 4–5 peixes |
| Slot extra — pesos ATO I | Tilápia 100 / Carpa 30 / Tambaqui 8 / Tucunaré 2 |
| `BoatVisual` | escala `0.18` |

# Apêndice D — Fontes consolidadas

## Documentação pré-projeto analisada

- `00 - Design.md`
- `01 - Conceito e Escopo.md`
- `02 - Arquitetura Técnica.md`
- `03 - Mecânica de Pesca.md`
- `04 - Direção de Arte.md`
- `05 - Referência Dique do Tororó.md`
- `06 - UI-UX.md`
- `07 - Áudio.md`
- `08 - Plano de Implementação.md`
- `09 - Passe de Hierarquia Visual.md`

## Documentação do ATO I analisada

- `Tempo-de-Pesca-Ato-I-README.md`
- `Tempo-de-Pesca-Ato-I-01-Arquitetura.md`
- `Tempo-de-Pesca-Ato-I-02-Gameplay-e-Sistemas.md`
- `Tempo-de-Pesca-Ato-I-03-Conteudo-e-Progressao.md`
- `Tempo-de-Pesca-Ato-I-04-Persistencia.md`
- `Tempo-de-Pesca-Ato-I-05-Validacao-e-Estado-Final.md`

## Encerramento

O ATO I deve ser tratado como **baseline funcional do jogo**, não como protótipo descartável. Os próximos atos devem ampliar `Tempo de Pesca` pela combinação de novos mapas, novas espécies, novos parâmetros, narrativa e equipamentos, preservando os contratos de sistemas que já passaram por validação real.

A principal diretriz técnica e de design para a continuidade é simples:

**especializar conteúdo; reutilizar mecânicas; alterar o núcleo apenas quando houver uma necessidade de design demonstrável e uma validação de regressão correspondente.**
