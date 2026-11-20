---
atualizado: 2026-11-20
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

Diretório local de entrega definido por Cristian: D:\Tempo de Pesca. O pacote atual é TempoDePesca-0.1.0-alpha-windows-x86_64.zip, com isolamento de partidas por exportação, incluído via Git LFS em distributions e com checksum SHA-256 ao lado. Substitui o ZIP de 18/11/2026 no mesmo caminho de download. Atualizar o projeto não atualiza automaticamente o ZIP. Executável e PCK devem permanecer juntos após a extração. Configuração Windows Desktop, x86_64, Compatibility, feature windows_distribution, sem assinatura digital. Preset inclui JSON/CSV e exclui testes, ferramentas, docs e materiais de trabalho.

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
