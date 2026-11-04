18-07-2026 - Tempo de Pesca — Mecânica de Pesca

Versão: 1.0.0 | Autor: Cristian (via Hermes Agent / RolandoLero)
Ecosystem: Game Dev | Skill: brainstorming
Hashtags: #game-dev #mecanica #pesca #gameplay

## Visão Geral

A mecânica de pesca tem 4 fases sequenciais. Foco em habilidade física (mirar, arremessar, recolher), não QTE.

## Fase 1: Navegação (barco no Dique)

- Personagem rema pelo lago (setas/WASD). Câmera segue o barco em visão lateral.
- Sparkles na água indicam zonas de peixes (random spawn por sessão).
- Jogador posiciona o barco sobre uma zona e para de remar → entra modo pesca.

## Fase 2: Arremesso (mirar + lançar)

- Câmera muda para visão split (20% acima da água / 80% abaixo).
- Jogador mira com linha pontilhada que angula a partir da vara. Segura botão direito do mouse para carregar potência → solta para arremessar.
- Iscas possuem tamos e pesos associados: isca leve (de superfície/bóia); isca média - peso médio afunda devagar; isca grande - peso maior afunda rapidamente;
- Sinker (peso) voa em arco e cai na água. Profundidade máxima é controlada pelo jogador: botão direito do mouse: puxa isca; botão esquerdo: afunda a isca (de acordo com o peso da isca).
- Linha fica ativa — anzol desce verticalmente até a profundidade do arremesso.

## Fase 3: Espera (peixes reagem)

- Peixes se movem em patterns de AI (swim path + atração ao anzol com isca).
- Quando um peixe se aproxima do anzol e a isca é do tipo que ele aceita, entra em "interessado" → morde.
- Durante a espera, a linha tensiona levemente quando peixes menores encostam (red herring — não é a fisgada).

## Fase 4: Fisgar + Recolher (minigame de habilidade)

- Quando o peixe morde (indicador visual: linha treme + som), jogador aperta Botão direito do mouse para fisgar.
- Se acerta o timing (janela ~500ms), começa o recolher.
- Recolher é um tug-of-war:
  - Segura botão direito do mouse para puxar, solta para descansar a linha quando a barra de tensão da linha aumenta
  - Barra de **tensão da linha**: se encher, linha arrebenta (perde o peixe)
  - Barra de **cansaço do peixe**: diminui conforme você puxa no momento certo
- Peixe é capturado quando cansaço chega a 0. Peixes maiores têm mais resistência e força.

## Peixes do Dique (MVP — 6 espécies locais)

| Peixe    | Raridade | Peso médio | Comportamento                                |
| -------- | -------- | ---------- | -------------------------------------------- |
| Tilápia  | Comum    | 0.5-1.5kg  | Morde rápido, pouca resistência              |
| Cará     | Comum    | 0.3-0.8kg  | Morde e cospe — timing apertado              |
| Tainha   | Incomum  | 1-3kg      | Nada em cardume, resistência média           |
| Carpa    | Incomum  | 1-2.5kg    | Ativo à noite (MVP: sempre ativo)            |
| Surubim  | Raro     | 3-8kg      | Resistência alta, força forte                |
| Tucunaré | Lendário | 5-12kg     | Só aparece com isca específica, luta intensa |

## Isca (3 tipos no MVP)

| Isca | Custo | Atrai |
|---|---|---|
| Minhoca | Barata | Comuns (tilápia, cará) |
| Camarão | Média | Incomuns (tainha, pacamã) |
| Artificial | Cara | Raros + lendário (surubim, dourado) |

Cada peixe tem preferência. Errar isca = peixe ignora.

## Loja

- Vender peixes por peso × raridade = moedas
- Comprar: isca, upgrade de vara (maior potência de arremesso, linha mais resistente), upgrade de anzol (maior janela de fisgada)

## Wikilinks

[[Tempo de Pesca]] | [[Godot 4]] | [[FishAI]]
