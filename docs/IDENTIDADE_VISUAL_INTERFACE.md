# Identidade visual da interface — análise e plano de produção

Data: 21/10/2026. Status da análise original: proposta de direção. A etapa 1 foi iniciada em seguida; a entrega e a revisão tipográfica estão documentadas em `docs/FUNDACAO_VISUAL_ETAPA_1.md`. As telas existentes do jogo permanecem sem alteração.

## Base da análise

Inspeção das artes de Dique do Tororó, Itacimirim e Pituaçu; personagens e equipamentos; composição da cutscene Maré Mansa; capturas existentes de navegação e comemoração em Pituaçu; cenas e scripts de menu, introdução, mapas, equipamentos, loja, pausa e indicadores de pesca. As capturas são registros existentes, não uma nova inspeção do jogo em execução. Não foi feita uma auditoria quadro a quadro de todas as animações.

As artes formam uma linguagem de ilustração com pinceladas visíveis, volumes suaves, natureza detalhada e personagens expressivos. A água conecta os três lugares. A convivência, o aprendizado e o crescimento de Arthur sugerem uma apresentação acolhedora, com espaço para contemplação e momentos de conquista.

O Dique fornece verdes profundos, tons terrosos e detalhes dourados; Itacimirim fornece azuis noturnos, prata de luar e luzes quentes; Pituaçu fornece verdes vivos, água azulada e luz diurna. Essas diferenças devem aparecer como variações de uma mesma interface.

## Diagnóstico do projeto

| Elemento | Situação observada | Trabalho necessário |
| --- | --- | --- |
| Tela inicial | Título em texto e lista de botões, sem fundo ilustrado na cena | Composição, marca, hierarquia, fundo em camadas e animação ambiente |
| Opções | Botão existe; ação ainda vazia em Main.gd | Definir funções efetivas, desenhar controles e implementar a tela |
| Introdução | Fundos de cor e texto com revelação progressiva | Direção dos quadros, apresentação do texto e transições |
| Mapas | Botões textuais gerados dinamicamente | Três cartões ilustrados, estados e progressão |
| Equipamentos | Lista textual de varas e iscas | Miniaturas, seleção, identificação de equipado e indisponível |
| Loja e inventário | Venda e compra/equipagem das três iscas da loja; inventário textual | Cartões, imagens, valores e mensagens de transação |
| Pausa | Painel e botões básicos | Aplicar componentes visuais comuns |
| Indicadores de pesca | Força, tensão, resistência e aviso de fisgada já existem | Desenhar medidores e sinais adequados à leitura durante a ação |
| Captura e conclusão | Fluxos e mensagens presentes; comemoração de Pituaçu tem painel simples | Cartão de resultado, apresentação de recompensa e conclusão de ato |
| Diálogos/cutscenes | Maré Mansa já tem arte e painel de diálogo | Unificar moldura, nome do personagem, texto e comandos |
| Marca e ícone | Nome em texto; icon.svg ainda é o ícone do Godot | Logotipo e símbolo próprio do jogo |
| Animações | Há folhas de Arthur, peixes, estados de NPC e efeitos ambientais | Reutilizar; revisar continuidade e criar os movimentos de interface e efeitos que faltarem |

Não foram encontrados arquivos de fontes .ttf/.otf ou um tema compartilhado de interface no inventário consultado. As cenas usam controles básicos e ajustes locais de cor/tamanho.

## Direção proposta

Conceito de trabalho: **memórias de pesca na Bahia**. Traduzir a pintura dos cenários para superfícies mais simples, contornos suaves e pequenos detalhes inspirados em água, linha de pesca e materiais naturais.

- Base escura azul-petróleo para painéis sobre os cenários; texto claro em tom de areia.
- Dourado fosco para seleção, recompensa e destaque. Verde e coral podem sinalizar sucesso e alerta, sempre acompanhados de texto ou forma.
- Textura discreta nos painéis grandes; áreas de leitura e ícones pequenos com pouco detalhe.
- Tipografia expressiva no logotipo e em títulos curtos; fonte de leitura simples nos comandos e números. Escolha de família e licença integra a produção futura.
- Mesma geometria de painéis, botões e ícones nos três atos; variações localizadas de cor, vinheta e ilustração.
- Motivos das estátuas do Dique pertencem à identidade daquele cenário; para a marca geral, priorizar água, percurso e pesca.

As cores são uma proposta visual, ainda sujeita à verificação de contraste sobre cenários claros, escuros e submersos.

## Peças a produzir

### 1. Fundação visual

Um guia com paleta e funções das cores, tipografia, espaçamentos, bordas, sombras, tamanhos de ícone e regras de movimento. Um logotipo principal, sua versão compacta e um símbolo de aplicação.

Biblioteca de componentes: botão principal/secundário, botão de ícone, painel, cartão de item, aba, barra de rolagem, medidor, aviso, dica de comando, caixa de diálogo e confirmação. Cobrir normal, foco por teclado/controle, ponteiro, pressionado, selecionado e desabilitado. Quando aplicável, distinguir bloqueado, não adquirido e equipado.

### 2. Tela inicial

Criar uma composição própria para o menu, aproveitando camadas existentes quando o enquadramento permitir. Recomenda-se começar pelo Dique, ponto de entrada da jornada, com água e vegetação em movimento suave, logo em área de respiro e menu em zona de contraste estável. O fundo precisa ser testado com texto; uma imagem de gameplay pode exigir outro enquadramento.

Prever versões com e sem salvamento, foco visível, identificação discreta da versão e confirmação antes de substituir o progresso ao iniciar novo jogo. Fundos de outros atos após o desbloqueio são expansão opcional e precisam evitar antecipar acontecimentos.

### 3. Menus e progressão

- Pausa: painel compacto que mantenha o local reconhecível ao fundo.
- Mapas: três ilustrações de cartão derivadas dos cenários; nome, ato e estados atual, disponível, bloqueado e concluído. Preservar também a apresentação de conteúdo em desenvolvimento quando necessária. Não é necessário desenhar um mapa geográfico nesta primeira etapa.
- Equipamentos: apresentação das três posições de vara e cinco iscas cadastradas, respeitando o estado real de disponibilidade. Duas varas ainda estão sem nome no cadastro; resolver sua identidade antes da arte final de catálogo.
- Loja/inventário: cartões de isca, moeda, preço, saldo, lista de capturas e retorno de compra/venda. A loja atual oferece minhoca, massa e artificial; camarão e sardinha constam no catálogo de equipamentos, o que não significa venda já implementada.
- Opções: prever volume, idioma, comandos e recursos de leitura/movimento conforme o escopo funcional que for implementado. A existência do botão atual não representa uma tela pronta.

### 4. Ícones

Família funcional inicial de aproximadamente 20 símbolos: continuar/jogar, novo jogo, pausa, mapas, equipamentos, loja, opções, sair, voltar, fechar, confirmar, bloqueado, equipado, moeda, vara, isca, peixe, peso, troféu e salvamento.

Miniaturas de conteúdo são uma família separada: três posições de vara, cinco tipos de isca e as dez espécies únicas presentes nos três atos. Reutilizar imagens canônicas para as miniaturas quando legíveis; criar enquadramento de catálogo apenas quando necessário. Camarão e sardinha precisam de arte de item no inventário consultado. Não confundir os sprites do equipamento em ação com ícones já prontos para menu.

Criar também dicas visuais dos comandos efetivamente suportados por teclado e controle. Ícones funcionais devem continuar legíveis em tamanho pequeno; itens podem receber pintura mais detalhada.

### 5. Pesca, resultado e narrativa

- Medidor de força de arremesso com preenchimento e marcação claros.
- Tensão da linha e resistência do peixe com silhuetas/legendas distintas, incluindo estado crítico sem depender apenas de cor.
- Aviso de fisgada com comando visível, destaque curto e contraste sobre água.
- Indicação da isca equipada e instruções contextuais sem cobrir peixe, linha ou ponto de arremesso.
- Cartão de captura com espécie e peso; valor apenas quando pertinente ao fluxo. Troféu e recorde somente quando respaldados pelo estado do jogo.
- Faixa de conclusão de ato e apresentação de novo local/recompensa usando a mesma linguagem.
- Moldura de diálogo comum para Maré Mansa e celebrações. Retratos exclusivos podem ficar para uma expansão; manter personagens em cena já comunica identidade.
- Introdução: decidir se os quadros serão ilustrações próprias ou composições das artes existentes, depois de conferir o texto narrativo.

### 6. Movimento e efeitos

Primeiro reutilizar as animações de personagem e peixe e os efeitos ambientais já integrados. A presença de uma folha de animação não garante, por si só, continuidade de todos os encaixes; eventuais correções devem nascer da inspeção em movimento. Conforme orientação posterior do usuário, novas animações serão geradas no AutoSprite: https://www.autosprite.io/app. Preparar referências estáticas e especificações para esse fluxo.

| Movimento/efeito | Tratamento proposto |
| --- | --- |
| Seleção de botão | Mudança de contorno/luz em cerca de 0,1–0,2 s |
| Abertura de painel | Entrada curta e suave em cerca de 0,2–0,3 s |
| Mudança de tela | Dissolução em cerca de 0,4–0,8 s, sem prolongar artificialmente a espera |
| Fundo inicial | Água/reflexos e vegetação em ciclos discretos |
| Captura/recompensa | Entrada do cartão e acento luminoso breve; distinguir captura comum de troféu |
| Compra, venda e salvamento | Feedback curto, consistente e legível |
| Contato com água | Verificar cobertura atual de respingo, ondulação e bolhas; produzir somente o que faltar |
| Falha e tensão crítica | Sinal claro e moderado; evitar flashes repetidos |

Os tempos são parâmetros iniciais para experimentar. Priorizar movimento por propriedades e efeitos reutilizáveis; novas folhas desenhadas devem ser reservadas para movimentos que realmente precisem delas. Oferecer redução de movimento ao implementar opções.

## Ordem de produção

1. Guia visual, logo e amostra de componentes.
2. Três composições representativas: tela inicial, pesca com indicadores e equipamento/loja com cartões. Conferir a mesma interface sobre Dique, Itacimirim e Pituaçu antes de multiplicar peças.
3. Biblioteca comum, ícones e miniaturas necessárias ao escopo funcional existente.
4. Aplicação em pausa, mapas, loja, equipamento, captura e conclusão.
5. Diálogos, introdução, transições e efeitos complementares.
6. Acabamento e verificação no jogo: leitura, escala, navegação, recortes e continuidade visual.

Álbum de peixes, conquistas adicionais, mapa geográfico, fundos evolutivos e novas cenas cinematográficas são possibilidades futuras; exigem definição de função e não compõem automaticamente esta etapa.

## Entrega e critérios para integração futura

- Usar assets/shared/ui para componentes realmente comuns; artes narrativas continuam no ato proprietário e são referenciadas sem duplicação, conforme assets/README.md.
- Entregar ícones com fundo transparente e tamanhos verificados; painéis redimensionáveis; fundos em camadas; textos de interface separados da pintura; fontes com licença documentada.
- Montar um Theme compartilhado do Godot para cores, fontes e controles e conservar as regras atuais de pesca, progresso e salvamento.
- Referência de composição: 1920×1080, resolução configurada no projeto. Conferir também redução para 1280×720 e outras proporções, pois o projeto permite expansão da área visível.
- Validar foco com teclado/controle, traduções em português/inglês, texto ampliado, estados sem itens/sem saldo/sem save e contraste durante a pesca.
- Comparar antes/depois dos três atos e conferir que avisos não cubram os pontos de ação. Verificar as transições com pausa e retomada.

A primeira entrega recomendada é um conjunto de três composições representativas acompanhado de logo, paleta e componentes. Esse conjunto permitirá avaliar a identidade aplicada ao jogo antes da produção completa das variações.
