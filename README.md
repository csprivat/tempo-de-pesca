# Tempo de Pesca

![Logo do Tempo de Pesca](assets/shared/ui/brand/tempo_de_pesca_logo_v2.png)

Tempo de Pesca é um jogo de pesca e aventura criado como um presente de pai para filho. A jornada acompanha Arthur em momentos de sua infância, passando pelo Dique do Tororó, Itacimirim e Pituaçu.

A experiência combina exploração, observação da água, escolha de iscas e desafios de captura com encontros e lembranças que dão significado a cada lugar.

**[Conheça a história do presente e veja os três atos, sem spoilers →](apresentacao/README.md)**

## Sobre o jogo

A aventura é dividida em **três atos**, cada um com seu próprio ambiente, espécies de peixes e desafios. Ao longo da jornada, o jogador conhece novos lugares e acompanha o crescimento de Arthur em uma experiência sobre descoberta, paciência e momentos compartilhados.

## Como jogar

- Explore os locais de pesca e observe os peixes para escolher onde arremessar.
- Escolha sua isca, ajuste o arremesso e aguarde a mordida.
- Faça a fisgada no momento certo e controle o recolhimento para cansar o peixe sem romper a linha.
- Guarde suas capturas, venda peixes e use as moedas para desbloquear iscas e melhorar o equipamento.
- Complete os objetivos de cada ato para avançar na jornada.

O jogo combina momentos tranquilos de observação com lutas que exigem atenção ao comportamento do peixe e à tensão da linha. Possui suporte a teclado e controle.

## Versão para Windows

O pacote [Tempo de Pesca 0.1.0 alpha para Windows x86_64](distributions/TempoDePesca-0.1.0-alpha-windows-x86_64.zip) está disponível neste repositório privado. Na página do arquivo, use a opção de download para obter o ZIP completo, armazenado com Git LFS.

Extraia o ZIP e mantenha `TempoDePesca.exe` e `TempoDePesca.pck` na mesma pasta. Consulte o `LEIA-ME.md` incluído no pacote. O acesso e o uso permanecem sujeitos à [licença de uso pessoal restrito](LICENSE.md).

## Desenvolvimento

Projeto configurado para Godot 4.8, com renderização Compatibility. A revisão local de 14/12/2026 usou o Godot 4.8 RC1. Para uma nova entrega Windows, valide na edição estável e use os modelos de exportação correspondentes. Para abrir, importe o arquivo `project.godot` no editor. Na primeira abertura, o Godot prepara os recursos e recria seu cache local.

Os recursos do jogo estão em `assets/`, as cenas em `scenes/` e os scripts em `scripts/`. A pasta `docs/` registra decisões e evolução do projeto; `tests/` e `tools/` contêm verificações e ferramentas de manutenção.

O projeto possui configurações de exportação para Windows Desktop e Web. A entrega planejada é uma versão para Windows, que pode ser adicionada à biblioteca pessoal do cliente Steam como jogo não Steam.

## Créditos e uso

**Concepção, direção, game design e desenvolvimento: Cristian S. Privat**, com o uso das ferramentas de inteligência artificial **Codex** e **AutoSprite** no processo de criação e produção do jogo.

**Todos os direitos reservados.** O jogo é disponibilizado gratuitamente e de forma pontual apenas a pessoas expressamente autorizadas por Cristian S. Privat. Seu uso é pessoal, não comercial e intransferível. Não é permitida a comercialização; a redistribuição do jogo depende de autorização expressa do titular. Consulte a [Licença de Uso Pessoal Restrito](LICENSE.md).

O Godot Engine e os recursos de terceiros permanecem sujeitos às respectivas licenças, cujas permissões não são limitadas pela licença do projeto. Consulte os [créditos dos áudios](assets/audio/CREDITS.md) e os demais registros de autoria e licença aplicáveis.
