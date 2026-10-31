# Análise de espaço e candidatos à limpeza

Data: 22/10/2026. Levantamento inicial somente de leitura; limpeza posteriormente autorizada e executada conforme registro abaixo. Medição por soma dos tamanhos dos arquivos, sem contabilizar o espaço adicional de alocação do sistema de arquivos. MB e GB decimais.

## Limpeza executada após autorização

O usuário autorizou a remoção dos candidatos listados. Foram removidos `.godot/`, `art_review/`, `.validation/`, `assets/shared/ui/backgrounds/title_water_frames_v2/`, `assets/shared/ui/backgrounds/title_water_animated_v1/` e `tools/__pycache__/`. Não foi criado arquivo de backup nesta execução. Fontes de trabalho e amostras contidas nesses diretórios também foram removidas; as cópias usadas pelo jogo permanecem em `assets`.

Total removido: **1.253.654.042 bytes, aproximadamente 1,25 GB**. Medição após a remoção e antes deste acréscimo ao relatório: **505.308.699 bytes, aproximadamente 505 MB**, em 930 arquivos. Os seis caminhos foram resolvidos e conferidos dentro da raiz do projeto, sem links de redirecionamento, antes da exclusão. Não havia processo Godot encontrado no momento da limpeza.

Verificação final: 278 caminhos de recursos em scripts, cenas e recursos de produção conferidos, sem referência de arquivo ausente encontrada; cena principal por UID resolvida para `scenes/Main.tscn`. Recursos ativos da abertura, áudios, créditos, scripts, cenas, testes, ferramentas e documentação preservados. Não houve alteração de código ou regras do jogo.

O jogo e o editor não foram executados após a limpeza para não recriar o cache imediatamente. A próxima abertura no editor fará a reimportação; o tamanho da pasta voltará a crescer conforme descrito na estimativa original abaixo. A verificação de referências é estática e não substitui executar a gameplay.

## Diagnóstico

O diretório tinha **1.758.953.436 bytes: 1,76 GB, ou aproximadamente 1,64 GiB**, distribuídos em 2.666 arquivos, antes da criação deste relatório.

| Pasta | Tamanho | Observação |
| --- | ---: | --- |
| `.godot` | 660,27 MB | Cache e dados locais do editor; a maior parcela é recriada pelo Godot |
| `assets` | 549,01 MB | Contém recursos usados pelo jogo; não remover em bloco |
| `art_review` | 347,40 MB | Materiais de comparação, fontes e versões de trabalho |
| `.validation` | 201,26 MB | Capturas, logs, perfis de teste isolados e fontes baixadas |
| `scripts` | 0,39 MB | Código do jogo; preservar |
| `docs` | 0,23 MB | Documentação, decisões e rastreabilidade; preservar |
| `tools` | 0,14 MB | Ferramentas de preparação de recursos; ganho mínimo ao remover |
| `tests` | 0,13 MB | Testes automatizados; ganho mínimo ao remover |
| `scenes` | 0,08 MB | Cenas do jogo; preservar |

## Candidatos à remoção da pasta do projeto

As linhas abaixo não se sobrepõem. Os detalhes das subseções são partes dessas mesmas pastas e não devem ser somados novamente.

| Caminho | Tamanho | Recomendação e consequência |
| --- | ---: | --- |
| `.godot/` | 660,27 MB | Pode ser regenerada. Fechar o jogo/editor antes de remover e reabrir pelo editor para reimportar. Preferências locais de edição dentro dessa pasta também podem ser perdidas. O cache voltará a ocupar espaço; não é economia inteiramente permanente. |
| `art_review/` | 347,40 MB | Pode sair do projeto sem participação direta na gameplay encontrada. Arquivar antes: há artes de origem, versões rejeitadas, MP4 e áudios necessários para refazer preparações. Algumas ferramentas e manifestos de autoria registram esses caminhos. |
| `.validation/` | 201,26 MB | Resultados de testes e perfis isolados podem ser apagados. Arquivar primeiro os subdiretórios de fontes de áudio e outros originais de trabalho. Os testes recriam logs e perfis quando executados novamente. |
| `assets/shared/ui/backgrounds/title_water_frames_v2/` | 44,15 MB | Versão anterior do fundo animado. Sem referência de produção encontrada fora de suas próprias referências internas. A versão ativa é a v3. Remover o conjunto completo, inclusive arquivos `.import`, se essa versão anterior não for mais desejada. |
| `assets/shared/ui/backgrounds/title_water_animated_v1/` | 0,53 MB | Primeira versão experimental do fundo. Sem referência de produção encontrada; pode ser removida como conjunto se não houver interesse no histórico visual. |
| `tools/__pycache__/` | 0,04 MB | Cache Python de dois arquivos, regenerável. |

### Material mais volumoso de revisão

| Caminho | Tamanho | Conteúdo |
| --- | ---: | --- |
| `art_review/ui/` | 193,48 MB | Prévias, SVGs e capturas de versões de interface |
| `art_review/audio/` | 115,67 MB | Amostras para audição e fontes de áudio |
| `art_review/arthur/` | 34,01 MB | Comparações e fontes de personagens/animações |
| `art_review/act1-shore/` | 4,24 MB | Material de revisão da margem do ato I |

O maior arquivo isolado é `art_review/audio/shore_ambience/sources/park_ambience_birds.wav`, **86,19 MB**. É a opção de aves rejeitada para Pituaçu; não integra o ambiente escolhido. Também são candidatos as prévias `pituacu_birds_preview.ogg`, `pituacu_water_preview.ogg`, `pituacu_wind_preview.ogg`, `pituacu_combined_preview.ogg`, `itacimirim_ocean_preview.ogg`, os recortes de comparação de Fisheefects e as sequências de passos na pasta `art_review/audio`. Os efeitos utilizados pelo jogo têm cópias próprias em `assets/audio`.

Outros exemplos de arquivos de trabalho:

- `art_review/ui/title_upscale_v1/title_water_upscale_3x.mp4`: 13,80 MB. Pode sair do projeto, mas arquivar se for necessário refazer os atlas da abertura atual.
- `art_review/audio/shore_ambience/sources/vistula_short.mp3`: 12,00 MB. Fonte da mistura final de Pituaçu; arquivar para permitir alterações futuras.
- `art_review/audio/shore_ambience/sources/calm_ocean_waves_hq_preview.mp3`: fonte da gravação integrada em Itacimirim; arquivar para futuras edições.
- `art_review/ui/stage2_v1/`: 55,34 MB de protótipos, incluindo SVGs grandes. Não é a interface carregada pelos scripts atuais.

### Resultados de validação

Os maiores conjuntos são `.validation/ui_identity/` (31,16 MB), `ui_results/` (30,41 MB), `ui_flow/` (25,19 MB), `final_review/` (23,29 MB), `act3/` (17,73 MB) e `title_animation/` (16,35 MB). São candidatos a limpeza de capturas, relatórios e logs.

Antes de remover `.validation` inteira, arquivar fontes de trabalho como:

- `.validation/dique_audio/sources/`: 12,73 MB, incluindo o pacote Nature Sounds Pack e Lake Ambience.
- `.validation/bite_audio/sources/`: 4,28 MB, incluindo o pacote Fisheefects e a fonte de Crunchy Bite.
- `.validation/capture_audio/sources/`: fonte original de Win sound effect.
- Outros arquivos de origem em subdiretórios de preparação de áudio. A ausência de dependência em runtime não significa que o material não tenha valor para futuras edições.

Os saves nesses perfis são de validação. Os saves normais usam `user://`, fora da raiz do projeto na configuração atual; esta análise não propõe apagar dados em AppData.

## Arquivos que podem sair de uma cópia somente para jogar, mas vale manter no desenvolvimento

- `tests/`: 67 arquivos, somente 0,13 MB. Sem referências de produção encontradas. Remover perde a possibilidade de repetir as verificações; não resolve o problema de tamanho. **Recomendo manter.**
- `tools/`: aproximadamente 0,10 MB sem o cache. São receitas de importação/conversão/geração de recursos. Sem referências de produção encontradas, mas necessárias para manutenção de fontes. **Recomendo manter.**
- `docs/`: 0,23 MB antes deste relatório. **Preservar**, especialmente registros de origem, licenças e decisões.

Não foram encontradas pastas de samples independentes nos diretórios principais; as amostras e experimentos estão sobretudo em `art_review` e `.validation`.

## Não apagar

- `assets/shared/ui/backgrounds/title_water_upscale_v3/`: **295,18 MB**, versão atual carregada por `scripts/TitleAnimatedBackground.gd`. Seus 49 atlas geram aproximadamente **369,17 MB de cache**. Fonte e cache somam aproximadamente **664,35 MB**. Para reduzir esse custo de forma duradoura, seria necessário otimizar a animação, não simplesmente excluir seus arquivos.
- `assets/shared/ui/backgrounds/title_water_memory_v1.png`: usado por `Main.gd` e `Intro.gd`, apesar do nome conter v1.
- `assets/audio/`: **15,46 MB**. Música, efeitos e ambientes selecionados e integrados. Preservar também `CREDITS.md` e os manifestos de origem.
- `assets/acts/`, recursos compartilhados de interface/personagens, `scripts/`, `scenes/`, `shaders/`, `translations/`, `project.godot` e o ícone do projeto.
- Arquivos `.uid` e configurações `.import` dos recursos mantidos: não são sobras de teste. A pasta `.godot/imported` é o cache regenerável; isso não torna descartável toda configuração de importação ao lado dos recursos de origem.

## Ganho estimado

Remover os materiais candidatos de revisão/validação e as versões antigas, além do pequeno cache Python, reduz o conteúdo da pasta em cerca de **593,38 MB**, preservando os recursos atualmente usados. O arquivamento deve ocorrer fora da pasta do projeto; mover um arquivo para outro diretório do mesmo disco reduz o projeto, mas não libera espaço no disco.

Remover também `.godot` produziria uma redução imediata total de aproximadamente **1,25 GB**, deixando a pasta perto de **505 MB antes da reimportação**. Esse valor não é o tamanho permanente: o Godot recria o cache. Cerca de **124,06 MB** do cache atual correspondem a arquivos de `art_review`, e aproximadamente **29,22 MB** às duas versões antigas de abertura; esses trechos deixam de ser necessários se suas fontes saírem do projeto. Os demais recursos ativos continuam exigindo cache.

Por isso, a expectativa depois da reimportação fica **próxima de 1 GB**, sujeita aos formatos de importação e à plataforma. Para ficar confortavelmente abaixo desse valor, a principal oportunidade adicional é reduzir o custo da animação atual da abertura, com revisão visual própria.

## Critério utilizado

Foram medidos arquivos e subdiretórios e pesquisadas referências textuais de produção em `scripts`, `scenes`, `assets` e `project.godot`. Não foram encontradas referências de runtime para `tests`, `tools` ou os diretórios antigos de abertura. A referência a `art_review` encontrada em `assets` é de procedência no manifesto da abertura v3, não um carregamento da gameplay.

O levantamento original não executou o jogo sem os candidatos nem constitui prova formal de ausência de dependências dinâmicas. A execução da limpeza autorizada está registrada no início deste documento. Após a próxima reimportação pelo editor, verificar abertura, mapas e áudio.
