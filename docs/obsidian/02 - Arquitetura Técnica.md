---
atualizado: 2026-12-10
projeto: Tempo de Pesca
status: documentação consolidada
---

# Arquitetura técnica atual

## Base

Godot 4.7.1, GDScript, renderizador GL Compatibility. Viewport-base 1920×1080, canvas_items e aspecto expand. O caminho de instalação é livre. Para restaurar o projeto, siga [[13 - Reconstrução e Salvaguarda]]. project.godot é a configuração vigente.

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
| FishingHaptics | Vibração ajustável do controle durante a pesca |
| FishData | Registro e preço das espécies |
| Localization | Leitura do CSV e preferência de idioma |
| SceneTransition | Cobertura visual, carga e recuperação de falhas de troca |

## Núcleo e consumidores

FishingSpot controla o Dique. ArthurFishingFoundation e ShoreFishingEncounter atendem à pesca terrestre; ItacimirimEnvironment e PituacuEnvironment fornecem conteúdo e progressão locais. Os componentes FishingCastModel, FishingLineSimulation, FishingRetrieveModel, FishingWaitBaitMotionModel, FishingHookRules, FishingFightRules, FishingFightMotionModel, FishBiteCandidateSelector, FishPopulationLifecycle e FishingCatchTransaction concentram regras reutilizáveis. FishAI fornece apresentação e comportamento por espécime.

SharedRuntimeUI, GersonShopView, FishingFightHUD, CaptureCard e UISkin fornecem interface comum. A loja é um painel compartilhado, não uma cena Shop.tscn independente. MapRegistry registra três mapas; MapSelectionPanel apresenta os destinos no mapa regional.

## Fluxo e transições

Main → Novo jogo → Intro → Dique. Continuar e seleção de mapas usam o destino válido do estado salvo. Itacimirim contém a cutscene Maré Mansa. Pituaçu encadeia comemoração → PituacuCutscene → FinalCredits → Main.

SceneTransition usa Thread dedicado para carregar o recurso; instanciação e troca ficam no fluxo principal. OK ao solicitar a troca significa pedido aceito, não conclusão. A boia aparece apenas se o carregamento continuar pendente; não existe atraso mínimo artificial.

## Persistência

Schema atual 2, com leitura/migração do schema 1. No editor, o arquivo principal é user://act_1_save.json, acompanhado de temporário e backup. No pacote Windows esses arquivos ficam no perfil da exportação. A gravação valida temporário, preserva backup, promove e verifica o arquivo ativo. A leitura tenta ativo e depois backup. O nome act_1_save é legado: o conteúdo inclui vários atos.

Progresso inclui inventário com catch_id, descobertas/recordes, moedas, iscas, varas, mapa, atos e narrativas pendentes. Estados transitórios de luta não são uma retomada no meio da captura. preferences.cfg guarda idioma e volumes separadamente; novo jogo preserva preferências.

O plugin windows_save_profile inclui um identificador novo em cada exportação Windows Desktop. SaveManager usa %APPDATA%/Tempo de Pesca/partidas/<identificador> para o progresso dessa edição. As preferências ficam em preferences.cfg na pasta comum. O editor usa seu perfil normal; testes usam perfis isolados. Localization lê translations/translations.csv diretamente e cria traduções em runtime; não presumir importação CSV → .translation.

DisplayPreferences lê e grava a preferência de tela em user://preferences.cfg. OptionsPanel é compartilhado pelo menu principal e pela pausa. FishInventoryView apresenta as descobertas de espécies.
