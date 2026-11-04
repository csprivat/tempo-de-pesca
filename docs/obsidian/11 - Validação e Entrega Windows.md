---
atualizado: 2026-11-04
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

builds/TempoDePesca-0.1.0-alpha-windows-x86_64.zip; executável e PCK em builds/windows. Ambos precisam permanecer juntos. Configuração Windows Desktop, x86_64, Compatibility, feature windows_distribution, sem assinatura digital. Preset inclui JSON/CSV e exclui testes, ferramentas, docs e materiais de trabalho.

Progresso e preferências em %APPDATA%/Tempo de Pesca. Atualizar arquivos do jogo preservando essa pasta. Há LEIA-ME, licença e créditos/fontes no pacote. A configuração de versão ainda é alpha; não registrar como 1.0 definitiva.

builds/TempoDePesca-kit-Steam.zip e builds/steam-artwork contêm material para adicionar o jogo à biblioteca pessoal como não Steam. Não é publicação na loja.

## Aceite ainda necessário

Partida humana integral do pacote final no computador de destino; controle físico; leitura em tela; áudio; reprodução completa de vídeos/créditos; salvar/fechar/continuar; atualização preservando progresso. Verificar correspondência do pacote com o estado de código escolhido para entrega. Não houve nova exportação nesta revisão documental.

Avisos históricos de recursos apareceram em alguns percursos mínimos e foram corrigidos em outros: não concluir que existe vazamento universal nem que toda a aplicação está livre deles. A ausência de erro nesta bateria vale para os percursos executados.
