---
atualizado: 2026-11-15
projeto: Tempo de Pesca
status: documentação consolidada
---

# Economia e equipamentos

## Venda

Captura adiciona um espécime ao inventário; moedas entram ao vender. FishData.calculate_price usa arredondar(5 + peso_valorizado × 20 + bônus). Até 1 kg, peso_valorizado é o peso real; acima de 1 kg, é 1 + ln(peso). Bônus: comum 0, incomum 5, raro 12, lendário 25. Espécie desconhecida ou peso inválido não tem valor.

Os multiplicadores antigos de raridade não são a fórmula atual de venda. O tucunaré de 5–12 kg vale 82–100 moedas, não milhares. Vender não apaga descobertas e recordes; deve impedir crédito duplicado pelo mesmo espécime.

## Aquisições permanentes

| Item | Preço | Efeito |
|---|---:|---|
| Minhoca | Grátis | Isca inicial |
| Massa | 60 | Amplia opções de captura |
| Plug de meia-água | 300 | Isca artificial |
| Maré Mansa | Presente de Fábio | Vara narrativa; resistência 40 |
| Brisa | 600 | Resistência 65 |
| Correnteza | 1800 | Resistência 100 |

Não há cobrança por uso das iscas desbloqueadas. Camarão e sardinha não têm oferta de compra implementada. Upgrade de anzol e bônus de alcance não devem ser prometidos como funções atuais.

Varas compradas são equipadas; trocar para uma já adquirida é gratuito. Receber Maré Mansa preserva uma vara superior já equipada. A identidade da vara determina o nível efetivo, com compatibilidade para saves legados. As varas identificadas compartilham potência de carga 30 e carga completa em 0,5 s; a progressão principal é tolerância à tensão. Não há compra obrigatória para vencer os troféus.

## Validação e limite

EconomyProbe, RodProgressionProbe e FightBalanceProbe passaram na bateria executada em 04/11/2026. Incluem venda, compras, persistência/rollback, perfis e efeitos do equipamento. O ritmo em minutos ainda precisa de avaliação humana; consistência matemática não prova que a progressão esteja divertida.

Referências: docs/ECONOMIA.md, docs/BALANCEAMENTO_BRIGA.md e código atual. Ver [[03 - Mecânica de Pesca]] para a variação de fases que atualiza o relato antigo de cadência fixa.

## Apresentação das compras — 15/11/2026

A loja do Gerson usa artes próprias e abas. SharedRuntimeUI bloqueia a compra de varas e iscas quando o saldo é insuficiente, informa o preço e distingue itens equipados, adquiridos e ainda compráveis. Esta revisão altera a apresentação e disponibilidade dos botões, sem redefinir a tabela de preços. Ver [[06 - UI-UX]].
