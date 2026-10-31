# Aviso de mordida — candidato para audição

Data: 22/10/2026. Status: primeiro recorte de uhoh escolhido para mordidas comuns; Crunchy bite escolhido exclusivamente para troféus. Ambos integrados aos três mapas e validados tecnicamente; aguardam avaliação auditiva no jogo.

O usuário aprovou no jogo os efeitos de arremesso e entrada da isca na água. A próxima etapa é um aviso curto que ajude a perceber o momento de fisgar.

## Fonte atual: Fisheefects

Indicado pelo usuário: https://opengameart.org/content/fisheefects . Autoria creditada: Memoraphile @ You're Perfect Studio. A página oferece CC0 entre as licenças alternativas; usar essa opção.

O ZIP foi baixado e contém nove WAV, preservados sem alterações em `art_review/audio/fisheefects`, com inventário no README da pasta. O usuário informa dois sons de mordida, mas os nomes publicados não os identificam explicitamente. Confirmar a correspondência após audição, sem presumir que `point_normal` e `point_special` são esses sons. Não alterar os efeitos já aprovados por causa da inclusão de um novo pacote.

## Análise e recorte de uhoh.wav

O usuário esclareceu que `uhoh.wav` contém três sons no mesmo arquivo. A análise da forma de onda e do espectrograma identificou três blocos, com ataques próximos de 0,00, 0,36 e 0,85 segundo. Os dois primeiros são mais curtos e têm estrutura espectral semelhante; o terceiro tem uma cauda mais longa. Essa leitura técnica não substitui audição humana nem atribui significado de gameplay a cada trecho.

Foram preparados em `art_review/audio/fisheefects`:

- `uhoh_part_01.wav`: trecho 0,00–0,36 s; duração de 0,36 s.
- `uhoh_part_02.wav`: trecho 0,36–0,85 s; duração de 0,49 s.
- `uhoh_part_03.wav`: trecho 0,85–1,75 s; duração de 0,90 s, excluindo o silêncio restante do original.

Recortes em WAV mono PCM 16 bits/48 kHz, com transições de 2 ms na entrada e 6–10 ms na saída para suavizar bordas. Original preservado. Os arquivos separados decodificam normalmente; a avaliação auditiva do acabamento e a escolha do trecho ficam com o usuário.

O usuário inicialmente autorizou [Crunchy bite, de fvcalderan](https://opengameart.org/content/crunchy-bite), como alternativa se o recorte fosse inviável. Após escolher `uhoh_part_01.wav`, determinou o uso de Crunchy bite apenas na mordida dos peixes troféu. A orientação posterior foi aplicada. A página declara CC0.

Uma cópia integral chegou a ser preparada e importada antes da correção do usuário, mas não foi ligada a nenhuma ação. A cópia e sua configuração de importação foram removidas do catálogo de runtime; os recortes continuam somente na pasta de revisão.

## Indicação anterior, substituída pela pesquisa do pacote

**Pleasing Bell Sound Effect — Spring Spring (Julie Damsgaard / Spring Enterprises).**

- Origem: https://opengameart.org/content/pleasing-bell-sound-effect
- Licença declarada: CC0 — https://creativecommons.org/publicdomain/zero/1.0/
- A página identifica o efeito como sino/ding/vibrafone. A seleção se baseia nessa apresentação; o timbre precisa ser avaliado ouvindo.

## Aplicação realizada após as escolhas

`FishingBiteAudio` é um componente compartilhado criado dentro de `FishingSpot` e `ArthurFishingFoundation`. O ato I o aciona junto do aviso visual em `_setup_hook`; os atos terrestres o acionam na entrada de HOOK, após `begin_hook` do encontro existente.

- Classes SMALL, MEDIUM e LARGE: `fish_bite_uhoh_01.wav`, 0,36 s, em -10 dB.
- Classe TROPHY: `fish_bite_trophy.wav`, derivado de Crunchy bite, 0,294 s, em -16 dB. A decisão usa `FishAI.is_trophy_specimen()`, sem inferir troféu pela espécie, raridade, peso ou objetivo narrativo.
- Os avisos tocam uma vez por oportunidade, junto da janela de fisgada já existente. Uma nova chamada na mesma oportunidade não reinicia o som.
- Ao sair de HOOK, a reprodução remanescente termina com saída curta de 0,05 s. Uma nova oportunidade cancela a saída antiga para impedir que ela interrompa o novo aviso.
- Canal Fish subordinado à preferência de efeitos, reprodução pausável e recursos locais liberados ao sair do mapa.
- Pistas visuais e regras de mordida/fisgada foram preservadas. Não houve alteração das janelas de reação, classificação, distribuição ou dificuldade dos peixes.

Fontes, licenças, durações e adaptações estão em `assets/audio/CREDITS.md`.

## Validação

`BiteAudioProbe` passou sem falhas nos três mapas, verificando: silêncio fora de HOOK, início junto do aviso visual, diferença entre exemplar LARGE e TROPHY da mesma espécie, pausa, volume zero, ausência de repetição na mesma oportunidade, saída pelo caminho real de perda da fisgada, término ao confirmar a fisgada, cancelamento de saída antiga numa nova oportunidade e liberação ao sair do mapa.

`RunAct3.ps1` passou nos modos principal, retomada e conclusão, incluindo os ciclos de pesca dos atos II e III. Testes sem janela não substituem avaliação auditiva humana.
