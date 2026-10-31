# Fundação visual — etapa 1

21/10/2026 · proposta v2 · material para avaliação visual.

## Entrega

- Prancha editável/interativa: `art_review/ui/foundation_v1/index.html`.
- Prancha para leitura e compartilhamento: `art_review/ui/foundation_v1/foundation_board_v2.png` e fonte SVG com letras convertidas em curvas.
- Marca principal: `assets/shared/ui/brand/tempo_de_pesca_logo_v2.png`, PNG RGBA transparente, produzido com a ferramenta integrada de geração de imagens.
- Assinatura compacta: `assets/shared/ui/brand/tempo_de_pesca_compact_v2.svg`, em curvas, com fonte de origem Grenze.
- Símbolo e ícone de aplicação: `tempo_de_pesca_symbol_v1.svg` e `tempo_de_pesca_app_icon_v1.svg` na mesma pasta. São simplificações vetoriais da boia e da ondulação, próprias para tamanhos menores.
- Doze ícones vetoriais iniciais em `assets/shared/ui/icons`.
- Paleta, dimensões e hierarquia em `assets/shared/ui/tokens_v2.json`.
- Tema nativo em `assets/shared/ui/themes/tempo_de_pesca_v2.tres`.
- Fontes e respectivas licenças em `assets/shared/ui/fonts`.

Os nomes de pasta `foundation_v1` identificam o pacote inicial. O conteúdo atual da prancha é a revisão tipográfica v2. A v1 do logotipo e dos recursos permanece preservada para histórico; Fraunces e Nunito Sans não fazem parte da proposta ativa.

## Revisão tipográfica solicitada

O usuário rejeitou a aparência comum de projetos gerados por IA da primeira escolha tipográfica. A v2 substitui Fraunces e Nunito Sans por **Grenze** e **Signika**. A marca principal também foi redesenhada: letras mais altas, serifas angulares, composição em caixa alta e menos floreios. O lettering raster é ilustrado; não é uma aplicação exata da fonte Grenze.

Grenze foi escolhida como direção para títulos curtos e assinatura compacta por suas formas estreitas e serifas marcantes. Signika foi escolhida para texto e comandos por seu desenho humanista e boa diferenciação das letras. Esta escolha é uma proposta de design, não uma alegação de frequência de uso de fontes por IA.

Origens oficiais e licenças preservadas:

- Grenze: https://github.com/google/fonts/tree/main/ofl/grenze
- Signika: https://github.com/google/fonts/tree/main/ofl/signika

As duas famílias incluem licença SIL Open Font License 1.1 nos arquivos fornecidos. Não é necessário instalar fontes no sistema para usar os artefatos: HTML e Godot usam os arquivos locais; SVG da assinatura compacta usa curvas.

## Linguagem e paleta

Pintura e textura ficam concentradas na marca e na paisagem. Comandos usam superfícies calmas, contornos suaves e símbolos simples. A unidade entre atos vem da estrutura; pequenas variações do painel respeitam a luz de cada ambiente.

| Cor | Valor | Função |
| --- | --- | --- |
| Água profunda | `#102D32` | Base, áreas internas e texto sobre dourado |
| Petróleo | `#183E43` | Painel comum |
| Superfície elevada | `#235159` | Destaque secundário e interação |
| Areia | `#F5EAD2` | Texto principal e contorno de foco |
| Dourado | `#D9B66F` | Ação principal, seleção e recompensa |
| Dourado claro | `#E9CB8A` | Ponteiro sobre ação principal |
| Dourado escuro | `#BE9956` | Ação principal pressionada |
| Verde claro | `#9FD8C1` | Confirmação e preenchimento positivo |
| Coral | `#F2A18D` | Atenção, acompanhado de palavra ou símbolo |
| Texto secundário | `#C3D3CB` | Descrições e informações auxiliares |
| Azul noturno | `#162E52` | Variação de painel de Itacimirim |
| Verde de mata | `#314E3E` | Variação de painel de Pituaçu |

Painéis informativos devem ter fundo sólido ou escurecimento suficiente. A proposta não depende da cor do cenário para garantir leitura. Verificar contraste novamente quando houver transparência ou imagem atrás do texto.

## Tipografia e geometria

- Títulos: Grenze 600, 40 px como referência em 1920×1080. Reservar para títulos curtos.
- Corpo: Signika 400, 24 px.
- Botões: Signika 700, 24 px.
- Informação secundária: mínimo inicial 20 px. A prancha usa legendas menores porque também é um documento de apresentação, não uma tela de jogo.
- Espaçamento: 8, 12, 16, 24, 32, 48 e 64 px.
- Botões: raio 12 px, altura mínima de 56 px no jogo; painéis: raio 20 px; cartões internos: raio 16 px.
- Ícones: grade 24×24, traço 1,8, terminações arredondadas. Usar a 24, 32 ou 48 px conforme o contexto.
- Foco de navegação: contorno areia de 3 px, afastado 5 px. O foco acompanha o elemento e não depende apenas do preenchimento.

## Componentes

| Componente | Regra da base |
| --- | --- |
| Botão principal | Dourado com texto água profunda; variantes de ponteiro, pressão, foco e desabilitado |
| Botão secundário | Petróleo com borda dourada e texto areia |
| Botão de ícone | Mesma regra de foco e área de ação; símbolo não substitui descrição acessível |
| Painel | Petróleo opaco, borda discreta e margem interna de 24–32 px |
| Cartão de item | Área de imagem separada do nome e estado; equipado com confirmação visível |
| Aba | Rótulo e marcador persistente na aba selecionada |
| Medidor | Trilho escuro e preenchimento legível; nome e estado independentes da cor |
| Aviso | Faixa lateral e mensagem curta, com símbolo quando necessário |
| Dica de comando | Tecla/botão em cápsula pequena e verbo próximo |
| Diálogo | Título/nome em Grenze; fala em Signika; contraste garantido sobre a cena |
| Confirmação | Ação principal explícita e retorno secundário; escolhas sem ambiguidade |
| Rolagem | Trilho discreto e indicador visível; dimensão de interação maior que o desenho quando preciso |

O tema v2 implementa a base de botão principal/secundário, painel, título e medidor. As regras dos demais componentes orientam sua montagem nas próximas etapas; não representam telas ou funções já implementadas.

## Marca

- Usar o logo ilustrado em apresentação grande. Largura inicial sugerida: 420 px ou mais; verificar em resolução real.
- Em cabeçalhos menores, usar assinatura compacta. Em botões pequenos ou ícone de aplicação, usar o símbolo.
- Manter área livre de pelo menos 10% da altura visual da marca.
- Não deformar, recolorir por ato, animar as letras individualmente sem estudo ou inserir texto de interface dentro da imagem.
- A frase da prancha é texto de apresentação da direção de arte, não um subtítulo obrigatório do jogo.

## Animações: produção no AutoSprite

Diretriz do usuário: as animações serão geradas em **https://www.autosprite.io/app**. Após a entrega estática, o usuário solicitou prosseguir com as animações: boia, captura e recompensa foram geradas na plataforma em 21/10/2026, usando os 15 créditos disponíveis. Boia e captura foram baixadas e preparadas como recursos independentes; a exportação da recompensa foi bloqueada pelo limite de dois downloads gratuitos mensais. Não houve compra. Detalhes em `art_review/ui/animation_autosprite_v1/README.md`.

Na continuação autorizada pelo usuário, a sessão exibiu novamente 15 créditos e permitiu exportação. Foi gerada e baixada a recompensa v2 por 5 créditos; o saldo final mostrado foi 10. As três folhas agora estão disponíveis na prévia e nos recursos independentes do Godot. O histórico do bloqueio inicial permanece documentado no relatório de produção.

O pacote estático deve servir como referência visual para o AutoSprite. Para cada animação futura, preparar: imagem aprovada, ação e estado de destino, início/fim, duração pretendida, indicação de ciclo, dimensões, transparência, escala e ponto de ancoragem. A organização da folha e os parâmetros de exportação deverão ser conferidos no AutoSprite e compatibilizados com o consumidor existente do Godot; este guia não presume recursos específicos da plataforma.

Primeiros movimentos a especificar: ondulação da boia no símbolo/carregamento, destaque de captura e efeito de recompensa. Para cada um, preservar o desenho aprovado, evitar deformação do texto e definir se o estado final volta ao inicial. Personagens e peixes conservam suas referências e regras próprias; a produção de interface não autoriza refazer suas folhas.

Os movimentos de ponteiro/foco presentes no HTML apenas demonstram interação e não são assets de animação entregues para o jogo.

## Integração e validação

O tema está preparado como recurso independente. Nenhuma cena de gameplay, menu existente ou configuração de ícone foi substituída. A aplicação às telas ocorre depois da avaliação das composições da etapa seguinte.

A checagem de recursos carrega tema, fontes, marcas e doze ícones no Godot e confere caracteres portugueses. A prancha estática permite inspeção da hierarquia e das dimensões. O HTML inclui botões demonstrativos e troca de cor por ato; sua interação no navegador não integra a validação automatizada executada.

Ferramentas de reprodução: `tools/BuildUIFoundation.py`, `tools/BuildUIFoundationPreview.py` e `tools/VerifyUIFoundation.gd`. O manifesto do pacote registra caminhos e hashes. Prompts da marca estão em `art_review/ui/foundation_v1/logo_prompts.md`.
