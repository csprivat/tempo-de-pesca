> [!important] Revisão de 15/11/2026
> Itacimirim agora usa céu/mar sem nuvens e uma camada transparente de nuvens com deriva horizontal, pausa e transparência compartilhadas com o céu. O mar conserva referência espacial de 3840×1080, e a faixa distante de rochas à esquerda/centro recebe recorte seletivo. Ver [[04 - Direção de Arte]] e [[11 - Validação e Entrega Windows]] para estado e evidências atuais. O conteúdo técnico antigo abaixo permanece histórico.

> [!important] Alcance atualizado em 04/11/2026
> Este documento preserva o marco técnico anterior do ato. Não é uma descrição integral da versão atual. Em divergências, consultar [[Tempo_de_Pesca_GDD_v1.0]] e as notas consolidadas. O original sem este aviso foi preservado em Histórico documental.

## Atualização de estado — 04/11/2026

O estado atual possui três atos, áudio e controle integrados, equipamentos compráveis, mapa regional e encerramento. Os nomes antigos de pastas, preços, fórmulas e afirmações de recursos futuros precisam ser lidos como históricos. Save atual é schema 2 em act_1_save.json. A luta atual possui variação por captura; margem permite recuperação limitada de stamina antes da exaustão. Consulte [[03 - Mecânica de Pesca]], [[10 - Economia e Equipamentos]] e [[11 - Validação e Entrega Windows]].

Itacimirim está funcional e incluído na integração aprovada em 04/11/2026: quatro ciclos de espécies, troféu narrativo, Maré Mansa e retomada. A recuperação limitada substitui o contrato antigo de estamina sempre monotônica. As varas compráveis Brisa/Correnteza estão implementadas; não são apenas reserva futura. O mapa regional e o guia de controle também já existem. As idades antigas ficam substituídas pela referência do jogo atual: oito no início, doze em Pituaçu; Itacimirim mantém a idade corrente. Ver [[01 - Conceito e Escopo]].

---

# Tempo de Pesca — Act Design Document (ADD)

## ATO II — Itacimirim

**Versão:** 1.0 — Consolidação do design e do estado implementado  
**Data:** 18 de agosto de 2026  
**Documento pai:** `Tempo de Pesca — Game Design Document (GDD) v1.0`  
**Engine de referência:** Godot 4.7.1 — OpenGL Compatibility  
**Mapa canônico:** `itacimirim`  
**Ato canônico:** `act_2`  
**Estado do documento:** Documento vivo. Consolida o design aprovado e o que já foi implementado/validado no ATO II; não equivale, por si só, à declaração de conclusão integral do ato.

---

## 1. Finalidade deste ADD

Este documento descreve **somente o que o ATO II adiciona, altera ou parametriza** em relação ao GDD mestre e ao baseline funcional do ATO I.

O ADD não deve duplicar a especificação completa de sistemas compartilhados. Quando uma mecânica já estiver definida no GDD — população de peixes, nado/AI, arremesso, linha, fisgada, luta, captura, inventário, economia ou persistência — o ATO II deve **reutilizar o contrato existente** e registrar aqui apenas seus dados, adaptações ou exceções reais.

### 1.1 Regra de precedência

Em caso de conflito, prevalece:

1. comportamento do ATO II aprovado em runtime;
2. este ADD, para decisões específicas do ATO II;
3. GDD mestre, para sistemas e princípios globais;
4. documentação técnica e dados vigentes, para valores de implementação não congelados neste ADD;
5. documentos e protótipos anteriores apenas como histórico.

### 1.2 Estados usados neste documento

| Estado | Significado |
| --- | --- |
| **HERDADO / CANÔNICO** | Sistema já definido no GDD/ATO I e que deve ser reutilizado. |
| **DELTA CANÔNICO** | Mudança de design específica e aprovada para o ATO II. |
| **ESPECÍFICO DO ATO II** | Conteúdo ou parametrização que não altera o núcleo global. |
| **IMPLEMENTADO / VALIDADO** | Comportamento já comprovado no desenvolvimento do ATO II. |
| **REQUISITO DE ACEITE** | Comportamento obrigatório antes de considerar o ato concluído. |
| **NÃO CANÔNICO / HISTÓRICO** | Tentativa anterior que não deve voltar ao runtime. |

---

## 2. Resumo executivo do ATO II

O ATO II leva Arthur, ainda com **seis anos**, do Dique do Tororó para **Itacimirim, Bahia**, introduzindo pesca de praia, exploração lateral a pé, ambiente marinho raso, novas espécies, novas iscas e a primeira progressão relevante de equipamento.

Fábio acompanha Arthur e funciona como presença narrativa do ato. O clímax é uma pescaria noturna em que Arthur captura um **Bagre-bandeira de história**, maior/troféu, após descobrir as outras três espécies do mapa. Ao retornar, Fábio presenteia Arthur com a vara **Maré Mansa**, sua primeira vara com **molinete**.

O ato deve parecer uma evolução do ATO I, e não um jogo diferente: o jogador reconhece o mesmo ciclo de pesca, mas passa a lidar com deslocamento terrestre, câmera de praia/submerso, peixes marinhos em faixas de profundidade, novo equipamento e progressão narrativa mais explícita.

### 2.1 Objetivos de design

- ampliar o mundo mantendo o núcleo de pesca reconhecível;
- demonstrar que o sistema suporta outro tipo de mapa sem fork do gameplay;
- introduzir quatro espécies marinhas de forma legível e data-driven;
- tornar a luta mais variada por espécie/equipamento sem criar bloqueios artificiais;
- introduzir a vara com molinete como recompensa emocional e mecânica;
- preservar a identidade visual 2.5D pintada do jogo;
- consolidar seleção de mapas, equipamentos e save multi-ato;
- preparar a arquitetura para atos seguintes com menos código específico por mapa.

---

## 3. Relação com o GDD mestre

### 3.1 Sistemas que o ATO II herda sem redefinir

O ATO II deve usar os mesmos contratos globais para:

- ciclo `NAVIGATE → AIM → CAST → WAIT → HOOK → FIGHT → CATCH`;
- arremesso e simulação da linha;
- endpoint autoritativo da linha/anzol;
- população dinâmica de peixes;
- nado/AI base;
- elegibilidade de mordida por instância real;
- reserva única de peixe;
- estamina monotônica;
- tensão com alívio e risco de ruptura;
- convergência de peixe exausto;
- captura por **estamina zero + distância ≤150 px**;
- classes de tamanho e espécime individual;
- descoberta separada do inventário;
- economia transacional;
- save validado e versionado;
- UI como leitura do estado autoritativo.

### 3.2 Regra obrigatória de reutilização no ATO II

Para qualquer requisito novo, a ordem de implementação é:

1. **reutilizar diretamente** um sistema compartilhado;
2. se necessário, criar **adapter/configuração** específica do mapa;
3. se o sistema estiver preso a uma cena do ATO I, **extrair o menor contrato validado**, preservando regressão do Dique;
4. somente criar um novo sistema quando houver uma diferença de design que não possa ser representada por dados, composição ou extensão limitada.

Copiar lógica de `FishingSpot.gd`, `FishAI.gd`, luta, população ou save para produzir uma “versão Itacimirim” independente é proibido.

### 3.3 Responsabilidade dos scripts específicos do mapa

Scripts de Itacimirim podem orquestrar:

- limites do mapa;
- ambiente e parallax;
- transições de câmera;
- configuração das quatro espécies;
- narrativa do ato;
- trigger do Bagre de história;
- cutscene e recompensa.

Eles **não devem se tornar autoridades paralelas** de física de linha, inventário, economia, save, luta ou AI comum.

---

## 4. Premissa narrativa

Arthur viaja para Itacimirim acompanhado por Fábio. A praia funciona como um segundo espaço de formação: o menino já entende o básico da pesca, mas encontra um ambiente novo, espécies novas e desafios mais intensos.

A narrativa deve permanecer leve e incorporada ao gameplay. Fábio não substitui a ação do jogador; sua função é contextualizar a viagem, reforçar vínculo afetivo e dar significado à recompensa final.

### 4.1 Estrutura narrativa do ato

1. **Chegada a Itacimirim** — apresentação do ambiente e da nova forma de exploração.
2. **Descoberta marinha** — Arthur captura Carapicu, Corre-costa e Pampo-galhudo em qualquer ordem.
3. **Pescaria noturna / clímax** — fica elegível o Bagre-bandeira narrativo, marcado como troféu de história.
4. **Captura confirmada** — o espécime é salvo com sucesso antes de iniciar a sequência narrativa.
5. **Retorno / Maré Mansa** — Fábio presenteia Arthur com sua vara com molinete.
6. **Conclusão do ATO II** — `act_2` torna-se concluído, a recompensa é persistida e o replay indevido é bloqueado.

### 4.2 Regra do Bagre de história

O Bagre narrativo não deve depender de sorte indefinida.

Ele só deve ser armado quando:

- `carapicu` foi descoberto;
- `corre_costa` foi descoberto;
- `pampo_galhudo` foi descoberto;
- `act_2` ainda não está concluído.

O indivíduo narrativo recebe um marcador específico de história e classe de tamanho **TROPHY**. Essa marca é contexto de narrativa; não substitui o sistema global de tamanho nem cria uma segunda categoria de peixe.

---

## 5. Entrada no ato, mapas e roteamento

### 5.1 Identificadores canônicos

| Elemento | ID |
| --- | --- |
| ATO II | `act_2` |
| Mapa | `itacimirim` |
| Cena | `Itacimirim.tscn` |
| Vara narrativa | `rod_fabio` |

### 5.2 Desbloqueio e seleção

O ATO II integra o sistema global de mapas.

- Itacimirim deve permanecer bloqueado até a conclusão de `act_1`; a conclusão do ATO I desbloqueia o mapa de forma persistente.
- O mapa desbloqueado permanece persistente.
- A troca de mapa só é oferecida pelo **menu principal** ou pelo **menu de pausa**.
- Não existe teleporte arbitrário de mapa durante uma tentativa ativa de pesca.
- O menu deve indicar claramente mapa atual e mapas bloqueados.

### 5.3 Persistência de contexto

O roteamento deve usar `MapRegistry` e o estado permanente compartilhado. O mapa não mantém uma versão privada de `current_map_id`, atos concluídos ou desbloqueios.

---

## 6. Mundo de Itacimirim

### 6.1 Identidade espacial

Itacimirim é uma praia lateral com leitura de superfície e ambiente submerso raso. O cenário deve comunicar costa baiana, areia, mar, vegetação e atmosfera noturna sem transformar a cena em “mar profundo”.

### 6.2 Exploração de Arthur

**DELTA CANÔNICO:** ao contrário do ATO I, Arthur se desloca a pé.

A movimentação deve ser:

- lateral;
- simples e previsível;
- sobre uma linha funcional praticamente plana;
- visualmente apoiada sobre a areia;
- desacoplada das pequenas ondulações da pintura do terreno.

O baseline validado posiciona o deslocamento funcional de Arthur em aproximadamente **Y = 953**, evitando a tentativa anterior de seguir a geometria irregular da praia pintada.

### 6.3 Princípio de terreno

A arte pode sugerir irregularidade, mas a locomoção não precisa reproduzir cada variação visual. A prioridade é estabilidade da leitura, alinhamento dos pés e consistência do arremesso.

---

## 7. Câmera e composição

### 7.1 Objetivo

A câmera de Itacimirim deve preservar simultaneamente:

- Arthur e a vara quando necessário;
- trajetória/linha;
- região de água relevante;
- peixe em luta;
- leitura do ambiente submerso raso.

### 7.2 Delta em relação ao Dique

O ATO I alterna composição a partir do barco. Itacimirim precisa adaptar a câmera à pesca de praia e à maior separação entre Arthur e o peixe.

A referência de sensação é uma câmera que **acompanha a ação após o arremesso**, com profundidade visual semelhante ao princípio observado em *Cast n Chill*, sem copiar interface ou conteúdo.

### 7.3 Ambiente submerso

- a câmera pode revelar abaixo da linha d'água;
- o limite inferior foi ampliado no baseline de implementação para permitir a leitura submersa;
- o ambiente continua raso;
- peixes devem permanecer dentro de uma composição jogável durante luta;
- oclusão entre superfície, peixe, linha e camadas submersas deve ser consistente.

O domínio da isca vai até o leito, em Y=1500. Em descida livre ou com o comando de afundar, a linha acompanha o conjunto até a profundidade permitida pelo seu tamanho e pelo enquadramento. As faixas usadas pela população de peixes e pelas lutas são configuradas separadamente.

### 7.4 Regra de câmera

Nenhum peixe deve se tornar impossível de jogar porque saiu do enquadramento por comportamento normal da luta.

---

## 8. Loop de pesca no ATO II

### 8.1 Núcleo herdado

O estado conceitual permanece:

**NAVEGAR → MIRAR → ARREMESSAR → ESPERAR → FISGAR → LUTAR → CAPTURAR**

No ATO II, `NAVIGATE` significa deslocamento lateral de Arthur, e não navegação de barco.

### 8.2 Adapter de pesca

`ArthurFishingFoundation.gd`/seu sucessor deve agir como adapter entre o personagem terrestre e o núcleo comum. Ele não deve possuir uma segunda versão das equações de linha ou luta.

### 8.3 Recuperação progressiva da linha

**REQUISITO DE ACEITE:** recolher a linha deve ser uma ação progressiva e legível, não uma transição instantânea de clique único.

A progressão deve usar o mesmo modelo autoritativo de distância, linha e luta. Não criar uma mecânica separada de “retrieve” desconectada do endpoint real.

### 8.4 Tutorial contextual

As dicas fundamentais de pesca já conhecidas do ATO I devem reaparecer de forma contextual a cada novo arremesso em Itacimirim, preservando a leitura do loop sem exigir que o jogador memorize controles entre tentativas.

O tutorial não deve bloquear save, captura, controles ou transições de estado.

---

## 9. População e ecologia marinha

### 9.1 Reutilização obrigatória

O algoritmo de população validado no ATO I continua sendo a referência:

- população local à área útil;
- entrada pelas bordas;
- reconcile;
- reposição;
- preservação dos indivíduos não envolvidos na captura;
- cobertura suficiente para evitar frustração de progresso.

O ATO II altera **dados de habitat**, não o princípio do sistema.

### 9.2 Delta de profundidade

A principal novidade é a distribuição vertical.

Cada espécie deve possuir uma faixa de profundidade/habitat coerente. Os peixes não podem parecer alinhados em uma única linha horizontal ou compartilhar a mesma profundidade por conveniência de implementação.

A configuração deve preferencialmente residir em dados (`itacimirim_fish_encounters.json` ou registro equivalente).

### 9.3 Regra de cobertura

As quatro espécies precisam permanecer encontráveis ao longo do ato. A raridade pode influenciar frequência, mas não pode tornar uma espécie obrigatória praticamente ausente.

O Bagre narrativo é uma exceção de progressão: sua elegibilidade depende da sequência de descoberta descrita na seção 4.2.

---

## 10. Espécies do ATO II

As quatro espécies canônicas de Itacimirim são:

| ID canônico | Nome | Papel de design |
| --- | --- | --- |
| `carapicu` | Carapicu | Introdução ao conjunto marinho e luta de menor exigência relativa. |
| `corre_costa` | Corre-costa | Variação de velocidade/comportamento e habitat. |
| `pampo_galhudo` | Pampo-galhudo | Degrau superior de força e leitura da luta. |
| `bagre_bandeira` | Bagre-bandeira | Espécie mais exigente e clímax narrativo do ato. |

### 10.1 Dados por espécie

Cada espécie deve ser descrita por dados, incluindo conforme aplicável:

- faixa de peso;
- comprimento de referência;
- classe/tamanho;
- velocidade de nado;
- faixa de profundidade;
- resistência/tier;
- estamina;
- compatibilidade de isca;
- peso de população;
- escala visual;
- sprites/animação;
- valor econômico.

O ADD não duplica todos os números de balanceamento. O registro de dados vigente é a fonte operacional, permitindo ajuste sem alterar lógica.

### 10.2 Baseline do Bagre-bandeira

O perfil implementado de referência inclui:

- comprimento: **42–55 cm**;
- peso: **0,55–0,975 kg**;
- resistência: **tier 4**;
- população regular: baixa;
- habitat: demersal/mais baixo dentro do ambiente raso;
- versão narrativa: classe **TROPHY** + marcador de história.

### 10.3 Animação de nado

Carapicu, Corre-costa, Pampo-galhudo e Bagre-bandeira devem usar o mesmo contrato de `FishAI` para movimento e orientação. Sprites/`SpriteFrames` específicos são conteúdo; lógica de nado paralela por espécie não é desejada.

---

## 11. Mordida, anzol e endpoint

### 11.1 Boca como ponto funcional

**IMPLEMENTADO / VALIDADO:** peixes possuem `MouthAnchor` e o equipamento possui `HookMouthAttachment`/endpoint equivalente.

Durante `HOOK` e `FIGHT`, a invariável visual e funcional é:

**último ponto da linha = boca do peixe = posição funcional do anzol**.

### 11.2 Ordem de atualização

O sistema deve primeiro resolver movimento/pose do peixe, depois a boca, sincronizar o terminal e então desenhar a linha. Isso evita o defeito de anzol separado do peixe ou preso no meio do corpo.

### 11.3 Regra visual

- o anzol não permanece parado na água depois da fisgada;
- a linha não termina no centro do peixe;
- a ponta da linha não fica deslocada da ponta funcional do anzol;
- o endpoint é único e autoritativo;
- o anzol é universal no ATO II e não cria bloqueio de espécie;
- a linha deve ser visualmente mais fina que no ATO I, mantendo contraste e legibilidade.

---

## 12. Luta e captura

### 12.1 Sistema comum

A luta do ATO II usa o contrato global de tensão, estamina, distância e estados comportamentais.

`FishingFightRules.gd` deve concentrar regras compartilháveis de luta e permitir que espécies forneçam parâmetros, evitando equações distintas dentro de scripts de encontro.

### 12.2 Diferença entre espécies

A sensação de cada espécie deve surgir principalmente de:

- estamina;
- resistência/tier;
- velocidade;
- padrão de movimento;
- profundidade;
- tamanho;
- influência do equipamento.

### 12.3 Captura

O predicado autoritativo continua:

**estamina ≤ 0 E distância até Arthur/rig de referência ≤ 150 px**.

Um peixe exausto deve conseguir convergir para a zona de captura. Geometria de costa, padding ou projeção não pode produzir um intervalo impossível de alcançar.

### 12.4 Equipamento não bloqueia espécies

Nenhuma vara deve tornar uma espécie formalmente “não pescável”. Uma vara mais fraca pode:

- aumentar dificuldade;
- reduzir margem de tensão;
- exigir melhor execução;
- tornar a luta mais longa.

Ela não deve transformar uma espécie válida em impossibilidade matemática.

---

## 13. Vara, molinete e Equipment Rig

### 13.1 Introdução do molinete

O ATO II introduz narrativamente a primeira vara com molinete. A partir deste marco, varas com molinete passam a ser o padrão visual/mecânico da progressão futura.

### 13.2 Contrato de geometria

A vara deve permanecer fisicamente vinculada a Arthur por um attachment de personagem. Grip e tip são dados específicos do recurso da vara.

Não usar calibração fixa baseada em dimensão de textura antiga para todas as varas.

### 13.3 Maré Mansa

A vara presenteada por Fábio possui ID canônico:

`rod_fabio`

Seu nome de apresentação é **Maré Mansa**.

Ao receber a recompensa:

- a vara é desbloqueada;
- torna-se a vara equipada;
- o estado é salvo;
- a operação é idempotente.

### 13.4 Progressão futura de equipamento

O registry já prevê varas adicionais compráveis. **A conclusão do ATO II deve desbloquear a compra/progressão dessas varas**, sem criar novos minigames por equipamento.

Cada vara futura varia por:

- aparência;
- nome comercial;
- grip/tip;
- força/margem de linha;
- potência ou modificadores equivalentes;
- preço/requisito de desbloqueio.

---

## 14. Iscas

O ATO II amplia o conjunto global com duas novas iscas:

- **camarão** — `camarao`;
- **sardinha** — `sardinha`.

Elas coexistem com as iscas já estabelecidas no ATO I:

- `minhoca`;
- `massa`;
- `artificial` / Plug.

### 14.1 Regras

- isca não é consumida por arremesso quando o modelo global permanecer de desbloqueio permanente;
- compatibilidade por espécie reside em dados;
- UI não decide se um peixe pode morder;
- novos atos podem adicionar iscas sem alterar o algoritmo de encontro;
- cada isca deve possuir identidade visual própria.

---

## 15. Fábio e Arthur

### 15.1 Arthur

Arthur permanece com **seis anos** no ATO II.

Identidade visual obrigatória:

- mesmo rosto, cabelo, proporções e personalidade visual do ATO I;
- cabelo castanho-escuro, espesso, levemente ondulado/despenteado;
- olhos castanho-escuros expressivos;
- proporção infantil;
- moletom camuflado em oliva/marrom/preto suave;
- punhos e barra cinza-claro;
- grande emblema branco de peixe;
- calça azul-escura;
- sapatos marrom/oliva.

Não envelhecer, redesenhar ou reinterpretar o personagem entre assets do mesmo ato.

### 15.2 Fábio

Fábio é adulto, pescador experiente, de altura média e relativamente magro. Sua presença deve comunicar experiência e vínculo afetivo, sem assumir a ação que pertence ao jogador.

### 15.3 Relação dramática

A recompensa final deve funcionar porque a vara é **de Fábio para Arthur**, e não porque é apenas um upgrade numérico. O equipamento tem valor emocional antes de ter valor de progressão.

---

## 16. UI/UX do ATO II

### 16.1 HUD de luta

O ATO II reutiliza as grandezas do HUD global.

As barras precisam ter significado claro. Não depender apenas de cor ou de uma barra sem legenda para comunicar:

- tensão;
- progresso/estado de exaustão/captura.

### 16.2 Informações de espécie

A apresentação de coleção/progresso deve mostrar apenas informações básicas úteis. Para peso, o registro permanente deve enfatizar **o maior peso capturado** por espécie, evitando transformar o jogo em uma lista extensa de históricos.

### 16.3 Equipamentos

A Loja do Gerson abre fora de uma tentativa ativa. Comprar e equipar itens na loja atualiza o estado em `GameState`.

### 16.4 Mapas

Seleção de mapas existe no menu principal e no menu de pausa. Não adicionar troca de mapa como comando normal do HUD.

### 16.5 Sobre o Jogo

Créditos devem estar disponíveis na área **Sobre o Jogo**.

---

## 17. Direção visual de Itacimirim

### 17.1 Estilo

Mantém-se o estilo global:

- ilustração digital pintada;
- visão lateral 2.5D;
- sem pixel art;
- parallax em múltiplos planos;
- cenário rico, mas com leitura funcional.

### 17.2 Atmosfera

O ato deve sustentar uma identidade costeira e, no clímax, uma atmosfera noturna mais contemplativa. O mar continua cinza-esverdeado/azulado e raso; escurecimento submerso é gradual.

### 17.3 Parallax

Itacimirim deve apresentar parallax mais elaborado que o Dique, sem usar movimentos de fundo que prejudiquem a leitura da linha ou criem sensação de profundidade incompatível com praia rasa.

### 17.4 Oclusão

A ordem visual precisa preservar:

- superfície da água;
- peixe;
- linha/anzol;
- camadas submersas;
- foreground.

O peixe não pode desaparecer atrás de uma camada que deveria estar mais distante.

---

## 18. Cutscene “Maré Mansa”

### 18.1 Papel

A cutscene encerra a progressão principal do ATO II e materializa o vínculo entre Fábio e Arthur através da entrega da vara.

### 18.2 Direção aprovada

A apresentação final usa **composição autorada em placas visuais**, com animação ambiental discreta no Godot, em vez da tentativa anterior de animar personagens por transformações procedurais da interface.

A estrutura visual validada contém:

- três actor plates principais em quadro completo;
- background contínuo;
- overlay atmosférico animado;
- apresentação de recompensa sem cobrir personagens/vara.

### 18.3 Identidade dos personagens

As placas devem preservar estritamente as artes aprovadas de Arthur e Fábio. Não gerar novas aparências que alterem idade, rosto, roupa ou identidade.

### 18.4 Fundo animado

A cena precisa continuar viva durante os quadros estáticos. O baseline aprovado usa nuvem/atmosfera única com oscilação suave, sem wrap visível ou clipping.

### 18.5 Recompensa

A confirmação final da cutscene é a autoridade para:

1. desbloquear/equipar `rod_fabio`;
2. concluir `act_2`;
3. limpar a pendência da cutscene;
4. salvar;
5. emitir conclusão uma única vez;
6. encerrar a apresentação.

### 18.6 Tentativa anterior — NÃO CANÔNICA

Nós e tweens residuais da tentativa procedural anterior não devem voltar ao runtime. Assets antigos podem permanecer apenas como histórico/source assets quando não interferirem na importação ou composição ativa.

---

## 19. Progressão e condição de conclusão

### 19.1 Descoberta

O jogador deve descobrir as quatro espécies do ato, mas a sequência narrativa é intencional:

- Carapicu, Corre-costa e Pampo-galhudo podem ser descobertos em qualquer ordem;
- somente depois o Bagre de história é armado;
- a captura válida do Bagre conduz à cutscene.

### 19.2 Commit antes da narrativa

A captura do Bagre deve ser consolidada no inventário e salva antes de a cutscene depender dela. O trigger narrativo não pode usar uma referência de peixe já liberada como única fonte de contexto.

O contexto transitório necessário deve ser copiado de forma imutável antes do cleanup do peixe, incluindo quando aplicável:

- espécie canônica;
- classe de tamanho;
- marcador narrativo;
- ID da captura;
- confirmação de commit do espécime;
- confirmação de save.

### 19.3 Idempotência

A conclusão do ATO II não pode duplicar vara, conclusão, cutscene ou recompensas ao reiniciar, recarregar ou reabrir a cena.

---

## 20. Persistência e retomada

### 20.1 Schema compartilhado

O ATO II usa o schema global versionado. Campos de mapa/ato/equipamento pertencem ao mesmo `GameState`/save compartilhado.

O baseline v2 inclui, entre outros:

- `schema_version`;
- `current_act`;
- `current_map_id`;
- `unlocked_map_ids`;
- `completed_act_ids`;
- `rod_level`;
- `hook_level`;
- `unlocked_rod_ids`;
- `equipped_rod_id`.

### 20.2 Pendência da cutscene

Quando o Bagre narrativo já foi consolidado, mas a apresentação ainda não terminou, deve existir uma pendência persistente (`pending_mare_mansa_cutscene` ou contrato equivalente).

Ao reabrir o jogo, a cadeia deve:

- detectar a pendência;
- retomar/lançar a cutscene;
- aplicar a recompensa uma única vez;
- limpar a pendência somente após confirmação final.

### 20.3 Compatibilidade com saves antigos

Saves legados que já indiquem `act_2` concluído não devem reproduzir automaticamente a recompensa/cutscene como se fossem uma nova conclusão. Migrações e gates devem preferir segurança e idempotência.

### 20.4 Estado transitório

Assim como no GDD, luta ativa, peixes instanciados, timers, endpoint momentâneo e câmera transitória não devem ser persistidos como gameplay retomável.

---

## 21. Economia e progressão de equipamento

O ATO II continua usando a economia compartilhada. Peixes capturados são espécimes vendáveis; descoberta e conclusão permanecem permanentes.

### 21.1 Varas

- `rod_fabio`: recompensa narrativa, não compra comum;
- `rod_purchasable_1`: registro de progressão comercial futura;
- `rod_purchasable_2`: registro de progressão comercial futura.

Preços, requisitos e balanceamento podem permanecer em dados/registry; não devem ser hardcoded em telas.

### 21.2 Princípio de progressão

Comprar uma vara melhora condições dentro do mesmo sistema de luta. Não desbloqueia espécies por chave binária e não substitui habilidade do jogador por uma checagem de equipamento.

---

## 22. Matriz de reutilização ATO I → ATO II

| Sistema / bloco | Origem compartilhada | Uso no ATO II | Regra |
| --- | --- | --- | --- |
| Estado global | `GameState.gd` | Mapas, atos, inventário, equipamento, descoberta | **Reutilizar diretamente** |
| Persistência | `SaveManager.gd` | Schema v2+, pendência narrativa, equipamento | **Evoluir por migração, nunca save paralelo** |
| Registro de mapas | `MapRegistry.gd` | `itacimirim` e roteamento | **Reutilizar** |
| Registro de equipamento | `EquipmentRegistry.gd` | Varas e 5 iscas | **Reutilizar** |
| AI/nado | `FishAI.gd` | Quatro espécies marinhas | **Reutilizar + dados** |
| Linha/arremesso | `FishingLineSimulation` / núcleo compartilhado | Pesca de praia | **Reutilizar via adapter** |
| Luta | contrato GDD + `FishingFightRules.gd` | Tiers/estamina por espécie | **Compartilhar regra; parametrizar** |
| População | algoritmo validado do ATO I | Cobertura, bordas, reconcile, profundidade | **Mesmo algoritmo; novos dados** |
| Encontro | contrato de reserva/mordida | Controller de encontros de Itacimirim | **Adapter, não segunda física** |
| Personagem pescando | estados do loop | `ArthurFishingFoundation.gd` | **Adapter para personagem terrestre** |
| Câmera | princípio global de legibilidade | `ItacimirimCameraController.gd` | **Específico do mapa** |
| Ambiente | — | `ItacimirimEnvironment.gd` | **Específico do mapa; orquestra narrativa** |
| Hook endpoint | contrato global | `MouthAnchor` + Equipment Rig | **Autoridade única** |
| Inventário/economia | `GameState.gd` | Capturas marinhas e venda | **Reutilizar diretamente** |
| Cutscene Maré Mansa | — | `MareMansaCutscene` | **Novo conteúdo narrativo, sem duplicar save/equipamento** |

### 22.1 Interpretação da matriz

A existência de um script com nome de Itacimirim não significa que o ato pode ter uma cópia privada do sistema. Scripts específicos são aceitáveis quando atuam como **adapter, configuração ou orquestrador**.

Se uma correção feita no ATO II é claramente geral — por exemplo, endpoint de boca, regra de captura ou resistência — ela deve migrar para o bloco compartilhado apropriado sempre que isso puder ser feito sem regressão.

---

## 23. Critérios de aceite do ATO II

O ato só deve ser considerado concluído quando os itens abaixo forem verdadeiros em execução real.

### 23.1 Entrada e navegação

- Itacimirim desbloqueia e roteia corretamente;
- Arthur surge alinhado à areia;
- deslocamento lateral é estável e praticamente plano;
- menu principal/pausa troca mapas sem corromper estado;
- reinício retorna a um estado seguro.

### 23.2 Câmera e ambiente

- superfície e ambiente submerso raso são legíveis;
- câmera acompanha a ação de pesca;
- peixe em luta permanece jogável dentro do enquadramento;
- parallax não interfere na leitura da linha;
- oclusão submersa não esconde peixes incorretamente.

### 23.3 População e espécies

- quatro espécies aparecem conforme configuração;
- população é reconciliada/reposta sem reset total;
- peixes usam profundidades variadas;
- captura de um indivíduo não remove os demais;
- nado/animação preserva o contrato comum.

### 23.4 Arremesso, hook e luta

- arremesso e recolhimento são progressivos e coerentes;
- vara permanece presa a Arthur;
- linha parte do tip correto da vara;
- após fisgada, endpoint acompanha a boca;
- anzol não fica no meio do corpo nem abandonado na água;
- estamina não regenera;
- tensão pode aliviar e romper;
- peixe exausto converge;
- captura ocorre somente com estamina zero + ≤150 px.

### 23.5 Narrativa e progressão

- três primeiras espécies armam a condição do Bagre;
- Bagre narrativo surge/é elegível sem depender de sorte indefinida;
- o espécime é commitado e salvo antes da cutscene;
- pending cutscene sobrevive a restart;
- Maré Mansa é desbloqueada/equipada uma única vez;
- `act_2` é concluído uma única vez;
- replay/restart não duplica recompensa.

### 23.6 UI e equipamento

- tutorial é legível e não bloqueia controles/save;
- barras de luta têm significado claro;
- maior peso por espécie é preservado/apresentado conforme design;
- equipamentos refletem o estado autoritativo;
- créditos estão acessíveis em Sobre o Jogo.

### 23.7 Regressão do núcleo

Qualquer mudança em sistemas compartilhados precisa preservar no ATO I, conforme aplicável:

- população dinâmica;
- arremesso/linha;
- luta;
- captura;
- inventário/economia;
- persistência.

---

## 24. Estratégia de validação

### 24.1 Princípio

Validação deve proteger comportamento real, não transformar o desenvolvimento em manutenção de harnesses desconectados do jogo.

### 24.2 Regras

- usar Godot 4.7.1 console/headless para importação, carregamento e smokes focados;
- preferir testes que atravessem os **owners reais de produção**;
- não aceitar smoke que apenas inspeciona assets/cena quando o defeito é de fluxo runtime;
- não criar harness complexo que passe a consumir mais esforço que a feature sendo validada;
- executar regressão do ATO I somente quando um bloco compartilhado foi alterado;
- validar visualmente câmera, oclusão, linha, personagem e cutscene em runtime real;
- manter backups antes de alterações relevantes;
- registrar validações objetivas, sem repetir suites alheias ao escopo.

---

## 25. Estado consolidado de implementação

Esta seção registra o estado conhecido na data deste ADD. Ela não altera as regras de design das seções anteriores.

| Área | Estado consolidado |
| --- | --- |
| Save schema v2 / mapas / equipamento | **IMPLEMENTADO / VALIDADO** como fundação multi-ato. |
| Cena base de Itacimirim e parallax | **IMPLEMENTADO / VALIDADO**. |
| Arthur terrestre / alinhamento / câmera submersa | **IMPLEMENTADO / VALIDADO** após correções de geometria. |
| Travessia plana em aproximadamente Y=953 | **IMPLEMENTADO / APROVADO**. |
| Carapicu | **IMPLEMENTADO / VALIDADO**. |
| Corre-costa | **IMPLEMENTADO / VALIDADO**. |
| Pampo-galhudo | **IMPLEMENTADO / VALIDADO**. |
| Bagre-bandeira | **IMPLEMENTADO / VALIDADO** como espécie; possui regra narrativa adicional. |
| Regra compartilhada de luta (`FishingFightRules`) | **IMPLEMENTADA** e utilizada pelo conjunto marinho. |
| Vara vinculada ao personagem | **IMPLEMENTADO / VALIDADO** após R2. |
| Landing de peixe exausto | **IMPLEMENTADO / VALIDADO** após R2A. |
| MouthAnchor / Hook endpoint unificado | **IMPLEMENTADO / VALIDADO** após R3A. |
| Geometria do Bagre narrativo | **CORRIGIDA / VALIDADA** em smoke focado. |
| Trigger de narrativa + contexto imutável da captura | **IMPLEMENTADO** na cadeia de produção. |
| Cutscene Maré Mansa v2 | **IMPLEMENTADA / VALIDADA** visual e funcionalmente. |
| Recompensa `rod_fabio` + conclusão `act_2` | **IMPLEMENTADA** na confirmação final da cutscene. |
| Validação integrada de todos os requisitos deste ADD em uma única jornada limpa | **REQUISITO DE FECHAMENTO DO ATO**; não presumir concluída apenas por validações isoladas. |

---

# Apêndice A — IDs canônicos do ATO II

| Categoria | ID |
| --- | --- |
| Ato | `act_2` |
| Mapa | `itacimirim` |
| Carapicu | `carapicu` |
| Corre-costa | `corre_costa` |
| Pampo-galhudo | `pampo_galhudo` |
| Bagre-bandeira | `bagre_bandeira` |
| Marcador narrativo do Bagre | `act_2_story_trophy` |
| Vara Maré Mansa | `rod_fabio` |
| Vara comprável 1 | `rod_purchasable_1` |
| Vara comprável 2 | `rod_purchasable_2` |
| Isca minhoca | `minhoca` |
| Isca massa | `massa` |
| Isca artificial | `artificial` |
| Isca camarão | `camarao` |
| Isca sardinha | `sardinha` |

---

# Apêndice B — Componentes de implementação de referência

Estes nomes registram o mapeamento atual do design para o projeto. Eles não congelam arquitetura interna futura.

- `Itacimirim.tscn`
- `ItacimirimEnvironment.gd`
- `ItacimirimCameraController.gd`
- `ArthurGroundController.gd`
- `ArthurFishingFoundation.gd`
- `ItacimirimCarapicuEncounter.gd` — nome histórico; atualmente generalizado para o conjunto de espécies do mapa
- `FishingFightRules.gd`
- `FishAI.gd`
- `FishingLineSimulation`
- `GameState.gd`
- `SaveManager.gd`
- `MapRegistry.gd`
- `EquipmentRegistry.gd`
- `itacimirim_fish_encounters.json`
- `MareMansaCutscene.tscn`
- `MareMansaCutscene.gd`

---

# Apêndice C — Decisões substituídas ou que não devem retornar

- fazer Arthur seguir cada ondulação da geometria pintada da praia;
- criar uma física de pesca paralela específica de Itacimirim;
- tratar cada espécie com um script de luta independente;
- posicionar peixes todos na mesma profundidade;
- manter anzol fixo na água depois da fisgada;
- prender a linha no centro do peixe em vez da boca;
- usar calibração única de tip/grip para texturas de vara com dimensões diferentes;
- bloquear espécies por possuir ou não uma vara específica;
- executar a entrega da Maré Mansa com a composição procedural de personagens descartada;
- depender de uma referência de peixe já liberada para disparar a narrativa;
- usar um smoke estrutural como prova de uma cadeia narrativa que não foi executada de ponta a ponta.

---

# Apêndice D — Definição de pronto do ATO II

O ATO II pode ser declarado concluído quando uma jornada limpa, partindo de um save válido após o ATO I, demonstrar em runtime:

1. desbloqueio e entrada em Itacimirim;
2. exploração lateral e câmera corretas;
3. captura funcional das quatro espécies;
4. variedade real de profundidade e comportamento;
5. luta/captura sem regressões do core;
6. descoberta das três espécies iniciais;
7. surgimento/armamento confiável do Bagre narrativo;
8. commit e save do Bagre;
9. retomada da pendência se houver restart antes da recompensa;
10. execução correta da cutscene Maré Mansa;
11. desbloqueio/equipagem da `rod_fabio`;
12. conclusão persistente de `act_2`;
13. replay bloqueado sem duplicação;
14. retorno aos menus/mapas sem perda de estado;
15. ATO I permanecendo funcional quando sistemas compartilhados tiverem sido alterados.

A diretriz de produção permanece a mesma do GDD mestre:

**novo conteúdo deve especializar dados e apresentação; mecânicas validadas devem ser reutilizadas; o núcleo só muda quando existe uma necessidade de design demonstrável.**

## Integração noturna dos personagens — 18/11/2026

Material canvas_item `CharacterNightMaterial`, aplicado por ItacimirimEnvironment apenas a Arthur/ArthurVisual/VisualRig/Sprite e Fabio/Idle. Shader `itacimirim_character_night.gdshader`: exposição -0,36 stop, saturação 0,84 e tonalidade fria suave nas sombras; sem amostragem de vizinhos, deslocamento UV, contorno ou alteração do alfa. As texturas originais e o componente compartilhado de Arthur permanecem intactos. O material acompanha automaticamente as trocas de animação.

Sombras de contato locais: força 0,72, cor RGB (0,035; 0,055; 0,095), raio Arthur (58; 8), Fábio (70; 9). A sombra de Arthur foi recentrada sob os pés em (10; 24). A posição da sombra de Fábio foi preservada. O script compartilhado ganhou cor exportável com o padrão anterior, preservando Pituaçu.

Comparação reproduzível `baseline`/`night` em 1920×1080 e 1280×720: mesmo enquadramento; apenas Itacimirim mudou, os seis PNGs de Dique/Pituaçu/loja permaneceram idênticos. Inspeção das duas capturas noturnas concluída. Validação técnica: importação headless, smoke das duas resoluções, ItacimirimNightProbe headless/OpenGL, ItacimirimOceanSurfaceProbe headless e RunAct3 (três modos) com resultados funcionais OK e saídas 0. O probe OpenGL compara alfa em todos os pixels do primeiro quadro de cada uma das oito animações de Arthur e idle/walk de Fábio: zero alterações; luminância média dos pixels opacos entre 74,9% e 75,5% da original. Não constitui validação visual de todos os quadros. Persistem avisos conhecidos de quatro instâncias/dois recursos no encerramento de alguns processos.

Capturas em .validation/visual-reference/night; logs em .validation/itacimirim-night e .validation/itacimirim-night-regression.log. Backup anterior em .validation/backups/itacimirim-night-20261118. A aprovação estética final de Cristian permanece pendente. Nenhum commit, envio ou pacote Windows novo foi realizado.
