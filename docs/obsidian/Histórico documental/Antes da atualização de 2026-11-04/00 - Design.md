20-07-2026 - Tempo de Pesca — Design Principal

Versão: 1.1.0 | Autor: Cristian
Ecosystem: Game Dev | Estado: alpha em desenvolvimento
Hashtags: #game-dev #godot #pesca #jogo #presente #projeto

## Objetivo

Jogo de pesca 2.5D (visão lateral) para presente ao filho do Cristian em janeiro de 2027, quando ele completará 15 anos. A visão narrativa prevê 4 atos (8→10→12→14 anos). O MVP é um ato completo no Dique do Tororó.

A prioridade de produção é entregar uma experiência pequena, funcional, estável, visualmente bonita e com gameplay madura. Conteúdo adicional não deve comprometer o polimento do núcleo jogável.

## Contexto

- Cristian sem experiência em desenvolvimento de jogos
- Stack: Godot 4.7.1 + GDScript + OpenGL Compatibility + VSCode
- Arte: digital pintada (não pixel art), gerada via ChatGPT Pro (DALL-E 3)
- Colaboração: o agente de desenvolvimento implementa tarefas delimitadas; Cristian valida cada etapa antes do avanço
- Plataforma alvo: Windows x64

## Documentação do Projeto

| Nota | Conteúdo |
|---|---|
| [[01 - Conceito e Escopo]] | Visão, MVP, escopo por release |
| [[02 - Arquitetura Técnica]] | Engine, estrutura de pastas, singletons, ciclo de cena |
| [[03 - Mecânica de Pesca]] | 4 fases: navegação, arremesso, espera, fisgar+recolher |
| [[04 - Direção de Arte]] | Estilo, paleta, parallax layers, prompt DALL-E 3 |
| [[05 - Referência Dique do Tororó]] | Pesquisa visual, elementos icônicos, prompt seed |
| [[06 - UI-UX]] | HUD, loja, intro narrativa, menus, fontes, paleta UI |
| [[07 - Áudio]] | Música ambiental, SFX, buses de áudio, fontes |
| [[08 - Plano de Implementação]] | Estado atual, prioridades e sequência de trabalho |
| [[09 - Passe de Hierarquia Visual]] | Diretrizes técnicas, etapas e critérios de validação visual |

## Decisões Chave

| # | Decisão | Racional |
|---|---|---|
| 1 | Godot 4 + GDScript | Grátis, IA-friendly, ParallaxBackground nativo |
| 2 | Arte digital pintada (não pixel art) | ChatGPT Pro gera bem, maior resolução solicitada |
| 3 | Dique do Tororó como 1º mapa | Identidade local forte (orixás, Fonte Nova) |
| 4 | 1 fase jogável como MVP | Evitar inflar escopo — evoluir por release |
| 5 | PT-BR + EN multi-idioma | Sistema nativo Godot (CSV → .translation) |
| 6 | Mecânica de habilidade física | Mirar/arremessar/recolher — ativa, não QTE |
| 7 | 2.5D com parallax | Imersão, 5 layers de profundidade |
| 8 | Escopo pequeno e polido | Reduzir risco de uma entrega ampla e incompleta em janeiro de 2027 |
| 9 | Validação incremental | Isolar uma variável visual por passe e comparar antes/depois |
| 10 | Assets originais preservados | Ajustes visuais reversíveis por shader e materiais, sem edição destrutiva dos PNGs |

## Estado atual resumido

O cenário principal, o barco, o garoto e o ciclo visual de pesca já estão integrados. Os principais erros de composição e animação foram corrigidos. O trabalho atual está concentrado em hierarquia visual e validação controlada das quatro classes de tamanho dos peixes.

O passe de hierarquia visual precede a produção de novas espécies. A primeira intervenção é exclusiva da cidade; vegetação, margem, estátuas, fonte e elementos de gameplay somente poderão ser alterados em etapas posteriores e após validação.

## Wikilinks

[[Godot 4]] | [[GDScript]] | [[Dique do Tororó]] | [[ChatGPT Pro]] | [[delegate_task]]
