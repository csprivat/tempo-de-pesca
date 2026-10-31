# Plano de migração dos personagens para AutoSprite

Data da análise: 28 de setembro de 2026.

## Decisão executiva

A migração é **tecnicamente viável**, mas deve ser tratada como uma reconstrução
artística assistida por IA, e não como uma conversão automática dos PNGs atuais.
O AutoSprite consegue gerar animações, exportar PNG + atlas JSON e integrar com
Godot 4.x. O projeto usa Godot 4.7 e `AnimatedSprite2D`/`SpriteFrames`, portanto a
base técnica é compatível.

Recomendação: fazer um piloto com Arthur do Ato II (`idle` e `walk`), validar o
contrato visual e somente então gerar o restante. Não substituir os assets
atuais até cada personagem passar pelos gates artístico, técnico e de gameplay.

## Motivação e prioridade imediata

O ciclo de caminhada atual compromete a leitura da locomoção: durante o loop,
Arthur aparenta apoiar e avançar sempre com a mesma perna. Isso afeta a
percepção de peso, velocidade e resposta do controle, mesmo quando a velocidade
física está correta.

Por esse motivo, a primeira entrega da migração passa a ser **somente um ciclo
de caminhada lateral direita anatomicamente válido**. A produção em lote fica
bloqueada até o ciclo cumprir todos estes critérios:

- quadro 01: contato com perna A à frente;
- quadro 03: perna B cruza a perna A de apoio;
- quadro 05: contato com perna B à frente;
- quadro 07: perna A cruza a perna B de apoio;
- braços contrabalançam as pernas, mas não mascaram a troca de apoio;
- primeiro e último quadros fecham o loop sem salto;
- cabeça, tronco, roupa, escala, pivô e linha de chão permanecem estáveis.

Só depois desse aceite devem ser gerados `idle` e os estados de pesca.

## Escopo encontrado no projeto

O escopo de runtime contém cinco variantes visuais e 26 animações/estados a
recriar. Arquivos de referência, previews, duplicatas antigas, peixes e placas
compostas de cutscene ficam fora da primeira etapa.

| Variante | Estados de runtime | Observação |
| --- | --- | --- |
| Arthur — Ato I | `idle`, `aim`, `cast`, `wait`, `hook` | Menino, barco e vara estão fundidos; maior risco |
| Arthur — Ato II | `idle`, `walk`, `aim`, `cast`, `wait`, `hook`, `fight`, `catch` | Corpo e equipamento já estão separados |
| Fábio — Ato II | `idle` | Folha atual tem quatro quadros |
| Arthur — Ato III | os mesmos oito estados do Ato II | Reutiliza o controlador visual do Ato II |
| Cristian — Ato III | `waiting`, `casting`, `snagged`, `celebrating` | `recovering` atual recompõe três poses existentes; não exige geração própria |

As placas da cutscene Maré Mansa v2 são composições de cena, não sprites de
gameplay. Devem formar um projeto separado se também precisarem ser refeitas.

## Por que é viável

- O AutoSprite aceita uma imagem de personagem e oferece animações predefinidas
  e personalizadas.
- A exportação regular entrega spritesheet PNG transparente e atlas JSON com
  coordenadas, sequência e velocidade.
- A extensão oficial suporta Godot 4.2 ou superior; o projeto está em Godot 4.7.
- O projeto já centraliza Arthur em recursos `SpriteFrames` e usa `flip_h` para
  obter a direção esquerda nos Atos II e III.
- O modo avançado permite lote, movesets reutilizáveis, tamanho de quadro,
  limite de frames, remoção de fundo e filtro de pixel art.

## Riscos que impedem uma troca direta

### 1. Consistência de personagem e figurino

Arthur possui aparências distintas por ato. Cada uma deve ser cadastrada como
um personagem separado. A identidade, roupa, idade, proporção e acabamento
pictórico podem variar entre gerações; qualquer alteração de rosto ou figurino
é motivo de rejeição.

### 2. Resolução, enquadramento e linha de chão

Os frames de Arthur nos Atos II e III têm 1024 × 1536 e são exibidos em escala
0,2. O controlador contém compensações baseadas na altura 1536 e em linhas de
chão específicas. O AutoSprite pode exportar quadros quadrados e com outro
enquadramento. Será necessário escolher uma destas estratégias:

1. normalizar/padronizar cada exportação para uma tela canônica de 1024 × 1536;
2. ou substituir as constantes e offsets do controlador por metadados por
   personagem e animação.

A primeira estratégia reduz mudanças de código e é preferível no piloto.

### 3. Mãos, vara, linha e eventos de gameplay

Nos Atos II e III, a vara é externa ao corpo e depende de pontos de contato por
estado/quadro. As novas animações precisarão de âncoras por frame. Também devem
preservar os eventos visuais `cast_release`, `hook_pull`, `fight_contact` e
`catch_hold`. A IA gera movimento; ela não conhece esses contratos.

### 4. Caminhada anatômica

O jogo já exige oito poses com alternância anatômica legível. Um vídeo fluido
pode produzir frames bonitos, mas repetidos ou com troca inconsistente das
pernas. Os oito quadros precisam continuar obedecendo ao contrato documentado
em `docs/ARTHUR_ANIMATION_SPRINT_SPEC.md`.

### 5. Arthur do Ato I

O sprite atual contém personagem, barco e vara na mesma imagem 1536 × 1024.
Animar esse conjunto como um único “personagem” pode deformar casco e vara. A
solução recomendada é separar em camadas:

- barco estático;
- corpo de Arthur animado;
- vara, linha e anzol controlados pelo jogo.

Gerar o conjunto fundido deve ser apenas um experimento, não a arquitetura
final.

### 6. Natureza probabilística e custo de repetição

Regenerações consomem créditos. É necessário aprovar primeiro frame, silhueta e
loop de um personagem antes de rodar um lote completo.

### 7. Direitos, privacidade e proveniência

Os termos atuais dizem que o usuário mantém os direitos dos inputs e, sujeito à
lei e aos direitos de terceiros, dos outputs. Também deixam claro que o serviço
não garante originalidade, ausência de infração ou adequação comercial. A
política de privacidade informa que uploads, prompts, outputs e metadados são
processados pelo serviço e seus fornecedores, mas não são usados para treinar
modelos além da prestação do serviço.

Antes da produção:

- confirmar que o estúdio possui os direitos de todas as referências enviadas;
- guardar prompt, imagem-base, data, output bruto e versão aprovada de cada
  geração;
- fazer revisão humana de semelhança indevida, marcas e detalhes inconsistentes;
- solicitar exclusão dos materiais na conta quando a retenção online não for
  mais necessária, conservando a cópia local versionada.

## Estimativa inicial de créditos

No tier `turbo`, a documentação atual informa 5 créditos por animação. Assim,
26 estados custam aproximadamente **130 créditos** em uma passagem, quando se
reutilizam/uploads as imagens iniciais existentes.

Reservar 30% a 50% para novas tentativas leva o orçamento de produção para
aproximadamente **170 a 195 créditos**. O plano Starter, hoje com 500 créditos
mensais, comporta o piloto e a primeira migração. Este valor não inclui uma
eventual reconstrução animada das cutscenes.

Antes da compra, confirmar o preview de custo mostrado pelo AutoSprite, porque
tier, duração, geração de primeiro/último frame e ferramentas de edição alteram
o consumo.

## Passo a passo recomendado

### Fase 0 — Congelar o contrato atual

1. Criar uma branch exclusiva para a migração.
2. Gravar capturas de cada estado no jogo, nas duas direções.
3. Registrar por estado: quantidade de frames, FPS, loop, linha de chão,
   dimensões, escala, ponto da mão, ponta da vara e evento de apresentação.
4. Preservar os PNGs e `.tres` atuais até o aceite final.
5. Definir que a fonte canônica será voltada para a direita; a esquerda será
   `flip_h`, sem gerar arquivos duplicados.

**Saída:** planilha/matriz de aceite e vídeos de referência do comportamento
atual.

### Fase 1 — Preparar os personagens-base

1. Criar no AutoSprite uma pasta/guild para `tempo_de_pesca`.
2. Cadastrar separadamente:
   - `arthur_ato1`;
   - `arthur_ato2`;
   - `fabio_ato2`;
   - `arthur_ato3`;
   - `cristian_ato3`.
3. Para cada cadastro, usar uma referência de corpo inteiro, vista lateral
   direita, pose neutra, silhueta limpa e fundo transparente ou simples.
4. Recortar com pouco espaço vazio, sem cortar cabeça ou pés.
5. Usar a arte atual como primeira imagem sempre que ela representar bem o
   figurino; não pedir à IA que redesenhe o personagem a partir apenas de texto.
6. Manter o filtro de pixel art desligado para preservar o acabamento
   pictórico atual.
7. No Ato I, produzir antes uma referência limpa de Arthur sem barco nem vara.

**Gate:** rosto, idade, roupa, proporções, paleta e orientação reconhecíveis em
100% das referências-base.

### Fase 2 — Piloto de Arthur do Ato II

1. Gerar primeiro somente `walk` no tier `turbo`; `idle` vem após o aceite da
   passada.
2. Solicitar vista lateral direita e câmera fixa, sem deslocamento de câmera,
   mudança de roupa, arma ou objeto nas mãos.
3. Configurar:
   - fundo removido;
   - sem áudio;
   - sem pixel-art filter;
   - gerar 12 a 16 quadros-fonte para `walk` e selecionar as oito poses
     canônicas; não incluir duas vezes o mesmo contato para fechar o loop;
   - 6 a 8 quadros para `idle`, apenas depois da aprovação de `walk`;
   - duração curta o bastante para não espalhar movimento demais entre frames.
4. Testar o loop dentro do AutoSprite antes de baixar.
5. Exportar PNG e JSON; nunca baixar apenas o GIF.
6. Normalizar o canvas de cada frame para 1024 × 1536, mantendo os pés em uma
   linha de chão comum e o personagem centralizado por pivô, não por bounding
   box variável.
7. Montar um `SpriteFrames` de staging com os nomes exatos `idle` e `walk`.
8. Testar em `ArthurAct2Visual.tscn`, a 8 FPS e nas duas direções.

**Gate artístico:** sem deriva de rosto/roupa, sem membros extras, passada A/B
legível, silhueta estável e loop sem salto.

**Gate técnico:** nenhuma mudança de posição mundial, colisão ou câmera ao
alternar entre `idle` e `walk`.

Se o piloto falhar após duas ou três tentativas bem especificadas, interromper
o lote. Como segunda abordagem, usar uma referência de movimento baseada no
blockout canônico de oito poses do projeto, disponível em
`assets/shared/characters/arthur/reference/preview/arthur_walk_cycle_dummy_8fps.gif`.
O recurso de transferência/motion reference tende a obedecer melhor uma passada
específica, embora tenha custo maior. Se ainda houver repetição da mesma perna,
avaliar correção manual. Não ampliar o lote antes de provar a alternância.

### Fase 3 — Definir o moveset de pesca

Criar uma animação personalizada por estado, sem juntar várias ações em um
único clipe. Usar primeiro frame próprio; para ações de uma vez, usar também um
último frame próprio.

| Estado | Tipo | Frames-alvo | Loop | Instrução essencial |
| --- | --- | ---: | --- | --- |
| `aim` | custom | 3–4 | não | ergue mãos e sustenta a pose de mira |
| `cast` | custom | 6–8 | não | recua e lança; máxima extensão perto de 40% |
| `wait` | custom | 4–6 | sim | respiração discreta, mãos firmes |
| `hook` | custom | 5–6 | não | puxão forte com pico no centro |
| `fight` | custom | 6–8 | sim | tração repetida, pés e torso estáveis |
| `catch` | custom | 6–8 | não | recebe/ergue peixe e sustenta o último frame |

Prompts devem descrever movimento, direção, partes do corpo e intensidade.
Evitar pedir “pesca completa”, pois mistura ações e elimina os marcos de
gameplay.

### Fase 4 — Gerar em lotes controlados

1. Assinar ao menos o Starter se for usar Advanced Mode, API/MCP e exportações
   ilimitadas.
2. Salvar dois movesets:
   - `arthur_ground`: `idle`, `walk`;
   - `arthur_fishing`: `aim`, `cast`, `wait`, `hook`, `fight`, `catch`.
3. Rodar primeiro todas as ações de Arthur Ato II.
4. Após aprovação, aplicar o mesmo moveset a Arthur Ato III, mantendo-o como
   personagem separado.
5. Gerar Cristian como quatro ações próprias. Conservar `recovering` como a
   sequência composta atual, a menos que haja uma decisão explícita de mudar o
   timing do NPC.
6. Gerar Fábio `idle`.
7. Migrar Arthur Ato I por último, depois da separação entre corpo, barco e
   equipamento.
8. Baixar e versionar cada PNG, JSON e configuração de prompt aprovada.

### Fase 5 — Importar no Godot sem quebrar o contrato

1. Usar a extensão oficial apenas em uma área de staging. Ela pode criar
   `SpriteFrames` e cena `AnimatedSprite2D`, mas o recurso final deve seguir a
   estrutura e os nomes do projeto.
2. Nunca salvar a chave da API em arquivo do repositório. A extensão informa
   que a guarda nas configurações do editor.
3. Organizar cada variante assim:

   ```text
   assets/acts/act_N/characters/<nome>/
   ├── frames/                  # frames finais normalizados
   ├── resources/               # SpriteFrames final
   └── reference/autosprite/    # PNG/JSON brutos, prompts e manifestos
   ```

4. Preservar exatamente os nomes esperados pelos scripts.
5. Manter uma única arte voltada para a direita e `flip_h` para a esquerda.
6. Ajustar FPS e loop por animação, não de forma global.
7. Recalibrar `state_ground_offsets_source_px` por personagem.
8. Preencher âncoras de empunhadura por frame para `aim`, `cast`, `wait`,
   `hook` e `fight`.
9. Confirmar os quadros que disparam `cast_release`, `hook_pull`,
   `fight_contact` e `catch_hold`.
10. Somente depois trocar a referência do `.tres` usado pela cena de produção.

### Fase 6 — QA por personagem

Executar estes testes antes do aceite:

- identidade visual e figurino constantes entre todos os estados;
- transparência sem halo ou recorte de cabelo/mãos;
- mesmo tamanho aparente entre `idle`, `walk` e ações;
- pés na mesma linha de chão;
- nenhuma oscilação horizontal do pivô em loops;
- caminhada com oito poses e alternância anatômica;
- loops de `idle`, `walk`, `wait` e `fight` sem salto;
- ações de uma vez terminam e sustentam a pose correta;
- vara permanece nas mãos em todos os frames;
- linha nasce na ponta correta da vara;
- esquerda funciona por espelhamento sem inverter a física;
- colisão, câmera, trajetória, janela da fisgada e captura permanecem iguais;
- consumo de memória e tamanho do build não crescem sem necessidade.

Testar as cenas, nesta ordem:

1. `ArthurAct2Visual.tscn` isolada;
2. `Itacimirim.tscn`;
3. `ArthurAct3Visual.tscn` isolada;
4. `Pituacu.tscn`;
5. `FishingSpot.tscn`.

### Fase 7 — Rollout e reversão

1. Integrar um personagem por commit/revisão.
2. Manter o conjunto anterior em `reference/legacy_pre_autosprite/` durante a
   estabilização.
3. Comparar vídeos antes/depois lado a lado.
4. Se um gate falhar, restaurar apenas o `.tres` anterior; não alterar gameplay
   para compensar arte inconsistente.
5. Remover duplicatas e assets antigos somente após todos os atos passarem pela
   regressão e existir um snapshot recuperável.

## Ordem recomendada de execução

1. Arthur Ato II — piloto e contrato-base.
2. Arthur Ato III — reutiliza a mesma integração.
3. Cristian Ato III — amplia o teste para NPC e estados compostos.
4. Fábio Ato II — caso simples de idle.
5. Arthur Ato I — exige separar corpo, barco e equipamento.
6. Cutscenes — projeto independente, se ainda fizer parte do escopo.

## Critério de sucesso do projeto

A migração estará concluída quando os cinco visuais de runtime usarem os novos
assets, os nomes e eventos continuarem compatíveis, os testes dos três atos
passarem e nenhum personagem apresentar deriva de identidade, pivô, linha de
chão ou contato com a vara.

## Referências oficiais consultadas

- Introdução: <https://www.autosprite.io/docs/introduction>
- Animações personalizadas: <https://www.autosprite.io/docs/guide-advanced-creation>
- Modo avançado: <https://www.autosprite.io/docs/guide-advanced-mode>
- Formatos de exportação: <https://www.autosprite.io/docs/reference-export-formats>
- Créditos e planos: <https://www.autosprite.io/docs/reference-credits>
- Integração Godot: <https://www.autosprite.io/docs/integration-godot>
- Extensão Godot: <https://www.autosprite.io/docs/integration-godot-extension>
- Termos: <https://www.autosprite.io/terms>
- Privacidade: <https://www.autosprite.io/privacypolicy>
