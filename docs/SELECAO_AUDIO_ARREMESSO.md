# Arremesso e entrada da isca — seleção inicial

Data: 22/10/2026. Status: implementação autorizada pelo usuário e efeitos integrados aos três atos. Equilíbrio auditivo aguardando avaliação no jogo.

O usuário aprovou o ambiente do Dique com natureza intercalada por silêncio e água sincronizada ao deslocamento do barco. A etapa atual é selecionar os efeitos do arremesso e do primeiro contato da isca com a água.

## Candidato para arremesso

[fishingreel_throw.wav — BranndyBottle](https://freesound.org/people/BranndyBottle/sounds/464697/).

- Licença declarada na página: CC0.
- Duração publicada: 1,161 segundo.
- A descrição informa lançamento de molinete seguido de boia atingindo a água.
- Candidato para avaliar o timbre da ação de pesca. O arquivo reúne arremesso e contato com água; não reproduzir o conjunto no início de todo arremesso, pois o tempo de voo do jogo varia.
- Antes de integrar, avaliar se é possível isolar o trecho útil. O componente de molinete só se aplica a equipamento compatível. Não atribuir molinete automaticamente à vara do ato I.

Alternativa para um arremesso genérico sem molinete: [Swishes Sound Pack — artisticdude](https://opengameart.org/content/swishes-sound-pack), CC0. A página informa 13 movimentos de ar, incluindo quatro leves. Selecionar um dos leves após audição se o candidato de pesca não combinar com o equipamento.

## Candidato para entrada da isca

[Water.wav — danielpodlovics](https://freesound.org/people/danielpodlovics/sounds/530359/).

- Licença declarada na página: CC0.
- Duração publicada: 0,330 segundo.
- O autor descreve um pequeno ploc de água para disparo único.
- Proposta: reproduzir uma vez no contato real da isca com a superfície, em volume discreto.

## Integração realizada

As descrições e licenças foram verificadas nas páginas individuais. Para os dois sons do Freesound, foram utilizadas as amostras públicas em MP3 de alta qualidade disponibilizadas pelas próprias páginas; os WAV originais exigem login e não foram baixados. O pacote Swishes foi obtido do arquivo original do OpenGameArt. Não houve audição humana durante a preparação.

O componente compartilhado `FishingCastAudio` é criado como filho dos controladores existentes. Cada instância tem dois reprodutores locais, sem reprodução contínua: lançamento em SFX e entrada na água em Water. Ambos respeitam a preferência de efeitos, pausam com o jogo e são liberados ao sair da cena.

- Ato I: movimento de ar de `swish-1.wav`, do pacote de artisticdude, sem atribuir molinete à vara do barco. Volume de -24 dB, compensando o nível mais alto da fonte.
- Atos terrestres: usam o trecho isolado do molinete apenas quando `EquipmentRegistry` classifica a vara equipada como `rod_with_reel`; as outras varas recebem o mesmo movimento de ar do ato I. Volume do molinete em -14 dB.
- O trecho de molinete foi recortado entre 0,14 e 0,50 segundo da amostra de BranndyBottle; o contato com a água presente depois no arquivo não faz parte do arremesso preparado.
- Entrada da isca: `Water.wav`, de danielpodlovics, em -14 dB. Toca apenas no resultado `contact` do modelo compartilhado, em cada controlador real; as funções de prévia e as políticas de contato permanecem sem efeitos colaterais de áudio.
- O lançamento terrestre toca em `_launch_cast`, respeitando o instante de liberação definido pela animação. A preparação anterior à liberação fica silenciosa.
- Nenhuma regra, fórmula, duração de animação ou geometria foi modificada. O áudio acompanha as mecânicas aprovadas.

Os arquivos foram convertidos para WAV mono PCM de 16 bits/44,1 kHz, com transições mínimas nas bordas. Fontes e adaptações estão em `assets/audio/CREDITS.md`; arquivos de trabalho em `.validation/cast_audio/sources`.

## Validação

`CastAudioProbe` passou sem falhas nos três mapas, cobrindo silêncio na mira/prévia, tentativa sem isca, preparação antes da liberação, lançamento compatível com equipamento, contato real com a água, pausa, efeitos em zero e encerramento sem repetição ou recursos presos após sair da cena. A validação sem janela não substitui a avaliação auditiva do usuário.

A regressão existente `RunAct3.ps1` passou nos três processos (principal, retomada e conclusão), incluindo ciclos de captura dos atos II e III. O encerramento do teste agora aguarda 0,25 segundo para o servidor de áudio liberar os trabalhos pendentes após a última cena; a execução final não apresentou avisos de recursos presos.
