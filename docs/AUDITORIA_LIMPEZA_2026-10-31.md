# Auditoria de arquivos — 31/10/2026

## Remoção posterior autorizada pelo usuário

Após informar que fez um backup do projeto, o usuário autorizou executar a remoção. Foram removidos 1.663 arquivos, totalizando 1.061.946.979 bytes: 790.350.082 bytes de cache antigo e 271.596.897 bytes de material de revisão/validação e assets. A parcela de assets soma 84.882.184 bytes em 147 arquivos, incluindo configurações de importação. O cache será recriado pela reimportação, portanto a redução permanente não é de 1,06 GB.

A lista exata está em `REMOCAO_EXECUTADA_2026-10-31.csv`. Foram preservados 73 assets candidatos que possuem menções em testes ou ferramentas, registrados em `ASSETS_PRESERVADOS_MANUTENCAO_2026-10-31.csv`, além dos marcadores `.gdignore`. Código, cenas, configurações de exportação, créditos, documentação e ferramentas foram preservados. Caminhos absolutos e ausência de links de redirecionamento foram verificados antes da exclusão. Não havia processo Godot detectado antes da limpeza.

A verificação estática após a remoção conferiu 437 referências de recursos e não encontrou arquivo ausente. A reimportação e as verificações de execução são registradas separadamente. As seções abaixo descrevem a auditoria anterior à autorização, não o estado posterior à remoção.

### Verificação após a limpeza

- Godot 4.7.1: reimportação completa terminou com código 0 e sem ERROR/Failed no log final `VERIFICACAO_IMPORTACAO_2026-10-31.log`. A tentativa inicial teve problemas de acesso às configurações locais do editor e foi interrompida; a repetição autorizada concluiu corretamente.
- `tests/RunAct3.ps1`: passou nos três processos (principal, retomada e conclusão), com `ACT3_INTEGRATION_OK`. Inclui capturas das três espécies de Pituaçu e quatro de Itacimirim, recompensa narrativa, progressão e salvamento; não equivale a uma partida manual completa no Dique.
- `ResourceLifecycleProbe.tscn --threaded`: atingiu `RESOURCE_LIFECYCLE_OK threaded=true`, após alternar abertura e introdução. No encerramento, reportou duas instâncias ObjectDB e um recurso ainda em uso. O teste não é considerado totalmente limpo; não foi investigado se esse aviso já existia antes da remoção.
- Referências de produção verificadas novamente após a reimportação: 437, sem arquivo ausente.
- `.validation` e `.godot` foram parcialmente recriadas pelos testes e pela reimportação. Os perfis de verificação são isolados; nenhum save pessoal foi apagado.
- Não foi feita exportação nem inspeção visual/auditiva de uma partida inteira. Código e regras do jogo não foram modificados.

Nenhum arquivo existente foi apagado, movido ou alterado. Foram criados somente os inventários e o script de auditoria em `.validation`. Este levantamento substitui as medidas antigas do relatório de 22/10 para avaliar o estado atual; não representa autorização de exclusão.

## Resultado dos assets

Inventário individual: `AUDITORIA_ASSETS_2026-10-31.csv`, separado por ponto e vírgula, UTF-8. Cada linha contém caminho, tamanho, classificação, arquivos que referenciam o asset e números de linha das referências.

Foram inspecionados 991 arquivos de assets e 626 arquivos textuais de produção (código, cenas, recursos, dados, configurações de importação e identificadores). A busca considera caminhos `res://` e identificadores UID de cenas, recursos e scripts. Referências internas de recursos também contam como motivo para preservar: uma imagem usada por uma animação não precisa aparecer diretamente num script.

| Classificação | Arquivos | Bytes |
| --- | ---: | ---: |
| Referenciados: manter | 347 | 679.157.012 |
| Configurações de importação desses recursos: manter | 322 | 315.388 |
| Documentação e origem: manter | 33 | 169.271 |
| Sem referência encontrada: revisar | 159 | 151.354.284 |
| Importações associadas a assets sem referência | 130 | 133.912 |

Os 159 arquivos sem referência incluem marcadores `.gdignore`. Estes não são imagens descartáveis: mantêm pastas de trabalho fora da importação. Não removê-los isoladamente. Outros candidatos incluem quadros individuais anteriores à montagem de folhas de animação, imagens antigas de abertura, prévias de composição e variantes de cenário.

Exemplos sem referência encontrada: `assets/shared/ui/brand/tempo_de_pesca_logo_v1.png`, as quatro imagens soltas `intro_01_a_lembranca_v1.png`, `intro_01_dique_tororo_v2.png`, `intro_01_preparativos_v3.png` e `intro_02_arthur_jornada_v1.png`, em `assets/shared/ui/intro/`, e prévias em `assets/acts/act_2/cutscenes/mare_mansa_v2/previews/`. A logo v2 e as duas animações atuais da introdução possuem referências e devem permanecer.

Não excluir pastas por conterem v1, frames ou reference no nome. Há dependências preservadas dentro de conjuntos antigos. A classificação é por arquivo; uma pasta pode misturar originais de trabalho e recursos referenciados. Mesmo uma referência oriunda de recurso possivelmente antigo foi tratada conservadoramente como motivo para manter.

## Carregamentos indiretos

Foram revisados os pontos de carregamento em scripts. Os caminhos dos peixes vêm de `assets/data/fish.json`; as populações vêm de arquivos JSON selecionados nas cenas; mapas e equipamentos vêm de registros do código; as imagens da interface vêm de caminhos cadastrados. Não foi encontrada varredura genérica de diretórios de assets nem caminho `res://` formatado com `%` ou `{` nos textos examinados. Os arquivos de salvamento usam caminhos próprios e não constituem assets descartáveis.

Não foram encontradas referências literais a recursos ausentes no conjunto examinado. Isso não é uma execução integral do jogo nem comprovação de que todo recurso esteja alcançável desde a tela inicial.

## Outros arquivos

Inventário: `AUDITORIA_ARQUIVOS_2026-10-31.csv`. Medidas do levantamento inicial, anteriores à geração dos próprios relatórios:

- `art_review/`: 97 arquivos, aproximadamente 44,75 MB decimais. Material de revisão, sem carregamento encontrado no jogo; pode conter fontes necessárias para refazer artes. Recomenda-se arquivar.
- `.validation/`: 381 arquivos, aproximadamente 141,96 MB decimais. Capturas, logs e perfis isolados de testes. Os novos resultados desta auditoria acrescentam alguns arquivos. Recomenda-se examinar e arquivar fontes de trabalho antes de limpar.
- `.godot/`: 1.036 arquivos, aproximadamente 790,35 MB decimais. Cache e estado local do editor. Remoção exige editor/jogo fechados e reimportação posterior; não é recomendação de limpeza imediata e o espaço será parcialmente recriado.
- `tests/`, `tools/`, `docs/` e `.vscode/`: aproximadamente 0,62 MB antes dos novos relatórios. Sem carregamento de produção encontrado; preservar para manutenção, testes e histórico.
- `.git/` está vazia neste ambiente; o comando de status não reconheceu um repositório Git utilizável. Não há base para presumir que os candidatos possam ser recuperados de um histórico local.

Preservar créditos e licenças, `project.godot`, `export_presets.cfg`, traduções, ícone, scripts, cenas, shaders e os arquivos auxiliares `.uid` e `.import` dos recursos mantidos. Os presets usam `all_resources` e não têm exclusões configuradas: recursos reconhecidos pelo Godot que não participam da partida ainda podem aumentar o pacote exportado. Não foi medido o conteúdo de um executável exportado nesta auditoria.

## Limite da recomendação

Nenhum dos 159 assets sem referência recebeu aprovação definitiva para apagar. A evidência atual é ausência de referência estática no jogo, não garantia de ausência de impacto em autoria, ferramentas, testes ou exportação. Para certificar uma lista final, é necessário validar uma cópia isolada sem esses candidatos, reimportar, exportar e conferir abertura, introdução, três mapas, personagens, peixes, menus, cutscene, áudio e retomada de salvamento. Essa etapa não foi executada, e os arquivos originais continuam intactos.
