18-07-2026 - Tempo de Pesca — Áudio

Versão: 1.0.0 | Autor: Cristian (via Hermes Agent / RolandoLero)
Ecosystem: Game Dev | Skill: brainstorming
Hashtags: #game-dev #audio #musica #sfx #freesound

## Princípio

Áudio ambiental imersivo. Música discreta que não compete com os SFX de pesca. Sons diegéticos (parte do mundo) priorizados.

## Música

| Cena | Faixa | Mood |
|---|---|---|
| Menu principal | Tema suave, violão + percussão leve | Nostálgico, calmo |
| Navegação (barco) | Ambient loop, piano minimalista + sons de natureza | Sereno, exploratório |
| Pesca (espera) | Quase silêncio — só natureza + água | Tensão suave, foco |
| Fisgar + recolher | Percussão aumenta, ritmo acelera | Tensão, ação |
| Loja | Melodia alegre, leve | Comercial, recompensa |
| Intro narrativa | Cordas suaves, crescendo | Emocional |

### Fontes

- **Freesound.org** (CC0/CC-BY): loops ambientais, sons de água, pássaros
- **OpenGameArt.org** (CC0/CC-BY): música 8-bit/orquestral, SFX de pesca
- Buscar por: "ambient lake", "tropical birds", "water lapping", "fishing reel", "splash"

## SFX

| Evento | Som | Origem |
|---|---|---|
| Arremesso (linha voa) | Whoosh curto | Freesound |
| Splash (anzol entra na água) | Splash médio | Freesound |
| Linha tensionando (peixe próximo) | Creak leve, looping | Freesound |
| Mordida (peixe morde) | "Tug" + linha estala | Freesound |
| Fisgada bem-sucedida | Ding + splash | Freesound |
| Linha arrebenta | Snap + linha recolhendo rápido | Freesound |
| Peixe capturado | Splash + "plop" + fanfare curto | OpenGameArt |
| Barco remando | Creak de remo + água | Freesound |
| Moeda (vender peixe) | Coin clink | OpenGameArt |
| Comprar (loja) | Cash register curto | Freesound |
| UI click/hover | Wood tap | Freesound |

## Buses de Áudio (Godot Audio Bus Layout)

```
Master
├── Music       (volume ajustável, -6dB default)
├── SFX         (volume ajustável, 0dB default)
│   ├── Water   (water-specific: splash, lapping)
│   ├── Fish    (peixes: mordida, captura)
│   └── UI      (botões, menus, loja)
└── Voice       (narrativa intro, se houver áudio no futuro)
```

Cada bus com volume independente — jogador ajusta música e SFX separadamente nas configurações.

## Implementação no Godot

- `AudioStreamPlayer` para música (loop, streaming)
- `AudioStreamPlayer` para SFX (one-shot)
- AudioManager (autoload) gerencia instâncias e volume
- SFX posicionais (menor volume conforme distância do barco) — opcional no MVP

## Formato

- Música: `.ogg` (Vorbis, qualidade 5, stereo, loop points)
- SFX: `.wav` (PCM 16-bit, 44100Hz, mono)
- Tamanho total estimado: ~15-25MB

## Wikilinks

[[Freesound]] | [[OpenGameArt]] | [[Godot 4]] | [[AudioStreamPlayer]]
