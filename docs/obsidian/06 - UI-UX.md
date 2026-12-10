---
atualizado: 2026-12-10
projeto: Tempo de Pesca
status: documentação consolidada
---

# Interface e experiência de uso

## Implementado

Tela inicial com Novo jogo, Continuar, mapas, opções, Como Jogar e saída. Novo jogo confirma substituição de progresso existente. Menus têm foco para teclado/controle e retorno; a pausa e a Loja do Gerson usam componentes compartilhados pelos três atos. Há confirmação de saída e tratamento de falha ao salvar.

O HUD mostra instruções por contexto, isca equipada e carga do arremesso. Durante a luta, os medidores Linha e Peixe ficam lado a lado e centralizados, com ícones de vara e peixe. O aviso de tensão alta aparece abaixo de Linha e reforça o marcador de limiar. Peixe cansado destaca o ícone e recebe uma indicação sob o próprio medidor. Os dois avisos podem aparecer juntos. A dica inicial de recolhimento cede espaço aos avisos. Os indicadores deixam a cena de pesca visível ao fundo. CaptureCard apresenta a captura confirmada. A loja mostra espécimes, valores e saldo. As abas Iscas e Varas indicam quais itens podem ser comprados ou equipados e quais ainda dependem da história. Iscas são desbloqueios permanentes, não um estoque consumível com contador obrigatório.

## Identidade e introdução

Botões e caixas de texto usam raio de canto de 6 px na resolução de referência. O padrão se aplica também aos estados de foco, passagem do ponteiro, pressionado e desabilitado, às abas da loja e às caixas de fala.

Tema tempo_de_pesca_v2.tres via UISkin: fundo verde-azulado escuro, texto areia, destaques dourados/menta e tipografia integrada. A antiga proposta de painéis pixelados de madeira e fontes manuscritas não é a implementação atual.

Introdução com duas passagens que agrupam os quatro textos intro_1 a intro_4, efeito de escrita, avanço manual/automático e Pular. O primeiro avanço pode revelar o texto antes de mudar a passagem. Transições têm cobertura/revelação e indicador condicional de carregamento, sem porcentagem fictícia.

## Mapa regional

MapSelectionPanel consulta MapRegistry/GameState. Três destinos, marcadores de disponível/concluído/bloqueado/atual, seleção por mouse, teclado e controle. Permite revisitar destinos concluídos; destino atual fica indisponível no contexto de pausa. Localidades costeiras e marcos de Salvador são decoração, não novos destinos. A arte v3 e a rosa dos ventos foram integradas em 04/11/2026.

## Preferências e tradução

Volumes de música e efeitos e idioma PT-BR/EN persistem em preferences.cfg. Novo jogo preserva essas opções. Efeitos abrangem SFX, Water, Fish e UI.

Não declarar tradução integral concluída: falas de PituacuCutscene e textos de FinalCredits estão diretamente em português. Há textos legados que mencionam próxima fase liberada; alguns rótulos estão ocultos. Isso é uma pendência de coerência, não prova de que o jogador esteja vendo todos esses textos.

## Limites

Não há comprovação de opções implementadas de tamanho de fonte ajustável, alto contraste, remapeamento ou galeria de replay. Resolução-base 1920×1080; documentos registram revisões de interface em 1280×720 e 1920×1080. Proporções adicionais e controle físico ainda precisam de conferência na entrega. Testes de eventos simulados não equivalem a ensaio com controle real.

## Loja do Gerson

A Loja do Gerson concentra a compra e a troca de iscas e varas e a venda de peixes. Abre pelo menu de pausa, por L no teclado ou por X no Xbox quando o personagem está livre para navegar. A tela separada de Equipamentos e seus atalhos foram removidos.

Na loja, o sprite original de Gerson tem um ciclo de repouso de oito segundos, com duas piscadas, respiração leve e inclinação discreta da cabeça. As mãos ficam apoiadas no balcão. O ciclo recomeça a cada abertura da loja. Com a opção de reduzir animações ligada, Gerson permanece na pose original.

Ao abrir a loja, Gerson diz uma de oito saudações sorteadas, sem repetir a frase da visita anterior na mesma sessão do mapa. Uma legenda sobre a frente do balcão exibe a fala em duas linhas. A saudação começa a desaparecer após sete segundos e as abas, páginas e ações de compra ficam disponíveis durante toda a apresentação.

O efeito Texts reveal usa subida curta, desfoque e opacidade nos textos de Gerson, Maré Mansa e Pituaçu. A segunda linha da saudação e a fala que segue o nome do personagem em Maré Mansa começam 40 ms depois. A preferência de reduzir animações mostra as falas imediatamente e remove a transição de saída da saudação.

O catálogo mantém as abas Iscas, Varas e Vender peixes. Iscas e Varas exibem até três itens por página, com Anterior e Próxima quando a categoria ocupa mais de uma página. Ao trocar de aba, o catálogo começa na primeira página. Itens bloqueados continuam visíveis com a condição de desbloqueio. A abertura direciona o foco à aba atual. Se os recursos do cenário ilustrado estiverem ausentes, a mesma loja é exibida em um painel central.

Varas e iscas já equipadas ficam indisponíveis para nova seleção. Compras sem saldo suficiente ficam desabilitadas e exibem a indicação de saldo insuficiente junto ao preço; itens já adquiridos continuam equipáveis sem nova cobrança. Foram acrescentados textos PT-BR/EN para a loja. Isso não encerra as pendências de tradução do final do jogo.

## Menu inicial e transições — 18/11/2026

A tela inicial apresenta a logo e os ícones existentes sobre a animação de água. Um gradiente escuro sustenta a leitura da lista de comandos em branco quente. O foco usa uma faixa lateral em terracota. A abertura não exibe nomes ou uma lista de locais. O botão Mapas mantém seu papel de navegação quando há progresso salvo. Opções acompanha a paleta do menu.

As novas transições usam Tween nativo do Godot. O indicador leva 120 ms para acompanhar o foco. Opções, Como Jogar, loja e confirmações usam entradas breves. A loja revela somente a aba ativa e atualiza o saldo com o valor real da transação. O cartão de captura faz uma entrada de 340 ms e tem saída breve quando seu tempo termina. Cancelar um painel devolve o controle imediatamente. Uma nova ação cancela a animação anterior do mesmo elemento.

Opções inclui o ajuste de vibração do controle, com intensidade inicial de 70% e opção de desligar em zero. A preferência é salva junto às demais opções e se aplica aos sinais de mordida e ruptura nos três atos.

A opção Reduzir animações da interface desativa as novas transições e é salva em preferences.cfg. A animação ambiental de água e os efeitos de captura já existentes são independentes dessa opção.

## Telas secundárias e interação do mapa

Opções, Como Jogar, Mapas e as confirmações do menu inicial compartilham painel grafite, texto claro e foco em terracota. O mapa conserva a ilustração e os símbolos existentes. Pela referência visual enviada por Cristian, o botão Voltar usa o mesmo estilo do botão de Opções: fundo cinza grafite, cantos discretamente arredondados, texto claro centralizado e contorno completo em terracota no foco. As caixas interativas dos destinos usam a mesma base e exibem o contorno sob o ponteiro ou em foco. O título e os textos cartográficos mantêm a tipografia aprovada do menu inicial. A lista de idiomas abre junto ao seletor. A confirmação de Novo Jogo começa em Voltar.

Nos destinos disponíveis, ponteiro e foco destacam o marcador e elevam o rótulo levemente em 120 ms. O clique também funciona no rótulo e a área de interação fica estável durante a animação. Destinos bloqueados e o destino atual conservam sua indicação de estado. Com movimento reduzido, o destaque é instantâneo e o rótulo permanece na posição original. Como Jogar e Mapas compartilham o visual entre menu inicial e pausa.

O mapa aberto pela pausa usa os mesmos emblemas de progresso e o mesmo fundo do mapa da abertura. Na pausa, o rótulo Atual identifica o local em que se está jogando e a seleção dele fica indisponível para evitar recarregar o cenário.

O oceano do mapa tem ondulação suave de luminosidade em vista de topo. Um shader 2D atua sobre a arte usando uma máscara alinhada a versão v3. A máscara delimita o Atlântico e a agua conectada da baía e atenua o movimento perto da costa. Menu inicial e pausa compartilham o efeito. Reduzir animações da interface conserva a arte estática.

A ondulação do mapa ganhou mais contraste e cristas móveis com filetes curtos de espuma em tom claro próximo ao da água. A espuma acompanha as ondas e se atenua junto à costa.

A partir da referência de água estilizada de GameIdea, a versão 2D passou a combinar ondas que se cruzam, variação irregular de direção e espuma em filamentos. O recorte do oceano e a opção de movimento reduzido continuam valendo.

## Abertura no Windows

Na primeira abertura, o padrão é tela cheia. As opções do menu principal e da pausa permitem alternar para janela. O jogo recupera a escolha na abertura seguinte. A interface usa a resolução de referência de 1920 × 1080. O teste de referência visual abre em janela para reproduzir as dimensões escolhidas na captura.

## Ícones de ação

Os botões de voltar e avançar compartilham símbolos no menu, mapa e cenas narrativas. A loja identifica iscas e varas por ícones, e o saldo usa o símbolo de moedas. As confirmações e os painéis de conclusão adotam o tema do menu. Os rótulos continuam identificando as ações junto aos símbolos.

## Feedback de pesca e inventário - 10/12/2026

O cartão destaca Nova espécie na primeira captura confirmada. Durante a navegação livre, Ver ficha abre o inventário na espécie da captura por clique, I ou View no controle Xbox. Fechar a ficha aberta pelo cartão retoma a pesca. Na pausa, Fechar retorna ao menu de pausa.

O inventário exibe as espécies já capturadas em ordem de descoberta. A ficha usa a imagem do jogo, um resumo, os locais registrados e os extremos de peso conhecidos. Saves anteriores podem ter registros sem local ou sem peso mínimo. Vender um peixe mantém a descoberta no inventário.

As dicas de pesca acompanham o último dispositivo utilizado e usam a nomenclatura do controle Xbox. Reduzir animações conserva os estados de aviso e desativa as transições novas do cartão, do ícone de peixe cansado e do inventário.

Na Loja do Gerson, Comprar adiciona o item ao conjunto de itens adquiridos. Equipar é uma ação separada e gratuita. O item ativo mostra o estado Equipado no espaço da ação.


Os marcadores de destino e a interface durante a pesca foram revisados. Os balões de diálogo ajustam a apresentação do texto, e a sequência de Pituaçu ganhou a interação com o envelope.
