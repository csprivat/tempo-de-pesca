> [!important] Alcance atualizado em 04/11/2026
> Este documento preserva o marco técnico anterior do ato. Não é uma descrição integral da versão atual. Em divergências, consultar [[Tempo_de_Pesca_GDD_v1.0]] e as notas consolidadas. O original sem este aviso foi preservado em Histórico documental.

## Atualização de estado — 04/11/2026

O estado atual possui três atos, áudio e controle integrados, equipamentos compráveis, mapa regional e encerramento. Os nomes antigos de pastas, preços, fórmulas e afirmações de recursos futuros precisam ser lidos como históricos. Save atual é schema 2 em act_1_save.json. A luta atual possui variação por captura; margem permite recuperação limitada de stamina antes da exaustão. Consulte [[03 - Mecânica de Pesca]], [[10 - Economia e Equipamentos]] e [[11 - Validação e Entrega Windows]].

---

# Tempo de Pesca — Persistência do Ato I

## 1. Objetivo

A persistência conserva apenas o progresso permanente do jogador e garante que
uma falha de arquivo não interrompa a inicialização.

Responsabilidades:

- `GameState.gd`: proprietário do estado autoritativo;
- `SaveManager.gd`: armazenamento, validação e recuperação;
- scripts de gameplay/loja: executam mutações e solicitam o save.

O carregamento ocorre uma vez durante a inicialização, antes que
`FishingSpot` ou a loja consumam a progressão.

## 2. Estado persistido

O esquema lógico de versão 1 contém:

| Campo lógico | Tipo | Regra |
| --- | --- | --- |
| `schema_version` | inteiro | Deve ser `1` |
| `coins` | inteiro | Não negativo |
| `fish_inventory` | lista | Espécimes válidos, IDs únicos |
| `next_catch_id` | inteiro | Maior que todo ID restaurado |
| iscas desbloqueadas | coleção de IDs | Apenas identificadores canônicos |
| `current_bait` | ID de isca | Deve estar desbloqueada |
| espécies capturadas | coleção de IDs | Apenas identificadores canônicos, sem duplicatas |
| `act_1_completed` | booleano | Monotônico; não regride |

Os nomes concretos dos campos de coleção devem ser preservados conforme a
implementação vigente do `GameState`/`SaveManager`. Esta tabela descreve o
contrato estável e não autoriza renomear chaves sem estratégia de migração.

### 2.1 Entrada de inventário

Cada entrada precisa restaurar um espécime coerente, incluindo identidade,
espécie, tamanho/peso e os dados usados pela loja. Não se deve aceitar
parcialmente uma entrada malformada.

## 3. Estado não persistido

Não é salvo:

- fase atual;
- arremesso, fisgada ou luta ativa;
- tensão e estamina;
- peixes instanciados;
- reservas de encontro;
- mensagens temporárias;
- timers e tweens;
- animações;
- loja aberta;
- posição do barco;
- posição/zoom corrente da câmera.

Assim, toda inicialização começa em `NAVIGATE`, sem retomar uma tentativa
interrompida.

## 4. Gatilhos de salvamento

O save é solicitado imediatamente após uma mutação permanente bem-sucedida:

| Evento | Estado alterado |
| --- | --- |
| Captura consolidada | Inventário, ID seguinte, espécie descoberta e possível conclusão |
| Venda concluída | Moedas e inventário |
| Isca desbloqueada/comprada | Moedas e posse de iscas |
| Isca selecionada | Seleção atual |
| Ato concluído | Flag permanente de conclusão |

Um save de saída pode existir como proteção secundária, mas nunca é o único
mecanismo. A aplicação não salva a cada frame nem durante simples atualização
visual.

## 5. Ordem de inicialização

```mermaid
sequenceDiagram
    participant App as Aplicação
    participant Save as SaveManager
    participant State as GameState
    participant Scene as FishingSpot
    App->>Save: carregar uma vez
    Save->>Save: validar ativo
    alt ativo válido
        Save->>State: aplicar snapshot
    else ativo inválido
        Save->>Save: tentar backup
        alt backup válido
            Save->>State: aplicar backup
        else sem fonte válida
            Save->>State: manter padrões
        end
    end
    App->>Scene: construir gameplay e loja
    Scene->>State: ler estado restaurado
```

Depois da aplicação do snapshot, nenhuma inicialização posterior pode zerar
moedas, inventário ou progresso.

## 6. Validação de entrada

Antes de aplicar o arquivo:

1. validar o objeto raiz;
2. validar a versão do esquema;
3. validar tipos esperados;
4. normalizar números JSON inteiros válidos;
5. rejeitar valores negativos ou fracionários onde se espera inteiro;
6. validar espécimes e unicidade dos IDs;
7. validar espécies e iscas nos registros canônicos;
8. garantir que a isca selecionada pertence ao jogador;
9. remover/rejeitar duplicatas de progresso;
10. reparar `next_catch_id`;
11. validar a flag de conclusão;
12. aplicar o snapshot como unidade coerente.

Números JSON que representam valores inteiros podem chegar com outro subtipo de
`Variant`. Eles são aceitos somente quando:

- são finitos;
- representam um número inteiro;
- respeitam a faixa válida;
- podem ser convertidos ao tipo canônico sem perda.

## 7. Coerência da progressão

Regras obrigatórias:

- espécies descobertas não são recalculadas apenas pelo inventário;
- vender um espécime não remove a descoberta;
- inventário vazio pode coexistir com progresso completo;
- a conclusão não depende de manter os quatro peixes;
- `act_1_completed = true` não regride por estado derivado incompleto;
- dados desconhecidos não causam crash.

## 8. Gravação atômica

Fluxo esperado:

1. produzir snapshot do estado autoritativo já atualizado;
2. serializar em arquivo temporário;
3. concluir e fechar a escrita;
4. reler e validar o temporário;
5. preservar uma cópia válida anterior como backup;
6. promover o temporário para arquivo ativo;
7. reler e validar o arquivo ativo;
8. considerar o save bem-sucedido apenas se o ativo contiver o estado esperado;
9. restaurar o backup se a promoção falhar.

No Windows, a substituição de um arquivo existente exige tratamento explícito.
A implementação corrigida não deve relatar sucesso apenas porque o temporário
foi escrito.

## 9. Seleção da fonte e recuperação

Ordem determinística:

1. arquivo ativo válido;
2. último backup válido;
3. padrões do jogo.

Casos:

| Situação | Resultado |
| --- | --- |
| Primeiro início, sem save | Padrões, sem erro ao jogador |
| Ativo válido | Carregar ativo |
| Ativo ilegível e backup válido | Carregar backup |
| Ambos inválidos | Registrar diagnóstico e iniciar com padrões |
| Temporário residual | Preservar para diagnóstico; não tratá-lo como sucesso sem validação |

Um save parcialmente malformado não é aplicado campo a campo se isso puder
criar uma progressão contraditória.

## 10. Venda e persistência de moedas

A regressão mais importante corrigida no Ato I ocorria no caminho:

```text
venda → GameState → snapshot → arquivo ativo → carga → loja
```

O contrato final exige:

- receita aplicada antes do snapshot;
- snapshot com saldo pós-venda e inventário pós-venda;
- arquivo temporário fechado;
- promoção segura no Windows;
- leitura de confirmação do arquivo ativo;
- carga de uma única fonte;
- nenhuma redefinição posterior para zero;
- rótulo da loja lendo `GameState`.

O saldo após venda e o saldo acumulado foram validados entre reinicializações.

## 11. Diagnóstico

Mensagens de diagnóstico de baixo volume devem identificar:

- confirmação da transação de venda;
- saldo presente no início do save;
- validação do arquivo ativo;
- operação exata que falhou;
- fonte escolhida no carregamento;
- saldo aplicado ao estado.

Não devem ser registrados dados a cada frame nem informações transitórias sem
utilidade para recuperação.

## 12. Restrições

O Ato I não implementa:

- múltiplos slots;
- sincronização em nuvem;
- seleção de perfil;
- criptografia;
- salvamento manual;
- migrações além da versão 1.

Qualquer expansão futura do esquema deve definir versão e migração antes de
alterar os campos existentes.
