# Padrão de organização dos assets

Os recursos gráficos do jogo ficam em `assets/acts/act_<n>/`. Cada ato é proprietário de seus personagens, peixes e paisagens.

## Estrutura obrigatória

```text
assets/
├── acts/
│   ├── act_1/
│   │   ├── characters/<personagem>/
│   │   ├── fish/<especie>/
│   │   └── landscape/<local>/
│   ├── act_2/
│   │   ├── characters/<personagem>/
│   │   ├── fish/<especie>/
│   │   ├── landscape/<local>/
│   │   ├── equipment/
│   │   └── cutscenes/
│   └── act_3/
│       ├── characters/<personagem>/
│       ├── fish/<especie>/
│       └── landscape/<local>/
├── audio/
└── data/
```

Dentro de um personagem, usar `frames/` para imagens consumidas pela animação, `resources/` para `SpriteFrames` e `reference/` para previews ou material histórico. Paisagens podem separar `surface/`, `underwater/`, `parallax/`, `effects/` e `reference/` conforme necessário.

## Regras

1. Usar nomes em inglês, minúsculos e `snake_case`. Não criar nomes de diretório com espaços.
2. Não criar diretórios gráficos específicos de ato diretamente em `assets/`.
3. Um recurso usado em mais de um ato mantém uma única fonte canônica. Se ele pertence narrativamente a um ato, permanece nesse ato e os demais o referenciam. Exemplo: o tucunaré continua em `act_1/fish/tucunare` e é reutilizado pelo ATO III.
4. Recursos realmente genéricos, sem proprietário narrativo, devem ir para `assets/shared/<categoria>/` quando surgirem. Não duplicar arquivos para preencher todas as pastas.
5. Imagens de contato, previews, fontes e duplicatas preservadas ficam em `reference/` e não devem ser usadas em runtime.
6. Os arquivos `.tres` devem permanecer próximos dos frames que organizam. Cenas e scripts continuam fora de `assets`.
7. Ao mover um recurso, atualizar todas as referências `res://`, reimportar o projeto e executar as regressões dos atos afetados.

## Propriedade atual

- ATO I: Arthur criança, tilápia, carpa, tambaqui, tucunaré e paisagem do Dique.
- ATO II: Arthur, Fábio, carapicu, corre-costa, pampo-galhudo, bagre-bandeira, Itacimirim, equipamento e cutscene Maré Mansa.
- ATO III: Arthur aos 12 anos, Cristian, traíra, tainha e paisagem de Pituaçu. O tucunaré é referenciado do ATO I.

`audio/` e `data/` permanecem no nível superior porque são catálogos transversais, não pastas gráficas.
