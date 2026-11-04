> [!important] Alcance atualizado em 04/11/2026
> Este documento preserva o marco técnico anterior do ato. Não é uma descrição integral da versão atual. Em divergências, consultar [[Tempo_de_Pesca_GDD_v1.0]] e as notas consolidadas. O original sem este aviso foi preservado em Histórico documental.

## Atualização de estado — 04/11/2026

O estado atual possui três atos, áudio e controle integrados, equipamentos compráveis, mapa regional e encerramento. Os nomes antigos de pastas, preços, fórmulas e afirmações de recursos futuros precisam ser lidos como históricos. Save atual é schema 2 em act_1_save.json. A luta atual possui variação por captura; margem permite recuperação limitada de stamina antes da exaustão. Consulte [[03 - Mecânica de Pesca]], [[10 - Economia e Equipamentos]] e [[11 - Validação e Entrega Windows]].

---

# Tempo de Pesca — Arquitetura Técnica do Ato I

## 1. Visão geral

O Ato I usa uma arquitetura orientada a cenas e estados, adequada ao Godot. O
mapa `FishingSpot.tscn` concentra a experiência jogável, enquanto o estado
permanente e o salvamento ficam separados da cena.

```mermaid
flowchart TD
    M["Main / Intro"] --> F["FishingSpot.tscn"]
    F --> C["Câmera e cenário"]
    F --> P["Ciclo de pesca"]
    F --> U["HUD e loja"]
    P --> A["FishAI.gd"]
    P --> G["GameState.gd"]
    U --> G
    G --> S["SaveManager.gd"]
```

Essa separação evita que a troca ou recarga da cena apague progressão,
inventário ou moedas.

## 2. Componentes principais

| Componente | Responsabilidade |
| --- | --- |
| `FishingSpot.tscn` | Cena principal do Dique do Tororó |
| `FishingSpot.gd` | Orquestra fases, arremesso, linha, luta, captura, câmera, HUD e integração com a loja |
| `FishAI.gd` | Movimento, entrada, natação e comportamento dos peixes |
| `GameState.gd` | Proprietário autoritativo do estado permanente da campanha |
| `SaveManager.gd` | Carregamento, validação, serialização, gravação atômica e recuperação |
| `Intro.gd` | Fluxo de entrada antes da cena jogável |
| `Main.gd` | Coordenação do fluxo principal da aplicação |
| `shaders/city_blur.gdshader` | Tratamento visual de profundidade do fundo urbano |

Os nomes acima refletem a estrutura consolidada do Ato I. Antes de renomear ou
redistribuir responsabilidades, deve-se verificar todas as referências de cena,
autoloads e sinais.

## 3. Estado autoritativo

O projeto distingue três grupos de estado:

### 3.1 Estado permanente

Pertence ao `GameState` e pode ser serializado pelo `SaveManager`:

- moedas;
- inventário de espécimes;
- próximo identificador de captura;
- iscas desbloqueadas;
- isca selecionada;
- espécies descobertas;
- conclusão do Ato I.

### 3.2 Estado transitório de gameplay

Pertence à tentativa de pesca atual:

- fase atual;
- arremesso ativo;
- peixe fisgado;
- tensão da linha;
- estamina do peixe;
- distância até a vara;
- timers e transições;
- populações instanciadas;
- animação atual.

### 3.3 Estado transitório de interface

Não deve alterar a autoridade dos dados:

- loja aberta ou fechada;
- textos temporários;
- feedback de compra ou venda;
- rótulos e barras já renderizados;
- painel ou animação em andamento.

A interface sempre lê o estado autoritativo. Um rótulo não pode atuar como
fonte para moedas, progresso ou inventário.

## 4. Mundo, câmera e coordenadas

### 4.1 Espaço de mundo

| Propriedade | Valor aprovado |
| --- | ---: |
| Dimensão do mundo | `3840 × 1080` |
| Faixa horizontal do barco | `x = 120–3720` |
| Posição-base validada do barco | `(960, 530)` |

### 4.2 Câmera

A `Camera2D` acompanha o barco e alterna entre duas composições:

| Contexto | Y | Zoom |
| --- | ---: | ---: |
| Navegação | `540` | `1.0` |
| Pesca | `720` | `1.8` |

A transição usa tween de aproximadamente `0,45 s`.

As comparações de distância durante a luta devem usar um único espaço de
coordenadas. Peixe, ponta da vara e limiar de captura não podem ser comparados
misturando coordenadas locais e globais.

## 5. Composição visual

O cenário segue uma composição lateral 2.5D em arte digital pictórica, sem
pixel art.

| Camada | Papel | Fator/efeito aprovado |
| --- | --- | --- |
| `StableBackground` | Céu e cidade | Fixa; menor saturação e maior suavidade |
| `ShoreLeft` / `ShoreRight` | Margens intermediárias | Parallax `0.50` |
| `StatuesParallax` | Oito orixás e fonte | Parallax `0.75` |
| Água-base | Plano de jogo | Referência visual do ambiente |
| `Foreground` | Moldura próxima | Sem parallax |

Tratamento de profundidade aprovado:

| Grupo | Saturação | Gamma | Exposição | Blur |
| --- | ---: | ---: | ---: | ---: |
| Céu/cidade | `0.86` | `0.84` | `1.05` | `0.65` |
| Margens | `0.84` | `0.78` | `1.08` | `0.30` |
| Estátuas | `0.88` | `0.88` | `1.03` | `0.20` |

O shader deve preservar o alpha da textura. O fundo precisa apoiar a leitura do
barco, linha, peixe e HUD, não competir com eles.

## 6. Personagem e barco

- Personagem: menino de seis anos, conforme referências artísticas aprovadas.
- `BoatVisual`: `AnimatedSprite2D`.
- Escala aprovada: `0.18`.
- Estados visuais: `idle`, `aim`, `cast`, `wait`, `hook`, `fight` e `catch`.
- Reação de esforço (`PullRig`): deslocamento de torso de aproximadamente
  `−5 px`, inclinação de `−4°`, espelhada conforme o lado, interpolação de
  `0,16 s`.

O movimento de cabeça permanece incorporado ao sprite. A lógica não deve
reintroduzir transformações concorrentes que causem deslocamento ou tremor.

## 7. Princípios para reutilização em novos mapas

Para um novo ato, devem ser preservados como sistemas comuns:

- máquina de estados de pesca;
- modelo de arremesso e linha;
- regras de luta e captura;
- inventário, loja e persistência;
- população local à câmera;
- contratos de dados de espécies, tamanhos e iscas.

Devem permanecer específicos do mapa:

- arte e camadas de cenário;
- limites de navegação;
- composição de câmera, quando necessária;
- espécies disponíveis;
- distribuição de população;
- ambientação e narrativa.

O objetivo é criar novos locais por configuração e conteúdo, evitando duplicar
o núcleo da pesca.
