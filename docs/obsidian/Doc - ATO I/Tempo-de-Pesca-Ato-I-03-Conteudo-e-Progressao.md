> [!important] Alcance atualizado em 04/11/2026
> Este documento preserva o marco técnico anterior do ato. Não é uma descrição integral da versão atual. Em divergências, consultar [[Tempo_de_Pesca_GDD_v1.0]] e as notas consolidadas. O original sem este aviso foi preservado em Histórico documental.

## Atualização de estado — 04/11/2026

O estado atual possui três atos, áudio e controle integrados, equipamentos compráveis, mapa regional e encerramento. Os nomes antigos de pastas, preços, fórmulas e afirmações de recursos futuros precisam ser lidos como históricos. Save atual é schema 2 em act_1_save.json. A luta atual possui variação por captura; margem permite recuperação limitada de stamina antes da exaustão. Consulte [[03 - Mecânica de Pesca]], [[10 - Economia e Equipamentos]] e [[11 - Validação e Entrega Windows]].

---

# Tempo de Pesca — Conteúdo, Economia e Progressão do Ato I

## 1. Ambientação

O Ato I ocorre no Dique do Tororó, em Salvador. A identidade visual inclui:

- água cinza-esverdeada;
- oito esculturas de orixás;
- fonte;
- vegetação tropical;
- Arena Fonte Nova;
- encosta urbana ao fundo;
- paleta de terras quentes contra água e céu frios.

O cenário usa luz tropical difusa e tratamento de profundidade para manter os
elementos interativos em primeiro plano.

## 2. Espécies

| Espécie | Papel no ato | Faixa de peso aprovada |
| --- | --- | ---: |
| Tilápia | Espécie dominante e introdução ao ciclo | `0.5–1.5 kg` |
| Carpa | Maior exigência de controle no início | `1.0–2.5 kg` |
| Tambaqui | Peixe mais pesado e resistente | `3.0–8.0 kg` |
| Tucunaré | Espécie atlética e captura marcante | `5.0–12.0 kg` |

Cada peixe pertence também a uma categoria:

- pequeno;
- médio;
- grande;
- troféu.

Espécie e tamanho alimentam os dados da luta e a apresentação do espécime. A
lógica genérica não deve conter exceções codificadas diretamente para uma
espécie quando o comportamento puder ser expresso por dados.

## 3. Identidade visual dos peixes

Os sprites seguem:

- ilustração digital pictórica;
- vista lateral exata;
- peixe inteiro;
- leitura clara em escala reduzida;
- fundo com alpha real;
- anatomia e coloração reconhecíveis;
- ausência de água, sombra, brilho, texto, anzol ou linha incorporados.

Os sprites representam o centro neutro de um ciclo suave de natação. A escala
de gameplay é aplicada separadamente.

## 4. Iscas

Iscas permanentes do Ato I:

- minhoca;
- massa;
- artificial.

Regras:

- a posse/desbloqueio é permanente;
- a seleção atual é permanente;
- a isca selecionada deve existir e estar desbloqueada;
- identificadores desconhecidos no save são rejeitados ou normalizados com
  segurança;
- compatibilidade e preços permanecem definidos pelos registros canônicos do
  projeto.

## 5. Inventário de espécimes

Cada captura consolidada gera um espécime individual no inventário. O registro
deve ser suficiente para preservar:

- identidade única;
- espécie;
- categoria/tamanho;
- peso;
- dados necessários à apresentação;
- valor de venda aplicável.

O identificador de captura é monotônico. Após restaurar um save:

```text
next_catch_id > maior identificador presente no inventário
```

Se o contador salvo estiver desatualizado, ele é reparado para o maior ID
restaurado mais um.

Inventário e espécies descobertas são conceitos diferentes:

| Conceito | Pode ser removido pela venda? | Persiste? |
| --- | --- | --- |
| Espécime capturado | Sim | Enquanto não vendido |
| Espécie descoberta | Não | Sim |
| Conclusão do Ato I | Não | Sim |

## 6. Economia

O modelo econômico do Ato I é deliberadamente simples:

- moedas são obtidas pela venda de peixes;
- espécimes vendidos saem do inventário;
- a receita é somada ao saldo autoritativo;
- iscas permanentes podem ser desbloqueadas/compradas;
- não há outra fonte de moedas documentada no ato.

Uma venda é uma única transação lógica:

1. calcular a receita;
2. atualizar moedas;
3. remover os espécimes correspondentes;
4. atualizar a interface a partir do estado resultante;
5. solicitar salvamento imediato.

O snapshot salvo precisa conter simultaneamente o novo saldo e o inventário já
reduzido. Salvar um lado da transação sem o outro criaria duplicação ou perda de
valor.

## 7. Loja

A loja:

- abre em `NAVIGATE` pela tecla `L`;
- apresenta saldo, inventário e iscas a partir do `GameState`;
- permite venda e desbloqueio/seleção de isca;
- não mantém uma cópia autoritativa local do saldo;
- não persiste mensagens temporárias ou o estado “aberta”.

Ao fechar e reabrir a loja, ou ao reiniciar o jogo, os valores exibidos devem
ser derivados do estado restaurado.

## 8. Progresso do Ato I

O progresso é um conjunto permanente de espécies já capturadas. A ordem não
importa.

```text
act_1_completed =
    Tilápia descoberta
    E Carpa descoberta
    E Tambaqui descoberto
    E Tucunaré descoberto
```

Comportamento:

- a captura confirma a espécie no progresso;
- duplicatas não criam entradas de progresso duplicadas;
- vender todos os espécimes não reduz o progresso;
- a conclusão acontece quando a quarta espécie inédita é consolidada;
- a conclusão é idempotente;
- depois de verdadeira, `act_1_completed` nunca volta a falso no gameplay
  normal.

## 9. Encerramento

Ao concluir:

- o painel de encerramento é exibido;
- as instruções comuns de gameplay ficam ocultas;
- os controles disponíveis são continuar e menu;
- o estado de conclusão é salvo imediatamente;
- reiniciar o jogo mantém o ato concluído.

O marco foi validado com a captura final do Tucunaré e a apresentação
“Um dia para lembrar”.

## 10. Limites de expansão

Novos conteúdos devem estender os registros canônicos, sem quebrar saves
existentes nem inserir condicionais dispersas:

- novas espécies: dados, arte, peso, luta, habitat e compatibilidade;
- novas iscas: identificador, posse, preço e compatibilidade;
- novos mapas: população e composição próprias;
- novos atos: regra de conclusão separada.

Nenhuma dessas expansões faz parte do escopo concluído do Ato I.
