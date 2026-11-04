20-07-2026 - Tempo de Pesca — Passe de Hierarquia Visual

Versão: 1.0.0 | Autor: Cristian
Ecosystem: Game Dev | Estado: aprovado para experimento inicial da cidade
Hashtags: #game-dev #direcao-visual #shader #validacao #godot

## Objetivo

Construir profundidade e prioridade de leitura por meio da combinação de nitidez, saturação, contraste, luminosidade e perspectiva atmosférica. O passe não altera a composição nem a mecânica da cena.

## Escopo da primeira execução

Somente `StableBackground/CityArtwork` e os recursos estritamente necessários ao seu material podem ser modificados. O blur atual deve permanecer em 1.5.

O primeiro experimento cromático deve usar valores conservadores:

- saturação: 0.80, equivalente a redução de 20%;
- contraste: 0.85, equivalente a redução de 15%;
- tonalidade: neutra;
- luminosidade: neutra;
- blur: 1.5.

A tonalidade fria não deve ser introduzida no primeiro teste. Ela somente será considerada após comparação, caso a cidade ainda não pareça suficientemente distante.

## Implementação esperada

- Ampliar `shaders/city_blur.gdshader` com parâmetros genéricos de saturação, contraste, tonalidade e luminosidade.
- Manter valores padrão neutros para compatibilidade com o material das estátuas.
- Criar um booleano de Inspector, por material, que habilite ou desabilite apenas os ajustes cromáticos.
- Manter o blur ativo durante a comparação antes/depois.
- Configurar os novos parâmetros somente em `ShaderMaterial_city_blur` de `FishingSpot.tscn`.
- Não criar shader adicional, não editar PNG e não editar scripts.

## Comparação visual inicial

A primeira comparação deve ser feita na posição central do mapa, em 1920×1080, com o barco parado no mesmo ponto e no mesmo estado de animação.

| Variante | Configuração |
|---|---|
| A — referência | Blur 1.5; ajustes cromáticos desativados |
| B — cidade tratada | Blur 1.5; saturação 0.80; contraste 0.85; tonalidade e luminosidade neutras |

As capturas A e B devem ter enquadramento e estado idênticos. Após essa comparação, registrar a variante B nas posições esquerda e direita para verificar consistência ao longo do mapa.

## Critérios de aprovação

- O barco e o garoto são percebidos primeiro em até dois segundos.
- Linha, anzol e peixes permanecem legíveis.
- A cidade parece mais distante sem perder a identidade do Dique.
- A imagem continua rica e colorida, sem aspecto lavado.
- Vegetação, margem, estátuas, fonte, água e primeiro plano permanecem visualmente idênticos à referência.
- Não existem halos escuros, recortes, vazamentos ou alteração de alpha.
- Esquerda, centro e direita permanecem consistentes.
- Não existem alterações de posição, escala, parallax, câmera, HUD, scripts ou mecânicas.
- O console não apresenta erro ou aviso novo.
- Não existe queda perceptível de desempenho no mesmo cenário de teste.

## Evidências obrigatórias

- Lista dos arquivos modificados.
- Local e identificação do backup criado.
- Captura central A antes do tratamento.
- Captura central B após o tratamento.
- Capturas da variante B à esquerda e à direita.
- Valores finais de todos os parâmetros do material da cidade.
- Resultado da importação/abertura headless e do teste de execução.
- Comparação de desempenho no mesmo ponto e nas mesmas condições, usando uma métrica disponível e repetível.
- Confirmação explícita de que os elementos fora de escopo não foram modificados.

## Restrições

- Não fazer commit.
- Não gerar ZIP.
- Não avançar para vegetação, margem, estátuas, fonte, primeiro plano ou peixes.
- Não realizar correções oportunistas fora do escopo.
- Encerrar após apresentar as evidências e aguardar aprovação.

## Wikilinks

[[02 - Arquitetura Técnica]] | [[04 - Direção de Arte]] | [[08 - Plano de Implementação]]
