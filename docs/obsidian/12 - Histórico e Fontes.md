---
atualizado: 2026-11-19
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

## Revisão contínua por commit — decisão de 15/11/2026

Por solicitação de Cristian, cada commit deve ser precedido de revisão e atualização da documentação em docs/obsidian. Registrar comportamento final, mudanças relevantes, evidências efetivamente executadas e limitações; incluir as notas no mesmo commit. A regra operacional está em AGENTS.md na raiz. As cópias em Histórico documental permanecem como registros históricos, sem reescrita a cada revisão.

Marcos posteriores à consolidação de 04/11:

- e1aa1cc: apresentação ilustrada dentro do repositório privado, preservando a surpresa do presente; não é GitHub Pages público.
- c0c2232: melhorias de contato com a água, sombras e ambiente de Pituaçu.
- f692429: atualização do pacote Windows via Git LFS, baseada em c0c2232.
- 64a4b13: movimento da água nos três mapas, folhagem de Pituaçu, loja do Gerson e temperamento dos peixes.
- Preparação de 15/11/2026: céu e nuvens separados em Itacimirim, deriva das nuvens, máscara das rochas e ajuste do mar à resolução do panorama; documentação alinhada ao estado atual.

## Entrega Windows atualizada — 15/11/2026

Pacote gerado com código de 5a938df, entregue em D:\Tempo de Pesca e incluído neste commit em distributions via Git LFS, por solicitação de Cristian. A atualização contém o mesmo ZIP local validado (752.762.722 bytes), checksum e registro dos testes em [[11 - Validação e Entrega Windows]]. Mantidos os avisos conhecidos de encerramento e a pendência de partida humana integral. Nenhuma arte experimental ou cache integra a entrega.

## 18/11/2026 — Referência visual

Criado fixture reproduzível dos três mapas e da loja nas duas resoluções, com perfis isolados. Oito imagens idênticas entre duas execuções; parâmetros, evidências e limitações registrados em [[11 - Validação e Entrega Windows]] e tests/VisualReference.md. Apenas instrumentação de teste e documentação; nenhuma alteração em produção, nova exportação ou commit nesta etapa.

## 18/11/2026 — Personagens na noite de Itacimirim

Shader local de exposição, saturação e sombras frias em Arthur e Fábio; sombras de contato ajustadas. Comparação nas duas resoluções, alfa renderizado e regressões técnicas registrados nas notas do ATO II e de validação. Sem commit, publicação ou novo pacote Windows; aguardando avaliação visual.

## Menu e transições — 18/11/2026

O menu inicial recebeu uma lista de comandos sobre a água, com gradiente de contraste e foco em terracota. A logo e os ícones foram preservados. Cristian orientou manter a tela inicial sem os locais do jogo. A composição continua usando o enquadramento de água existente. Transitions.dev serviu de referência para o ritmo das interações, implementadas com os recursos do Godot. Ver [[06 - UI-UX]] e [[11 - Validação e Entrega Windows]].

### Telas secundárias e mapa

A paleta do menu inicial foi estendida às telas secundárias. Cristian pediu que o mapa seguisse diretamente a aparência do menu inicial. O botão Voltar passou a reutilizar o estilo dos comandos da abertura, e títulos e textos do mapa adotaram a mesma fonte. Os destinos do mapa agora reagem ao ponteiro e ao foco com destaque e movimento curto, inspirado em Learn more hover da biblioteca Transitions.dev e implementado com Tween nativo. Os estados de progresso, a ilustração e os símbolos foram preservados. Ver [[06 - UI-UX]] e [[11 - Validação e Entrega Windows]].

A referência visual do botão Voltar em Opções passou a definir o acabamento dos botões do mapa, com texto centralizado e contorno terracota completo no foco.

A tela compartilhada de Mapas recebeu ondulações suaves de luminosidade no oceano, com máscara da arte v3 e suporte a movimento reduzido. Ver [[06 - UI-UX]] e [[11 - Validação e Entrega Windows]].

Em resposta à baixa visibilidade do efeito no mapa, as ondas receberam cristas com mais contraste e filetes suaves de espuma.

A referência [Creating a Stylized 3D Water Shader](https://gameidea.org/2026/02/01/creating-a-stylized-3d-water-shader/) orientou a revisão da ondulação e da espuma do mapa. O projeto usa uma implementação própria em 2D.

### Consolidação das melhorias de 18/11/2026

O commit reúne a iluminação noturna de Itacimirim, o contato dos pedalinhos com a lagoa de Pituaçu, o tratamento visual da loja e a interface revisada. Menu inicial e pausa acessam a mesma tela de mapa. A animação do oceano com espuma foi aprovada por Cristian. Na data deste commit de código, o pacote Windows distribuído ainda se baseava em 5a938df.

### Pacote Windows com as melhorias de 18/11/2026

O ZIP baseado em 1b97e4d substitui o pacote anterior no link de distribuição do repositório privado via Git LFS. O executável e os recursos foram conferidos e o checksum acompanha a entrega. Ver [[11 - Validação e Entrega Windows]].

### Partida limpa em cada exportação Windows — 19/11/2026

O jogador passou a iniciar uma partida do zero ao abrir uma nova exportação Windows mesmo quando há progresso salvo de outra versão no computador. O progresso é isolado por exportação e continua disponível ao reabrir a mesma versão. A correção foi validada com duas exportações. A entrega local de 19/11/2026 também substitui o ZIP de distribuição no GitHub, no mesmo endereço. Ver [[11 - Validação e Entrega Windows]].
