# Progressão das varas e das brigas

Decisão de Cristian nesta implementação: a progressão está nos peixes e nos desafios posteriores. A dificuldade não aumenta automaticamente quando o jogador equipa uma vara melhor. Revisão solicitada: considerar espécie, raridade e tamanho do exemplar no algoritmo compartilhado de briga.

## Autoridade compartilhada

`FishingFightRules.specimen_profile` calcula força e stamina a partir dos dados do peixe e de seu peso individual. `FishAI.get_fight_profile` expõe esse cálculo. `FishingSpot._setup_fight` (Dique) e `ShoreFishingEncounter.begin_fight` (Itacimirim/Pituaçu) registram o perfil no início da briga e o usam nas regras de tensão, esgotamento e movimento. Nenhum consumidor mantém uma fórmula própria.

O perfil não recebe equipamento, saldo ou idade do jogador. Alterar uma vara não modifica os atributos do peixe. A força de movimento usa referência 20, permitindo distinguir os perfis avançados que antes saturavam a referência 10.

## Fórmula

`tamanho = limitar((peso - peso_mínimo) / (peso_máximo - peso_mínimo), 0, 1)`

`força = força_da_espécie × fator_de_raridade × interpolar(0,80; 1,20; tamanho)`

`stamina_máxima = (30 + stamina_da_espécie × 5) × fator_de_raridade × interpolar(0,85; 1,15; tamanho)`

| Raridade | Fator de briga |
|---|---:|
| Comum | 1,00 |
| Incomum | 1,08 |
| Raro | 1,16 |
| Lendário | 1,24 |

Os fatores de venda (até 15) não são usados no combate. A raridade acrescenta uma diferença moderada, preservando o temperamento próprio de cada espécie. Não se exige que todo peixe raro seja mais forte que qualquer incomum de espécie diferente.

O tamanho é relativo à faixa de peso da espécie: um carapicu grande continua diferente de um tucunaré pequeno. O tamanho visual e a classe pequeno/médio/grande/troféu já derivam do peso individual; não há segundo multiplicador por classe, nem salto artificial ao cruzar uma categoria. Dentro de uma mesma espécie e configuração de encontro, peso maior sempre significa mais força e stamina. Peso não finito ou faixa degenerada usa o ponto médio.

## Desafios locais

As configurações de população podem oferecer `fight_overrides` e `trophy_fight_overrides`, restritos aos campos `fight_strength` e `fight_stamina`. São aplicados sobre uma cópia local da espécie antes de criar o peixe; não modificam `FishData` nem outros mapas. O troféu narrativo recebe seu perfil próprio, e depois o mesmo cálculo de raridade e peso que qualquer exemplar.

| Encontro | Força-base | Stamina-base |
|---|---:|---:|
| Itacimirim: carapicu | 1 | 1 |
| Itacimirim: corre-costa | 2 | 3 |
| Itacimirim: pampo-galhudo | 5 | 6 |
| Itacimirim: bagre regular | 6 | 8 |
| Itacimirim: bagre troféu narrativo | 12 | 12 |
| Pituaçu: tainha | 3 | 4 |
| Pituaçu: tucunaré | 12 | 12 |
| Pituaçu: traíra regular | 10 | 11 |
| Pituaçu: traíra troféu narrativo | 14 | 14 |

O Dique preserva as bases cadastradas das espécies e passa a consumir o mesmo perfil individual. A base do tucunaré do Dique continua 10/10. A comparação entre mapas depende também da raridade e do tamanho; nem toda captura de um ato posterior supera todas as capturas anteriores.

## Ritmo e controle

Nos ATOS II e III, ao soltar o recolhimento antes do esgotamento, o peixe recupera por segundo uma fração de sua stamina máxima: pequeno/comum 0,3%; médio ou incomum 0,5%; grande ou raro 0,7%; troféu ou lendário 0,9% a 1,1% conforme o peso relativo na espécie. Havendo mais de uma classificação, vale a maior taxa. Cada briga limita a recuperação acumulada a 25% da stamina máxima, e a stamina nunca ultrapassa o máximo inicial. Ao chegar a zero, o esgotamento é definitivo. A recuperação e o contador são exclusivos dos encontros de margem; o ATO I permanece sem recuperação. Quatro segundos contínuos sem recolher continuam permitindo fuga.

Simulação conservadora de balanceamento com recuperação de 1,1%/s e limite de 25% para todos os perfis: maior traíra troféu chega ao esgotamento em 41,70 s com linha inicial, 37,40 s com linha 65 e 36,70 s com linha 100. São tempos simulados até esgotar, sem incluir aproximação final; dependem da estratégia de recolhimento e da aleatoriedade da briga.

O ciclo mantém oportunidade de 1,60 s e resistência de 1,20 s. Recolher na oportunidade consome 12 pontos de stamina por segundo e aumenta a tensão por força × 2. Recolher durante resistência consome apenas 2 e aumenta a tensão por força × 3,5. Soltar reduz a tensão em 20 pontos/s; quatro segundos contínuos sem recolher permitem fuga. Capturar ainda exige esgotamento e aproximação pelo modelo compartilhado.

O integrador divide o tempo exatamente nas fronteiras das fases. Um quadro que atravessa a fronteira não aplica uma taxa única à duração inteira. A integração de tensão/stamina é equivalente em 30, 60 e 120 FPS para a mesma sequência de entradas.

Resistências das varas: configuração inicial/Maré Mansa 40; Brisa 65; Correnteza 100. A melhoria aumenta a margem para erros e permite sustentar períodos maiores de recolhimento. Não reduz artificialmente a stamina nem assegura vitória. Mesmo a traíra troféu máxima é vencível com o equipamento inicial e controle adequado; não há compra obrigatória para concluir um ato.

## Validação

- `FightBalanceProbe`: 150 combinações de espécie, tamanho e resistência de linha; progressão contínua de tamanho, prêmio de raridade, captura real no Dique, consumo do mesmo perfil nos três atos, equivalência entre taxas de quadros, fuga e controle da traíra troféu máxima. Os tempos de esgotamento simulados não incluem toda a aproximação/desembarque.
- `RodProgressionProbe`: compras, equipamento, persistência, falha ao salvar, artes e perfis narrativos locais.
- `RunAct3.ps1`: ciclos completos de pesca nos atos II/III, incluindo os dois troféus narrativos, retomada e estado concluído; inicialização e terminais do Dique.
- `EconomyProbe`: venda e compras de iscas preservadas.

Os testes usam perfis separados em `.validation`. A aprovação técnica não substitui a avaliação de sensação e duração por Cristian; preços e parâmetros são uma primeira calibração jogável.

Execução conjunta: `tests/RunEquipmentBalance.ps1`. O runner reúne os três probes e a integração dos atos, grava logs e restaura as variáveis de perfil ao terminar.
