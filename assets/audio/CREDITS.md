# Créditos e origem dos áudios — Tempo de Pesca

## Encerramento de Pituaçu — Childhood

- Autor: Scott Buckley.
- Escolhida pelo usuário em 03/11/2026 para `res://scenes/PituacuCutscene.tscn`.
- Origem: https://www.scottbuckley.com.au/library/childhood/
- Arquivo oficial: https://www.scottbuckley.com.au/library/wp-content/uploads/2019/01/sb_childhood.mp3
- Licença: Creative Commons Attribution 4.0 International — https://creativecommons.org/licenses/by/4.0/
- Arquivo no jogo: `res://assets/audio/music/childhood_scott_buckley.mp3`.
- MP3 oficial preservado integralmente, sem cortes, conversão ou normalização; duração aproximada de 137,08 segundos. As amostras de seleção não são usadas em runtime.
- Reprodução em -16 dB no canal Music, com entrada de 2,5 segundos, contínua entre planos e falas, sem repetição automática. Saída de 0,6 segundo junto do encerramento visual; ao pular, o fade continua no AudioManager após a cena ser liberada. Remoção inesperada da cena interrompe sua música. Respeita o volume de música, inclusive zero, e funciona durante a pausa narrativa.
- O ambiente existente de água e vento da cutscene foi reduzido de -12 dB para -20 dB no canal SFX para dar espaço ao piano.
- SHA-256 do MP3 utilizado: `7BC1A9BF1D57D1EB96DCFD9EAD5D31371D378FA6C238FE7F59700CD6E5936460`.

> 'Childhood' by Scott Buckley - released under CC-BY 4.0. www.scottbuckley.com.au

Para vídeos publicados com a música, o compositor solicita crédito na descrição do vídeo.

## Salto do tucunaré no ato I — Fisheefects / splash

- Crédito indicado: Memoraphile @ You're Perfect Studio.
- Página: https://opengameart.org/content/fisheefects
- Arquivo original: https://opengameart.org/sites/default/files/splash.wav
- Licença escolhida entre as alternativas oferecidas: CC0 — https://creativecommons.org/publicdomain/zero/1.0/
- Integração solicitada pelo usuário em 24/10/2026 para a mecânica de salto já existente no ato I.
- Resultado aprovado pelo usuário no jogo em 24/10/2026.
- Arquivo no jogo: `res://assets/audio/sfx/fish_jump_splash.wav`.
- Adaptação: primeiros 0,95 segundo do original de 2,243 segundos, excluindo a cauda silenciosa; conversão para mono PCM de 16 bits/48 kHz, entrada de 3 ms e saída de 100 ms a partir de 0,85 segundo. Sem normalização, metadados ou capítulos.
- Reprodução em -14 dB no canal Water, uma vez quando o centro visual do tucunaré cruza a superfície no salto durante a luta. Sem repetição no ar ou novo disparo na aterrissagem. Respeita efeitos, pausa e saída da luta/mapa.
- SHA-256 do WAV original: `F0CABB047509B0AD0237F1D82966D39E2F46CE6DF9F69E350952F7B4FA235DE8`.
- SHA-256 do WAV utilizado: `FAA88AA6FC8B72DE11C55BB374287D61866E999F0BD775F1A5EFF9538A93BDCA`.

## Passos de Itacimirim — Fantozzi's Footsteps

- Autor: Fantozzi; recortes publicados por qubodup.
- Página: https://opengameart.org/content/fantozzis-footsteps-grasssand-stone
- Pacote: https://opengameart.org/sites/default/files/Fantozzi-footsteps.7z
- Licença: CC0 — https://creativecommons.org/publicdomain/zero/1.0/
- Fontes: seis FLAC de areia, `Fantozzi-SandL1/R1/L2/R2/L3/R3.flac`, mapeados na ordem para `step_sand_01.wav` a `step_sand_06.wav`, em `res://assets/audio/sfx/footsteps/`.
- Preparação: mono PCM de 16 bits/44,1 kHz; ganho individual visando RMS de -32 dBFS e limitado para pico de -14 dBFS; entrada de 3 ms e saída de 10 ms.
- Aprovados pelo usuário em 22/10/2026 com pedido de volume bem suave. Reprodução adicional em -10 dB no canal SFX, nos contatos da caminhada e somente com deslocamento real. Sem repetição imediata da variante; respeita pausa, efeitos e saída do mapa.
- Ganhos exatos e SHA-256 de cada WAV utilizado: `res://assets/audio/sfx/footsteps/manifest.json`.

## Passos de Pituaçu — Nature Sounds Pack

- Autor: Antoinemax (Antoine).
- Página: https://opengameart.org/content/nature-sounds-pack
- Pacote: https://opengameart.org/sites/default/files/nature_sounds_pack.7z
- Licença: CC BY 4.0 — https://creativecommons.org/licenses/by/4.0/
- Fontes: `Nature Sounds Pack/Footstep/FootstepGrass01.wav`, `FootstepGrass02.wav`, `FootstepGrass03.wav`.
- Arquivos no jogo: `res://assets/audio/sfx/footsteps/step_grass_01.wav` a `step_grass_03.wav`.
- Ajuste de sincronia posterior: reprodução a partir de 0,035, 0,052 e 0,112 segundo, respectivamente, para aproximar o impacto do apoio do pé na animação de Pituaçu. Arquivos, hashes e volume preservados.
- Preparação: mono PCM de 16 bits/44,1 kHz; ganho individual visando RMS de -32 dBFS e limitado para pico de -14 dBFS; entrada de 3 ms e saída de 10 ms. Ganhos exatos e SHA-256 dos WAV utilizados em `res://assets/audio/sfx/footsteps/manifest.json`.
- Aprovados pelo usuário em 22/10/2026 com pedido de volume bem suave. Reprodução adicional em -10 dB no canal SFX, nos contatos da caminhada e somente com deslocamento real, respeitando pausa, efeitos e saída do mapa.

> Nature Sounds Pack — Antoinemax — CC BY 4.0 — OpenGameArt.org. Passos de grama adaptados em volume, formato e bordas para Tempo de Pesca.

## Oportunidade perdida / peixe perdido — Error

- Autor: EZduzziteh.
- Página: https://opengameart.org/content/error
- Arquivo vinculado: https://opengameart.org/sites/default/files/error_0.ogg
- Licença: CC0 — https://creativecommons.org/publicdomain/zero/1.0/
- Amostra aprovada pelo usuário em 22/10/2026 e integrada nos três atos.
- Arquivo no jogo: `res://assets/audio/sfx/fish_lost.wav`.
- Adaptação: primeiros 0,45 segundo do Ogg original, excluindo o silêncio final; redução de 8 dB, entrada de 3 ms e saída de 70 ms a partir de 0,38 segundo. WAV estéreo PCM de 16 bits/44,1 kHz, sem metadados.
- Reprodução: uma vez por oportunidade de fisgada perdida, fuga ou quebra de linha, no canal SFX, sem redução adicional de ganho; respeita efeitos, pausa e saída do mapa. Cancelamento voluntário não dispara.
- SHA-256 do Ogg original: `64D9464C9223E100014DB916F8BF28279DE67D4824625FCDA8E2251DC1DC79F6`.
- SHA-256 do WAV utilizado: `48AC116B71DFA76CD650C84B6FABE79E9E8A7F03585E31B94B29F7C4046C5AE5`.

## Pituaçu: combinação de água e vento

- Escolha do usuário em 22/10/2026: combinar água e vento com equilíbrio de volume, substituindo a opção de aves reprovada.
- Água: **Sea and river wave sounds**, RandomMind, https://opengameart.org/content/sea-and-river-wave-sounds . Arquivo baixado: https://opengameart.org/sites/default/files/VistulaShort_0.mp3 . CC0: https://creativecommons.org/publicdomain/zero/1.0/ . SHA-256: `8C24607E41EDD6F018EC3582A07E5A8DBC57347276339CB68440951A0FB4CFB1`.
- Vento: **Soft Wind Trees Moving Ambience.wav**, jordir, https://freesound.org/people/jordir/sounds/360568/ . CC0: https://creativecommons.org/publicdomain/zero/1.0/ . Fonte efetivamente baixada: amostra pública MP3 de alta qualidade, https://cdn.freesound.org/previews/360/360568_501389-hq.mp3 . O WAV original não foi baixado. SHA-256 do MP3: `A4A66822B724B7369512CA1E9529C981F1B88B95CF23AD0EA2DE62626C758D97`.
- Arquivo no jogo: `res://assets/audio/ambience/pituacu_water_wind.ogg`, estéreo/48 kHz, 300 segundos.
- Adaptação: água com redução de 11 dB; vento com ganho de 7 dB e limitador em amplitude 0,3 sem ganho automático, circulado em trecho de 76 segundos por sobreposição de 2 segundos entre as extremidades dos primeiros 78 segundos. Soma com redução adicional de 2 dB, convertida em Ogg Vorbis qualidade 5, sem metadados. Nenhuma camada adicional de pássaros.
- Reprodução em -6 dB no canal SFX, trechos de 30–60 segundos e silêncios de 45–75 segundos, com entrada/saída de 3/4 segundos. Respeita pausa, volume de efeitos e saída do mapa.
- SHA-256 da mistura utilizada: `4F6C1F44F2FC1170DDED3A885D56FC9DF1AF84F123584F402414B1F0665C73C8`.

## Itacimirim: mar — Calm ocean waves

- Autor: SamsterBirdies.
- Fonte: https://freesound.org/people/SamsterBirdies/sounds/578524/
- Licença: CC0 — https://creativecommons.org/publicdomain/zero/1.0/
- Aprovado pelo usuário em 22/10/2026 para o ambiente de Itacimirim.
- Fonte efetivamente baixada: amostra pública MP3 de alta qualidade da página, https://cdn.freesound.org/previews/578/578524_5487341-hq.mp3 . O FLAC original não foi baixado.
- Arquivo no jogo: `res://assets/audio/ambience/itacimirim_calm_ocean.ogg`.
- Adaptação: conversão integral para Ogg Vorbis estéreo, qualidade 5, sem metadados e sem mudança de ganho, aproximadamente 179,71 segundos.
- Reprodução em -8 dB no canal SFX, em trechos de 30–60 segundos separados por 45–75 segundos de silêncio. Entrada de 3 segundos e saída de 4 segundos; avança pela gravação entre trechos. Respeita efeitos, pausa e saída do mapa.
- SHA-256 do MP3 baixado: `FD505DBD43CB1C3508F884279BF5D3E060BB14F2BC3D9B4CCE334EB7A75B5D7F`.
- SHA-256 do Ogg utilizado: `8F6512AF852B6D7057E588A1AE40549350DEF7CB6786AD4F17EBF47559EBE01F`.

## Música tema: Growing Up

- Autor: Scott Buckley.
- Escolhida pelo usuário em 22/10/2026.
- Status: aprovada e integrada à tela inicial em 22/10/2026.
- Arquivo no jogo: `res://assets/audio/music/growing_up_scott_buckley.mp3`.
- Duração lida pelo Godot: 115,20 segundos (aproximadamente 1min55s).
- SHA-256 do arquivo baixado: `3E2AE6D6EAF813D2A1FCC48C461A9287F4BF23B25AF73429425E219A7EA19DD7`.
- Origem: https://www.scottbuckley.com.au/library/growing-up/
- Arquivo oficial: https://www.scottbuckley.com.au/library/wp-content/uploads/2018/05/sb_growingup.mp3
- Licença: Creative Commons Attribution 4.0 International (CC BY 4.0).
- Link da licença: https://creativecommons.org/licenses/by/4.0/
- Alterações no arquivo: nenhuma; MP3 oficial preservado, sem cortes ou conversão. Na reprodução, volume de base em -12 dB, entrada gradual de 2,5 segundos e saída gradual de 0,8 segundo. O final original é preservado, sem repetição abrupta.

Crédito indicado pelo compositor, registrado aqui; título, autor, site e endereço da licença também aparecem na tela inicial:

> 'Growing Up' by Scott Buckley - released under CC-BY 4.0. www.scottbuckley.com.au

Incluir também o link da licença e informar eventuais alterações. Para vídeos publicados com a faixa, o compositor solicita crédito na descrição do vídeo.

## Interface: Menu Selection Click

- Autor: NenadSimic.
- Fonte indicada pelo usuário e integrada em 22/10/2026.
- Origem: https://opengameart.org/content/menu-selection-click
- Arquivo original: https://opengameart.org/sites/default/files/Menu%20Selection%20Click.wav
- Licença declarada na página: Creative Commons Attribution 3.0 Unported (CC BY 3.0).
- Link da licença: https://creativecommons.org/licenses/by/3.0/
- Arquivo no jogo: `res://assets/audio/sfx/menu_selection_click.wav`.
- Duração lida pelo Godot: aproximadamente 0,228 segundo.
- SHA-256: `AA10D400E97A59AA8FC1F8BC88B24C7D888EDE9BD9E457B340AD659A045B440A`.
- Alterações no arquivo: nenhuma; WAV original preservado. Volume de reprodução em -12 dB, no canal UI, subordinado à preferência de efeitos.
- Aplicação: botões principais da tela inicial, confirmação/cancelamento de novo jogo, seleção de idioma, retorno das opções e seleção/retorno de mapas. O mesmo arquivo é usado para confirmar e voltar, sem criar uma variação nova.

Crédito:

> Menu Selection Click — NenadSimic — OpenGameArt.org — CC BY 3.0.

O autor informou no comentário de 23/08/2016 na própria página que dispensa crédito. Mesmo assim, esta distribuição conserva a atribuição e os links de origem e licença neste registro.

## Dique: água acompanhando o barco — Lake Ambience

- Autor: Alexander / Orange Free Sounds.
- Uso autorizado pelo usuário em 22/10/2026: discreto e sincronizado ao movimento do barco.
- Origem: https://orangefreesounds.com/lake-ambience/
- Arquivo original: https://orangefreesounds.com/wp-content/uploads/2023/06/Lake-ambience.mp3
- Licença: Creative Commons Attribution-NonCommercial 4.0 International (CC BY-NC 4.0).
- Link da licença: https://creativecommons.org/licenses/by-nc/4.0/
- Arquivo no jogo: `res://assets/audio/ambience/dique_boat_water_loop.ogg`.
- Adaptação: seleção dos primeiros 72 segundos, junção gradual de 2 segundos entre fim e começo, reorganização circular para repetição e conversão para Ogg Vorbis. Loop resultante de 70 segundos. Reprodução em até -16 dB, com intensidade proporcional ao deslocamento real e entrada/saída de aproximadamente 0,12/0,35 segundo.
- SHA-256 do original: `986F4865BAE2629057541CC5B93205FBA0C7E28F648457F4CA27204424370185`.
- SHA-256 do adaptado: `7B25E6A442EAD93894CB0E4E41321AA754FA933FADC5A1EB562D4069D91376D3`.

> Lake Ambience — Alexander / Orange Free Sounds — CC BY-NC 4.0. Adaptado para repetição em Tempo de Pesca.

## Dique: fundo de natureza — Nature Sounds Pack

- Autor: Antoinemax (Antoine).
- Pacote indicado pelo usuário em 22/10/2026 para o fundo do ambiente.
- Origem: https://opengameart.org/content/nature-sounds-pack
- Pacote original: https://opengameart.org/sites/default/files/nature_sounds_pack.7z
- Faixa utilizada: `Nature Sounds Pack/Ambient/AmbientNatureBirdsWater01.wav`.
- Licença declarada na página: Creative Commons Attribution 4.0 International (CC BY 4.0).
- Link da licença: https://creativecommons.org/licenses/by/4.0/
- Arquivo no jogo: `res://assets/audio/ambience/dique_nature_birds_water_loop.ogg`.
- Adaptação: junção gradual de 1 segundo entre fim e começo da faixa de 10 segundos, reorganização circular, ganho de 27,7 dB para compensar o nível baixo da fonte e conversão para Ogg Vorbis. Trecho resultante de 9 segundos, reproduzido em -14 dB com entrada e saída graduais de 2 segundos. Após ajuste solicitado pelo usuário, não repete continuamente: cada reprodução é seguida de 30–50 segundos de silêncio, sorteados independentemente das mecânicas de pesca. As faixas de chuva, tempestade, passos e riachos do pacote não foram usadas.
- SHA-256 da faixa original: `32A7CAE709C576D2AEEC3AE8DFBE3C5359505506A065D828ABA12BF20D5F8DBC`.
- SHA-256 do adaptado: `65AB215A7AE1B434D0EBD22879E7F008C6DE2D6FE81971F1D92042B2CBE1969C`.

> Nature Sounds Pack — Antoinemax — CC BY 4.0 — OpenGameArt.org. Faixa AmbientNatureBirdsWater01 adaptada para volume e repetição em Tempo de Pesca.

## Arremesso sem molinete — Swishes Sound Pack

- Autor: artisticdude.
- Origem: https://opengameart.org/content/swishes-sound-pack
- Pacote: https://opengameart.org/sites/default/files/swishes.zip
- Faixa utilizada: `swishes/swish-1.wav`.
- Licença: CC0 — https://creativecommons.org/publicdomain/zero/1.0/
- Arquivo no jogo: `res://assets/audio/sfx/fishing_cast_swish.wav`.
- Adaptação: conversão do WAV original para mono PCM de 16 bits/44,1 kHz, com entrada de 2 ms e saída de 6 ms. Duração aproximada de 0,126 segundo. Reprodução em -24 dB no canal SFX.
- Uso: lançamento do ato I e varas terrestres sem classificação de molinete.
- SHA-256 do adaptado: `630DEE12D02A02EDAFDF4A621A54EFA15F2342EC1FA6023771F34947FBF67905`.

## Arremesso com molinete — fishingreel_throw.wav

- Autor: BranndyBottle.
- Origem: https://freesound.org/people/BranndyBottle/sounds/464697/
- Fonte efetivamente baixada: amostra pública MP3 de alta qualidade disponibilizada pelo Freesound, https://cdn.freesound.org/previews/464/464697_7358035-hq.mp3 . O WAV original não foi baixado.
- Licença: CC0 — https://creativecommons.org/publicdomain/zero/1.0/
- Arquivo no jogo: `res://assets/audio/sfx/fishing_cast_reel.wav`.
- Adaptação: recorte de 0,14 a 0,50 segundo, excluindo o contato com a água posterior; conversão para WAV mono PCM de 16 bits/44,1 kHz; entrada de 5 ms e saída de 10 ms. Duração de 0,36 segundo. Reprodução em -14 dB no canal SFX.
- Uso: apenas nas varas classificadas como `rod_with_reel` pelo catálogo de equipamentos.
- SHA-256 do adaptado: `D0443B3C083B6A446C9D802743F677E601EAE89145BA78C3AA8A342562B4E2D9`.

## Entrada da isca na água — Water.wav

- Autor: danielpodlovics.
- Origem: https://freesound.org/people/danielpodlovics/sounds/530359/
- Fonte efetivamente baixada: amostra pública MP3 de alta qualidade disponibilizada pelo Freesound, https://cdn.freesound.org/previews/530/530359_10106687-hq.mp3 . O WAV original não foi baixado.
- Licença: CC0 — https://creativecommons.org/publicdomain/zero/1.0/
- Arquivo no jogo: `res://assets/audio/sfx/lure_water_entry.wav`.
- Adaptação: conversão para WAV mono PCM de 16 bits/44,1 kHz, com entrada de 2 ms e saída de 10 ms. Duração aproximada de 0,33 segundo. Reprodução em -14 dB no canal Water.
- Uso: um disparo no contato real do arremesso com a superfície, nos três atos.
- SHA-256 do adaptado: `9B181A09483255A0F11A38AF3A62CD225421E67964DF61DF78ECB76F130E5FAE`.

Os três efeitos foram preparados a partir de bancos livres, sem síntese de novos sons. Os nomes dos autores são mantidos por rastreabilidade, mesmo nos arquivos CC0.

## Mordida comum — Fisheefects / uhoh, primeiro trecho

- Crédito indicado: Memoraphile @ You're Perfect Studio.
- Fonte: https://opengameart.org/content/fisheefects
- Pacote utilizado: https://opengameart.org/sites/default/files/FisheefectsComplete.zip
- Arquivo original no pacote: `uhoh.wav`; também publicado em https://opengameart.org/sites/default/files/uhoh.wav .
- Licença escolhida entre as alternativas oferecidas: CC0 — https://creativecommons.org/publicdomain/zero/1.0/
- Escolha explícita do usuário: `uhoh_part_01.wav`, em 22/10/2026.
- Arquivo no jogo: `res://assets/audio/sfx/fish_bite_uhoh_01.wav`.
- Adaptação: primeiro trecho de 0,00 a 0,36 segundo; conversão para WAV mono PCM de 16 bits/48 kHz; entrada de 2 ms e saída de 6 ms. Os outros dois sons do compilado não são reproduzidos.
- Reprodução: -10 dB no canal Fish, uma vez no início da oportunidade de fisgar. Exclusivo das classes não troféu; respeita o controle de efeitos e a pausa.
- SHA-256 do recorte utilizado: `70BE2922A44D87E7BF14C4DF5B231C40D296AF200515DE87F46908F4AD5C5FA5`.

## Mordida de peixe troféu — Crunchy bite

- Autor: fvcalderan.
- Origem: https://opengameart.org/content/crunchy-bite
- Arquivo original: https://opengameart.org/sites/default/files/crunchybite_0.ogg
- Licença: CC0 — https://creativecommons.org/publicdomain/zero/1.0/
- Uso autorizado pelo usuário em 22/10/2026: apenas na mordida dos exemplares troféu.
- Arquivo no jogo: `res://assets/audio/sfx/fish_bite_trophy.wav`.
- Adaptação: decodificação do Ogg original para WAV mono PCM de 16 bits/48 kHz, sem cortes; duração aproximada de 0,294 segundo.
- Reprodução: -16 dB no canal Fish para compensar o pico mais alto da fonte, uma vez no início da oportunidade de fisgar. Seleção pela classificação existente `FishAI.is_trophy_specimen()`; não muda o tamanho nem as probabilidades dos peixes.
- SHA-256 do Ogg original: `679E360C29FD61BBAA47BD5FF130652F9FF7D9B3A30FC010810671D19F0EBC71`.
- SHA-256 do WAV utilizado: `F50D5A13253BFD1E4DC55CC44D2FB9E94E16DE2C3A2E2E07C5BD1B7B59047BF9`.

Ambos os avisos terminam naturalmente e não repetem durante a mesma oportunidade. Se houver fisgada, perda da oportunidade ou cancelamento antes do final do som, a reprodução é encerrada com uma saída de 0,05 segundo. Os reprodutores pertencem aos controladores locais e são liberados ao sair do mapa.

## Recolhimento com molinete — Fisheefects / reel

- Crédito indicado: Memoraphile @ You're Perfect Studio.
- Fonte: https://opengameart.org/content/fisheefects
- Pacote: https://opengameart.org/sites/default/files/FisheefectsComplete.zip
- Arquivo original: `reel.wav`.
- Licença escolhida entre as alternativas oferecidas: CC0 — https://creativecommons.org/publicdomain/zero/1.0/
- Arquivo no jogo: `res://assets/audio/sfx/fishing_retrieve_reel_loop.ogg`.
- Adaptação: corte inicial em 8,9 segundos; união das extremidades com sobreposição de 0,15 segundo, conversão para mono Ogg Vorbis. Duração final de 8,75 segundos; sem normalização.
- Reprodução: -10 dB no canal SFX; entrada de 0,08 segundo e saída de 0,12 segundo, retomando a posição anterior quando o recolhimento recomeça.
- Uso: recolhimento nos atos II e III com as varas com molinete apresentadas pelo rig (três varas padrão por nível e Maré Mansa), inclusive antes do presente de Fábio. O ato I não possui vara com molinete e não utiliza esse efeito.
- SHA-256 do WAV original: `9CCB4DFAAFF7A79B5EEC36C9276FEAD51F0DBAB78BC5223FADAC8AD1BF05BF51`.
- SHA-256 do Ogg adaptado: `FC4B865F34E4452E2A76A1BC02F0E3B89A6C78D2E52983DF5F644B828F6EB411`.

## Captura confirmada — Win sound effect

- Autor: Listener.
- Página: https://opengameart.org/content/win-sound-effect
- Arquivo original: https://opengameart.org/sites/default/files/Win%20sound.wav
- Licença: CC0 — https://creativecommons.org/publicdomain/zero/1.0/
- Escolha explícita do usuário em 22/10/2026, substituindo o candidato point_normal do Fisheefects.
- Arquivo no jogo: `res://assets/audio/sfx/fish_capture_win.wav`.
- Cópia integral do original, sem edição: WAV estéreo PCM de 16 bits/44,1 kHz, aproximadamente 4,446 segundos.
- Reprodução em -6 dB no canal SFX ao apresentar o cartão da captura confirmada, nos três atos; uma execução por apresentação, sem repetição. Respeita volume de efeitos, pausa e saída do mapa.
- SHA-256 do original e da cópia utilizada: `E4BB5377BF9490CA9BC5BC4D3D957F1EC74B930450D8AD578D15FE1C4F319CAF`.
