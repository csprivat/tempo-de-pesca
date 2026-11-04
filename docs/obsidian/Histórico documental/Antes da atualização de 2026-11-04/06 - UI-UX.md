18-07-2026 - Tempo de Pesca — UI/UX

Versão: 1.0.0 | Autor: Cristian (via Hermes Agent / RolandoLero)
Ecosystem: Game Dev | Skill: brainstorming
Hashtags: #game-dev #ui #ux #hud #menus

## Princípio

UI minimalista durante gameplay. O Dique é o protagonista visual — UI não compete com a cena. Inspirado em jogos como Stardew Valley e Animal Crossing (discreta, não intrusiva).

## HUD Durante Pesca

| Elemento | Posição | Quando aparece |
|---|---|---|
| Potência de arremesso | Barra inferior centro | Segurando Espaço (carregando) |
| Linha de mira | Pontilhada da vara → água | Modo arremesso |
| Tensão da linha | Barra vertical direita | Fase de recolher (tug-of-war) |
| Cansaço do peixe | Barra vertical direita (abaixo de tensão) | Fase de recolher |
| Indicador de mordida | Ícone pulsante + linha treme | Peixe mordeu (janela de fisgada) |
| Contador de isca | Ícone + número, canto inferior esquerdo | Sempre |
| Botão sair/pausar | Ícone engrenagem, canto superior direito | Sempre |

Sem HUD de pontuação visível durante pesca — ponto aparece só ao capturar (pop-up flutuante) e na loja.

## Loja (Shop.tscn)

Layout em painel lateral sobreposto à cena do Dique (não troca de cena visualmente):

| Seção | Conteúdo |
|---|---|
| Vender peixes | Lista dos peixes no inventário com peso e preço. Clique = vender. |
| Comprar isca | 3 tipos (minhoca, camarão, artificial) com preço e quantidade |
| Upgrade de vara | 3 níveis (bambu → fibra → profissional). Mostra diferença em potência/resistência |
| Upgrade de anzol | 2 níveis. Mostra janela de fisgada aumentada |
| Saldo | Moedas no canto superior |

Estilo: painel de madeira pixelado/pintado, botões grandes, ícones dos itens. Fonte manuscrita.

## Intro Narrativa (Intro.tscn)

| Cena | Duração | Conteúdo |
|---|---|---|
| 1 | 5s | Fade-in: Dique ao amanhecer, neblina, silêncio |
| 2 | 8s | Texto narra (typewriter effect): "Salvador, 20XX. O menino acordou cedo hoje. Vovô disse que hoje era o dia de aprender a pescar." |
| 3 | 5s | Cena: barquinho de remo na margem, menino pequeno de 8 anos |
| 4 | 8s | Texto: "O Dique do Tororó. Onde os orixás guardam os peixes. Cada um deles tem uma história. Cada peixe também." |
| 5 | 3s | Fade-out → transição para FishingSpot |

Texto em PT-BR ou EN conforme locale. Botão "Pular" (Skip) disponível.

## Menus

### Menu Principal (Main.tscn)

- Tela título: arte do Dique ao pôr do sol
- Botões: Novo Jogo / Continuar / Opções / Sair
- Música tema suave

### Menu de Pausa

- Acessível via Esc durante gameplay
- Opções: Continuar, Salvar, Configurações, Sair para Menu

### Configurações

| Categoria | Opções |
|---|---|
| Áudio | Volume música (0-100), Volume SFX (0-100) |
| Idioma | PT-BR / EN |
| Gráficos | Janela/Fullscreen, Resolução |
| Input | Ver controles (read-only no MVP) |

## Inventário de Peixes (FishMenu.tscn)

- Acessível via tecla I durante navegação
- Grid de ícones: cada peixe capturado aparece com contorno (preenchido = capturado, vazio = não capturado)
- Clique mostra: nome, peso, raridade, descrição curta (texto narrativo)
- Peixes lendários têm animação especial no ícone (brilho)

## Fontes

- **HUD/UI**: fonte manuscrita (DALL-E 3 ou Google Font tipo "Patrick Hand" / "Kalam")
- **Títulos**: fonte serifada (tipo "Cinzel" ou "EB Garamond")
- **Diálogo narrativo**: fonte monoespaçada suave (tipo "Cousine")

## Paleta UI

| Elemento | Cor |
|---|---|
| Painel loja | Madeira escura (#3E2C1A) |
| Botões | Azul-claro desbotado (#A8C4D4) |
| Texto principal | Bege claro (#F5E6C8) |
| Destaques | Dourado (#D4A843) |
| Barras (tensão/cansaço) | Vermelho (#C44) / Verde (#5A5) |

## Acessibilidade

- Tamanho de fonte ajustável (configurações)
- Alto contraste toggle (inverte cores do HUD)
- Indicador de mordida visual + sonoro (não só sonoro)

## Wikilinks

[[Tempo de Pesca]] | [[Godot 4]] | [[Stardew Valley]]
