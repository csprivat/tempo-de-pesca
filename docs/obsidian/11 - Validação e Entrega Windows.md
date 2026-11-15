---
atualizado: 2026-11-15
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

Diretório local de entrega definido por Cristian: D:\Tempo de Pesca. O pacote atual é TempoDePesca-0.1.0-alpha-windows-x86_64.zip, gerado a partir de 5a938df e incluído via Git LFS em distributions neste commit, com checksum SHA-256 ao lado. Substitui o pacote de f692429, que usava código de c0c2232. Atualizar o projeto não atualiza automaticamente o ZIP. Executável e PCK devem permanecer juntos após a extração. Configuração Windows Desktop, x86_64, Compatibility, feature windows_distribution, sem assinatura digital. Preset inclui JSON/CSV e exclui testes, ferramentas, docs e materiais de trabalho.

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
