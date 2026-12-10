---
atualizado: 2026-12-10
projeto: Tempo de Pesca
status: documentação consolidada
---

# Tempo de Pesca — GDD consolidado

Revisão documental 2 — 04/11/2026. O nome de arquivo v1.0 foi preservado para os links existentes; não é o número da versão distribuída do jogo. Substitui a consolidação limitada ao ATO I de 18/08/2026. O texto anterior integral está em Histórico documental.

## Edição de referência de 10/12/2026

A edição Windows de 10/12 inclui o inventário de descobertas, as dicas por dispositivo de entrada e as opções compartilhadas de exibição. Nas margens, a vara equipada acompanha a mão de Arthur durante os movimentos de pesca. A interface de luta reúne a tensão da linha, a resistência do peixe e o aviso de alívio da tensão. O Dique tem folhagem animada em primeiro plano. Os botões de navegação e da loja usam ícones compartilhados. Os três atos incluem bolhas subaquáticas, transições de câmera, respingo e áudio de entrada da isca. A loja reúne compra e equipagem. A vibração do controle é ajustável. A primeira abertura de cada exportação inicia uma partida própria. Para recuperar o material original, exportar e verificar o jogo, use [[13 - Reconstrução e Salvaguarda]].

## Revisão de 15/11/2026

Documentação passa a ser revisada e atualizada em cada commit. O acabamento atual inclui água animada nos três cenários, folhagem de Pituaçu, loja do Gerson, temperamentos de peixes nas margens e nuvens independentes em Itacimirim. Detalhes e limites nas notas [[03 - Mecânica de Pesca]], [[04 - Direção de Arte]], [[06 - UI-UX]], [[11 - Validação e Entrega Windows]] e [[12 - Histórico e Fontes]]. Em 15/11, o pacote disponível ainda correspondia a uma revisão anterior do código.

## Visão e princípios

Presente pessoal de Cristian para Arthur aos 15 anos em janeiro de 2027. Jogo single-player de pesca/aventura 2.5D na Bahia. Pescar envolve posicionamento, observação, isca, arremesso, fisgada e gestão da luta. A narrativa de crescimento e memória familiar dá significado aos lugares e às recompensas.

Preservar leitura imediata do personagem e da pesca; identidade local; descobertas separadas dos espécimes; regras compartilhadas com diferenças por dados; estabilidade e acabamento antes de expansão. A versão atual contém três atos e encerramento, com Windows x64 como entrega. Ports de consoles cancelados. ATO IV não implementado.

## Autoridade documental

Decisão recente explícita de Cristian governa escopo. Código, cenas e dados atuais governam valores concretos. Evidências identificadas sustentam validação automática; aprovação humana não é inferida de um teste. Documentação antiga serve de histórico quando conflita com estado atual. Sugestões não são compromissos de implementação.

## Jornada e conteúdo

| Ato | Identidade | Conteúdo e marco |
|---|---|---|
| I — Dique | Barco, lago, esculturas e Salvador | Tilápia, carpa, tambaqui e tucunaré; descoberta das quatro espécies |
| II — Itacimirim | Caminhada e pesca marinha de margem; Fábio | Carapicu, corre-costa e pampo-galhudo preparam o bagre-bandeira troféu narrativo; cutscene/presente Maré Mansa; acesso a Pituaçu |
| III — Pituaçu | Parque/lagoa, caminhada e presença de Cristian | Tainha, tucunaré e traíra; traíra troféu narrativa; comemoração, cutscene e créditos; retorno ao menu |

Em Pituaçu, não há espécies pré-requisito configuradas para armar a traíra narrativa. Não inventar essa exigência por analogia ao ato II. O tucunaré é compartilhado entre mapas; o catálogo possui dez espécies distintas.

Idades de referência, conforme orientação de Cristian em 04/11/2026: oito anos no início e doze em Pituaçu, seguindo o jogo atual. Itacimirim não altera a idade e mantém o valor corrente. Os seis anos dos documentos antigos não prevalecem. Não afirmar idade 10 em Itacimirim como implementada.

## Ciclo e contratos de pesca

Navegação → mira → carga/arremesso → espera/recuperação de isca → fisgada → luta → aproximação/desembarque → captura confirmada. Falha/cancelamento limpa a tentativa. Os estados concretos e adapters variam entre barco e margem, mas usam modelos/regras comuns.

População por instâncias reais; preferência de isca; seleção/reserva única de candidato; boca/vara como pontos funcionais; representação visual de tamanho ligada ao espécime. Ornamentos não criam capturas nem economia paralela.

Força/stamina vêm de espécie, raridade e peso relativo. O equipamento não aumenta a força do peixe. Há fases variáveis por captura de oportunidade e resistência; direção/intensidade também variam. Opportunity 0,85–2,10 s, resistência 0,65–1,85 s no gerador atual; constantes fixas persistem como fallback. Não usar a antiga cadência 1,60/1,20 s como descrição integral do runtime.

Recolher na oportunidade esgota mais rápido do que resistindo. Soltar alivia tensão; quatro segundos contínuos sem recolher permitem fuga. Atos II/III têm recuperação limitada de stamina antes da exaustão, com orçamento de 25%. Depois de esgotado, o peixe não recupera. Captura exige esgotamento e distância até 150 px, seguida da apresentação/transação apropriada. A barra considera stamina e aproximação; não interpretar seu valor como a única autoridade de captura.

Varas ampliam tolerância à tensão. O equipamento inicial pode vencer os troféus: compra não é barreira obrigatória de progressão. Valores e exceções locais pertencem ao código/dados, não a cópias de fórmulas por mapa. Ver [[03 - Mecânica de Pesca]].

## Economia, inventário e recompensa

Espécime vendável tem catch_id, espécie e peso. Descobertas guardam contagem/maior peso e permanecem após a venda. Venda paga uma única vez. O preço resulta do peso valorizado, da tarifa por quilograma da espécie e da raridade. Acima do peso de referência da espécie, o valor cresce de forma logarítmica. O peso é calculado a partir do comprimento visual do espécime.

Minhoca grátis, Massa 60 e Isca Artificial 300. Itacimirim libera Camarão (90), Sardinha (120) e Plug costeiro (350). Pituaçu libera a Isca de fundo (450). A compra desbloqueia o item permanentemente. Equipar é uma ação separada. Maré Mansa é presente de Fábio. Brisa custa 600 e Correnteza 1800. As resistências das três varas são 40, 65 e 100. Reequipar é gratuito. Receber a vara narrativa preserva uma vara superior já equipada. Ver [[10 - Economia e Equipamentos]].

## Persistência e fluxo

SaveManager schema 2, compatível com schema 1; act_1_save.json/temporário/backup, validação e verificação após promoção. Inclui progresso multiato, mapas, inventário, moedas, equipamento e pendências narrativas. Ativo inválido tenta backup. Não salva luta para retomar no mesmo quadro.

Narrativa pendente é persistida para retomada; recompensa/captura não pode ser duplicada. Na entrega Windows, dados em %APPDATA%/Tempo de Pesca, separados do editor. Preferências de idioma/volumes em preferences.cfg, preservadas ao reiniciar progresso. Ver [[02 - Arquitetura Técnica]].

Main oferece novo jogo/continuação/mapas/opções/guia/saída. Introdução tem duas passagens, agrupando quatro textos do CSV. Transições usam cobertura, carga e recuperação, sem duração mínima artificial. MapRegistry lista os três destinos; seleção respeita desbloqueio e revisita. A Loja do Gerson, compartilhada pelos três atos, reúne compra, troca de equipamentos e venda de peixes. As abas Iscas e Varas exibem até três itens por página.

## Apresentação e áudio

Arte pintada, ambientes em camadas e identidade própria de cada local. Personagens/peixes/animações e cenário de Pituaçu já integrados. Identidade compartilhada por UISkin/tema; título e introdução animados; mapa regional v3 com rosa dos ventos.

Áudio já integrado: música, natureza intermitente, passos de areia/grama, arremesso/água, mordida, molinete terrestre, captura, perda e salto do tucunaré no ato I. Growing Up no título/créditos, Childhood no encerramento de Pituaçu. Aprovações específicas e atribuições em assets/audio/CREDITS.md e docs de seleção. Ver [[04 - Direção de Arte]], [[06 - UI-UX]] e [[07 - Áudio]].

## Final e caráter pessoal

Pituaçu encerra com comemoração, caminhada, três falas e créditos com fotos e vídeo reais, autoria, ferramentas, agradecimento e músicas. O retorno é ao menu. O convite narrativo à próxima pescaria não constitui promessa de mapa IV disponível.

Uso pessoal restrito e não comercial, conforme LICENSE.md. A licença do projeto não substitui licenças dos terceiros. Adicionar ao cliente Steam como jogo não Steam não é publicação na loja.

## Qualidade e pendências

Em 04/11/2026, passaram economia, progressão de varas, 150 combinações de balanceamento e integração principal/retomada/conclusão dos atos. Há registros adicionais de mapa, guia, cutscene, créditos e exportação Windows. Ver [[11 - Validação e Entrega Windows]] para fontes e alcance.

Não afirmar teste humano integral recente, desempenho universal, ausência total de vazamentos ou cobertura completa em inglês. Restam avaliação do pacote no computador final, controle físico, áudio/vídeos, ritmo real, coerência dos textos e acabamento da versão de entrega. A identificação distribuída continua 0.1.0 alpha.

Rever lembranças, caderno, dedicatória adicional e assistência são sugestões discutidas, não funcionalidades entregues. O plano atual está em [[08 - Plano de Implementação]]; cronologia e fontes em [[12 - Histórico e Fontes]].
