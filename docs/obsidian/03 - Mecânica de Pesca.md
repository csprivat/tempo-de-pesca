---
atualizado: 2026-11-29
projeto: Tempo de Pesca
status: documentação consolidada
---

# Mecânica de pesca implementada

## Ciclo

Navegar → mirar → carregar e arremessar → esperar/mover isca → fisgar → lutar → aproximar/desembarcar → confirmar captura. O Dique usa barco; atos II e III usam caminhada e pesca de margem. Cada espécie tem uma faixa de comprimento em centímetros em `assets/data/fish.json`. A categoria e o sorteio do espécime determinam sua posição nessa faixa. Nos três mapas, 1 cm corresponde a 2 px de corpo visível. O peso em quilogramas deriva do comprimento pela relação a × comprimentoᵇ ÷ 1000, com coeficientes por espécie. O mesmo espécime conserva as medidas apresentadas na captura.

Os peixes existem na população do cenário. Elegibilidade de mordida considera preferência de isca e encontro real; seleção e reserva evitam disputa duplicada pelo mesmo anzol. Linha/anzol acompanham os pontos funcionais de vara e boca. Ornamentos ambientais não integram o inventário nem a população capturável.

As populações mantêm suas espécies, quantidades, faixas de profundidade e categorias de tamanho. Por exemplo, Pituaçu tem tainhas de 22 a 42 cm, tucunarés de 33,1 a 55,8 cm e traíras de 33 a 62 cm. O Tucunaré usa a mesma faixa no Dique. A Traíra da história ocupa a categoria troféu dentro da faixa da espécie.

Nos três atos, a boca procura o ponto da isca no anzol do conjunto natural ou a garateia inferior do plug. A garateia acompanha o espelhamento e a animação do plug. Durante a mordida e a luta, esse ponto acompanha a boca do peixe. A linha permanece ligada à chumbada no conjunto natural e ao olhal dianteiro do plug no artificial.

Em Itacimirim, a linha tem curvatura flexível durante o voo e ganha folga na entrada na água. A isca cruza a superfície antes de atingir o ponto submerso, em até 0,42 s. O comando de afundar acelera essa passagem e o recolhimento pode interrompê-la. Na descida livre, a velocidade lateral se dissipa após a entrada na água. A linha acompanha a ponta da vara na troca para a pose de espera.

Um respingo breve marca a entrada da isca na água nos três atos. No Dique, usa o ponto de contato com a superfície. Em Itacimirim, segue o contorno da área pescável abaixo da praia. Em Pituaçu, coincide com a borda da lagoa. As gotas se dispersam em direção à água.

O som da entrada da isca é disparado junto com o respingo, no cruzamento da borda pescável.

Nos três atos, o controle usado para jogar recebe um pulso leve de 90 ms na mordida e um mais forte de 230 ms na ruptura da linha. A vibração acompanha os sinais de pesca. O jogador pode ajustar a intensidade nas Opções ou desativá-la ao reduzir o controle a zero.

Em Itacimirim, Arthur mantém a mão firme na vara durante a espera. Ele volta a essa pose ao soltar o comando de recolher e inicia a animação de fisgada quando o jogador confirma a mordida.

## Controles atuais

| Ação | Teclado/mouse | Controle Xbox |
|---|---|---|
| Mover/ajustar mira | A/D ou ←/→ | Analógico esquerdo/direcional |
| Preparar/carregar/soltar arremesso | Espaço, ↑ ou clique esquerdo | A |
| Fisgar | Espaço, ↑, W ou clique esquerdo | A ou acionamento de RT |
| Recolher | Segurar W ou clique esquerdo | Segurar RT |
| Afundar isca | S ou clique direito | LT |
| Pausa/voltar | Esc | Menu/B conforme contexto |
| Loja do Gerson | L | X |

O guia HowToPlay é a referência de instruções exibidas. A ação I existe no InputMap, mas não comprova um caderno de capturas ou FishMenu independente implementado.

## Luta

FishingFightRules calcula força e stamina pelo perfil da espécie, raridade e tamanho relativo do espécime. Equipar vara não aumenta os atributos do peixe. Melhor equipamento oferece tolerância à tensão. Captura exige esgotamento (epsilon técnico 0,01) e aproximação até o limite comum de 150 px; stamina zero sozinha não entrega o peixe.

Recolher na oportunidade consome 12 pontos de resistência por segundo. Na resistência, o perfil padrão consome 2 por segundo e as arrancadas com recuperação podem devolver resistência até o máximo inicial. Soltar alivia a tensão em 20 por segundo. Quatro segundos contínuos sem recolher permitem fuga. Atos II e III também conservam a recuperação limitada fora das arrancadas. O esgotamento encerra a recuperação e o HUD mostra “Cansado · recolha”. O aviso “Solte para aliviar” aparece a partir de 77% da tensão máxima e desaparece abaixo de 72%. Essa margem evita que o aviso pisque quando a tensão oscila perto do limite.

Atualização importante em relação aos GDDs antigos e a trechos de BALANCEAMENTO_BRIGA.md: o runtime usa variação por captura em FishingFightRules.new_behavior. Oportunidades variam de 0,85–2,10 s; resistências de 0,65–1,85 s, com intensidade e direção variáveis. As constantes 1,60/1,20 s continuam como fallback, não descrevem sozinhas a cadência atual. A integração divide quadros nas fronteiras das fases. Os tempos simulados antigos não são promessa de duração de uma captura real.

## Desfechos e transações

Fisgada perdida, fuga, ruptura, cancelamento e captura têm limpeza do estado. Apenas captura confirmada entra no inventário. Descoberta/recorde é diferente do espécime vendável; vender não apaga descoberta. Commit, salvamento e recompensas narrativas precisam respeitar idempotência.

Fontes: scripts/FishingFightRules.gd, FishingSpot.gd, ShoreFishingEncounter.gd, FishingCatchTransaction.gd, HowToPlay.gd; [[10 - Economia e Equipamentos]] e [[11 - Validação e Entrega Windows]].

## Temperamento por espécie nas margens — 15/11/2026

ShoreFishingEncounter fornece o identificador da espécie a FishingFightRules.new_behavior. Corre-costa usa alternâncias curtas; pampo-galhudo combina resistência intensa com oportunidades maiores; bagre-bandeira mantém resistência prolongada e menos lateral; traíra alterna arrancadas fortes e janelas amplas de recolhimento. A diferenciação modifica duração, intensidade e direção das fases, sem sortear novamente atributos do espécime. Cada resistência é seguida por uma oportunidade.

As faixas gerais descritas acima continuam sendo o padrão para espécies sem especialização; não são limites universais para essas quatro espécies. A alteração do identificador foi integrada ao encontro de margem, sem presumir a mesma especialização no fluxo do barco.
