# Plano simples de áudio — Tempo de Pesca

Data: 22/10/2026. Status: música tema, toque de menu, ambiente do Dique, lançamento, entrada da isca na água, avisos de mordida, recolhimento com molinete e captura bem-sucedida integrados e aprovados pelo usuário. Recolhimento aplicado nos atos II e III, sem molinete no ato I. Captura bem-sucedida com Win sound effect nos três atos. Demais efeitos de pesca ainda pendentes.

Contexto confirmado pelo usuário: o jogo é um presente para seu filho e não será vendido. Planejar para uso pessoal e não comercial.

Música tema definida e integrada: **Growing Up — Scott Buckley**, sob CC BY 4.0, com atribuição. Reprodução na abertura, respeitando o volume salvo, com entrada e saída graduais. A escolha não aprova automaticamente seu uso contínuo em todos os mapas. Ver `SELECAO_MUSICA_TEMA.md` e `assets/audio/CREDITS.md`.

Encerramento de Pituaçu, atualizado em 03/11/2026: usuário escolheu uma faixa diferente com proposta semelhante ao tema, **Childhood — Scott Buckley**, CC BY 4.0. Integrada em `PituacuCutscene`, contínua entre caminhada e três falas, em -16 dB no canal Music, entrada de 2,5 segundos e saída de 0,6 segundo no fim ou ao pular. Água e vento da cutscene reduzidos para -20 dB. Não reinicia nos quadros e não repete automaticamente após terminar a gravação completa. Respeita o volume de música e a pausa narrativa. Escolha concluída; equilíbrio final disponível para avaliação no jogo.

Interface: **Menu Selection Click — NenadSimic**, publicado sob CC BY 3.0. Arquivo original integrado aos botões principais, confirmação/cancelamento, idioma e seleção/retorno de mapas, em -12 dB e respeitando o controle de efeitos. Mesmo som para confirmar e voltar nesta etapa. Sem som ao apenas mudar o foco ou arrastar volume. O áudio da interface continua processando durante a pausa e a troca de cena, para o clique não ser cortado. A saída pelo botão Sair aguarda os 0,228 segundo do efeito antes de encerrar.

Ritmo do fundo do Dique ajustado a pedido do usuário: trechos de natureza de aproximadamente 9 segundos, com entrada/saída suaves, intercalados com 30–50 segundos de silêncio. O som de água continua vinculado ao movimento real do barco durante esses intervalos. A pausa congela também o intervalo de silêncio.

Arremesso: componente compartilhado `FishingCastAudio`, com movimento de ar para vara sem molinete, trecho de molinete apenas para equipamento compatível e pequeno ploc no contato real com a água. O lançamento terrestre respeita a liberação da animação; prévias e tentativas sem isca ficam silenciosas. Fonte, preparação e testes em `SELECAO_AUDIO_ARREMESSO.md`.

Mordida: componente compartilhado `FishingBiteAudio`, usando `uhoh_part_01.wav` nas classes não troféu e Crunchy bite apenas quando `FishAI.is_trophy_specimen()` é verdadeiro. Um disparo junto do início da janela existente de fisgada, com término ao sair da oportunidade. Detalhes em `SELECAO_AVISO_MORDIDA.md`.

Recolhimento: `reel.wav` do Fisheefects adaptado para repetição discreta nos atos II e III, acompanhando a vara apresentada: as três varas padrão por nível e a Maré Mansa têm molinete. Corrigida a integração inicial reprovada, que dependia apenas da Maré Mansa e deixava a vara padrão silenciosa. O ato I não possui vara com molinete e não recebe esse efeito. Detalhes em `SELECAO_AUDIO_RECOLHIMENTO.md`.

Validação da interface sonora: `MenuAudioProbe` passou sem falhas em perfil isolado, cobrindo abertura e retorno de opções, teclado, foco inicial silencioso, volume zero/restauração, mapas inválidos silenciosos, continuidade da música e encerramento dos efeitos em pausa. `UIFinalReview` também passou. Testes sem janela não substituem avaliação auditiva no jogo.

Captura confirmada: **Win sound effect — Listener**, CC0, escolhido pelo usuário. Reprodução pelo `CaptureCard` compartilhado, após confirmação no inventário, em -6 dB no canal SFX. Detalhes em `SELECAO_AUDIO_CAPTURA.md`.

Aviso de perda: **Error — EZduzziteh**, CC0, amostra de 0,45 segundo aprovada e integrada nos três atos, com volume reduzido. Um disparo por oportunidade de fisgada perdida, fuga ou quebra de linha; cancelamento voluntário fica silencioso. Detalhes em `SELECAO_AUDIO_PERDA.md`.

Passos terrestres integrados e aprovados no jogo: areia de Fantozzi (CC0) para Itacimirim e grama de Nature Sounds Pack/Antoinemax (CC BY 4.0) para Pituaçu. A pedido do usuário, volume bem suave, com redução adicional de 10 dB. Sincronia de Pituaçu corrigida e aprovada: apoios específicos nos quadros 0, 5, 10, 15 e 20 e compensação do início das gravações. Configuração de Itacimirim preservada. Ausentes no barco do ato I. Detalhes em `SELECAO_AUDIO_PASSOS.md`.

Ambientes terrestres integrados e aprovados: mar **Calm ocean waves — SamsterBirdies**, CC0, em Itacimirim, com trechos de 30–60 segundos, intervalos silenciosos de 45–75 segundos e volume de -8 dB. Pituaçu: primeira opção de aves reprovada por excesso de pássaros; água de RandomMind e vento de jordir combinados e aprovados pelo usuário, integrados em -6 dB, com o mesmo ritmo de trechos e silêncios. Detalhes em `SELECAO_AMBIENTES_ATOS_II_III.md`.

## Direção

Atualização de 24/10/2026: splash do salto do tucunaré integrado e aprovado pelo usuário no ato I, seguindo a mecânica existente. Um disparo discreto na saída visual da água, sem repetição no ar ou na aterrissagem. Fonte Fisheefects, CC0; reprodução em -14 dB no canal Water. Detalhes e testes em `INTEGRACAO_AUDIO_SALTO.md`.

Música calma, natureza em primeiro plano e efeitos suaves que ajudem a entender a pesca. Diretriz atual do usuário: primeiro usar músicas e sons livres já existentes; criar sob demanda somente os itens que não forem aprovados. Esta orientação substitui a preferência anterior por criação própria. O processo não depende de gravações do usuário, equipamentos de áudio ou assinaturas pagas.

A música deve ser instrumental, com poucas camadas, melodia espaçada e sem mudanças bruscas. Começar com andamento aproximado de 60–80 BPM; avaliar pelo que se ouve, sem transformar esse intervalo em obrigação. Água e efeitos de fisgada precisam continuar claros. Intercalar música e trechos apenas com ambiente para reduzir cansaço.

## O que o projeto já oferece

- `AudioManager.gd` é um autoload, com reprodução básica e canais Music, SFX, Water, Fish e UI.
- Opções de música e efeitos já salvam preferências. O controle de efeitos também atua em Water, Fish e UI.
- A inspeção inicial encontrou zero arquivos de áudio. Após a aprovação, a música tema foi adicionada a `assets/audio/music` e ligada à tela inicial. Efeitos e ambientes continuam pendentes.
- O gerenciador agora suporta entrada e saída graduais de música, sem alterar as preferências de volume. Falta ligar os eventos de pesca aos sons, controlar efeitos contínuos e definir o áudio de pausa e cutscenes.
- A análise inicial foi feita pelos arquivos. A integração do tema passou por testes automatizados de reprodução e preferências; não houve avaliação auditiva humana nesta etapa.

## Ordem de obtenção dos áudios

1. Selecionar arquivos gratuitos de bancos livres, conferindo a licença de cada item.
2. Apresentar uma seleção pequena para o usuário ouvir e aprovar.
3. Manter os aprovados e criar alternativas apenas para os itens reprovados. Antes de criar, registrar o motivo da reprovação para orientar o resultado: timbre, intensidade, duração, repetição ou clima.

Ajustes simples de corte, volume e repetição podem ser feitos nos arquivos selecionados, respeitando suas licenças. Não iniciar composição ou geração em paralelo à primeira seleção.

## Ferramentas de criação sob demanda

| Ferramenta | Uso no projeto | Gratuidade e limite |
| --- | --- | --- |
| [ElevenLabs — efeitos](https://elevenlabs.io/sound-effects) | Criar alternativas para efeitos naturais reprovados, por descrição e sem gravações pessoais | Plano gratuito com cota limitada e uso não comercial, compatível com o objetivo informado. Ao compartilhar os resultados, cumprir a atribuição indicada nos termos oficiais; registrar também a origem no jogo. |
| [Adobe Firefly — efeitos](https://www.adobe.com/products/firefly/features/sound-effect-generator.html) | Gerar água, ondas, arremesso, linha e outros sons por descrição escrita | Conta gratuita com gerações diárias limitadas; exporta WAV. A Adobe permite uso comercial dos efeitos da versão comercialmente lançada, seguindo suas diretrizes. Usar o modelo de efeitos da Adobe; não presumir as mesmas condições para modelos parceiros. |
| [ChipTone](https://sfbgames.itch.io/chiptone) | Criar confirmação, aviso e pequenos efeitos de interface | Gratuito no navegador; o autor declara os sons gerados como CC0, inclusive para uso comercial. Usar timbres suaves; evitar estética de arcade nos sons naturais. |
| [BeepBox](https://www.beepbox.co/) | Compor uma primeira melodia instrumental original | Gratuito no navegador; as músicas originais pertencem aos autores. É um sequenciador, não um gerador por texto; exige inserir notas. Usar para uma proposta simples, sem exigir que o usuário aprenda composição. |

Estas ferramentas ficam em reserva. Após uma reprovação, escolher apenas a ferramenta adequada ao item: ElevenLabs ou Firefly para efeitos naturais, ChipTone para interface e BeepBox para uma composição simples, quando apropriado. Não exigir que o usuário aprenda ferramentas adicionais. As condições de efeitos do ElevenLabs não devem ser presumidas para seu produto de música.

As páginas oficiais foram consultadas, mas não foram criadas contas nem testadas geração e exportação. O primeiro teste deve confirmar disponibilidade na conta e no navegador. A cota gratuita do Firefly é variável; não contar com produção ilimitada. Se faltar cota, aguardar a renovação ou usar banco livre, sem assinatura automática.

## Execução em três etapas

### 1. Selecionar um pequeno conjunto de arquivos livres para ouvir

Começar pelo Dique do Tororó, com apenas oito itens:

1. Uma faixa calma existente, apresentada inicialmente em um trecho de 30–60 segundos.
2. Um ambiente de água tranquila de 15–30 segundos, preparado para repetição.
3. Arremesso.
4. Entrada da isca na água.
5. Aviso de mordida/fisgada disponível.
6. Recolhimento da linha.
7. Captura bem-sucedida.
8. Confirmação de botão.

Selecionar uma opção principal por item; apresentar uma segunda apenas quando ajudar na escolha. Confirmar licença e possibilidade de download antes de apresentar. Não produzir uma biblioteca inteira antes de ouvir esse conjunto. Os arquivos aprovados seguem para integração; somente os reprovados recebem alternativas criadas sob demanda, orientadas pelo motivo da reprovação.

O usuário só precisa avaliar três aspectos: agradável ou cansativo; claro ou confuso; combina ou não combina com o jogo. Aprovar o estilo não exige conhecer termos de áudio.

### 2. Aplicar ao ciclo de pesca e completar os três locais

Integrar os arquivos aprovados ao Dique. Para cada item reprovado, criar e apresentar uma substituição antes de integrá-lo. Depois de validar uma sessão curta, acrescentar apenas o que falta, sempre começando por bancos livres:

| Parte | Conteúdo necessário |
| --- | --- |
| Dique do Tororó | Água de lago e movimento discreto do barco; música acolhedora |
| Itacimirim | Ondas suaves e vento costeiro; música mais espaçada, acompanhando a atmosfera noturna documentada |
| Pituaçu | Lagoa, folhas e aves ocasionais; música leve e familiar |
| Pesca compartilhada | Fisgada confirmada, tensão da linha, fisgada perdida, fuga e quebra; pequenas variações de arremesso e água |
| Navegação | Passos nos atos terrestres, compatíveis com a superfície; movimento do barco no ato I |
| Interface | Voltar/cancelar, equipamento e compra; reutilizar confirmação quando fizer sentido |
| Narrativa | Presente Maré Mansa, comemoração de Pituaçu e pequeno som de galho no evento de Cristian |

Para simplificar, selecionar inicialmente uma música completa de aproximadamente 2–3 minutos compartilhada entre menu e pesca, com pausas entre execuções. Caso seja necessário variar, buscar outras faixas livres; a criação musical fica reservada ao que o usuário reprovar. Os três ambientes devem ser diferentes desde essa etapa. Sem dublagem nesta primeira versão.

O evento de Cristian fica discreto e perde destaque durante mordida, luta, captura ou menus. Som de molinete só deve acompanhar equipamento compatível. Para recolhimento terrestre, observar também as varas padrão por nível apresentadas pelo rig, que possuem molinete mesmo com `equipped_rod_id` vazio. O ato I permanece sem molinete.

### 3. Ajustar ouvindo o jogo

- Tocar cada efeito no evento real, uma vez por ocorrência; não criar um novo som a cada quadro.
- Aviso de mordida começa junto da janela válida de fisgada; nunca antecipa a regra ou o sorteio.
- Recolhimento só soa enquanto ativo; tensão acompanha o estado existente, sem mudar dificuldade ou limites da linha.
- Captura, recompensa e conclusão usam os resultados confirmados pelos sistemas existentes, sem disparos duplicados nem anunciar salvamento bem-sucedido quando ele falhar.
- Usar entrada e saída graduais de música e ambiente. Recolhimento e tensão precisam de sons contínuos que possam ser encerrados explicitamente.
- Na pausa, interromper sons de ação e manter interface audível. Em cutscenes que pausam a árvore, manter o áudio da apresentação funcionando; distinguir pausa do jogador de pausa narrativa.
- Encerrar os sons do mapa anterior ao trocar de cena. Música não deve reiniciar ao abrir inventário ou loja.
- Manter pistas visuais: deve ser possível jogar com áudio desligado.
- Ouvir com fones e alto-falantes comuns, incluindo uma sessão de 15–20 minutos. Verificar repetição, desconforto, cortes nos loops e equilíbrio entre água, música e sinais de pesca.
- Confirmar volume zero, restauração do volume, persistência das opções, pausa, troca de mapas, perda de peixe e cutscenes nos três atos. Verificar também o jogo exportado.

Reutilizar as mecânicas existentes, conforme `DIRETRIZ_REUSO_MECANICAS.md`. O áudio observa os estados; não implementa novas regras de pesca. Reutilizar `phase_changed` nos atos terrestres e adicionar apenas os sinais de apresentação ausentes. O ato I precisa de integração equivalente nos pontos reais do seu fluxo.

Manter os dois controles atuais de volume. Se o roteamento dos canais for reorganizado para passarem por SFX, remover a aplicação duplicada do volume aos canais filhos; caso contrário, o controle ficará atenuado duas vezes. Não é necessário refazer esse sistema antes da primeira amostra.

## Arquivos e fontes

Guardar música em `assets/audio/music`, efeitos em `assets/audio/sfx` e ambientes em `assets/audio/ambience`. Usar nomes como `cast_soft_01.wav` e `dique_water_loop_01.ogg`. Efeitos curtos em WAV; música e ambientes longos em Ogg Vorbis, conforme a recomendação do Godot. Preservar os arquivos originais de trabalho fora do catálogo consumido pelo jogo.

Manter uma única lista de créditos e origem em `assets/audio/CREDITS.md` quando os primeiros arquivos forem produzidos: arquivo, autor/ferramenta, URL de origem, licença/condições, data e edição realizada. Um som de banco editado continua tendo origem de banco.

Fontes iniciais: [Freesound](https://freesound.org/help/faq/) com filtro CC0 para natureza; [Kenney UI Audio](https://kenney.nl/assets/ui-audio), publicado em CC0, para interface. Para música, procurar arquivos individuais no OpenGameArt; [calm theme, de pebonius](https://opengameart.org/content/calm-music-0), é um candidato cuja página declara CC0, ainda sem avaliação auditiva. CC BY e CC BY-NC também podem ser considerados conforme as condições de cada arquivo e os créditos exigidos, pois o projeto terá uso pessoal e não comercial.

ElevenLabs fica disponível para substituições sob demanda, compatível com o uso pessoal e não comercial informado. Seu plano gratuito exige atribuição quando o conteúdo é compartilhado: a página oficial indica “elevenlabs.io” ou “11.ai” no título. Conferir a aplicação dessa exigência à forma de entrega do jogo e não presumir que apenas uma entrada nos créditos substitui essa condição.

## Primeiro resultado esperado

Uma seleção de oito itens de bancos livres para ouvir, com origem e licença registradas. Depois da avaliação, criar somente as substituições necessárias e integrar o conjunto aprovado ao ciclo de pesca do Dique. Em seguida, expandir os ambientes e ajustar os três atos. Nenhuma gravação pessoal ou ferramenta paga é necessária para iniciar.

## Referências consultadas em 22/10/2026

- [Firefly: geração, plano gratuito, WAV e uso comercial](https://www.adobe.com/products/firefly/features/sound-effect-generator.html).
- [Adobe: cotas e disponibilidade variáveis](https://helpx.adobe.com/creative-cloud/apps/generative-ai/generative-credits-faq.html).
- [ChipTone: ferramenta e licença dos sons](https://sfbgames.itch.io/chiptone).
- [BeepBox: gratuidade e autoria das músicas](https://www.beepbox.co/).
- [ElevenLabs: publicação e limites comerciais do plano gratuito](https://help.elevenlabs.io/hc/en-us/articles/13313564601361-Can-I-publish-the-content-I-generate-on-the-platform).
- [Godot: formatos de áudio](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_audio_samples.html).
