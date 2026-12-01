---
atualizado: 2026-12-01
projeto: Tempo de Pesca
status: documentação consolidada
---

# Direção de arte atual

## Identidade

Arte digital pintada, sem pixel art, em composição lateral com profundidade por camadas. Personagem, vara, linha, anzol e peixe devem permanecer legíveis. A identidade local diferencia os atos: Dique urbano com esculturas, Itacimirim costeiro e Pituaçu como parque/lagoa.

O processo atual inclui geração de imagens OpenAI e animações produzidas com AutoSprite, além da integração no Godot. A antiga menção exclusiva a DALL-E 3 não descreve toda a produção. Cristian S. Privat responde por concepção, direção, game design e desenvolvimento; ferramentas de IA constam dos créditos.

## Ambientes e personagens

- Dique: céu, cidade/Fonte Nova, margem, estátuas, fonte, superfície e subaquático. Barco com Arthur e estados visuais de pesca. Vegetação e cardumes ornamentais enriquecem o fundo.
- Itacimirim: exploração terrestre, praia/mar, parallax, espuma e composição submersa. Arthur, Fábio, vara/molinete e cutscene Maré Mansa.
- Pituaçu: composição própria de parque, corredor de caminhada, lagoa, vegetação, rochas, partículas, pedalinhos e cardumes. Arthur aos 12 na configuração local e Cristian com apresentação autônoma de pescaria/enrosco.

As artes e personagens de Pituaçu foram produzidos e integrados; o estado antigo de “blockout com sprites adiados” foi superado. Traíra e tainha usam nomes populares/arquétipos visuais, sem atribuição taxonômica específica. Tucunaré reutiliza a arte aprovada do ato I.

Em Itacimirim, a Camera2D move o enquadramento da praia para a visão parcial ao mirar e para a visão submersa ao arremessar. Posição, zoom e limite inferior mudam juntos. A passagem do arremesso para a espera mantém o enquadramento de pesca, e o retorno à praia recupera a visão parcial gradualmente.

Pituaçu usa a mesma transição gradual com o enquadramento da lagoa. No Dique, a câmera suaviza a aproximação iniciada na mira e mantém o movimento em curso durante o arremesso e a entrada da isca. O retorno à navegação recupera a vista do barco.

## Interface, abertura e memórias

Identidade compartilhada por tema, logo, ícones, cartões e animações. Fontes presentes no conjunto incluem Signika, Nunito Sans, Fraunces e Grenze. Tela inicial e introdução têm apresentação animada. O mapa regional ilustrado de Salvador/Litoral Norte recebeu revisão tonal v3 e rosa dos ventos.

Créditos finais usam fotos reais e vídeo memoria.ogv; o encerramento de Pituaçu usa mídia própria. Não substituir memórias pessoais por recursos gerados sem decisão de Cristian.

## Organização e manutenção

Recursos por ato em assets/acts; itens compartilhados em assets/shared. assets/README.md orienta organização. Ajustes visuais devem preservar composição aprovada, transparência, contatos de mãos/vara e legibilidade. Não aplicar automaticamente as escalas e parâmetros numéricos antigos de julho a todos os mapas. A verificação geométrica não substitui avaliação em movimento.

### Proporções do equipamento de pesca

Nos três atos, a arte visível mede cerca de 15 px de altura para o anzol, 16 px para a minhoca, 9 px para a massa, 14 px para a chumbada e 26 px de comprimento para os plugs. Os valores são em coordenadas do jogo, antes do zoom da câmera. A isca natural fica encaixada no anzol. Camarão e Sardinha usam o conjunto natural existente, sem sprite de isca próprio.

Maré Mansa, Brisa e Correnteza têm cerca de 157 px entre a empunhadura e a ponta. Cada uma conserva sua silhueta. A vara do Dique é pintada nos quadros do Arthur no barco e conserva o comprimento e as poses da animação.

Em Itacimirim e Pituaçu, a empunhadura acompanha a mão de Arthur quadro a quadro. O cabo passa atrás da mão e a parte dianteira usa a mesma textura da vara equipada. As duas partes acompanham o espelhamento do personagem e a linha parte da ponta da vara. Em Itacimirim, o arremesso combina 25 quadros de poses sem vara desenhada, para exibir a vara que o jogador equipou.

Referências técnicas: docs/DIQUE_PARALLAX.md, ITACIMIRIM_PARALLAX.md, PLANO_ATO_III_PITUACU.md, ATO_III_DESENVOLVIMENTO.md e MAPA_REGIONAL_INTERFACE.md.

## Acabamento de ambientes — 15/11/2026

Dique e Pituaçu possuem movimento de superfície da água por shader, com relógio controlado pelo jogo. A árvore de Pituaçu mantém a arte base estática e anima grupos de folhas com a textura pau_brasil_folhas_camadas_v1.png.

Itacimirim agora separa o panorama de céu/mar sem nuvens (itacimirim_clear_sky_ocean_v2.png) da camada transparente itacimirim_clouds_v2.png. ItacimirimCloudDrift aplica deslocamento horizontal limitado, com amplitude local de 14 pixels e ciclo de 180 segundos; a camada acompanha parallax, pausa e transparência do céu durante a pesca. A lua não é deslocada por esse script. As máscaras e amplitudes do mar usam referência de 3840×1080, preservando o enquadramento com a nova resolução das imagens. Um shader recorta a faixa distante de rochas à esquerda/centro, preservando as demais áreas da costa. As espumas animadas antigas continuam ocultas.

Artes experimentais da margem de Pituaçu e materiais de impressão locais não estão integrados às cenas deste commit e não compõem esta atualização.

## Integração visual — 18/11/2026

- Itacimirim: o material local de Arthur e Fábio reduz os realces quentes e integra as sombras à luz noturna. As sombras de contato foram ajustadas junto aos pés. Os sprites originais foram preservados.
- Pituaçu: reflexos e ondulações acompanham os pedalinhos na lagoa, usando as texturas existentes e efeitos nativos do Godot.
- Loja do Gerson: os materiais das imagens aproximam o brilho, o contraste e a saturação do retrato, cenário e itens. A apresentação do catálogo usa divisórias discretas e conserva espaço para mensagens sem deslocar os controles.
- Mapa regional: a arte original recebe água em vista de topo com ondulações que se cruzam e espuma nas cristas. A máscara protege o litoral e a moldura. Ver [[06 - UI-UX]].

## Bolhas subaquáticas

Pequenas bolhas translúcidas sobem de pontos distribuídos pelo leito e desaparecem aos poucos. Os três atos compartilham a mesma textura radial gerada no Godot. O Dique usa até 12 partículas, Itacimirim usa 6, mais lentas e com um leve tom azulado, e Pituaçu usa 8.

## Folhagem do Dique

Grupos de folhas em primeiro plano oscilam com o vento. A máscara do shader delimita o movimento na imagem, e o parallax acompanha a câmera do barco.
