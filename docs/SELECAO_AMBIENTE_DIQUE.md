# Ambiente do Dique do Tororó — seleção para aprovação

Data: 22/10/2026. Status: Lake Ambience aprovado para acompanhar o movimento do barco e Nature Sounds Pack indicado para fundo. Ambos integrados ao Dique; aguardando avaliação auditiva no jogo.

## Água do barco: Lake Ambience — Alexander

- [Página original](https://orangefreesounds.com/lake-ambience/).
- [Ouvir o MP3](https://orangefreesounds.com/wp-content/uploads/2023/06/Lake-ambience.mp3).
- Autor creditado na página: Alexander.
- Duração publicada: 1min12s.
- Licença declarada: CC BY-NC 4.0, com atribuição e uso não comercial, compatível com o contexto informado de presente pessoal.
- [Link da licença](https://creativecommons.org/licenses/by-nc/4.0/).

A página descreve água e pequenas ondas gravadas em um pequeno porto de lago, e identifica o áudio como loop. É uma primeira opção para representar a água próxima do barco. A seleção se baseia na descrição do publicador; a adequação sonora, a presença de ruídos indesejados e a continuidade da emenda precisam ser confirmadas ouvindo. Não é uma gravação do Dique do Tororó.

## Alternativa pesquisada

[Small Boat Wake on River lapping under Wooden Boardwalk — Alex_hears_things](https://freesound.org/people/Alex_hears_things/sounds/758858/): CC0, duração publicada de 1min50,271s. A descrição informa pequenas ondas de um barco passando, ressonância sob um passadiço e aves ao fundo. Gravação feita na Austrália, não no Dique. Fica como alternativa secundária porque mistura elementos mais específicos; o download original exige login no Freesound.

## Integração autorizada e realizada

O usuário autorizou Lake Ambience de forma discreta, acionado em sincronia com o movimento do barco, e acrescentou [Nature Sounds Pack](https://opengameart.org/content/nature-sounds-pack) como fundo. A implementação respeita essa separação:

- `DiqueSoundscape`, filho local de `FishingSpot`, observa o deslocamento horizontal real do barco depois do controlador existente. Não altera posição, velocidade, entrada, limites ou regras de pesca.
- Água: `dique_boat_water_loop.ogg`, até -16 dB no canal Water; acompanha a intensidade do deslocamento com transições de 0,12 segundo na entrada e 0,35 segundo na saída. Parado, na mira ou pressionando contra o limite do mapa, o barco fica sem essa camada. Ao retomar movimento, continua a amostra da posição guardada para evitar repetir sempre o mesmo início.
- Fundo: `dique_nature_birds_water_loop.ogg`, derivado de `AmbientNatureBirdsWater01.wav`, por Antoinemax, sob CC BY 4.0. Volume de -14 dB no canal SFX, com entrada e saída de 2 segundos. A pedido do usuário, o trecho de 9 segundos agora é intercalado com 30–50 segundos de silêncio; os inícios ficam separados por aproximadamente 39–59 segundos de jogo ativo. O temporizador pausa com o jogo e o sorteio usa um gerador independente da pesca. Nenhuma chuva ou tempestade foi adicionada.
- Ambas as camadas respeitam o controle de efeitos e pausam com o jogo. A pausa também zera o som de movimento para evitar retorno indevido ao retomar parado.
- Os reprodutores pertencem ao mapa e são liberados ao sair. Itacimirim e Pituaçu não recebem o fundo do Dique.
- As emendas foram preparadas por sobreposição gradual entre começo e fim: 70 segundos para a água e 9 segundos para o fundo de natureza. Origem, licenças e alterações estão em `assets/audio/CREDITS.md`.

Os originais de trabalho e o pacote baixado foram preservados localmente em `.validation/dique_audio/sources`. Somente os dois Ogg derivados entram no catálogo de ambientes do jogo. O áudio não é uma gravação específica do Dique do Tororó; é uma ambientação artística construída com as fontes aprovadas.

## Validação

`DiqueAudioProbe` passou sem falhas em perfil isolado. Cobriu: barco inicialmente parado, deslocamento pelo controlador real, parada, mudança de direção, bloqueio no limite do mapa, pausa, retomada parada, mira com direção pressionada, menu bloqueando movimento, efeitos em zero/restauração, fim do trecho seguido de silêncio, duração do intervalo, pausa do temporizador, retorno do fundo após o intervalo, saída/retorno ao mapa e ausência de áudio do Dique em Itacimirim. Testes sem janela não substituem audição humana; o equilíbrio e o ritmo das entradas de aves devem ser avaliados no jogo.

Medição dos Ogg decodificados: natureza com pico de -4,8 dBFS e água com pico de -2,5 dBFS, antes da atenuação de reprodução. Não foi detectada saturação nesses arquivos. A sensação de volume discreto ainda depende da avaliação auditiva do usuário.
