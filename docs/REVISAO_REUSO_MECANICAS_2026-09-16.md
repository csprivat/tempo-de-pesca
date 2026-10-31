# Revisão de reutilização das mecânicas — 16/09/2026

Diretriz: [DIRETRIZ_REUSO_MECANICAS.md](DIRETRIZ_REUSO_MECANICAS.md).

## Aprovação

Cristian aprovou explicitamente as modificações nesta conversa: “modificações aprovadas”. Esta etapa está concluída e passa a integrar a base aprovada do projeto. A aprovação não especifica quais casos foram testados manualmente; os resultados automatizados e seus limites permanecem descritos abaixo.

Os próximos atos devem reutilizar as implementações compartilhadas desta base. Alterações intencionais dessas mecânicas exigem nova decisão explícita de Cristian; correções de regressão devem restaurar o comportamento aprovado.

## Resultado

Foram encontrados desvios reais mesmo após as auditorias de agosto. A existência de serviços compartilhados não garantia sua utilização completa: a luta do ATO II compartilhava stamina/tensão, mas mantinha outro algoritmo de movimento; a linha recebia tensão zero; WAIT e fisgada tinham regras repetidas nos controladores.

Esses desvios foram corrigidos. As regras extraídas do Dique agora são consumidas pelos dois atos. A revisão não substitui uma aprovação humana do ritmo, dificuldade ou qualidade visual da experiência.

## Matriz de responsabilidade

| Mecânica | Situação encontrada | Resultado |
| --- | --- | --- |
| Mira e carga da vara | Mesmas equações copiadas nos dois controladores | Métodos únicos em `FishingCastModel`; interfaces e animações locais |
| Trajetória aérea e prévia | `FishingCastModel` já era chamado pelos dois atos | Reutilização mantida; sem nova física de arremesso |
| Entrada na água | Retenção de velocidade compartilhada; contato e assentamento definidos por cada mapa | Mantidos os adaptadores geométricos existentes |
| Isca em WAIT | Aceleração compartilhada, mas integração, recolhimento, soltura, retenção de posição e limites repetidos | Um passo completo em `FishingWaitBaitMotionModel.advance`, usando `FishingRetrieveModel` |
| Linha | `FishingLineSimulation` compartilhado, mas ATO II passava tensão zero e não informava recolhimento na luta | ATO II passa tensão normalizada e entrada real de recolhimento |
| Nado e animação do peixe | Os dois atos instanciam `Fish.tscn` e executam `FishAI` | Preservado; geometria, profundidades e parâmetros de espécies continuam no mapa |
| Seleção e reserva da mordida | Ambos chamam `FishBiteCandidateSelector`; aproximação/mordida executadas por `FishAI` | Preservado; ATO II fornece alvo compatível com boca/anzol e costa |
| Janela de fisgada | Fórmula e prioridade do clique duplicadas | `FishingHookRules.resolve` usado pelos dois atos |
| Falha de fisgada | Dique voltava à navegação; ATO II mantinha WAIT | ATO II passa a encerrar a tentativa, seguindo o ciclo do Dique |
| Stamina, tensão, resistência e fuga | Ambos já chamavam `FishingFightRules.advance` | Mantido; ordenação de quebra/fuga/captura alinhada no ATO II |
| Movimento durante a luta | ATO II usava atração/afastamento simples com velocidades locais | `FishingFightMotionModel`, extraído da implementação validada do Dique; inclui resistência, força, inércia, oscilação e recolhimento do peixe esgotado |
| Condição de captura | Predicado compartilhado, com alvo geométrico específico de costa | Mantido `FishingFightRules.is_capture_ready`; corrigido alvo costeiro inalcançável para troféus |
| Medidor de captura | Fórmula repetida | `FishingFightRules.capture_bar_remaining` compartilhado |
| Inventário e gravação da captura | Autoridades compartilhadas, mas transação local repetida; mutação dentro de `assert` no ATO II | `FishingCatchTransaction.commit`, com progressão do ato como callback antes de salvar |
| População | `FishPopulationLifecycle` já compartilhado, com políticas de configuração diferentes | Mantido; inicialização de espécie e tamanho troféu removida de expressões `assert` |
| Persistência/equipamento/narrativa | `GameState`, `SaveManager`, registries e narrativa existente | Preservados; retomada da narrativa e recompensa testadas em novos processos |

## Adaptações locais preservadas explicitamente

- Dique: barco, correnteza, superfície e limites próprios.
- Itacimirim: caminhada, câmera, composição costeira, profundidade inicial visível do terminal, contorno corporal do peixe, alinhamento da boca e animação de desembarque após autorizar a captura.
- O controle vertical de descida do ATO II, aprovado na correção anterior do mouse, continua com prioridade sobre recolhimento simultâneo e sem deslocamento horizontal. Agora essa política é um parâmetro explícito do modelo compartilhado; não há uma segunda integração física no controlador. O Dique conserva seu comportamento anterior.
- O alvo de chegada do ATO II permanece aquático, como na correção de desembarque anteriormente validada. Ele não exige transportar o peixe em FIGHT através da terra até a vara. O predicado compartilhado recebe a distância a esse alvo.
- O mapa continua escolhendo parâmetros de espécies e alcances de detecção. Reutilização não significa igualar dimensões, coordenadas ou velocidades configuradas de todas as espécies.

## Correções complementares ligadas à integração

1. O Bagre troféu pode ocupar corredores separados por uma área central estreita demais para seu corpo. A busca anterior podia escolher um ponto do outro lado dessa barreira. A escolha agora parte do peixe e procura um ponto no corredor contínuo em direção a Arthur. A lei de movimento não foi alterada para contornar esse problema de geometria.
2. Chamadas de inicialização do peixe, configuração do troféu e inclusão no inventário estavam dentro de `assert`. Como as asserções podem ser removidas na distribuição, essas operações agora são executadas explicitamente.
3. A instrução de WAIT persistia durante FIGHT. A apresentação agora mostra a mesma instrução traduzida de luta usada no Dique e esconde a instrução ao sair da fase correspondente.
4. O HUD continua em CanvasLayer 1. Sua transparência deixa peixes visíveis atrás das barras; esta revisão não redesenhou o HUD.

## Validação e limites da evidência

- Comparação com o código original salvo antes desta alteração: 240 amostras de movimento de luta e 200 passos de WAIT do Dique, verificando posição e velocidade. Resultados equivalentes dentro da tolerância numérica do Godot.
- Fluxo exercitado pelos métodos de produção: AIM/CAST → WAIT → aproximação/mordida de `FishAI` → HOOK → FIGHT → captura e salvamento no Dique; no ATO II, todas as quatro espécies, incluindo Bagre narrativo e desembarque.
- Verificações de prioridade da descida, pausa do recolhimento, limiar de captura, quebra/fuga pelas regras compartilhadas, tensão enviada à linha e instrução da luta.
- Save isolado: quatro capturas marinhas persistidas e narrativa marcada pendente pelo fluxo de produção. Outro processo retoma os três planos da Maré Mansa, concede/equipa a vara e conclui o ato. Um terceiro processo confirma a persistência e impede repetição.
- Execução OpenGL Compatibility, 1920×1080, com capturas dos dois mapas e das quatro espécies marinhas; imagens inspecionadas para apresentação de linha, personagem, peixe e HUD.
- Os testes controlam o tempo e posicionam os peixes para selecionar a espécie desejada. Não injetam sucesso de mordida, stamina esgotada ou captura: esses resultados passam pelos métodos de produção. Isso é integração determinística, não uma partida humana nem uma medição de dificuldade/FPS. As capturas gráficas usam estados estabilizados para inspeção.
- Não foi produzido um executável de distribuição. A remoção das mutações de `assert` foi verificada no código e nos fluxos testados, sem alegar teste de exportação release.
- Os saves normais do usuário não foram utilizados. `APPDATA` e `LOCALAPPDATA` foram isolados para todos os testes.

## Como repetir

No PowerShell, a partir do projeto:

```powershell
& .\tests\RunMechanicsReuse.ps1 -GodotPath 'D:\Tempo de Pesca\Godot_v4.7.1-stable_win64.exe\Godot_v4.7.1-stable_win64.exe'
```

O executor verifica ciclos voltados à direita/esquerda no ATO II, retomada narrativa e reinício após conclusão. Falha se encontrar erros de script, código de saída diferente de zero ou ausência da assinatura de sucesso. A única mensagem ambiental tolerada é a falha conhecida de leitura do repositório de certificados do Windows.

`-CompareBaseline` acrescenta a comparação com o snapshot local anterior. Essa opção requer o backup desta sessão; o teste de integração normal independe dele.

## Rastreabilidade local

- Backup anterior: `.validation/mechanics_reuse_20260916/baseline/`.
- Logs: `.validation/mechanics_reuse_20260916/*.log`.
- Capturas: `.validation/mechanics_reuse_20260916/evidence/`.
- Diff contra o backup: `.validation/mechanics_reuse_20260916/changes.diff`.
- Novos serviços: `FishingFightMotionModel`, `FishingHookRules`, `FishingCatchTransaction`.
- Serviços ampliados: `FishingCastModel`, `FishingWaitBaitMotionModel`, `FishingFightRules`.
- Consumidores ajustados: `FishingSpot`, `ArthurFishingFoundation`, `ItacimirimCarapicuEncounter`.

O diretório `.validation` contém `.gdignore` para impedir a importação dos backups como scripts ativos. Não houve commit: o diretório Git local não foi reparado nesta tarefa.

## Regra para próximos atos

O próximo ato deve consumir esses mesmos serviços. Uma nova regra de física ou interação dentro do controlador de mapa exige demonstrar por que não pertence ao núcleo compartilhado. Alterações intencionais do comportamento aprovado continuam sujeitas à decisão explícita de Cristian.
