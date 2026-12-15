---
atualizado: 2026-12-10
projeto: Tempo de Pesca
---
# Reconstrução e salvaguarda

Comece aqui se o computador de desenvolvimento tiver sido perdido. Uma pessoa autorizada precisa de acesso de leitura ao repositório privado **csprivat/tempo-de-pesca**. O repositório guarda o projeto editável, inclusive arte, áudio, fontes, fotos e vídeo dos créditos. O cofre Obsidian fica em `docs/obsidian` no mesmo repositório. Para a edição de 10/12/2026, use a branch da entrega enquanto o PR aguarda revisão. A tag prevista após a integração é **windows-2026-12-10**.

Há duas formas de recuperação. Para entregar ao Arthur exatamente a edição de 10/12, recupere o ZIP publicado. Para voltar a desenvolver ou produzir um executável novo, restaure os fontes dessa revisão. Cada nova exportação gera um identificador de partida próprio, portanto seu pacote e seu hash podem diferir do original mesmo usando o mesmo código.

## 1. Recuperar o repositório e conferir a versão publicada

Em um Windows x64 com Git e Git LFS instalados, abra o PowerShell em uma pasta vazia onde você tenha permissão de escrita. Autentique-se no GitHub com a conta autorizada quando solicitado. Execute os blocos na mesma sessão. O clone em repositorio guarda o manual mais recente. A pasta edicao fixa os fontes e o pacote na revisão escolhida. Use os caminhos relativos abaixo para escolher um disco diferente do usado por Cristian.

```powershell
$base = (Get-Location).Path
$rev = 'windows-2026-12-10'
$env:GIT_LFS_SKIP_SMUDGE = '1'
git clone https://github.com/csprivat/tempo-de-pesca.git repositorio
Remove-Item Env:GIT_LFS_SKIP_SMUDGE
if ($LASTEXITCODE) { throw 'Falha ao clonar o repositório privado' }
Set-Location repositorio
git show-ref --verify --quiet "refs/tags/$rev"
if ($LASTEXITCODE -ne 0) { $rev = 'origin/codex/atualizacao-jogo-20261210' }
git lfs install --local
git worktree add --detach (Join-Path $base 'edicao') $rev
if ($LASTEXITCODE) { throw 'Revisão de referência indisponível' }
Set-Location (Join-Path $base 'edicao')
git lfs pull --include="distributions/TempoDePesca-0.1.0-alpha-windows-x86_64.zip"
if ($LASTEXITCODE) { throw 'Falha ao obter o ZIP via Git LFS' }
$repo = (Get-Location).Path
$zip = Join-Path $repo 'distributions/TempoDePesca-0.1.0-alpha-windows-x86_64.zip'
$esperado = ((Get-Content "$zip.sha256" -Raw).Trim() -split '\s+')[0]
if ((Get-FileHash -LiteralPath $zip).Hash -ne $esperado) { throw 'ZIP incompleto ou de outra edição' }
```

Para a edição de 10/12, o ZIP tem **752.875.135 bytes** e SHA-256 `36e34725d15cd3f11253ddef185326510eda4b70ba357cf7705f725d56a99e94`. Um arquivo de poucas linhas iniciado por `version https://git-lfs.github.com/spec/v1` é o ponteiro. Confira o login e repita o download LFS se encontrar apenas o ponteiro. Extraia o ZIP e mantenha o executável e o PCK juntos.

```powershell
$original = Join-Path $base 'Windows-original'
Expand-Archive -LiteralPath $zip -DestinationPath $original
```

Para jogar essa edição, abra `Windows-original/TempoDePesca.exe`. Para reconstruir, prossiga.

## 2. Restaurar os fontes em uma pasta limpa

Instale o **Godot 4.7.1 stable padrão para Windows x86_64** e os **export templates oficiais da mesma versão** pelo gerenciador de modelos de exportação do editor. O projeto usa GDScript e GL Compatibility. O modelo de release usado no ensaio foi `%APPDATA%/Godot/export_templates/4.7.1.stable/windows_release_x86_64.exe`. Guarde os instaladores com a cópia de segurança se precisar recuperar o projeto sem internet.

O clone completo já pode ser aberto pelo arquivo `project.godot`. Para reproduzir o ensaio limpo, extraia somente os arquivos de desenvolvimento necessários da revisão identificada. O comando inclui também os testes e a licença. Use uma pasta nova a cada ensaio.

```powershell
$fontes = Join-Path $base 'fontes.zip'
$projeto = Join-Path $base 'Projeto-restaurado'
git archive --format=zip -o $fontes $rev -- project.godot export_presets.cfg icon.svg icon.svg.import addons/windows_save_profile assets scenes scripts shaders translations tests LICENSE.md README.md
if ($LASTEXITCODE) { throw 'Não foi possível extrair os fontes' }
Expand-Archive -LiteralPath $fontes -DestinationPath $projeto
$godot = Read-Host 'Caminho completo do executável de console do Godot 4.7.1'
& $godot --version
& $godot --headless --editor --path $projeto --import
if ($LASTEXITCODE) { throw 'Falha na importação' }
```

| O que preservar | Onde encontrar e o que conferir |
|---|---|
| Entrada, controles, serviços e vídeo | `project.godot` define a cena inicial, os serviços carregados na abertura e a tela cheia de referência 1920 × 1080. |
| Jornada e regras | `scenes/` e `scripts/` contêm mapas, loja, pesca, gravação, cenas narrativas e créditos. `assets/data/` contém espécies e encontros regionais. Ver [[02 - Arquitetura Técnica]] e [[03 - Mecânica de Pesca]]. |
| Identidade e material familiar | Preserve `assets/acts/`, `assets/shared/`, `assets/audio/`, os shaders, os arquivos de importação e os identificadores de recursos. As descrições artísticas orientam alterações futuras. Os arquivos originais recuperam as imagens, sons e memórias exatas. |
| Interface e idiomas | `translations/translations.csv`, cenas, temas, fontes e scripts da interface. Ver [[04 - Direção de Arte]], [[06 - UI-UX]] e [[07 - Áudio]]. |
| Exportação e partidas | `export_presets.cfg` e `addons/windows_save_profile/`. O plugin habilitado insere o identificador de partida no PCK. Preserve o preset **Windows Desktop** e sua opção `windows_distribution`. |
| Direitos e arquivos de entrega | `LICENSE.md` na raiz. O ZIP publicado contém `LEIA-ME.md` e `licencas/`, com avisos do Godot, fontes e áudio. Acesso pessoal restrito conforme a licença. |

## 3. Gerar e conferir outra edição Windows

```powershell
$saida = New-Item -ItemType Directory -Path (Join-Path $base 'Windows-reconstruido')
$exe = Join-Path $saida.FullName 'TempoDePesca.exe'
& $godot --headless --path $projeto --export-release 'Windows Desktop' $exe
if ($LASTEXITCODE -or !(Test-Path $exe) -or !(Test-Path (Join-Path $saida.FullName 'TempoDePesca.pck'))) { throw 'Exportação incompleta' }
Copy-Item -LiteralPath (Join-Path $projeto 'LICENSE.md') -Destination $saida.FullName
Copy-Item -LiteralPath (Join-Path $original 'LEIA-ME.md') -Destination $saida.FullName
Copy-Item -LiteralPath (Join-Path $original 'licencas') -Destination $saida.FullName -Recurse
```

Leia os logs de importação e exportação. Um erro de script ou recurso ausente exige correção mesmo que o processo termine com código zero. Se faltar o modelo Windows, confira a versão e a instalação dos templates. Atualize a data e a descrição da edição no LEIA-ME antes de empacotar uma nova entrega. Compacte o conteúdo da pasta Windows reconstruída e calcule seu próprio SHA-256. O código de origem e os arquivos de teste pertencem ao projeto editável.

## 4. Aceite da restauração

1. Abra o executável reconstruído. Na primeira abertura, espere **Novo Jogo**, Ato I e saldo inicial. Depois de jogar e salvar nessa edição, feche e abra o mesmo executável para verificar **Continuar**. Use um perfil Windows de teste para ensaiar a edição original sem usar progresso pessoal.
2. Para verificar progressão, retomada e conclusão automaticamente, execute no PowerShell `& (Join-Path $projeto 'tests/RunAct3.ps1') -GodotPath $godot`. Os três percursos devem emitir `ACT3_INTEGRATION_OK`. O roteiro isola os dados de teste. Veja [[11 - Validação e Entrega Windows]] para as verificações do pacote publicado.
3. Na revisão visual e sonora, percorra Dique, Itacimirim e Pituaçu, abra o mapa e a loja, confira música, fontes, proporções e bolhas. Confira o vídeo e as fotos dos créditos em janela de jogo e a vibração com controle físico. A verificação automatizada da progressão cobre o encadeamento dos créditos. A apreciação da imagem, do som e da vibração requer equipamento de reprodução.

## 5. Manter a salvaguarda utilizável

Antes de cada commit, atualize as notas funcionais afetadas e [[12 - Histórico e Fontes]]. Para cada nova distribuição, registre a revisão, o tamanho, o SHA-256, o resultado da abertura e a política de partidas em [[11 - Validação e Entrega Windows]]. Atualize a revisão de referência deste manual depois de validar a restauração correspondente.

Para proteger a família também de perda de acesso à conta ou exclusão do repositório, guarde uma cópia privada independente com os fontes, o cofre, o ZIP **materializado** e o checksum. Uma cópia de `.git` ou um `git bundle` sozinho pode omitir o conteúdo dos objetos LFS. Teste a leitura da cópia pelo hash. O Obsidian abre diretamente a pasta `docs/obsidian`; os links entre notas são relativos ao cofre.

### Cópia portátil da edição de referência

Depois do passo 1, use o bloco abaixo dentro do clone completo. Aponte o destino para outro disco privado. O arquivo bundle conserva os commits e referências Git disponíveis no clone, incluindo o cofre publicado. A cópia separada do ZIP conserva os bytes do pacote jogável da revisão selecionada. Para conservar outras entregas LFS, materialize e copie seus objetos também.

```powershell
$backup = Read-Host 'Pasta de destino em outro disco'
New-Item -ItemType Directory -Force -Path $backup | Out-Null
git bundle create (Join-Path $backup 'TempoDePesca.gitbundle') --all
if ($LASTEXITCODE) { throw 'Falha ao criar a cópia do histórico' }
git bundle verify (Join-Path $backup 'TempoDePesca.gitbundle')
if ($LASTEXITCODE) { throw 'Falha na verificação do histórico' }
Copy-Item -LiteralPath $zip, "$zip.sha256" -Destination $backup
if ((Get-FileHash (Join-Path $backup (Split-Path $zip -Leaf))).Hash -ne $esperado) { throw 'Cópia do pacote divergente' }
```

Em caso de indisponibilidade do GitHub, abra uma sessão PowerShell, defina `$env:GIT_LFS_SKIP_SMUDGE = "1"` e clone o arquivo com `git clone "CAMINHO/TempoDePesca.gitbundle" repositorio`. Remova a variável dessa sessão com `Remove-Item Env:GIT_LFS_SKIP_SMUDGE`. Selecione a revisão registrada e copie o ZIP preservado para `distributions/`. Confira o hash e prossiga a partir da seção 2. A criação e a guarda dessa segunda cópia são ações do responsável pelo acervo.

## Proteção do clone e revisão de mudanças

Depois de clonar o projeto, execute `python tools/git-hooks/install.py` na raiz. Os hooks ficam no diretório Git local e são compartilhados pelas worktrees desse clone. Repita a instalação quando os hooks versionados forem atualizados. O instalador preserva hooks anteriores, inclusive o envio via Git LFS. Clones com core.hooksPath personalizado precisam integrar os scripts ao caminho escolhido pelo proprietário.

Abra uma branch por alteração, envie a branch e abra uma PR para main. Cristian confere os arquivos alterados e o resultado dos testes antes de efetuar o merge no GitHub. O hook pre-commit verifica o conteúdo preparado para commit e nomes sensíveis, inclusive arquivos adicionados à força. Também barra commits locais em main. O pre-push barra qualquer atualização da referência remota main, incluindo exclusão e reescrita. Um clone sem os hooks, a opção --no-verify ou uma operação pela API podem contornar a proteção local.

A checagem local reconhece formatos usuais de tokens, material de chave privada e algumas atribuições literais. A inspeção do conteúdo cobre arquivos de texto preparados. Arquivos LFS aparecem no índice como ponteiros; para as entregas Windows, confira também o conteúdo real do ZIP. Armazene credenciais fora do histórico, no gerenciador de credenciais ou, para automações, nos segredos do repositório. Caso uma credencial real já tenha sido publicada, revogue-a no provedor antes de corrigir o histórico.

Em 10/12/2026, o GitHub confirmou acesso administrativo e recusou a criação da regra de main no repositório privado pelo plano vigente (HTTP 403). Para ativar a imposição no servidor em plano compatível, aplique à referência refs/heads/main regras ativas de bloqueio de exclusão, bloqueio de atualização fora da sequência do histórico e exigência de PR. Para um mantenedor único, a revisão humana pode ser feita por Cristian antes do merge. O Actions está configurado para token padrão de leitura e sem permissão para criar ou aprovar PRs pelo token padrão. Revise as permissões explícitas de cada workflow novo e conceda apenas as necessárias.


## Recuperação da segunda edição de 10/12/2026

Use o procedimento acima com a referência origin/codex/proxima-edicao-20261210 durante a revisão e com windows-2026-12-10-r2 após a integração e a criação da tag. O ZIP via Git LFS, no caminho de distribuição descrito acima, tem 757.721.085 bytes. SHA-256: cc7f4d975a027cb95a6cd7d00daa343c503ced4874948fd69a2a613afe8cf9f3. Mantenha o executável e o PCK juntos.

## Recuperação da edição de 14/12/2026

No procedimento acima, use a revisão origin/codex/edicao-windows-20261214 enquanto o PR estiver em revisão. Após a integração e a publicação da tag, use windows-2026-12-14. O ZIP segue no mesmo caminho de distribuição e tem 721440625 bytes. Confira o SHA-256 90f1901ac1d78044e0f982ca1ab064df34ea8c6e37e9ca1633ecd3f5dc5dd617 antes de extrair. Mantenha o executável e o PCK juntos. Para recriar esta edição, use Godot 4.8 RC1 e os modelos 4.8.rc1 oficiais, mantendo o preset Windows Desktop e seu identificador de partida por exportação. A folha do Ato II e o panorama usado pela ferramenta de Pituaçu estão em arquivo/Matriz.
