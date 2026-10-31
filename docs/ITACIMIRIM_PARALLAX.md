# Parallax do ATO II

O panorama original continha céu e mar no mesmo PNG de 3840 × 1080. `FarSkyOcean` mantém a base e `FarOcean` reutiliza o PNG com máscara alpha gradual ao redor do horizonte (y=650..690), permitindo deslocar o oceano independentemente sem recriar ou reduzir a resolução da arte.

Velocidades aparentes horizontais: céu 0,10; oceano 0,30; costa e espuma de contato 0,55; primeiro plano/chão 1,00. A posição é calculada a partir do centro real da câmera, com referência em x=1920. Não existe deslocamento vertical entre camadas, e o piso jogável permanece ancorado às colisões. A camada oceânica acompanha a mesma transição de opacidade da base durante a pesca.

A espuma panorâmica estática foi desativada. Os dois efeitos existentes de oito quadros foram reposicionados em (1000,820) e (2840,820), escala 0,65 e reprodução 3,5 FPS com diferença de fase. Ambos têm deslocamento idêntico ao da costa; a opacidade varia suavemente no ciclo e acompanha a transição da pesca. Esta é a correção funcional com a arte existente, não uma nova animação do AutoSprite.

Correção de oclusão após revisão da gravação: os efeitos permanecem com z_index local 0 no grupo Surface (z global -1), atrás do PlayableGround (z global 0). A costa MidCoast permanece com alpha 1 durante todas as transições. O posicionamento anterior acima do piso fazia a espuma atravessar visualmente as pedras. Regiões cobertas pelo piso agora ocultam o efeito; os futuros assets devem mostrar o contato na borda exposta à água, sem elevar a espuma acima de toda a rocha.

Referências para novas ondas: executar `tools/prepare_coast_wave_references.py`. Dois recortes fixos de 768 × 384 serão preparados em `.validation/autosprite_coast_waves/`. No AutoSprite, manter pedras e enquadramento imóveis e animar somente água junto à borda; preferir uma camada de água separada com transparência para evitar duplicação das pedras. Receber vídeo e spritesheet, comparar resolução real por quadro e preservar alpha; MP4 normalmente não contém transparência. Extrair vídeo somente quando trouxer qualidade ou quantidade de quadros útil. Validar ponto de contato, horizonte, recorte, resolução e emenda do loop antes de substituir os efeitos existentes.

`Act2ParallaxProbe.tscn`: movimento relativo crescente, cobertura da janela, chão ancorado e ausência de subaquático antes da interação verificados em x=1000,1920,2840. Capturas de 1280 × 720 inspecionadas, com preservação das cores após a máscara. Resultado `ACT2_PARALLAX_OK`. Regressão de pesca e persistência dos três atos: `ACT3_INTEGRATION_OK` nos três processos.
