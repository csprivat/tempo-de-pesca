> [!important] Alcance atualizado em 04/11/2026
> Este documento preserva o marco técnico anterior do ato. Não é uma descrição integral da versão atual. Em divergências, consultar [[Tempo_de_Pesca_GDD_v1.0]] e as notas consolidadas. O original sem este aviso foi preservado em Histórico documental.

## Atualização de estado — 04/11/2026

O estado atual possui três atos, áudio e controle integrados, equipamentos compráveis, mapa regional e encerramento. Os nomes antigos de pastas, preços, fórmulas e afirmações de recursos futuros precisam ser lidos como históricos. Save atual é schema 2 em act_1_save.json. A luta atual possui variação por captura; margem permite recuperação limitada de stamina antes da exaustão. Consulte [[03 - Mecânica de Pesca]], [[10 - Economia e Equipamentos]] e [[11 - Validação e Entrega Windows]].

---

# Tempo de Pesca — Gameplay e Sistemas do Ato I

## 1. Máquina de estados

O ciclo principal é controlado pelas seguintes fases:

```mermaid
stateDiagram-v2
    [*] --> NAVIGATE
    NAVIGATE --> AIM
    AIM --> CAST
    CAST --> WAIT
    WAIT --> HOOK
    HOOK --> FIGHT
    FIGHT --> CATCH
    CATCH --> NAVIGATE
```

| Fase | Responsabilidade |
| --- | --- |
| `NAVIGATE` | Movimentar o barco e permitir acesso à loja |
| `AIM` | Definir direção e força do arremesso |
| `CAST` | Executar trajetória do anzol e da linha |
| `WAIT` | Aguardar encontro e mordida válidos |
| `HOOK` | Reagir à mordida e confirmar fisgada |
| `FIGHT` | Administrar tensão, estamina, distância e ruptura |
| `CATCH` | Consolidar o espécime, progresso e feedback |

O jogo deve iniciar em `NAVIGATE`, inclusive após carregar um save. Fases
interrompidas não são retomadas após reinicialização.

## 2. Controles e interface contextual

- A instrução contextual é exibida em português e inglês.
- A instrução é ocultada durante `CATCH`, loja e painel de conclusão.
- A loja é acessada pela tecla `L` somente em `NAVIGATE`.
- Barras e textos representam dados autoritativos da luta; não controlam a
  regra de captura.

## 3. Mira e arremesso

### 3.1 Pré-visualização

A mira usa uma curva de Bézier para antecipar a trajetória. A visualização deve
ser coerente com o lado do barco e com a trajetória física resultante.

### 3.2 Movimento do anzol

Parâmetros de referência aprovados:

| Parâmetro | Faixa/valor |
| --- | ---: |
| Velocidade inicial | `280–720 px/s` |
| Gravidade | `900 px/s²` |
| Arrasto | `0.12` |
| Restituição | `0.12` |
| Retenção na água | `0.32` |
| Duração | `0.35–0.75 s` |
| Altura de arco | `90–220 px` |

### 3.3 Linha

A linha em runtime é uma curva analítica atualizada junto aos frames da
animação. Isso mantém a origem sincronizada com a ponta da vara e evita:

- arco rígido;
- linha estática;
- origem atrasada;
- desconexão visual durante mudança de pose.

Posições de referência da ponta da vara:

| Estado | Posição aproximada |
| --- | --- |
| Espera | `(±128, −11)` |
| Mordida | `(±126, 5)` |
| Reação | `(±112, −38)` |

O sinal horizontal depende do lado para o qual o barco/personagem está
orientado.

## 4. População e movimento dos peixes

O sistema mantém uma população local à câmera:

1. calcula a área relevante ao redor do jogador;
2. reconcilia a quantidade de peixes ativos;
3. cria novos peixes nas bordas quando necessário;
4. aposenta peixes que deixaram a área útil;
5. preserva a população após uma fisgada ou captura.

Regras validadas:

- entrada pelas duas bordas;
- natação contínua;
- criação dinâmica conforme o barco se desloca;
- nenhuma “fisgada parcial”;
- captura de um peixe não faz os demais desaparecerem;
- o lado de entrada não é fixo.

O sistema não persiste peixes instanciados. Após reiniciar, a população é
reconstruída normalmente.

## 5. Escalas dos peixes

As quatro categorias compartilham escalas globais aplicadas na inicialização:

| Categoria | Escala |
| --- | ---: |
| Pequeno | `0.0220` |
| Médio | `0.0314` |
| Grande | `0.0440` |
| Troféu | `0.0597` |

Esses valores garantem diferença legível sem romper a proporção com barco,
linha e câmera. Alterações futuras devem ser avaliadas em natação, fisgada,
luta e tela de captura.

## 6. Fisgada

Durante `WAIT`, uma mordida válida prepara a transição para `HOOK`. A fisgada
deve:

- referenciar um peixe real e elegível;
- impedir reservas duplicadas;
- preservar os demais peixes;
- atualizar pose e ponta da vara de forma sincronizada;
- entrar em `FIGHT` apenas uma vez.

Reservas de encontro, timers e referências ao peixe fisgado são transitórios.

## 7. Luta

### 7.1 Grandezas autoritativas

A luta combina:

- tensão atual e resistência máxima da linha;
- estamina atual e máxima do peixe;
- distância atual entre peixe e vara;
- estado comportamental do peixe;
- entrada do jogador;
- modificadores de espécie, tamanho e equipamento.

Estados de comportamento:

- `OPPORTUNITY`: janela mais favorável ao recolhimento;
- `RESISTING`: resistência mais forte e maior risco.

### 7.2 Contrato de estamina

A estamina:

- é inicializada uma única vez ao entrar em `FIGHT`;
- permanece estável ou diminui;
- nunca é recuperada ao soltar o recolhimento;
- é limitada ao intervalo válido;
- ao chegar ao limiar de exaustão, é fixada em zero;
- permanece esgotada até o fim daquela luta.

Esse contrato evita que uma pausa necessária para reduzir tensão apague o
progresso conquistado.

### 7.3 Contrato de tensão

- Recolher aumenta o risco de tensão.
- Soltar reduz a tensão e cria margem de segurança.
- Recolhimento contínuo incorreto ainda pode romper a linha.
- A transição entre região segura e ruptura deve oferecer tempo humano de
  reação.
- A barra e a regra de ruptura usam a mesma grandeza e o mesmo máximo.

### 7.4 Convergência

O ciclo correto de recolher/soltar deve produzir progresso líquido positivo. Em
especial:

- um peixe exausto deve poder aproximar-se da vara;
- `RESISTING` pode desacelerar, mas não criar bloqueio permanente;
- uma liberação curta não pode restaurar a estamina;
- a perda posicional deve corresponder ao movimento real;
- nenhuma categoria de Carpa pode estabilizar fora da zona de captura durante
  jogo correto.

O balanceamento final da Carpa foi validado em execução como parte do marco de
conclusão. Os números concretos vigentes devem ser lidos dos recursos/scripts
atuais; valores de versões intermediárias não devem ser restaurados.

## 8. Regra de captura

A captura usa um único predicado autoritativo:

```text
estamina esgotada E distância até a vara <= 150 px
```

Invariantes:

- estamina zero a mais de `150 px` não captura;
- distância de até `150 px` com estamina positiva não captura;
- após o movimento final do frame, a condição é reavaliada;
- se ambas as condições forem verdadeiras, a transição para `CATCH` ocorre
  imediatamente;
- nenhum movimento posterior pode desfazer uma captura já válida;
- `CATCH` é acionado apenas uma vez.

## 9. Barras de luta

As barras devem refletir as mesmas grandezas usadas pelo gameplay:

- tensão: risco atual de ruptura;
- avanço/estado da captura: trabalho restante, combinando os componentes
  autoritativos definidos no código.

O indicador de captura:

- pode retroceder apenas quando houver perda posicional real;
- continua avançando quando um peixe exausto é recolhido;
- chega ao valor terminal somente quando o predicado completo é verdadeiro;
- não pode ficar artificialmente preso em `1%`;
- ao chegar a `0%`, deve entrar em `CATCH` no mesmo ciclo de atualização.

## 10. Falhas de tentativa

Uma tentativa pode falhar por ruptura da linha. A falha deve limpar apenas o
estado transitório da luta e retornar o jogador ao fluxo normal, sem:

- remover capturas anteriores;
- alterar espécies descobertas;
- apagar moedas ou iscas;
- destruir a população inteira;
- salvar tensão, estamina ou referências temporárias.
