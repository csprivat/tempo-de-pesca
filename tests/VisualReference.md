# Referência visual dos três mapas e da loja

Fixture em `VisualReference.gd`/`.tscn`, sem mudanças em scripts, cenas ou arte de produção. Requer Godot 4.8 e usa Compatibility/OpenGL. Os testes aceitam o caminho do executável de console por `-GodotPath` ou pela variável de ambiente `GODOT4`. Sem esses parâmetros, procuram `godot` no PATH. A captura força o modo janela antes do redimensionamento para respeitar a resolução solicitada mesmo com o jogo configurado para tela cheia.

## Executar

Na raiz do projeto, em PowerShell:

```powershell
./tests/RunVisualReference.ps1 -Headless -Label technical
./tests/RunVisualReference.ps1 -Label baseline
./tests/RunVisualReference.ps1 -Label repeat
./tests/CompareVisualReference.ps1 -Reference baseline -Candidate repeat
```

Se necessário, informar o executável disponível com `-GodotPath`. O runner valida sua versão. Cada execução usa APPDATA/LOCALAPPDATA em `.validation/visual-reference/<label>/<resolução>/profile`, e restaura as variáveis ao terminar. Não carregar o fixture diretamente com perfil pessoal: os autoloads carregam saves antes da inicialização da cena. O runner é o ponto de entrada seguro.

Para o comparativo depois de uma alteração, usar `-Label after` e comparar `baseline` com `after`. Não sobrescrever `baseline` durante o refinamento. Pixels diferentes são esperados após alterações; mudanças de câmera, atores ou dimensões invalidam o enquadramento e fazem a comparação falhar.

## Contrato fixo

| Captura | Ator principal (mundo) | Câmera (centro) | Zoom |
| --- | --- | --- | --- |
| Dique | Barco/Arthur: 1920, 530 | 1920, 540 | 1 |
| Itacimirim | Arthur: 1920, 953; Fábio: 1468, 663 | 1920, 510 | 1,0588236 |
| Pituaçu | Arthur: 2040, 1015; Cristian: 1530, 920 | 1920, 527,5 | 1,0236968 |
| Loja | Aba Varas, 850 moedas, scroll inicial, foco na aba | Interface integral | Layout nativo |

Saídas: oito PNGs, quatro em 1920×1080 e quatro em 1280×720. A imagem é capturada diretamente do viewport na resolução real, sem redimensionamento posterior. Os manifestos registram dimensões, posições, zoom, engine e perfil. O runner registra argumentos e logs por resolução.

Estado fixo de navegação, seed global 20261118, cena sem ticks de física/processamento, animações no quadro zero, clocks de ambiente no início, câmera sem smoothing. Shaders baseados em TIME recebem cópias locais ao teste com TIME=0. A interface mantém o tamanho de design nativo e o escalonamento normal. Esses controles existem apenas no fixture e não alteram a experiência do jogador.

## Execução de 18/11/2026

Base de código: HEAD `e0fab8a` mais os scripts deste fixture e arquivos locais já existentes. Importação/parsing headless: saída 0. Smoke headless nas duas resoluções: saída 0. Captura OpenGL nas duas resoluções, repetida em processos/perfis separados: saída 0, oito PNGs idênticos por SHA-256 e mesmo enquadramento nos manifestos. Capturas inspecionadas nas duas resoluções. Nenhuma exportação Windows, commit ou envio ao GitHub foi realizado.

Limitações: alguns processos registraram quatro instâncias ObjectDB e dois recursos ainda em uso ao encerrar; os logs completos são preservados. O runner tolera somente essa mensagem específica de recursos no encerramento, sem tolerar outros erros. Não houve correção de lifecycle nesta etapa. A igualdade de hashes vale para este renderer/GPU/driver; não garante igualdade binária em outro hardware. A referência é estática de navegação/loja e não valida animação, pesca ou todos os estados possíveis da UI. Não representa nova captura do pacote Windows distribuído.
