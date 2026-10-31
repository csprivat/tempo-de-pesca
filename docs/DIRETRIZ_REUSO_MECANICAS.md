# Diretriz obrigatória: reutilização das mecânicas validadas

Decisão explícita de Cristian, registrada em 16/09/2026.

## Regra de desenvolvimento

As mecânicas validadas pertencem ao jogo e devem ser reutilizadas por todos os atos. Implementar um ato novo não autoriza recriar, copiar ou substituir essas mecânicas por versões locais, mesmo que aparentem produzir resultado equivalente.

Esta regra abrange o ciclo completo de pesca: arremesso, comportamento da isca e da linha dentro e fora da água, descida e recolhimento, nado e comportamento dos peixes, seleção/mordida/fisgada, luta, esgotamento e captura. Abrange também os contratos compartilhados de população, inventário, equipamentos e persistência.

## Variações permitidas

Os atos podem fornecer cenário, geometria, posicionamento, apresentação, animações, espécies e parâmetros previstos pelos contratos compartilhados. Adaptadores locais traduzem entradas, coordenadas e apresentação; não reimplementam regras ou física. Uma limitação geométrica do cenário não autoriza silenciosamente mudar o comportamento esperado.

## Antes de implementar ou corrigir um ato

1. Identificar a implementação validada e seus consumidores reais.
2. Confirmar que o ato chama essa implementação no fluxo de produção; nomes de classes ou arquivos compartilhados, isoladamente, não comprovam reutilização.
3. Se a mecânica ainda estiver acoplada a um ato, tratar explicitamente sua extração mínima para um componente compartilhado, preservando o comportamento, em vez de criar uma segunda versão.
4. Verificar tanto a ausência de regressão no ato de referência quanto o comportamento integrado no ato consumidor. Compilação e testes isolados não bastam para declarar paridade de gameplay.
5. Informar claramente o que foi reutilizado, quais adaptações locais foram necessárias e quais comportamentos foram efetivamente testados.

Alterações intencionais das mecânicas validadas exigem decisão explícita de Cristian. Correções que restauram o comportamento já aprovado não devem ser confundidas com autorização para redesenhar a mecânica.

## Critério de conclusão

Uma etapa não está concluída se funcionar por meio de uma implementação paralela de mecânica existente. O reaproveitamento precisa ser estrutural (mesma implementação compartilhada) e comportamental (experiência validada preservada, respeitados os parâmetros próprios do mapa).

Este registro não certifica a conformidade atual de todos os sistemas nem autoriza uma refatoração geral. Deve orientar os próximos trabalhos e a verificação das integrações existentes.
