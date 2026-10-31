# Valor de venda dos peixes

Regra compartilhada pelos três atos, calculada em `FishData.calculate_price`:

`arredondar(5 + peso_valorizado × 20 + bônus_de_raridade)`

Até 1 kg, peso valorizado = peso real. Acima disso, peso valorizado = `1 + ln(peso_em_kg)`. O retorno diminui gradualmente sem deixar de crescer.

Bônus de venda: comum +0; incomum +5; raro +12; lendário +25. Os multiplicadores legados de `fish.json` não são mais usados na venda.
Pesos inválidos e espécies desconhecidas não possuem valor de venda.

O valor-base dá utilidade às capturas pequenas. O peso aumenta a recompensa dentro da espécie e a raridade acrescenta um prêmio em comparação com peixes do mesmo peso. Como as moedas são inteiras, pesos próximos podem resultar no mesmo valor.

Faixas do ATO II pelos pesos cadastrados:

| Espécie | Raridade | Peso | Venda |
|---|---|---|---|
| Carapicu | Comum | 0,08–0,32 kg | 7–11 |
| Corre-costa | Comum | 0,20–1,10 kg | 9–27 |
| Pampo-galhudo | Incomum | 0,18–0,56 kg | 14–21 |
| Bagre-bandeira | Incomum | 0,55–0,975 kg | 21–30 |
| Tucunaré (ATOS I e III) | Lendário | 5–12 kg | 82–100 |

## Preços da loja

As compras desbloqueiam iscas e varas permanentemente, sem custo por uso.

| Item | Preço | Papel na progressão |
|---|---:|---|
| Minhoca | Grátis | Acesso inicial à pesca |
| Massa | 60 | Primeira ampliação das espécies disponíveis |
| Plug de meia-água | 300 | Acesso a espécies raras e lendárias |
| Maré Mansa | Presente | Recompensa narrativa de Fábio, fora da venda |
| Brisa | 600 | Resistência da linha 65; primeira melhoria comprável |
| Correnteza | 1800 | Resistência da linha 100; maior margem nas lutas avançadas |

O preço reflete utilidade e acesso às raridades dos peixes; não cria uma nova classificação de raridade para equipamentos. Camarão e sardinha ainda não têm oferta de compra implementada e não recebem preços fictícios.

Brisa e Correnteza usam os identificadores já reservados `rod_purchasable_1` e `rod_purchasable_2`, com as artes existentes dos slots 2 e 3. Comprar equipa a vara; equipar uma vara já adquirida não cobra novamente. A Maré Mansa permanece um presente com resistência 40; recebê-la preserva uma vara superior já equipada. Equipar uma vara determina seu nível efetivo, inclusive ao carregar um save cujo `rod_level` esteja desatualizado. Saves sem vara identificada preservam o nível legado.

As melhorias oferecem tolerância à tensão, sem prometer alcance extra: o modelo atual normaliza o arremesso pela potência máxima. As três varas identificadas compartilham potência de carga 30 e tempo de carga completo de 0,5 segundo, evitando que uma melhoria fique apenas mais lenta para arremessar. Saves legados sem vara identificada preservam o comportamento anterior de seus níveis.

O ganho exagerado de 1.575–3.675 moedas por Tucunaré foi corrigido para 82–100. Partindo de zero, são necessários 6–8 Tucunarés para Brisa e 18–22 para Correnteza; capturas intermediárias também contribuem. Cinco Tucunarés no peso máximo somam 500 moedas e não compram sozinhos a primeira vara de 600. Os preços da loja foram mantidos; o ritmo deve ser avaliado pelo tempo real de captura.

Referências de esforço, partindo de saldo zero e sem outras compras:

- Massa: 6–9 Carapicus (7–11 moedas) ou 3–4 Tilápias (15–33).
- Plug: 28–43 Carapicus, 15–22 Pampos (14–21), ou 10–15 Bagres (21–30).
- Comprar Massa primeiro exige mais 300 moedas para obter o Plug, totalizando 360 moedas de investimento.

Esse balanceamento mantém uma melhoria inicial acessível e uma compra avançada que incentiva variar as capturas. Deve ser avaliado com o tempo real de captura. Itens já comprados permanecem desbloqueados; não há cobrança retroativa.

Capturar adiciona o peixe ao inventário. O dinheiro só é creditado ao vender. A loja usa a mesma fórmula para exibir e pagar o valor. Peixes já guardados passam a valer o novo preço; dinheiro recebido em vendas anteriores não é recalculado.

Teste: `tests/EconomyProbe.tscn`, com perfil isolado em `.validation`, verifica progressão de peso, prêmio de raridade, valores inválidos, total mostrado na loja e venda sem pagamento duplicado.

Varas: `tests/RodProgressionProbe.tscn` verifica saldo insuficiente, compra exata, compra duplicada, troca gratuita, rollback quando o salvamento falha, retomada de saves, efeitos reais e artes do equipamento. As regras de briga e os perfis de desafios estão documentados em `BALANCEAMENTO_BRIGA.md`.
