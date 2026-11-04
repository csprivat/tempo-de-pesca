> [!important] Alcance atualizado em 04/11/2026
> Este documento preserva o marco técnico anterior do ato. Não é uma descrição integral da versão atual. Em divergências, consultar [[Tempo_de_Pesca_GDD_v1.0]] e as notas consolidadas. O original sem este aviso foi preservado em Histórico documental.

## Atualização de estado — 04/11/2026

O estado atual possui três atos, áudio e controle integrados, equipamentos compráveis, mapa regional e encerramento. Os nomes antigos de pastas, preços, fórmulas e afirmações de recursos futuros precisam ser lidos como históricos. Save atual é schema 2 em act_1_save.json. A luta atual possui variação por captura; margem permite recuperação limitada de stamina antes da exaustão. Consulte [[03 - Mecânica de Pesca]], [[10 - Economia e Equipamentos]] e [[11 - Validação e Entrega Windows]].

---

# Tempo de Pesca — Validação e Estado Final do Ato I

## 1. Estado do marco

Em 23 de julho de 2026, o Ato I foi declarado concluído após validação em
execução do ciclo completo, incluindo a captura das quatro espécies e o painel
final.

O marco cobre:

- mapa e câmera;
- navegação;
- arremesso e linha;
- população dinâmica;
- fisgada, luta e captura;
- quatro espécies e quatro escalas;
- inventário;
- loja, moedas e iscas;
- persistência;
- descoberta de espécies;
- conclusão do ato.

## 2. Matriz de aceitação

| Área | Critério | Estado |
| --- | --- | --- |
| Inicialização | Jogo entra em `NAVIGATE` | Validado |
| Navegação | Barco percorre a faixa útil e câmera acompanha | Validado |
| Câmera | Transição entre navegação e pesca | Validado |
| Arremesso | Mira, trajetória, água e linha coerentes | Validado |
| População | Entrada pelos dois lados e reposição dinâmica | Validado |
| Continuidade | Captura não remove a população restante | Validado |
| Espécimes | Pequeno, médio, grande e troféu legíveis | Validado |
| Fisgada | Peixe elegível entra no ciclo uma vez | Validado |
| Luta | Tensão, alívio, estamina e ruptura funcionam | Validado |
| Carpa | Ciclo de luta capturável após balanceamento | Validado no marco final |
| Captura | Estamina esgotada + distância de `150 px` | Validado |
| Inventário | Espécimes persistem e novos IDs não colidem | Validado |
| Venda | Inventário diminui e moedas aumentam | Validado |
| Moedas | Saldo persiste após reinício | Validado |
| Iscas | Desbloqueio e seleção persistem | Validado |
| Progresso | Descoberta permanece após venda | Validado |
| Conclusão | Quatro espécies concluem o Ato I | Validado |
| Persistência final | Conclusão não regride após reinício | Validado no encerramento do ato |

## 3. Checklist funcional consolidado

### 3.1 Sessão nova

- iniciar sem save;
- confirmar padrões;
- confirmar fase `NAVIGATE`;
- confirmar ausência de mensagens ou estados antigos.

### 3.2 Pesca

- navegar para ambos os lados;
- observar reposição local de peixes;
- mirar e arremessar;
- aguardar, fisgar, lutar e capturar;
- testar ruptura intencional;
- repetir com tamanhos diferentes.

### 3.3 Luta

- confirmar que estamina não aumenta;
- alternar recolher e soltar;
- confirmar alívio útil da tensão;
- confirmar progresso líquido positivo;
- esgotar estamina fora de `150 px` sem captura;
- aproximar o peixe exausto;
- confirmar indicador terminal e `CATCH` imediato.

### 3.4 Economia e save

- capturar dois espécimes;
- vender apenas parte;
- reiniciar;
- confirmar saldo e itens restantes;
- capturar novamente;
- confirmar novo ID;
- desbloquear e selecionar isca;
- reiniciar e confirmar posse/seleção;
- vender todos os peixes;
- confirmar que as espécies continuam descobertas.

### 3.5 Conclusão

- capturar Tilápia, Carpa, Tambaqui e Tucunaré;
- confirmar conclusão uma única vez;
- validar painel e controles;
- reiniciar;
- confirmar conclusão permanente;
- continuar ou vender sem regressão.

## 4. Regressões relevantes resolvidas

### 4.1 Apresentação e profundidade

- fundo excessivamente saturado;
- camadas competindo com o gameplay;
- blur alterando alpha;
- posicionamento inadequado de margens e primeiro plano;
- escala insuficiente do barco.

### 4.2 Linha e personagem

- origem da linha fora da ponta da vara;
- arco rígido;
- linha estática durante animações;
- transformações conflitantes na pose.

### 4.3 Peixes

- desaparecimento da população após captura;
- criação por apenas um lado;
- falta de reposição ao navegar;
- proporções inconsistentes entre categorias.

### 4.4 Persistência

- saldo pós-venda retornando a zero;
- promoção do temporário sobre arquivo existente no Windows;
- possibilidade de validar um arquivo sem confirmar o ativo;
- risco de `next_catch_id` desatualizado;
- risco de progresso depender do inventário já vendido.

### 4.5 Luta

- recuperação indevida de estamina ao soltar;
- indicador terminal sem condição completa;
- bloqueio artificial em `1%`;
- Carpa com ciclo de tensão/progresso desfavorável;
- convergência insuficiente até a zona de captura.

Os valores usados em correções intermediárias não são referência de
balanceamento. O estado final validado e os arquivos atuais são as fontes
corretas.

## 5. Riscos para manutenção

| Risco | Proteção recomendada |
| --- | --- |
| Duplicar estado em UI | Rótulos e painéis devem ler `GameState` |
| Salvar antes da mutação | Snapshot somente após transação concluída |
| Regressão da conclusão | Flag monotônica e progresso independente do inventário |
| Misturar coordenadas | Comparar peixe e vara no mesmo espaço |
| Reintroduzir estamina regenerativa | Manter contrato monotônico durante `FIGHT` |
| Balancear apenas por HUD | Validar equações e movimento real |
| Quebrar saves | Versionar esquema antes de alterar campos |
| Duplicar lógica por mapa | Extrair configuração e reutilizar núcleo |
| Alterar arte sem escala real | Validar no zoom e tamanho de gameplay |

## 6. Critérios para considerar uma mudança segura

Toda alteração posterior no núcleo do Ato I deve:

1. declarar o sistema afetado;
2. preservar o contrato dos sistemas não relacionados;
3. criar backup antes da edição;
4. evitar reformatação ampla;
5. usar tipagem explícita em novas declarações GDScript;
6. executar verificação estática;
7. executar um teste runtime focado;
8. repetir somente os testes de regressão diretamente afetados;
9. registrar valores anteriores e novos quando houver balanceamento.

## 7. Limites desta documentação

O material registra a arquitetura aprovada e os resultados conhecidos. Ele não
substitui:

- inspeção dos arquivos atuais antes de editar;
- documentação automática de APIs;
- inventário exato de todos os nós da cena;
- tabela completa de preços e compatibilidade;
- valores finais de taxas de luta não registrados no histórico consolidado.

Esses detalhes devem ser extraídos do projeto vigente quando uma futura etapa
precisar modificá-los.

## 8. Próximo marco recomendado

O Ato I deve ser tratado como baseline estável. Antes de iniciar o Ato II:

- marcar uma versão recuperável do projeto;
- registrar o build usado na validação;
- preservar o save de teste;
- separar configuração reutilizável de conteúdo específico do Dique;
- definir o próximo mapa, espécies, objetivo e variações sem alterar o núcleo
  validado.

Nenhuma dessas ações faz parte do Ato I concluído; são apenas condições de
entrada recomendadas para a próxima fase.
