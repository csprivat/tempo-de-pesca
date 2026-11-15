---
atualizado: 2026-11-15
projeto: Tempo de Pesca
status: documentação consolidada
---

# Mecânica de pesca implementada

## Ciclo

Navegar → mirar → carregar e arremessar → esperar/mover isca → fisgar → lutar → aproximar/desembarcar → confirmar captura. O Dique usa barco; atos II e III usam caminhada e pesca de margem. Classes de tamanho e peso individual distinguem espécimes da mesma espécie.

Os peixes existem na população do cenário. Elegibilidade de mordida considera preferência de isca e encontro real; seleção e reserva evitam disputa duplicada pelo mesmo anzol. Linha/anzol acompanham os pontos funcionais de vara e boca. Ornamentos ambientais não integram o inventário nem a população capturável.

## Controles atuais

| Ação | Teclado/mouse | Controle Xbox |
|---|---|---|
| Mover/ajustar mira | A/D ou ←/→ | Analógico esquerdo/direcional |
| Preparar/carregar/soltar arremesso | Espaço, ↑ ou clique esquerdo | A |
| Fisgar | Espaço, ↑, W ou clique esquerdo | A ou acionamento de RT |
| Recolher | Segurar W ou clique esquerdo | Segurar RT |
| Afundar isca | S ou clique direito | LT |
| Pausa/voltar | Esc | Menu/B conforme contexto |
| Equipamentos/loja | E/L | Y/X |

O guia HowToPlay é a referência de instruções exibidas. A ação I existe no InputMap, mas não comprova um caderno de capturas ou FishMenu independente implementado.

## Luta

FishingFightRules calcula força e stamina pelo perfil da espécie, raridade e peso relativo. Equipar vara não aumenta os atributos do peixe. Melhor equipamento oferece tolerância à tensão. Captura exige esgotamento (epsilon técnico 0,01) e aproximação até o limite comum de 150 px; stamina zero sozinha não entrega o peixe.

Oportunidade consome 12 pontos de stamina/s ao recolher; resistência consome 2. Soltar alivia tensão em 20/s, mas quatro segundos contínuos sem recolher permitem fuga. A tensão também considera força, fase e intensidade. Atos II/III permitem recuperação limitada antes da exaustão: taxas de 0,3% a 1,1% da stamina máxima por segundo, orçamento total de 25%; exaustão definitiva.

Atualização importante em relação aos GDDs antigos e a trechos de BALANCEAMENTO_BRIGA.md: o runtime usa variação por captura em FishingFightRules.new_behavior. Oportunidades variam de 0,85–2,10 s; resistências de 0,65–1,85 s, com intensidade e direção variáveis. As constantes 1,60/1,20 s continuam como fallback, não descrevem sozinhas a cadência atual. A integração divide quadros nas fronteiras das fases. Os tempos simulados antigos não são promessa de duração de uma captura real.

## Desfechos e transações

Fisgada perdida, fuga, ruptura, cancelamento e captura têm limpeza do estado. Apenas captura confirmada entra no inventário. Descoberta/recorde é diferente do espécime vendável; vender não apaga descoberta. Commit, salvamento e recompensas narrativas precisam respeitar idempotência.

Fontes: scripts/FishingFightRules.gd, FishingSpot.gd, ShoreFishingEncounter.gd, FishingCatchTransaction.gd, HowToPlay.gd; [[10 - Economia e Equipamentos]] e [[11 - Validação e Entrega Windows]].

## Temperamento por espécie nas margens — 15/11/2026

ShoreFishingEncounter fornece o identificador da espécie a FishingFightRules.new_behavior. Corre-costa usa alternâncias curtas; pampo-galhudo combina resistência intensa com oportunidades maiores; bagre-bandeira mantém resistência prolongada e menos lateral; traíra alterna arrancadas fortes e janelas amplas de recolhimento. A diferenciação modifica duração, intensidade e direção das fases, sem sortear novamente atributos do espécime. Cada resistência é seguida por uma oportunidade.

As faixas gerais descritas acima continuam sendo o padrão para espécies sem especialização; não são limites universais para essas quatro espécies. A alteração do identificador foi integrada ao encontro de margem, sem presumir a mesma especialização no fluxo do barco.
