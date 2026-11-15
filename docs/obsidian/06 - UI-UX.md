---
atualizado: 2026-11-15
projeto: Tempo de Pesca
status: documentação consolidada
---

# Interface e experiência de uso

## Implementado

Tela inicial com Novo jogo, Continuar, mapas, opções, Como Jogar e saída. Novo jogo confirma substituição de progresso existente. Menus têm foco para teclado/controle e retorno; pausa, loja e equipamentos usam componentes compartilhados. Há confirmação de saída e tratamento de falha ao salvar.

HUD mostra instruções por contexto, isca equipada, carga e medidores durante as fases pertinentes. CaptureCard apresenta a captura confirmada. A loja mostra espécimes, valores e saldo; equipamentos distinguem disponível, equipado e indisponível. Iscas são desbloqueios permanentes, não um estoque consumível com contador obrigatório.

## Identidade e introdução

Tema tempo_de_pesca_v2.tres via UISkin: fundo verde-azulado escuro, texto areia, destaques dourados/menta e tipografia integrada. A antiga proposta de painéis pixelados de madeira e fontes manuscritas não é a implementação atual.

Introdução com duas passagens que agrupam os quatro textos intro_1 a intro_4, efeito de escrita, avanço manual/automático e Pular. O primeiro avanço pode revelar o texto antes de mudar a passagem. Transições têm cobertura/revelação e indicador condicional de carregamento, sem porcentagem fictícia.

## Mapa regional

MapSelectionPanel consulta MapRegistry/GameState. Três destinos, marcadores de disponível/concluído/bloqueado/atual, seleção por mouse, teclado e controle. Permite revisitar destinos concluídos; destino atual fica indisponível no contexto de pausa. Localidades costeiras e marcos de Salvador são decoração, não novos destinos. A arte v3 e a rosa dos ventos foram integradas em 04/11/2026.

## Preferências e tradução

Volumes de música e efeitos e idioma PT-BR/EN persistem em preferences.cfg. Novo jogo preserva essas opções. Efeitos abrangem SFX, Water, Fish e UI.

Não declarar tradução integral concluída: falas de PituacuCutscene e textos de FinalCredits estão diretamente em português. Há textos legados que mencionam próxima fase liberada; alguns rótulos estão ocultos. Isso é uma pendência de coerência, não prova de que o jogador esteja vendo todos esses textos.

## Limites

Não há comprovação de opções implementadas de tamanho de fonte ajustável, alto contraste, remapeamento, caderno independente ou galeria de replay. Resolução-base 1920×1080; documentos registram revisões de interface em 1280×720 e 1920×1080. Proporções adicionais e controle físico ainda precisam de conferência na entrega. Testes de eventos simulados não equivalem a ensaio com controle real.

## Loja do Gerson — revisão de 15/11/2026

GersonShopView apresenta a loja com fundo e personagem próprios e três abas. A abertura direciona o foco à aba atual. A interface compartilhada mantém o fluxo de venda, equipamentos e mensagens; se as duas artes exigidas não estiverem disponíveis, preserva a apresentação anterior.

Varas e iscas já equipadas ficam indisponíveis para nova seleção. Compras sem saldo suficiente ficam desabilitadas e exibem a indicação de saldo insuficiente junto ao preço; itens já adquiridos continuam equipáveis sem nova cobrança. Foram acrescentados textos PT-BR/EN para a loja. Isso não encerra as pendências de tradução do final do jogo.
