---
atualizado: 2026-12-10
projeto: Tempo de Pesca
status: documentação consolidada
---

# Economia e equipamentos

## Venda

Cada captura adiciona um espécime ao inventário. A loja só credita moedas na venda. O preço multiplica o peso valorizado pela tarifa por quilograma da espécie e pelo fator de raridade. Os fatores são 1,00 para comum, 1,15 para incomum, 1,30 para raro e 1,50 para lendário. Até o peso de referência da espécie, vale o peso real. Acima dele, o peso valorizado é peso de referência × (1 + ln(peso real ÷ peso de referência)). Vendas válidas arredondam para moedas inteiras, com mínimo de uma moeda. Espécie desconhecida ou peso inválido retorna zero.

A venda consome o espécime e conserva as descobertas e os recordes.

As novas capturas usam as faixas de comprimento por espécie. Essa padronização reduz o peso e o valor de exemplares que antes cresciam por configuração de mapa. Pelas medidas máximas do cadastro, um Tucunaré de 55,8 cm vale 49 moedas e uma Traíra de 62 cm vale 45. O inventário e os recordes preservam os pesos já gravados.

## Aquisições permanentes

| Item | Preço | Efeito |
|---|---:|---|
| Minhoca | Grátis | Isca inicial |
| Massa | 60 | Amplia opções de captura |
| Isca Artificial (plug de meia-água) | 300 | Isca artificial inicial |
| Camarão | 90 | Após liberar Itacimirim. Atrai Carapicu nesse mapa |
| Sardinha | 120 | Após liberar Itacimirim. Atrai Corre-costa nesse mapa |
| Plug costeiro | 350 | Após liberar Itacimirim. Afunda devagar nas pausas e atrai Pampo-galhudo |
| Isca de fundo | 450 | Após liberar Pituaçu. Desce rápido no início, desacelera em descida livre e atrai Traíra |
| Maré Mansa | Presente de Fábio | Vara narrativa; resistência 40 |
| Brisa | 600 | Resistência 65 |
| Correnteza | 1800 | Resistência 100 |

A compra desbloqueia a isca. Para usá-la, selecione Equipar na loja. O desbloqueio é permanente e reequipar é gratuito. Camarão e Sardinha usam o símbolo de anzol no catálogo e no HUD.

Em descida livre, a Isca de fundo desacelera e continua até o fundo pescável. O comando de afundar chega ao mesmo limite mais rápido. O limite considera o tamanho e a oscilação do plug para mantê-lo dentro da água. A isca continua subindo devagar ao recolher.

Na Loja do Gerson, comprar uma vara adiciona a vara à coleção. Equipar uma vara já adquirida é gratuito. Receber Maré Mansa preserva uma vara superior já equipada. A identidade da vara determina o nível efetivo, com compatibilidade para saves legados. As varas identificadas compartilham potência de carga 30 e carga completa em 0,5 s; a progressão principal é tolerância à tensão. Não há compra obrigatória para vencer os troféus.

## Validação e limite

EconomyProbe, RodProgressionProbe e FightBalanceProbe passaram na bateria executada em 04/11/2026. Incluem venda, compras, persistência/rollback, perfis e efeitos do equipamento. O ritmo em minutos ainda precisa de avaliação humana; consistência matemática não prova que a progressão esteja divertida.

Referências: docs/ECONOMIA.md, docs/BALANCEAMENTO_BRIGA.md e código atual. Ver [[03 - Mecânica de Pesca]] para a variação de fases que atualiza o relato antigo de cadência fixa.

## Apresentação das compras

A loja do Gerson usa artes próprias e abas. SharedRuntimeUI bloqueia a compra de varas e iscas quando o saldo é insuficiente, informa o preço e distingue itens equipados, adquiridos e ainda compráveis. O catálogo é construído a partir do cadastro de equipamentos e também lista itens que ainda dependem de um mapa ou de um presente da história. Ver [[06 - UI-UX]].


A interface usa ilustrações próprias para camarão, sardinha e isca de fundo. Os ícones integram o catálogo e a interface de pesca.
