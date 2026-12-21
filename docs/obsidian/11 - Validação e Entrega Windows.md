---
atualizado: 2026-12-21
projeto: Tempo de Pesca
status: documentação consolidada
---

# Validação e entrega Windows

## Evidência executada nesta conversa em 04/11/2026

tests/RunEquipmentBalance.ps1 terminou com EQUIPMENT_BALANCE_SUITE_OK. Logs locais:

| Verificação | Resultado | Log em .validation |
|---|---|---|
| EconomyProbe | ECONOMY_OK | equipment-balance/EconomyProbe.log |
| RodProgressionProbe | RODS_OK | equipment-balance/RodProgressionProbe.log |
| FightBalanceProbe | FIGHT_BALANCE_OK; 150 combinações | equipment-balance/FightBalanceProbe.log |
| Integração principal | ACT3_INTEGRATION_OK | act3/main.log |
| Retomada em processo separado | ACT3_INTEGRATION_OK | act3/resume.log |
| Estado concluído | ACT3_INTEGRATION_OK | act3/finished.log |

Os perfis são isolados em .validation; não usam o progresso normal. Os tempos FIGHT_TROPHY registrados são simulações até exaustão, não duração total de uma pescaria humana. Os testes não representam uma nova aprovação visual/auditiva completa.

## Evidências anteriores localizadas

| Área | Evidência | Alcance |
|---|---|---|
| Mapa regional | WORLD_MAP_OK em .validation/commit-map-v3/Godot/app_userdata/tempo_de_pesca/logs/godot.log | Destinos, estados, seleção e retorno; docs/MAPA_REGIONAL_INTERFACE.md registra revisão visual em 1280×720 |
| Como Jogar | HOW_TO_PLAY_OK em .validation/commit-howto/Godot/app_userdata/tempo_de_pesca/logs/godot.log | Guia e navegação cobertos pelo probe |
| Encerramento | PITUACU_CUTSCENE_OK em .validation/revised-ending/Godot/app_userdata/tempo_de_pesca/logs/godot.log | Percurso coberto pelo teste |
| Créditos | FINAL_CREDITS_PROBE_OK em .validation/cleanup-final-credits/Godot/app_userdata/tempo_de_pesca/logs/godot.log | Estrutura, mídia e retorno exercitados pelo probe |
| Interface/transições | docs/REVISAO_FINAL_INTERFACE_ETAPA_6.md e INTRODUCAO_TRANSICOES_ETAPA_5.md | Registros de testes em 1920×1080/1280×720 e preferências; não reexecutados nesta atualização |
| Windows | docs/EXPORTACAO_WINDOWS.md; windows-export.log, windows-runtime-fixed.log e windows-first-run.log | Exportação e inicialização; primeiro início com LOAD_SOURCE defaults |

Não transformar existência de um script de teste em resultado aprovado. Relatos de aprovação humana anteriores permanecem atribuídos aos respectivos documentos.

## Pacote Windows existente

Diretório local de entrega definido por Cristian: D:\Tempo de Pesca. O pacote atual é TempoDePesca-0.1.0-alpha-windows-x86_64.zip, com isolamento de partidas por exportação, incluído via Git LFS em distributions e com checksum SHA-256 ao lado. A edição de 10/12 segue para revisão nesse caminho na branch da entrega. Atualizar o projeto não atualiza automaticamente o ZIP. Executável e PCK devem permanecer juntos após a extração. Configuração Windows Desktop, x86_64, Compatibility, feature windows_distribution, sem assinatura digital. Preset inclui JSON/CSV e exclui testes, ferramentas, docs e materiais de trabalho.

Progresso e preferências em %APPDATA%/Tempo de Pesca. Atualizar arquivos do jogo preservando essa pasta. Há LEIA-ME, licença e créditos/fontes no pacote. A configuração de versão ainda é alpha; não registrar como 1.0 definitiva.

builds/TempoDePesca-kit-Steam.zip e builds/steam-artwork contêm material para adicionar o jogo à biblioteca pessoal como não Steam. Não é publicação na loja.

## Aceite ainda necessário

Partida humana integral do pacote final no computador de destino; controle físico; leitura em tela; áudio; reprodução completa de vídeos/créditos; salvar/fechar/continuar; atualização preservando progresso. Verificar correspondência do pacote com o estado de código escolhido para entrega. Não houve nova exportação nesta revisão documental.

Avisos históricos de recursos apareceram em alguns percursos mínimos e foram corrigidos em outros: não concluir que existe vazamento universal nem que toda a aplicação está livre deles. A ausência de erro nesta bateria vale para os percursos executados.

## Revisão funcional de 15/11/2026

Na preparação de 64a4b13, sete probes passaram: DiqueWaterSurfaceProbe, ItacimirimOceanSurfaceProbe, PituacuLagoonSurfaceProbe, PituacuTreeWindProbe, GersonShopProbe, FightBalanceProbe e FishFightRandomProbe. Logs locais em .validation/commit-20261115. A verificação da árvore registrou quatro instâncias e dois recursos ainda em uso ao encerrar, apesar do resultado funcional PITUACU_TREE_WIND_OK. Não considerar esse aviso resolvido.

A nova revisão de Itacimirim amplia o probe para verificar transparência da camada de nuvens, herança do céu, pausa, continuidade do ciclo, limites de deslocamento e transições da pesca. Testes sem janela não validam visualmente a composição final ou a renderização dos shaders. Nenhum novo pacote Windows foi gerado nesta preparação.

Reexecução desta preparação: ItacimirimOceanSurfaceProbe passou com ITACIMIRIM_OCEAN_OK, sem erros no log .validation/commit-itacimirim-20261115/ItacimirimOceanSurfaceProbe.log. A auditoria de referências locais verificou 524 ocorrências sem recurso ausente.

## Novo pacote Windows — 15/11/2026, código 5a938df

Exportação Windows x86_64 concluída a partir de uma cópia dos arquivos versionados em 5a938df. Inclui a loja do Gerson, temperamentos de pesca e o novo céu/nuvens de Itacimirim. O executável separado exige TempoDePesca.pck na mesma pasta. Destino solicitado: D:\Tempo de Pesca; pasta jogável TempoDePesca-Windows-20261115 e ZIP TempoDePesca-0.1.0-alpha-windows-x86_64.zip. O mesmo ZIP entregue localmente está incluído neste commit para substituir a versão anterior no GitHub.

Exportação e geração das licenças concluídas sem erro. Inicialização do executável passou, mas seu encerramento automático ainda registrou duas instâncias e um recurso não liberados. O teste do PCK carregou menu e os três mapas, conferiu a camada de nuvens de Itacimirim e terminou com WINDOWS_PACK_VALIDATION_OK, sem erros. Os testes usaram perfil isolado e não alteraram o progresso pessoal. Logs em .validation/windows-refresh-20261115. Não houve partida humana integral ou nova aprovação visual.

Entrega local confirmada: ZIP de 752.762.722 bytes, integridade verificada por leitura completa e varredura sem credenciais detectadas. SHA-256: a58fab663d6d4fb2a60d6743b46a4b89a0392dd234d00757fa62b5ec16c4e4ae. Arquivos copiados para D:\Tempo de Pesca e conferidos por hash. A geração inicial foi local; em seguida, Cristian autorizou a atualização do pacote no GitHub. O envio usa Git LFS e preserva o acesso privado do repositório.

## Referência visual reproduzível — 18/11/2026

Etapa 1 executada sobre o código atual (HEAD e0fab8a mais fixture local), sem nova exportação Windows. Oito capturas: Dique, Itacimirim, Pituaçu e Loja do Gerson (aba Varas), em 1920×1080 e 1280×720. Câmeras, personagens, poses e relógios de ambiente fixados apenas no fixture. Perfis isolados por execução/resolução em .validation/visual-reference; saves pessoais não usados.

Godot 4.7.1, Compatibility/OpenGL/NVIDIA: importação headless, smoke headless nas duas resoluções e duas execuções renderizadas concluídos com saída 0. Comparação confirmou oito PNGs idênticos por SHA-256 e mesmo enquadramento nos manifestos. Inspeção visual realizada nas oito capturas. Alguns encerramentos registraram quatro instâncias e dois recursos ainda em uso; aviso preservado, não corrigido nesta etapa. Igualdade binária confirmada nesta máquina, sem garantia entre GPUs/drivers.

Reprodução e contrato em tests/VisualReference.md; runner tests/RunVisualReference.ps1 e comparação tests/CompareVisualReference.ps1. Baseline local em .validation/visual-reference/baseline, excluída do versionamento. Não valida animação ou gameplay; não foi executado commit nem envio ao GitHub.

## Personagens noturnos — 18/11/2026

Capturas baseline/night nas duas resoluções mantêm câmera e posições; somente Itacimirim mudou, com os outros seis PNGs idênticos. ItacimirimNightProbe passou em headless e OpenGL: oito animações de Arthur e duas de Fábio mantêm o material; primeiro quadro de cada animação com zero diferenças no alfa renderizado. ItacimirimOceanSurfaceProbe headless e três modos de RunAct3 passaram. Avisos de recursos no encerramento persistem; não foram corrigidos. Parâmetros e limitações em Doc - ATO II/Tempo_de_Pesca_ADD_ATO_II_Itacimirim_v1.0.md. Capturas atuais do projeto; nenhuma nova exportação Windows. Aprovação estética pendente.

## Menu e transições locais — 18/11/2026

UIMotionProbe, GersonShopProbe e HowToPlayProbe passaram no Godot 4.7.1 com perfis isolados. Os testes cobriram navegação rápida, reposicionamento do indicador após redimensionar, reabertura de painéis, preferência de movimento reduzido, guia durante a pausa, transações da loja e substituição de um cartão de captura durante a saída do anterior. Menu e Opções foram renderizados e conferidos em capturas de 1280×720 e 1920×1080. O aviso conhecido de recursos ainda em uso apareceu ao encerrar algumas execuções. As verificações não incluíram controle físico nem nova exportação Windows.

## Telas secundárias e mapa — 18/11/2026

WorldMapProbe, UIMotionProbe, GersonShopProbe e HowToPlayProbe passaram durante a revisão. Com renderização em 1280×720 e 1920×1080, a verificação abriu as telas do menu, acionou o seletor de idioma, conferiu o foco seguro na confirmação de Novo Jogo e simulou o ponteiro sobre o marcador, o rótulo e um destino bloqueado. Também conferiu o foco com movimento reduzido. Algumas execuções exibiram o aviso conhecido de recursos em uso ao encerrar. Esta alteração permanece no código local e o pacote Windows distribuído corresponde à versão anterior.

Após o alinhamento do mapa ao menu inicial, WorldMapProbe voltou a passar e as capturas das telas secundárias foram geradas em 1280×720 e 1920×1080. A navegação por foco, o destaque por ponteiro e o movimento reduzido foram exercitados novamente.

O teste de mapa confirmou que o oceano anima durante a pausa e permanece estático com movimento reduzido. A comparação de duas fases em 1280×720 e 1920×1080 confirmou mudança no mar e zero pixels alterados no interior da área protegida, com margem ao redor da borda filtrada da máscara. A maior diferença medida por canal foi de 6 em 255. Esta verificação foi feita no Godot 4.7.1, em Compatibility. Desempenho e exportação Windows ficam para a validação da próxima entrega.

Após o ajuste das cristas, WorldMapProbe passou. Capturas com 1,25 s de diferença entre as fases, em 1280×720 e 1920×1080, tiveram mudanças na água e zero pixels alterados no interior da área protegida pela máscara. A maior diferença por canal foi de 31 em 255.

Após o ajuste inspirado na referência de água estilizada, WorldMapProbe passou e a comparação de fases em 1280×720 e 1920×1080 manteve zero pixels alterados no interior da área protegida. A diferença máxima medida na imagem foi de 35 em 255 por canal.

## Verificação do commit de 18/11/2026

Passaram WorldMapProbe, UIMotionProbe, GersonShopProbe, HowToPlayProbe e ItacimirimNightProbe. RunVisualReference.ps1 passou em modo sem janela nas duas resoluções. A comparação gráfica de fases do oceano foi reexecutada em 720p e 1080p com zero mudanças no interior da área protegida. Alguns percursos ainda registram avisos de recursos em uso ao encerrar. Não houve nova exportação Windows.

## Exportação e publicação Windows — 18/11/2026

Pacote Windows x86_64 0.1.0-alpha gerado a partir do commit 1b97e4d. A pasta jogável TempoDePesca-Windows-20261118 e o ZIP TempoDePesca-0.1.0-alpha-windows-x86_64.zip foram entregues em D:\Tempo de Pesca. O mesmo ZIP foi preparado para publicação no repositório privado, no caminho de distribuição existente.

O executável iniciou em perfil isolado. O teste do PCK abriu o menu e os três cenários e conferiu que a máscara do oceano foi incluída e que a fase da animação avançou. O teste do executável registrou o aviso conhecido de recursos em uso ao encerrar. A verificação não foi uma partida completa.

O ZIP tem 752.823.859 bytes. A leitura integral confirmou a integridade, a varredura não apontou credenciais e os hashes conferiram após a cópia. SHA-256: dc4abbf1387ebfcff7b74b7d773323861763223b62172574b18e72343e52eaf4.

## Partida independente por exportação — 19/11/2026

Cada exportação com a opção Windows Desktop recebe um identificador próprio pelo plugin Windows Save Profile, habilitado no projeto. O pacote inclui esse identificador, e o jogo grava progresso e backup em %APPDATA%/Tempo de Pesca/partidas/<identificador>. Preferências continuam na pasta comum. Uma nova exportação não importa partidas legadas nem de outra exportação. A mesma exportação conserva sua partida entre execuções.

WindowsSaveProfileProbe verificou duas exportações do mesmo código no mesmo perfil isolado: a primeira ignorou um save legado, gravou e retomou seu progresso em outro processo, e a segunda abriu com Novo Jogo e sem Continuar ou Mapas. Os dois executáveis reais também confirmaram a retomada e a partida inicial, respectivamente. O save legado permaneceu intacto. RunAct3 registrou sucesso nos três percursos e o aviso conhecido de encerramento apareceu nas verificações Windows.

A versão corrigida foi entregue localmente em D:\Tempo de Pesca. ZIP de 752.825.984 bytes. SHA-256: 181a39128980c7b948a4a62b9aee80ab433a1a905ba3b17e2bcbf43e5beeaf6a. A integridade e a cópia foram conferidas. O ZIP foi incluído neste commit para substituir o pacote de 11bc191 no repositório privado.

## 19/11/2026 — Loja do Gerson e equipamentos

No código de trabalho, importação com Godot 4.7.1 em modo headless concluída com código 0. GersonShopProbe, BaitHUDProbe, EconomyProbe, RodProgressionProbe, UIIdentityProbe, UIFinalReview, UIMotionProbe e Act3Integration passaram em modo headless com perfis isolados. Foram exercitados catálogo e paginação nos três mapas, compra, troca gratuita, persistência, reversão de transação, HUD, atalhos simulados e ciclos de captura de Carapicu com Camarão e Corre-costa com Sardinha.

Capturas da loja em OpenGL Compatibility foram conferidas em 1280×720 e 1920×1080. O teste confirmou que três itens cabem no catálogo e que o foco permanece navegável nos limites da paginação. O controle Xbox físico não foi exercitado. A validação se refere ao código de trabalho. O pacote Windows distribuído pertence a uma revisão anterior.

## 20/11/2026 — Validação da revisão de pesca e interface

No Godot 4.7.1 em modo headless, EconomyProbe, FightBalanceProbe, RodProgressionProbe, Act3Integration, GersonShopProbe e UIMotionProbe passaram em perfis isolados. A simulação de luta avaliou 150 combinações. A integração percorreu os atos e confirmou capturas com as iscas regionais. Os testes da loja e da interface cobriram compra, equipagem, saudações, expiração e movimento reduzido.

## 20/11/2026 — Exportação Windows da revisão 26c662f

O preset Windows Desktop gerou TempoDePesca.exe e TempoDePesca.pck x86_64 a partir dos arquivos de produção dessa revisão. O executável iniciou em perfil isolado. O PCK carregou os três mapas e abriu a loja em cada um. WindowsSaveProfileProbe confirmou a partida inicial e a retomada em outro processo do mesmo pacote. A primeira execução do probe registrou um recurso em uso no encerramento. A verificação automatizada não inclui uma partida humana integral.

O ZIP de 752.828.490 bytes passou na leitura integral. A pasta jogável e o ZIP foram verificados por hash após a cópia para builds/windows no projeto local. SHA-256: f05fef3aa9dd7223db962ae16246a2efd9bc2d81dba27f60e9a2c8e494437b00. O objeto Git LFS contém o mesmo arquivo, com o ponteiro no caminho de distribuição existente.

Na conferência da entrega em D:\Tempo de Pesca, o ZIP passou pela leitura integral sem indícios de credenciais. Os arquivos extraídos corresponderam aos da pasta jogável validada. Em perfil isolado, o pacote começou do início, retomou o progresso e abriu a loja nos três mapas. O teste dos mapas registrou quatro instâncias e dois recursos ainda em uso ao encerrar.

## 20/11/2026 - Descida da Isca de fundo em Pituaçu

Em Godot 4.7.1 headless, a Isca de fundo passou de duas para cinco capturas de Traíra em seis cenários de descida livre com a espécie isolada. Com a população do mapa ativa, a Isca de fundo e o plug de meia-água capturaram cinco de seis. Nas cinco capturas em comum, a Isca de fundo economizou de 1,2 a 1,5 segundo entre o arremesso e a captura. Em uma rodada com o Tucunaré posicionado próximo ao arremesso, a Isca de fundo repetiu cinco capturas de Traíra e o plug de meia-água não capturou nenhuma. A rodada com comando de afundar repetiu as quatro capturas em seis da Isca de fundo antes do ajuste.

EconomyProbe, RodProgressionProbe, FightBalanceProbe e os três percursos de Act3Integration passaram na bateria RunEquipmentBalance. A comparação usou arremessos com posição inicial controlada e limite de 30 segundos de espera pela fisgada. Os resultados se referem ao código de trabalho e ainda precisam de avaliação em partida manual. O pacote Windows distribuído corresponde à revisão anterior.

Depois da correção do alcance, RunEquipmentBalance passou novamente. Em Pituaçu, Act3Integration conferiu que ponta da linha e terminal chegaram a Y=1492,1, com 7,9 px de folga em relação ao limite do cenário. No arremesso de teste, a descida levou 20,18 s em queda livre e 2,97 s com o comando de afundar. A rodada controlada com a população ativa repetiu cinco capturas de Traíra em seis tentativas. A captura renderizada em OpenGL Compatibility a 1920 × 1080 mostrou a linha junto ao leito e registrou avisos de limpeza de recursos ao encerrar. Essas verificações se referem ao código local.

## 20/11/2026 - Alcance da linha em Itacimirim

Capturas com janela em OpenGL Compatibility a 1920 × 1080 confirmaram que o Plug costeiro passou de Y=1316,8 para Y=1492,1 com o comando de afundar. A imagem final mostrou o conjunto junto ao leito. A execução visual registrou avisos de limpeza de recursos ao encerrar.

No Godot 4.7.1 headless, Act3Integration confirmou a ligação da linha com o terminal e a chegada ao leito em descida livre e com o comando de afundar. No arremesso simulado, a Minhoca chegou a Y=1490,6, em 26,47 s e 3,70 s, respectivamente. O Plug costeiro chegou a Y=1492,1, em 74,00 s e 6,03 s. A Isca de fundo de Pituaçu continuou chegando a Y=1492,1 nos dois modos. RunEquipmentBalance passou. A verificação se refere ao código local.

## 20/11/2026 - Proporções do equipamento de pesca

A medição dos pixels visíveis orientou a escala do anzol, da chumbada, da minhoca, da massa e dos plugs. Capturas em OpenGL Compatibility a 1280 × 720 mostraram minhoca no Dique, Plug costeiro em Itacimirim e massa em Pituaçu. RunEquipmentBalance e BaitHUDProbe passaram no Godot 4.7.1 headless. A integração confirmou o encaixe da linha, o alcance inferior em Itacimirim e Pituaçu e o comprimento comum das varas de margem.

O Act2CameraProbe repetiu em modo headless a leitura de Y=1750 já registrada antes desta revisão. Com janela a 1280 × 720, passou com Y=1580 e registrou avisos de limpeza de recursos ao encerrar. A validação cobre o código local.

## 20/11/2026 - Contato da mordida

RunEquipmentBalance e BiteAudioProbe passaram no Godot 4.7.1 headless. A integração verificou a aproximação e a mordida no Dique com minhoca e plug e conferiu o contato na mordida e durante a luta em Itacimirim e Pituaçu. As verificações incluíram a separação entre a amarração da linha e o ponto de mordida, além da orientação do olhal do plug.

Capturas controladas da fase de mordida em OpenGL Compatibility a 1920 × 1080 mostraram a tilápia na minhoca, o pampo no Plug costeiro e a traíra na Isca de fundo. A validação cobre o código local.

## 20/11/2026 - Linha flexível integrada em Itacimirim

Depois da aprovação do protótipo jogável, a cena normal de Itacimirim recebeu a mecânica. A importação headless e a bateria RunEquipmentBalance passaram no Godot 4.7.1, assim como CastAudioProbe e BiteAudioProbe. A integração conferiu a chegada à superfície, a ligação da linha na troca de pose e capturas nos mapas de margem. Um arremesso controlado na cena normal mediu erro de encaixe de 0 px nas pontas da linha e confirmou a chegada ao fundo e o início do recolhimento. Houve avisos de limpeza de recursos ao encerrar alguns processos. A validação se refere ao código de trabalho.

## 20/11/2026 - Escala dos peixes

RunEquipmentBalance e FishFightRandomProbe passaram em modo headless no Godot 4.7.1. Os testes conferiram a relação entre corpo visível, comprimento e peso nas dez espécies. O mesmo estágio de crescimento do Tucunaré gerou a mesma escala, comprimento e peso no Dique e em Pituaçu. A integração concluiu as capturas dos atos de margem, inclusive as capturas narrativas.

A inspeção visual em OpenGL Compatibility a 1920 × 1080 posicionou exemplares gerados pelas cenas dentro do enquadramento, em suas faixas de profundidade. Foram examinadas as proporções em Itacimirim e Pituaçu. O Act3VisualProbe passou e registrou avisos de limpeza de recursos ao encerrar. A validação cobre o código de trabalho.

## 20/11/2026 — Pacote Windows com a linha flexível

A exportação Windows x86_64 pelo Godot 4.7.1 inclui a linha flexível e a empunhadura de Itacimirim, o ajuste da mordida e as faixas de comprimento por espécie. O executável abriu no Ato I em perfil isolado. O teste do pacote conferiu uma primeira partida com um save legado presente e retomou o progresso desta exportação em outro processo. Os três mapas carregaram e a loja abriu em cada um. Na abertura e no teste da primeira partida, o Godot registrou um recurso ainda em uso ao encerrar. No projeto, RunAct3 passou nos percursos principal, retomada e conclusão.

A pasta jogável TempoDePesca-Windows-20261120-r2 e o ZIP de 752.832.090 bytes foram conferidos após a cópia para D:\Tempo de Pesca. SHA-256 do ZIP de distribuição: 977d3b10284ac0dc2db3044122f37ffacc618756ad0de5333248b620f1a1cb7b.

## 24/11/2026 — Pacote Windows e partida inicial

No mesmo perfil isolado, a versão de 20/11 r2 criou uma partida e a retomou em outro processo. O pacote de 24/11 apresentou Novo Jogo, Ato I e saldo inicial, com Continuar e Mapas ocultos. O executável entregue em D:\Tempo de Pesca também iniciou com os valores iniciais nesse perfil. Em teste separado, a versão de 24/11 retomou seu próprio progresso. O teste do pacote carregou os três mapas e abriu a loja em cada um. Na abertura e no teste da primeira partida, o Godot indicou um recurso ainda em uso ao encerrar.

No projeto, RunAct3 passou nos modos principal, retomada e conclusão. CastAudioProbe passou nos três atos e UIFinalReview passou na gravação e na leitura das preferências. Esta rodada foi automatizada, sem aferição física da vibração. A pasta jogável e as duas cópias do ZIP foram conferidas por hash. A leitura integral do ZIP de 752.837.485 bytes passou sem indícios de credenciais. SHA-256 do pacote: 3e068097c68ee37b130f60fbe48cba1f2d2c8c1f907c01f3f8b34f294162799e.

## 28/11/2026 — Pacote Windows com bolhas subaquáticas e tela cheia

Em um perfil isolado, o pacote de 24/11 gravou uma partida. No mesmo perfil, a exportação de 28/11 apresentou Novo Jogo, Ato I e saldo zero, com Continuar e Mapas ocultos. O novo executável também iniciou com os valores iniciais. Em seguida, a nova versão salvou e retomou sua própria partida em outro processo.

O teste do pacote carregou os três mapas, verificou a emissão de bolhas em pontos do leito e abriu a loja de cada ato. A configuração de tela cheia foi conferida no pacote em modo headless. O teste dos mapas registrou dois recursos ainda em uso ao encerrar. A pasta jogável TempoDePesca-Windows-20261128 e o ZIP de 752.838.744 bytes foram conferidos após a cópia para D:\Tempo de Pesca. SHA-256 do ZIP: a9822c3ab3118060b85855a45b3e885beea3de4890beee1bb2925d678bdd6abc.

## 28/11/2026 — Ensaio de reconstrução do zero

Os fontes da revisão b88e0b1 foram extraídos para uma pasta vazia, incluindo recursos de produção, plugin de perfil Windows e testes. O Godot 4.7.1 importou os recursos sem aproveitar o cache do editor e gerou um novo EXE e PCK usando o template oficial Windows x86_64. O executável iniciou com os valores padrão. No pacote reconstruído, WindowsSaveProfileProbe confirmou a partida nova e a retomada em outro processo. O teste dos mapas abriu a loja nos três atos e verificou os emissores de bolhas e a configuração de tela cheia. Ao encerrar esse teste, o Godot registrou quatro instâncias e dois recursos ainda em uso. No projeto restaurado, Act3Integration passou nos modos principal, retomada e conclusão. A rodada foi automatizada, sem revisão humana de imagem, áudio e controle.

Em um armazenamento LFS vazio, o ZIP original foi recuperado do GitHub. A leitura integral e o SHA-256 coincidiram com a entrega registrada acima. Os arquivos de licença e o LEIA-ME também conferiram. A exportação do ensaio foi usada apenas para validar o procedimento. Ver [[13 - Reconstrução e Salvaguarda]].

Um clone independente da revisão de referência, obtido diretamente do repositório privado, passou pela verificação de integridade dos objetos Git. O pacote LFS foi verificado separadamente. Após o ensaio, o clone, os fontes extraídos, os caches, os perfis de partida, a exportação temporária e os logs foram removidos.

## 29/11/2026 — Interface e folhagem do Dique

O executável iniciou no Ato I em perfil isolado com partida da edição anterior. O teste da nova exportação verificou Novo Jogo, gravação e retomada em outro processo. O pacote abriu a loja nos três mapas. No projeto, UIFlowProbe passou, assim como os percursos principal, retomada e conclusão de RunAct3. O teste de abertura registrou um recurso em uso ao encerrar, e o dos mapas registrou dois. A validação foi automatizada.

A pasta local é TempoDePesca-Windows-20261129. O ZIP tem 752.844.174 bytes e SHA-256 d96dc5f5b1529c49fe86ad081895f62520f59f5913bba6b7cb703b1b64ebc085. A pasta jogável e ambas as cópias do ZIP foram conferidas por hash. A referência Git da edição é windows-2026-11-29.

## 29/11/2026 — Segunda edição: medidores de luta

O pacote de referência é windows-2026-11-29-r2. O executável abriu no Ato I, com saldo inicial, no mesmo perfil de teste onde a primeira edição do dia havia gravado uma partida. A segunda edição salvou e retomou seu próprio progresso em outro processo. A loja abriu nos três mapas. No projeto, UIIdentityProbe verificou a centralização dos medidores, a retirada do painel de fundo e a passagem dos comandos de ponteiro. RunAct3 passou nos modos principal, retomada e conclusão. Os testes foram automatizados. O Godot indicou um recurso em uso ao encerrar a abertura e dois ao encerrar o teste dos mapas.

A pasta jogável local é TempoDePesca-Windows-20261129-r2. A integridade das cópias foi conferida. O ZIP tem 752.845.737 bytes e SHA-256 de7fdd0bbc7c9ce75d1bf5b91ab62b35abfd15861affe828682a7b91f18dbc00.

## 01/12/2026 — Validação das varas nos três mapas

No projeto, RodMapMatrixProbe passou nas 12 combinações de mapa e vara e registrou 2.056 verificações de quadro. RunAct3 passou nos percursos principal, retomada e conclusão. A verificação da empunhadura foi automatizada, em modo headless.

O pacote Windows abriu no Ato I com uma partida de 29/11 r2 presente no perfil isolado e retomou a própria partida em outro processo. A loja abriu nos três mapas. O Godot indicou um recurso em uso ao encerrar o teste de troca de versão e dois ao encerrar o teste dos mapas. A pasta local é TempoDePesca-Windows-20261201. As cópias da entrega foram conferidas por hash. O ZIP tem 752.846.119 bytes e SHA-256 f72d595632ff44328374cf1b7bd023cbb07edface707a7cb2dc0206f9d1ad801. A referência de recuperação é windows-2026-12-01.

## 10/12/2026 — Pacote Windows para revisão

Com uma partida da edição de 01/12 presente em um perfil isolado, o pacote abriu no Ato I. Uma partida salva na nova edição foi retomada em outro processo com saldo de 843 moedas. O teste do pacote carregou os três mapas e abriu suas lojas. O Godot registrou um recurso em uso ao encerrar o teste de troca de edição e dois ao encerrar o teste dos mapas. Estes foram testes automatizados.

A pasta jogável local é TempoDePesca-Windows-20261210. O ZIP de 752.875.135 bytes passou pela leitura integral e pela varredura de credenciais. As cópias locais foram conferidas por hash. SHA-256 do ZIP: 36e34725d15cd3f11253ddef185326510eda4b70ba357cf7705f725d56a99e94.


## 10/12/2026 — Segunda edição Windows

O executável iniciou no Ato I com uma partida da primeira edição de 10/12 no perfil isolado e retomou a própria partida em outro processo com 843 moedas. Os três mapas e lojas abriram. O ZIP passou pela leitura integral e a cópia local foi conferida por SHA-256. A pasta local se chama TempoDePesca-Windows-20261210-r2.

## 14/12/2026 — Revisão local no Godot 4.8 RC1

O projeto já estava importado. O executável usado foi 4.8.rc1.official.7c97c2977. A comparação com a cópia 4.7 confirmou scripts e shaders de produção idênticos, ações de entrada equivalentes após normalizar espaços e os mesmos nomes e quantidades de nós nas 17 cenas. A cena do Dique deixou de declarar duas texturas de repouso sem referência. A verificação de carregamento percorreu 132 recursos em scenes, scripts e shaders sem erro.

Com perfis isolados, 46 testes com nomes terminados em Probe emitiram indicação de sucesso funcional na última execução de cada um. A câmera foi verificada em 1280×720 e 1920×1080 nos três atos. RodMapMatrixProbe percorreu 12 combinações e 2.056 quadros. RunEquipmentBalance passou, incluindo integração, retomada e partida concluída. UIFinalReview passou na gravação e na leitura das preferências em processos separados. O fluxo de Pituaçu abriu e fechou o envelope, retomou a caminhada e voltou ao menu pelos créditos. O envelope exibe uma dedicatória em texto. O vídeo dos créditos é independente.

A inspeção das oito capturas OpenGL na RTX 2080 SUPER cobriu os três mapas em navegação e a loja nas duas resoluções. O teste de animação do título, o da introdução e o dos cardumes de Pituaçu também foram executados com renderização.

Algumas execuções registraram instâncias e recursos em uso ao sair. No teste isolado de créditos, o log detalhado identificou o MP3 do título e instâncias de reprodução. O teste de alternância entre menu e introdução passou com e sem carregamento em segundo plano. Esses resultados não descartam vazamentos durante sessões prolongadas.

Faltam a validação no Godot 4.8 estável, o teste com controle físico e uma partida manual completa. Não houve exportação ou teste de um novo pacote Windows. O ambiente tinha modelos de exportação 4.7.1.

## 14/12/2026 — Entrega Windows para revisão

A branch parte da main em 52c82dc. O projeto importou e foi exportado com o Godot 4.8 RC1 (7c97c2977) e o modelo Windows x86_64 oficial correspondente. A importação reutilizou o cache local. O executável e o PCK foram testados em processos separados com um perfil isolado. O teste gravou uma partida usando o pacote de 10/12 r2, confirmou o Ato I e a ausência de Continue na nova edição e verificou a retomada de uma partida da edição atual com 843 moedas. O executável também registrou o carregamento inicial e a retomada esperados. O Godot reportou recursos em uso ao encerrar ao menos um dos processos de teste. A validação desta edição foi automatizada.

O ZIP passou por leitura integral. A pasta jogável e o ZIP foram conferidos por SHA-256 após a cópia para D:/Tempo de Pesca. Tamanho: 721.440.625 bytes. SHA-256: 90f1901ac1d78044e0f982ca1ab064df34ea8c6e37e9ca1633ecd3f5dc5dd617.

## 21/12/2026 — Entrega Windows para revisão

A edição foi exportada com Godot 4.8 RC1 (7c97c2977) e o modelo oficial Windows x86_64 da mesma versão. A importação na cópia isolada reutilizou o cache de recursos. Com uma partida gravada pelo pacote de 14/12 no perfil de teste, o novo pacote abriu no Ato I e mostrou o menu de partida nova. Em outro processo, o executável retomou a própria partida com as 843 moedas esperadas. Alguns processos registraram um recurso ainda em uso no encerramento.

PituacuCutsceneProbe passou e o vídeo vertical de 432 × 768 reproduziu diretamente do PCK exportado. Os testes foram automatizados. A leitura integral do ZIP passou. A pasta TempoDePesca-Windows-20261221 e o ZIP com sufixo 20261221 foram copiados para D:/Tempo de Pesca e conferidos por hash. O ZIP tem 735.991.921 bytes e SHA-256 9b65b21dead9cc1ce2baaee63aaa8cc10220787e3f3d208c1e21bfeaa541bd25.
