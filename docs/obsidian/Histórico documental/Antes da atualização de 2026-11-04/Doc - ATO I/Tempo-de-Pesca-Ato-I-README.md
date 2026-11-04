# Tempo de Pesca — Documentação Técnica do Ato I

**Versão da documentação:** 1.0  
**Data de consolidação:** 23 de julho de 2026  
**Estado do produto:** Ato I concluído e validado em execução  
**Mapa:** Dique do Tororó — Salvador, Bahia  
**Engine de referência:** Godot 4.7.1, renderização OpenGL

## 1. Objetivo

Este conjunto documenta a arquitetura, os sistemas de jogo, o conteúdo, a
persistência e os critérios de validação do primeiro ato de **Tempo de Pesca**.

O Ato I estabelece a base reutilizável do jogo:

- navegação de barco em um mapa lateral;
- ciclo completo de pesca;
- população dinâmica de peixes;
- quatro espécies e quatro categorias de tamanho;
- inventário de espécimes;
- loja, moedas e iscas permanentes;
- progressão por descoberta de espécies;
- salvamento local tolerante a falhas;
- conclusão persistente do ato.

## 2. Escopo funcional entregue

O fluxo principal validado é:

```mermaid
flowchart TD
    A["Navegar no Dique"] --> B["Escolher local e isca"]
    B --> C["Arremessar"]
    C --> D["Aguardar fisgada"]
    D --> E["Lutar com o peixe"]
    E --> F["Capturar espécime"]
    F --> G["Guardar no inventário"]
    G --> H["Vender na loja"]
    F --> I["Registrar espécie"]
    I --> J{"Quatro espécies?"}
    J -- "Não" --> A
    J -- "Sim" --> K["Concluir Ato I"]
```

O ato é concluído quando o jogador captura ao menos um exemplar de cada
espécie:

1. Tilápia;
2. Tambaqui;
3. Tucunaré;
4. Carpa.

A descoberta é permanente. Vender o espécime não remove a espécie do
progresso, e a conclusão do ato não regride.

## 3. Organização desta documentação

| Arquivo | Conteúdo |
| --- | --- |
| [Tempo-de-Pesca-Ato-I-01-Arquitetura.md](Tempo-de-Pesca-Ato-I-01-Arquitetura.md) | Componentes, cenas, scripts, camadas, câmera e responsabilidades |
| [Tempo-de-Pesca-Ato-I-02-Gameplay-e-Sistemas.md](Tempo-de-Pesca-Ato-I-02-Gameplay-e-Sistemas.md) | Máquina de estados, arremesso, peixes, luta e captura |
| [Tempo-de-Pesca-Ato-I-03-Conteudo-e-Progressao.md](Tempo-de-Pesca-Ato-I-03-Conteudo-e-Progressao.md) | Espécies, tamanhos, iscas, economia, inventário e conclusão |
| [Tempo-de-Pesca-Ato-I-04-Persistencia.md](Tempo-de-Pesca-Ato-I-04-Persistencia.md) | Estado durável, esquema lógico, gatilhos, gravação e recuperação |
| [Tempo-de-Pesca-Ato-I-05-Validacao-e-Estado-Final.md](Tempo-de-Pesca-Ato-I-05-Validacao-e-Estado-Final.md) | Matriz de validação, regressões resolvidas, limites e próximos cuidados |

## 4. Fontes de verdade

Esta documentação consolida as decisões arquiteturais e os resultados de
validação do Ato I. Em caso de divergência:

1. o comportamento validado em execução define a experiência esperada;
2. `GameState.gd` define o estado permanente em memória;
3. `FishingSpot.gd` define a orquestração do mapa e do ciclo de pesca;
4. `FishAI.gd` define o comportamento dos peixes;
5. `SaveManager.gd` define a serialização, validação e recuperação do save;
6. cenas e recursos do projeto definem os valores concretos não registrados
   aqui.

Não se deve copiar para atos futuros um valor numérico apenas porque ele
apareceu em uma versão intermediária. Os valores finais do código prevalecem,
especialmente no balanceamento da luta.

## 5. Convenções

- Identificadores técnicos e nomes de arquivos aparecem em `monoespaçado`.
- Valores em pixels referem-se ao espaço de mundo, salvo indicação contrária.
- “Permanente” significa persistido entre reinicializações.
- “Transitório” significa válido apenas durante a sessão ou a tentativa atual.
- “Espécime” é uma captura individual; “espécie descoberta” é progresso
  permanente.

## 6. Fora do escopo do Ato I

Não fazem parte desta entrega:

- novos mapas ou atos;
- múltiplos perfis ou slots de save;
- sincronização em nuvem;
- conquistas;
- criptografia do save;
- interface de salvamento manual;
- expansão de espécies, iscas ou equipamentos;
- polimento adicional posterior ao marco de conclusão.
