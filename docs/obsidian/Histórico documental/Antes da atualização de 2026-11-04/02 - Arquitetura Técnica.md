20-07-2026 - Tempo de Pesca — Arquitetura Técnica

Versão: 1.1.0 | Autor: Cristian
Ecosystem: Game Dev | Estado: implementação atual inspecionada
Hashtags: #game-dev #arquitetura #godot #gdscript

## Engine

- **Godot 4.7.1**, GDScript
- **Renderer**: GL Compatibility (OpenGL)
- **Editor no Windows**: Godot editor + VSCode (extensão Godot Tools)
- **Export**: Windows .exe 64-bit (template de exportação oficial)

## Estrutura implementada relevante

```
tempo-de-pesca/
├── project.godot
├── assets/
│   ├── art/
│   │   ├── dique/            # céu, cidade, margem, água, primeiro plano e estátuas
│   │   ├── characters/       # barco e garoto
│   │   └── sprites/          # quadros de animação e peixes
│   └── data/                 # dados de espécies
├── scenes/
│   ├── Main.tscn             # cena raiz
│   ├── FishingSpot.tscn      # cena de pesca (Dique)
│   ├── Intro.tscn            # intro narrativa
│   └── Fish.tscn             # entidade lógica e visual do peixe
├── scripts/
│   ├── FishingSpot.gd        # fluxo da cena e mecânica de pesca
│   ├── FishAI.gd             # comportamento e escala visual dos peixes
│   ├── FishData.gd           # dados de espécies
│   ├── GameState.gd          # estado global
│   ├── SaveManager.gd        # persistência
│   ├── AudioManager.gd       # áudio
│   └── Localization.gd       # localização
└── shaders/
    └── city_blur.gdshader    # blur parametrizável por ShaderMaterial
```

## Composição da cena de pesca

`FishingSpot.tscn` organiza os planos visuais principais da seguinte forma:

| Grupo/nó | Função | Tratamento atual |
|---|---|---|
| `StableBackground/SkyLeft`, `SkyRight` | Céu | Sem shader |
| `StableBackground/CityArtwork` | Cidade distante | `ShaderMaterial_city_blur`, intensidade 1.5 |
| `StableBackground/ShoreLeft`, `ShoreRight` | Vegetação e margem | Sem shader |
| `StableBackground/WaterBaseLeft`, `Center`, `Right` | Água funcional | Sem shader |
| `StatuesParallax/Statue01` a `Statue08`, `Fountain` | Estátuas e fonte | `ShaderMaterial_statues_blur`, intensidade 0.75 |
| `CornerForeground/ForegroundLeft`, `ForegroundRight` | Moldura de primeiro plano | Sem shader |
| `Boat/BoatVisual` | Barco e garoto | Sem shader; deve permanecer nítido |
| `FishingLine`, `Hook`, `FishContainer` | Gameplay | Sem tratamento de fundo |

Cidade e estátuas utilizam o mesmo recurso de shader, mas instâncias independentes de `ShaderMaterial`. Parâmetros podem variar por grupo sem duplicar o shader.

## Shader de profundidade

O arquivo `shaders/city_blur.gdshader` implementa blur horizontal de nove amostras baseado em `TEXTURE_PIXEL_SIZE`. O cálculo acumula RGB ponderado por alpha e reconstrói a cor ao final, reduzindo halos escuros em bordas transparentes.

O shader pode ser ampliado com controles de saturação, contraste e tonalidade, desde que:

- os novos parâmetros tenham valores padrão neutros;
- o cálculo de blur e alpha existente seja preservado;
- os ajustes cromáticos sejam aplicados ao RGB reconstruído, sem alterar alpha;
- cada grupo continue usando material próprio;
- exista um parâmetro booleano no Inspector que desligue somente os ajustes cromáticos, mantendo o blur atual para uma comparação válida;
- não sejam criados shaders individuais por sprite.

## Escala visual dos peixes

`FishAI.gd` aplica a escala ao `AnimatedSprite2D`, mantendo o nó lógico sem escala:

| Classe | Escala |
|---|---:|
| Pequeno/comum | 0.0220 |
| Médio/incomum | 0.0314 |
| Grande/raro | 0.0440 |
| Troféu/lendário | 0.0597 |

Ainda é necessária uma validação controlada com as quatro classes simultaneamente visíveis.

## Autoload Singletons

| Singleton | Responsabilidade |
|---|---|
| `GameState` | Inventário, dinheiro, idade do protagonista, progressão, peixes capturados |
| `SaveManager` | Save/load em `user://save.json` (Godot path portável) |
| `AudioManager` | Música e SFX (buses de áudio separados p/ volume) |

## Ciclo de Cena (MVP)

```
Intro.tscn (narrativa)
  → FishingSpot.tscn (Dique — pesca)
    → Shop.tscn (vender/comprar)
      → volta pra FishingSpot
```

## Save

JSON simples em `user://save.json`. Godot mapeia para `%APPDATA%/TempoDePesca/` no Windows automaticamente.

## Input

- Teclado p/ MVP (setas/WASD mover barco, Espaço arremessar, clique para fisgar)
- Gamepad no futuro — Godot InputMap já suporta, só mapear

## Resolução

Base 1920x1080, com `canvas_items` e aspecto `expand`.

## Wikilinks

[[Godot 4]] | [[GDScript]] | [[ParallaxBackground]]
