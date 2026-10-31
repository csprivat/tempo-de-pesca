# Parallax horizontal do ATO I

`StableBackground` usa `DiqueBackgroundParallax.gd` para aplicar profundidade a partir da posição real suavizada da câmera. Âncora de composição: x=1920. Movimentos verticais não deslocam as camadas entre si, preservando o alinhamento da margem e da água.

Velocidades aparentes relativas ao mundo: céu 0,10; cidade 0,25; margem 0,50; estátuas 0,60 (Parallax2D existente); primeiro plano e água 1,00. Casas, estádio e torre pertencem à mesma textura urbana e permanecem no mesmo plano.

As duas metades do céu mantêm o mesmo deslocamento e o espelhamento que elimina a emenda. As metades da margem têm sobreposição de 48 pixels para cobrir margens transparentes da imagem. Árvores de primeiro plano permanecem ancoradas às bordas para não revelar o recorte vertical do asset.

`DiqueParallaxProbe.tscn` verificou deslocamento crescente de céu/cidade/margem/primeiro plano, cobertura horizontal e junção do céu em x=960,1920,2880, com capturas inspecionadas. Resultado: `DIQUE_PARALLAX_OK`. Regressão integrada dos três atos: `ACT3_INTEGRATION_OK` nos três processos.
