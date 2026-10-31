# Abertura ampliada aplicada ao jogo — v3

Fonte: `art_review/ui/title_upscale_v1/title_water_upscale_3x.mp4`, ampliação 3× do vídeo fornecido pelo usuário. SHA256 e regiões de cada quadro estão em `manifest.json`.

Tela Main usa `scripts/TitleAnimatedBackground.gd` → `title_water_upscale_v3.tres`: 97 quadros opacos de 2256×1680, a 24 fps. O ciclo mantém os 4,041667 segundos. A proporção é preservada com preenchimento e recorte central, como na versão anterior. Música, créditos, logotipo, menus e preferências existentes não foram alterados.

São 49 atlas PNG com borda de proteção duplicada de dois pixels. Importação em compressão VRAM de alta qualidade, sem mipmaps, para reduzir a memória de textura em relação aos quadros RGB expandidos. Os frames são desenhados pelo Godot como sprites; o jogo não reproduz MP4 ou OGV.

Reprodução da conversão:

```powershell
python tools/BuildTitleWaterFrames.py --source art_review/ui/title_upscale_v1/title_water_upscale_3x.mp4 --output assets/shared/ui/backgrounds/title_water_upscale_v3 --resource-name title_water_upscale_v3.tres --vram
```

A origem do upscale é interpolação Lanczos e ajuste leve de nitidez, sem modelo de reconstrução por IA. Não representa detalhes nativos de uma geração em 2256×1680. O vídeo original e as versões anteriores foram preservados.

Verificação: importação no Godot e `tests/TitleAnimationProbe.tscn`, incluindo dimensões dos quadros usados pelo jogo, opacidade, taxa de quadros, avanço e repetição, opções/foco, redimensionamento e saída. Log e capturas finais: `.validation/title_animation/`. Prévia e capturas atualizadas: `art_review/ui/title_animation_v1/index.html`.

Para evitar carregar os 49 atlas no navegador, a prévia usa o MP4 ampliado e uma composição estática do menu. As capturas PNG vinculadas documentam a renderização real no Godot.
