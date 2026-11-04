---
atualizado: 2026-11-04
projeto: Tempo de Pesca
status: documentação consolidada
---

# Arquitetura técnica atual

## Base

Godot 4.7.1, GDScript, renderizador GL Compatibility. Viewport-base 1920×1080, canvas_items e aspecto expand. Código em D:/Tempo de Pesca/Dev/tempo-de-pesca. project.godot é a configuração vigente.

## Organização

- assets/acts/act_1, act_2 e act_3: personagens, peixes, cenários e cenas narrativas por ato.
- assets/shared: identidade, fontes, interface, mapa regional e memórias dos créditos.
- assets/audio: músicas, ambientes, efeitos e CREDITS.md.
- assets/data: fish.json e populações de Itacimirim/Pituaçu.
- scenes, scripts, shaders e translations: execução do jogo.
- docs, tests e tools: decisões, testes e manutenção; excluídos da exportação Windows.
- .godot e .validation: cache e verificações regeneráveis; não são conteúdo da entrega.

## Autoloads

| Serviço | Responsabilidade |
|---|---|
| GameState | Progresso, moedas, capturas, iscas, varas, mapa e narrativas pendentes |
| SaveManager | Validação, migração e gravação recuperável do progresso |
| AudioManager | Reprodução, barramentos e volumes persistentes |
| FishData | Registro e preço das espécies |
| Localization | Leitura do CSV e preferência de idioma |
| SceneTransition | Cobertura visual, carga e recuperação de falhas de troca |

## Núcleo e consumidores

FishingSpot controla o Dique. ArthurFishingFoundation e ShoreFishingEncounter atendem à pesca terrestre; ItacimirimEnvironment e PituacuEnvironment fornecem conteúdo e progressão locais. Os componentes FishingCastModel, FishingLineSimulation, FishingRetrieveModel, FishingWaitBaitMotionModel, FishingHookRules, FishingFightRules, FishingFightMotionModel, FishBiteCandidateSelector, FishPopulationLifecycle e FishingCatchTransaction concentram regras reutilizáveis. FishAI fornece apresentação e comportamento por espécime.

SharedRuntimeUI, EquipmentPanel, FishingFightHUD, CaptureCard e UISkin fornecem interface comum. A loja é um painel compartilhado, não uma cena Shop.tscn independente. MapRegistry registra três mapas; MapSelectionPanel apresenta os destinos no mapa regional.

## Fluxo e transições

Main → Novo jogo → Intro → Dique. Continuar e seleção de mapas usam o destino válido do estado salvo. Itacimirim contém a cutscene Maré Mansa. Pituaçu encadeia comemoração → PituacuCutscene → FinalCredits → Main.

SceneTransition usa Thread dedicado para carregar o recurso; instanciação e troca ficam no fluxo principal. OK ao solicitar a troca significa pedido aceito, não conclusão. A boia aparece apenas se o carregamento continuar pendente; não existe atraso mínimo artificial.

## Persistência

Schema atual 2, com leitura/migração do schema 1. Arquivos user://act_1_save.json, act_1_save.tmp e act_1_save.backup.json. A gravação valida temporário, preserva backup, promove e verifica o arquivo ativo. A leitura tenta ativo e depois backup. O nome act_1_save é legado: o conteúdo inclui vários atos.

Progresso inclui inventário com catch_id, descobertas/recordes, moedas, iscas, varas, mapa, atos e narrativas pendentes. Estados transitórios de luta não são uma retomada no meio da captura. preferences.cfg guarda idioma e volumes separadamente; novo jogo preserva preferências.

A feature windows_distribution usa %APPDATA%/Tempo de Pesca na entrega. O editor usa seu perfil normal; testes usam perfis isolados. Localization lê translations/translations.csv diretamente e cria traduções em runtime; não presumir importação CSV → .translation.
