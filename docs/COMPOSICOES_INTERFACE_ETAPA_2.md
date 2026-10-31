# Composições da interface — etapa 2

21/10/2026 · estudo v3 · composição visual antes da aplicação às cenas do jogo.

Atualização: abertura, HUD, pausa, equipamentos e loja foram aplicados ao Godot. Consulte `docs/INTEGRACAO_INTERFACE_ETAPA_3.md` e a galeria `art_review/ui/runtime_v1/index.html`. As observações abaixo registram a proposta da etapa 2.

Revisão solicitada pelo usuário: a tela inicial não pode revelar o Dique ou outro mapa. O fundo foi substituído por arte própria de água, reflexos e vegetação sem local identificável. O texto sob o logotipo agora é exatamente **Uma jornada sobre memórias**.

## Entrega

Navegador de composições: `art_review/ui/stage2_v1/index.html`. Permite selecionar tela inicial, pesca, equipamentos e loja; os comandos externos alternam também salvamento presente/ausente e pesca em espera/luta. São controles de revisão, não uma simulação do jogo.

Cada composição tem PNG em 1920×1080 e SVG editável no mesmo diretório. O SVG incorpora imagens existentes e letras em curvas para manter aparência independente das fontes instaladas.

| Arquivo base | Composição |
| --- | --- |
| `01_title_continue` | Tela inicial com salvamento e Continuar em foco |
| `01_title_new_game` | Tela inicial sem salvamento e Novo jogo em foco |
| `02_fishing_wait` | Indicadores na fase de espera |
| `02_fishing_fight` | Tensão e resistência na fase de luta |
| `02_fishing_tutorial` | Dicas restritas ao início da fase ou tutorial |
| `03_equipment` | Vara, iscas e conjunto equipado |
| `03_shop` | Compra de iscas e venda das capturas |

## Direção aplicada

### Tela inicial

A composição usa `assets/shared/ui/backgrounds/title_water_memory_v1.png`: arte exclusiva da abertura, com água, luz refletida e vegetação, sem estátuas, edifícios, margens distantes ou outros marcos que revelem um mapa. Mantém o painel à esquerda, o logotipo v2 e o botão principal dourado com contorno de foco. O rodapé de navegação tem fundo próprio para permanecer legível.

Com salvamento, Continuar tem prioridade; Novo jogo, Mapas, Opções e Sair permanecem acessíveis. Sem salvamento, a versão proposta mostra Novo jogo, Opções e Sair. Esta escolha visual difere da cena atual, que desabilita Continuar e Mapas; deverá ser aplicada conscientemente na integração. Iniciar novo jogo deverá confirmar a substituição de progresso existente.

A frase sob a marca foi definida pelo usuário: **Uma jornada sobre memórias**. O nome do último local foi retirado do menu e substituído por uma indicação genérica de continuidade. A versão sem salvamento também não nomeia o destino inicial. Removida a placa com Dique do Tororó/Salvador. A integração deverá manter o fundo próprio da abertura; não usar camadas de mapas como substituição. A imagem estática foi criada com image_gen integrado; o prompt está em `assets/shared/ui/backgrounds/README.md`. Eventuais animações continuam reservadas ao AutoSprite.

### Pesca

Revisão minimalista solicitada pelo usuário: removidos o cabeçalho de largura total, o título “A disputa começou”, percentuais numéricos, recomendações permanentes e a faixa inferior de comandos. Todo o HUD fica na faixa de céu, acima da área de ação: dois medidores compactos no canto superior esquerdo, exclusivamente durante a luta com um peixe; isca e um acesso ao Menu no canto superior direito. Loja e Equipamentos passam a ser acessados pelo menu. Na espera, no início da fase e no tutorial geral, os medidores ficam ocultos e seu painel não é desenhado. O nome do mapa foi retirado de todos os estados da pesca. A água, a linha e o personagem não recebem painéis ou botões sobrepostos.

Os fundos verdes da pesca usam 45% de opacidade à esquerda e 42% à direita, sem tornar o texto ou os medidores transparentes. O painel de tutorial usa 48%. Os rótulos “Minhoca” e “Menu” usam 18 px, reduzidos a pedido do usuário; conferir legibilidade na escala real durante a integração. As dicas de comandos só aparecem no início da fase ou em tutorial, de forma temporária, conforme pedido do usuário. A integração deverá ocultá-las ao terminar a introdução e não reexibi-las continuamente em cada ciclo de pesca; definir o tempo com o ritmo real do jogo. O navegador de revisão tem uma opção separada para esse estado.

A barra de força pertence ao arremesso e não foi misturada ao painel de luta. Arremesso/fisgada seguirão a mesma regra de reservar a área de ação, a ser conferida com os estados reais do jogo. A posição final deverá acompanhar as áreas seguras e a câmera; as coordenadas desta composição não garantem ausência de oclusão em todos os mapas e enquadramentos.

O fundo das composições de pesca deriva de uma captura existente de navegação em Pituaçu. Para remover os botões antigos que interferiam com a transparência, image_gen editou essa captura e gerou `art_review/ui/stage2_v1/pituacu_ui_clean_reference_v1.png`. Esse arquivo é somente referência de apresentação e não pode substituir cenário ou personagens no jogo. O original e todas as artes canônicas permanecem preservados. Arthur aparece em navegação; a composição de luta não é um registro de combate em execução. Os preenchimentos 64% e 38% são ilustrativos.

A espera não usa aviso decorativo permanente ou animação de carregamento. A boia animada continua disponível para transições/carregamento que façam sentido; não deve ocupar a área de interação da pesca só para aproveitar o asset.

### Equipamentos e loja

São telas separadas com cabeçalho, cartões, retorno e a mesma hierarquia de cores. Equipamentos destaca Maré Mansa e a isca selecionada. Os PNGs foram enquadrados pelos limites de alfa e dimensionados uniformemente através do layout vetorial; nenhum pixel das artes foi alterado.

A proposta não cria nomes para as duas varas sem identidade definida e não apresenta camarão/sardinha como produtos da loja atual. Os cartões demonstram minhoca, massa e plug de meia-água. A seleção e a disponibilidade mostradas são exemplos de apresentação, não leitura do salvamento do usuário.

Na loja, os preços 30 para massa e 150 para artificial vêm de GameState. Saldo 180 e duas capturas são valores ilustrativos. O valor final da venda deverá vir do cálculo existente do jogo; não foi inventado um preço para cada peixe.

## Relação com as animações

Nenhuma geração adicional foi realizada. A etapa 1 já fornece boia, captura e recompensa. Na integração, usar boia em espera/carregamento apropriado, peixe no retorno de captura e troféu somente em conquista correspondente ao estado real do jogo. Não repetir automaticamente efeitos de recompensa ou bloquear a navegação pela duração de um efeito decorativo.

## Verificação e limites

- Inspeção visual dos PNGs da tela inicial, pesca, equipamentos e loja; conferência das variações de salvamento e espera.
- Proporções das imagens preservadas e enquadramento da vara corrigido para retirar o excesso de margem transparente na apresentação.
- Paleta e fontes Grenze/Signika da fundação v2 mantidas.
- Arquivos de saída, fontes utilizadas, imagens de origem, dados ilustrativos e preços registrados em `manifest.json`.
- O HTML referencia PNGs e faz a navegação de revisão. Sua execução no navegador não foi validada automaticamente; a revisão visual usou os PNGs renderizados diretamente dos SVGs.
- Sem alteração de cenas, regras de pesca, equipamento, loja ou salvamento. Estas composições ainda não são interfaces funcionais no Godot.

## Próxima aplicação

Aplicar primeiro a tela inicial à cena Main, mantendo a navegação e a persistência existentes. Em seguida, montar os componentes de cartões em equipamentos/loja e aplicar os estados do HUD à pesca. Na integração, conferir 1920×1080, redução para 1280×720, foco por teclado/controle, traduções, dados reais e ausência de sobreposição com os elementos de ação.
