# Peixes: nado e briga

Os sprites fornecidos em `Matriz/Sprites/Peixes` são importados por
`tools/import_fish_sheets.py`: dez espécies, duas animações de 25 quadros.
As imagens originais são copiadas sem redesenho; AtlasTexture recorta os
quadros com uma área comum às duas animações. A escala de referência do
nado anterior fica registrada em fish.json. A silhueta do bagre exige menor
comprimento visual em Itacimirim para acomodar suas nadadeiras na água rasa.

FishAI mostra `fight` na mordida e enquanto fisgado, retornando a `swim`
quando solto. A intensidade da resistência controla a velocidade da animação.
Cada captura cria seu próprio gerador aleatório, compartilhado pelas regras
e pelo movimento, tanto no barco quanto na margem.

- Alívio: 0,85–2,1 segundos, intensidade de 0,8–1,05.
- Arrancada: 0,65–1,85 segundos, intensidade de 1,15–1,85.
- Durante a arrancada, a pressão cresce e diminui suavemente; recolher aumenta
  a tensão mais depressa e pode quebrar a linha. A direção de fuga também varia.
- Soltar o recolhimento reduz a tensão em 20 unidades por segundo. Permanecer
  sem recolher por quatro segundos permite a fuga, como na regra anterior.
- Esgotamento e aproximação continuam necessários para a captura.

Validação: FishFightRandomProbe cobre animações, risco de quebra, alívio e
equivalência entre taxas de quadros para 40 sementes. FightBalanceProbe usa
a lógica aleatória em 150 combinações e verifica a captura no Dique.
RunAct3 verifica captura, progressão, retomada e conclusão nos mapas da margem.

## Protótipo de salto

Somente o tucunaré pode saltar durante uma arrancada próxima da superfície.
A chance por arrancada cresce de 38% a 64% conforme o peso individual. O
peixe usa os quadros de briga existentes, sobe e retorna em 0,82 segundo;
durante a parte central do salto, continuar recolhendo acrescenta tensão à
linha. O corpo lógico permanece na água para preservar limites, colisões e
captura. A linha acompanha a boca animada. Uma spritesheet própria de salto
seria a próxima melhoria visual caso este protótipo fique convincente em jogo.

## Progressão da tensão no ATO I

Para aliviar as primeiras capturas, a pressão de recolhimento usa 50% do valor
original na tilápia, 62% na carpa, 28% no tambaqui e 82% no tucunaré. No
tambaqui, a tensão também sobe no máximo 27% da capacidade da linha por segundo.
O fôlego,
os movimentos e a força relativa entre os peixes permanecem próprios de cada
espécie. A pressão extra durante o salto do tucunaré também foi reduzida de
1,5 para 0,45 vez sua força por segundo.

O medidor de resistência mostra o fôlego real do peixe. A distância até a vara
continua sendo exigida para concluir a captura, mas não mantém esse medidor
artificialmente cheio quando um peixe forte se afasta.

No tucunaré, a tensão sobe no máximo 25% da capacidade da linha por segundo
até 70%. Acima desse alerta, sobe no máximo 10% por segundo, inclusive durante
o salto. Assim, de 80% a 100% há pelo menos dois segundos para reagir ao pico.

No tucunaré, o segundo medidor agora se chama "Progresso da captura": 70% dele
representa o fôlego e 30% a distância até a vara. Ele começa a baixar enquanto
o peixe se cansa e só chega a zero quando o peixe também está próximo o
suficiente para ser capturado. As outras espécies continuam exibindo fôlego.
