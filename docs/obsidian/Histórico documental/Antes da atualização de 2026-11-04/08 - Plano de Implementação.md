20-07-2026 - Tempo de Pesca — Plano de Implementação

Versão: 1.1.0 | Autor: Cristian
Ecosystem: Game Dev | Estado: plano evolutivo
Hashtags: #game-dev #plano #implementacao #mvp

## Objetivo

Plano evolutivo para concluir um MVP pequeno e polido até janeiro de 2027. Cada passe deve ser delimitado, reversível e validado antes do avanço.

## Princípio de execução

Uma tarefa de implementação somente deve começar após validação de sentido, identificação de riscos, definição de efeitos colaterais aceitáveis e critérios objetivos de aprovação. Tarefas simples devem ser consolidadas em um único prompt.

## Estado atual

| Área | Estado |
|---|---|
| Composição do cenário | Principais erros de posicionamento, duplicação e enquadramento corrigidos |
| Barco e garoto | Asset e estados visuais aprovados; foco deve ser preservado |
| Linha e anzol | Origem e atualização por quadro corrigidas |
| Peixes | Nado horizontal, nadadeiras e escala corrigidos |
| Blur de profundidade | Cidade em 1.5; estátuas e fonte em 0.75 |
| Hierarquia visual | Próxima etapa; iniciar somente pela cidade |
| Escalas dos peixes | Falta captura controlada das quatro classes simultâneas |

## Sequência imediata obrigatória

1. Criar backup local somente dos arquivos que serão alterados.
2. Registrar captura de referência do estado atual.
3. Executar o passe inicial exclusivamente na cidade.
4. Comparar a cidade tratada com a referência, mantendo cena, câmera, barco e estado de gameplay idênticos.
5. Validar posições central, esquerda e direita.
6. Apresentar capturas, parâmetros finais, arquivos alterados, validações técnicas e resultado de desempenho.
7. Interromper o trabalho e aguardar aprovação.

Vegetação, margem, estátuas, fonte, primeiro plano, peixes e novas espécies estão fora desta etapa.

## Riscos

| Risco | Mitigação |
|---|---|
| Ajustes da cidade afetarem as estátuas pelo shader compartilhado | Usar parâmetros neutros por padrão e materiais independentes; ativar cor somente no material da cidade |
| Imagem ficar lavada | Começar pelo limite conservador das faixas e comparar lado a lado |
| Halo em transparências | Preservar acumulação RGB ponderada por alpha e não alterar o canal alpha nos ajustes cromáticos |
| Comparação inválida por enquadramentos diferentes | Repetir exatamente posição de câmera, estado do barco e resolução |
| Regressão de gameplay | Não editar scripts, posições, escalas, parallax, câmera, HUD ou mecânicas |
| Queda de desempenho | Medir no mesmo cenário e confirmar ausência de queda perceptível |

## Próximos Passos

1. Concluir e aprovar o passe inicial da cidade.
2. Decidir, com base nas capturas, se vegetação e margem necessitam de ajuste.
3. Ajustar estátuas e fonte em passe separado, se necessário.
4. Validar as quatro escalas dos peixes simultaneamente.
5. Retomar novas espécies somente após estabilizar a leitura visual da cena.

## Wikilinks

[[Tempo de Pesca]] | [[Godot 4]] | [[04 - Direção de Arte]] | [[09 - Passe de Hierarquia Visual]]
