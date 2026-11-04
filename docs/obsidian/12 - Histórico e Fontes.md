---
atualizado: 2026-11-04
projeto: Tempo de Pesca
status: documentação consolidada
---

# Histórico, fontes e decisões

## Cronologia consolidada

| Período | Marco e evidência |
|---|---|
| Julho/2026 | Pré-projeto e experimentos de composição; notas anteriores preservadas |
| Agosto/2026 | GDD pós-ATO I e ADD de Itacimirim; contratos detalhados de pesca e persistência |
| Setembro/2026 | Desenvolvimento de Pituaçu, diferenciação de composição, personagens, espécies e NPC; docs/ATO_III_DESENVOLVIMENTO.md |
| Outubro/2026 | Interface compartilhada, transições, preferências, áudio, economia e varas; documentos específicos em docs |
| 31/10/2026 | Auditoria/limpeza e marco inicial do histórico Git atual; relatórios descrevem estados anteriores e posteriores distintos |
| 02/11/2026 | Ambientes subaquáticos e dinâmica da pesca; commit 2a8d209 |
| 03/11/2026 | Encerramento de Pituaçu, Childhood, licença, créditos pessoais e retorno ao menu; commits 970f047, f15189c, c609530, 2008264 e e6b98c7 |
| 04/11/2026 | Mapa regional, Como Jogar, fisgada no controle, arte v3 e rosa dos ventos; commits 8eb68c8 e 05dc197 |
| 04/11/2026, nesta conversa | Bateria de economia/equipamentos/integração aprovada; avaliação de melhorias; ports de Switch Lite/Xbox One X cancelados; atualização do Obsidian |

## Precedência e rastreabilidade

Decisões explícitas mais recentes de Cristian determinam escopo. Código/cenas/dados atuais determinam configuração concreta. Testes e logs identificam o que foi exercitado. Aprovações humanas só são atribuídas onde há registro. Documentos antigos são evidência histórica e podem conter especificações substituídas.

Fontes locais consultadas: README.md, LICENSE.md, project.godot, export_presets.cfg; GameState, SaveManager, FishData, Localization, UISkin, HowToPlay, MapRegistry, FishingFightRules e consumidores, ItacimirimEnvironment, PituacuEnvironment, PituacuCutscene e FinalCredits; cenas e dados de população; docs/ECONOMIA.md, BALANCEAMENTO_BRIGA.md, ATO_III_DESENVOLVIMENTO.md, PLANO_SOUND_DESIGN.md, revisões de interface, MAPA_REGIONAL_INTERFACE.md, EXPORTACAO_WINDOWS.md; assets/audio/CREDITS.md; logs referenciados em [[11 - Validação e Entrega Windows]].

## Divergências que esta revisão corrige ou expõe

- MVP de um ato → três atos funcionais.
- Seis espécies previstas no Dique → quatro ativas: tilápia, carpa, tambaqui, tucunaré.
- Controle e áudio futuros → implementados, sem certificar toda a experiência física/auditiva.
- Iscas consumíveis/upgrade de anzol/alcance → não descrevem a loja atual.
- save.json → act_1_save.json com schema 2 e recuperação.
- assets/art como estrutura principal → assets/acts e assets/shared.
- CSV convertido automaticamente → leitura direta por Localization.
- Estamina monotônica universal → recuperação limitada nos atos de margem antes da exaustão.
- Cadência fixa universal → comportamento variável por captura no código atual.
- Arte de Pituaçu adiada → arte e personagens integrados.
- Git ausente em relatórios antigos → repositório atual utilizável, com histórico de 31/10 a 04/11.
- Idades dos documentos de agosto → substituídas pelas do jogo atual por decisão de Cristian: oito no início e doze em Pituaçu; Itacimirim preserva a idade corrente.
- PT/EN → sistema disponível, cobertura textual ainda incompleta no encerramento.
- Próxima fase liberada → não há quarto mapa implementado.

## Preservação

Antes de gravar, a revisão cria cópia byte a byte das 18 notas originais em Histórico documental/Antes da atualização de 2026-11-04, preservando subpastas. Um manifesto registra hashes e a lista de arquivos atualizados. Os documentos técnicos antigos dos atos I/II permanecem acessíveis com aviso de alcance e atualização de estado. Seu conteúdo não deve prevalecer sobre os deltas atuais.
