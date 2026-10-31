"""Prepare static vector references for animation production in AutoSprite."""
from pathlib import Path
import json
import fitz

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'art_review/ui/animation_autosprite_v1'

def main():
    ref=OUT/'references';ref.mkdir(parents=True,exist_ok=True)
    symbol=(ROOT/'assets/shared/ui/brand/tempo_de_pesca_symbol_v1.svg').read_text(encoding='utf-8')
    symbol=symbol.replace('width="128" height="128"','width="512" height="512"')
    fish='''<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 128 128"><g fill="none" stroke-linecap="round" stroke-linejoin="round"><path d="M25 65q34-43 64 0-30 43-64 0zM89 65l18-20v40z" fill="#183E43" stroke="#D9B66F" stroke-width="4"/><path d="M60 43l13-12 6 16" stroke="#D9B66F" stroke-width="4"/><circle cx="43" cy="61" r="3" fill="#F5EAD2"/><path d="M32 99q30 13 62-1" stroke="#9FD8C1" stroke-width="3"/><path d="M18 28v12M12 34h12M104 22v10M99 27h10" stroke="#F5EAD2" stroke-width="3"/></g></svg>'''
    trophy='''<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 128 128"><g stroke-linecap="round" stroke-linejoin="round"><path d="M44 36H26v14q0 20 22 20M84 36h18v14q0 20-22 20" stroke="#D9B66F" stroke-width="5" fill="none"/><path d="M43 26h42v28c0 18-42 34-42 0z" fill="#D9B66F" stroke="#F5EAD2" stroke-width="3"/><path d="M64 76v22M48 101h32" stroke="#D9B66F" stroke-width="6" fill="none"/><path d="M64 36l3 7 8 1-6 5 2 8-7-4-7 4 2-8-6-5 8-1z" fill="#183E43" stroke="none"/><path d="M20 81v10M15 86h10M105 12v12M99 18h12" stroke="#9FD8C1" stroke-width="3" fill="none"/></g></svg>'''
    specs=[
        {'id':'ui_float_idle','reference':'float_idle_reference.png','loop':True,'target_seconds':1.5,'target_frames':12,'target_fps':8,'prompt':'''Animate only this approved fishing-float UI symbol. Keep the entire composition and camera locked. The coral and ivory float gently bobs vertically by at most 3 percent of canvas height and tilts by at most 4 degrees. Mint water ripples softly widen and fade, then return seamlessly. The fishing line bends naturally without changing its design or thickness. Preserve the exact colors, clean outlines and transparent background. Keep consistent scale, center and padding in every frame. Seamless calm idle loop, no text, no new objects, no camera motion, no perspective change, no flashes. The last frame must connect smoothly to the first.'''},
        {'id':'ui_capture_highlight','reference':'capture_reference.png','loop':False,'target_seconds':0.75,'target_frames':9,'target_fps':12,'prompt':'''Animate this approved fish capture UI emblem as a short single success accent. Keep the fish silhouette, tail, eye and colors unchanged. Start at the reference pose, lift the emblem very slightly and scale it uniformly up to 106 percent, then settle exactly back to its reference scale and position. Two small ivory highlights gently brighten once and settle; the mint ripple briefly expands and returns. Keep the camera locked and the background fully transparent. No fish species transformation, no swimming or tail deformation, no lettering, no extra elements, no particle explosion, no metallic 3D effect. Fixed canvas and anchor. Finish on the original stable pose; this is a one-shot accent, not a loop.'''},
        {'id':'ui_reward_reveal','reference':'reward_reference.png','loop':False,'target_seconds':1.0,'target_frames':12,'target_fps':12,'prompt':'''Animate this approved matte gold trophy UI emblem as a restrained one-shot reward reveal. Preserve the cup, handles, stem, base and central star exactly. Begin with the intact emblem at 90 percent uniform scale, rise softly to 104 percent and settle to 100 percent at the fixed center. The two existing mint glints brighten in sequence and fade back to their reference appearance. Keep the shape rigid, with no bending, no rotation, no changes in perspective and no camera movement. Fully transparent background and constant canvas. No text, coins, confetti, new stars, metallic reflections or 3D bevels. End in a stable reference pose.'''},
    ]
    for spec,svg in zip(specs,[symbol,fish,trophy]):
        stem=Path(spec['reference']).stem
        (ref/f'{stem}.svg').write_text(svg,encoding='utf-8')
        doc=fitz.open(stream=svg.encode(),filetype='svg')
        doc[0].get_pixmap(alpha=True).save(ref/spec['reference'])
        spec.update({'canvas':[512,512],'anchor':[256,256],'alpha':True,'status':'awaiting_autosprite_generation','timing_note':'Targets for integration; configure according to options actually available in AutoSprite.'})
    (OUT/'animation_specs.json').write_text(json.dumps(specs,ensure_ascii=False,indent=2),encoding='utf-8')
    sections=['# Animações de interface — AutoSprite\n\nStatus: referências estáticas e prompts preparados; geração pendente de acesso à conta.\n\nPlataforma definida pelo usuário: https://www.autosprite.io/app.\n\nAs três imagens em references/ são entradas estáticas, não animações entregues. Os números de quadros e tempos abaixo são metas de integração; não representam opções verificadas na plataforma.\n']
    for s in specs:
        sections.append(f"## {s['id']}\n\nReferência: `references/{s['reference']}`. Canvas 512×512 RGBA, âncora central. Meta: {s['target_frames']} quadros, {s['target_fps']} FPS, {s['target_seconds']} s. Repetição: {'contínua' if s['loop'] else 'uma vez'}.\n\n{s['prompt']}\n")
    sections.append('## Verificação após exportação\n\nConferir dimensões e ordem dos quadros, alfa real, escala estável, margens, ausência de texto inventado, alinhamento central, consistência da boia/peixe/troféu e continuidade do ciclo da boia. Conferir a prévia em movimento antes de integrar. Preservar o download original e registrar formato, configuração e caminho de saída. Criar SpriteFrames apenas após validar a exportação. Não redesenhar o logotipo ou animar suas letras neste lote.\n')
    (OUT/'README.md').write_text('\n'.join(sections),encoding='utf-8')
    print('Prepared 3 static references and motion prompts:',OUT)

if __name__=='__main__':main()
