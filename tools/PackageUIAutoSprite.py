"""Package exported AutoSprite frames without redrawing or modifying the images."""
from pathlib import Path
import json
import hashlib
import shutil
from PIL import Image

ROOT=Path(__file__).resolve().parents[1]
REVIEW=ROOT/'art_review/ui/animation_autosprite_v1'
DEST=ROOT/'assets/shared/ui/animations'
DEFINITIONS=[
    {'id':'ui_float_idle','label':'Boia / espera','source':'ui_float_idle_original.png','animation':'idle','indices':[0,1,2,3,2,1],'fps':4,'loop':True,'note':'O ciclo recomendado usa os quatro primeiros quadros em ida e volta. Nos quadros posteriores da geração, a linha e as ondulações variam mais. Todos os 16 quadros originais permanecem disponíveis em source_full.'},
    {'id':'ui_capture_highlight','label':'Destaque de captura','source':'ui_capture_highlight_original.png','animation':'capture','indices':list(range(16)),'fps':20,'loop':False,'note':'Movimento discreto com variação de cor e brilho no desenho. Reproduzir uma vez; avaliar na escala final antes de aplicar ao jogo.'},
    {'id':'ui_reward_reveal','label':'Recompensa / troféu','source':'ui_reward_reveal_original.png','animation':'reward','indices':list(range(16)),'fps':16,'loop':False,'note':'Troféu com pequeno balanço e brilho das estrelas. Reprodução única. A geração introduziu inclinação, apesar do pedido de manter a orientação; avaliar antes de usar.'},
]

def spriteframes(item):
    blocks=[]
    for i in range(16):
        blocks.append(f'[sub_resource type="AtlasTexture" id="frame_{i}"]\natlas = ExtResource("1_sheet")\nregion = Rect2({i%4*256}, {i//4*256}, 256, 256)')
    def frames(indices):
        return ',\n'.join('{"duration": 1.0, "texture": SubResource("frame_%d")}'%i for i in indices)
    return f'''[gd_resource type="SpriteFrames" load_steps=18 format=3]

[ext_resource type="Texture2D" path="res://assets/shared/ui/animations/{item['id']}_sheet_v1.png" id="1_sheet"]

'''+'\n\n'.join(blocks)+f'''

[resource]
animations = [{{
"frames": [{frames(item['indices'])}],
"loop": {str(item['loop']).lower()},
"name": &"{item['animation']}",
"speed": {float(item['fps'])}
}}, {{
"frames": [{frames(list(range(16)))}],
"loop": false,
"name": &"source_full",
"speed": 8.0
}}]
'''

def main():
    DEST.mkdir(parents=True,exist_ok=True)
    reports=[]
    cards=[]
    for item in DEFINITIONS:
        source=REVIEW/'downloads'/item['source']
        destination=DEST/f'{item["id"]}_sheet_v1.png'
        shutil.copyfile(source,destination)
        image=Image.open(source)
        assert image.mode=='RGBA' and image.size==(1024,1024)
        frame_info=[]
        for i in range(16):
            frame=image.crop((i%4*256,i//4*256,i%4*256+256,i//4*256+256))
            alpha=frame.getchannel('A');bbox=alpha.getbbox()
            assert bbox is not None and alpha.getextrema()[0]==0
            frame_info.append({'index':i,'alpha_bbox':bbox,'touches_edge':bbox[0]==0 or bbox[1]==0 or bbox[2]==256 or bbox[3]==256})
        (DEST/f'{item["id"]}_v1.tres').write_text(spriteframes(item),encoding='utf-8')
        reports.append({**item,'status':'downloaded_and_packaged_for_review','sha256_original':hashlib.sha256(source.read_bytes()).hexdigest(),'sha256_runtime':hashlib.sha256(destination.read_bytes()).hexdigest(),'dimensions':[1024,1024],'cell':[256,256],'grid':[4,4],'frame_count':16,'frames':frame_info})
        cards.append(f'''<article><h2>{item['label']}</h2><div class="stage"><div class="sprite" data-id="{item['id']}" style="background-image:url('downloads/{item['source']}')"></div></div><p>{item['note']}</p><button data-play="{item['id']}">Reproduzir</button> <button data-original="{item['id']}">Ver 16 quadros originais</button><small>{len(item['indices'])} posições · {item['fps']} FPS · {'ciclo' if item['loop'] else 'uma vez'}</small></article>''')
    report={'platform':'https://www.autosprite.io/app','date':'2026-10-21','generation':{'mode':'Turbo 2s','credits_per_animation':5,'total_used':20,'remaining':10,'sessions':[{'used':15,'remaining':0},{'used':5,'remaining':10}],'frames':16,'cell':256,'compression':False,'bg_removal':'Default / fast'},'assets':reports,'reward':{'id':'ui_reward_reveal','name_in_autosprite':'Tempo de Pesca · Recompensa UI v2','status':'downloaded_and_packaged_for_review','history':'First version export blocked; current session showed 15 credits and 2 unlocks. User authorized continuing; regenerated once and exported.','credits_used_total':10,'purchase_made':False},'integration':'Independent resources only; no existing game scene changed.'}
    (REVIEW/'production_report.json').write_text(json.dumps(report,indent=2,ensure_ascii=False),encoding='utf-8')
    animations={x['id']:{'indices':x['indices'],'fps':x['fps'],'loop':x['loop']} for x in DEFINITIONS}
    page='''<!doctype html><html lang="pt-BR"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Tempo de Pesca · Animações AutoSprite</title><style>@font-face{font-family:Signika;src:url('../../../assets/shared/ui/fonts/signika_variable.ttf')}@font-face{font-family:Grenze;src:url('../../../assets/shared/ui/fonts/grenze_variable.ttf')}*{box-sizing:border-box}body{margin:0;background:#102d32;color:#f5ead2;font:19px Signika,sans-serif}main{max-width:1200px;margin:auto;padding:36px}h1,h2{font-family:Grenze,serif}h1{font-size:42px;margin-bottom:10px}h2{font-size:28px;margin:0 0 20px}.sub{color:#c3d3cb}.grid{display:grid;grid-template-columns:repeat(2,1fr);gap:24px}article{background:#183e43;padding:26px;border-radius:20px;border:1px solid #547277}.stage{display:flex;justify-content:center;padding:20px;background:#0b2226;border-radius:14px}.sprite{width:256px;height:256px;background-size:1024px 1024px;background-repeat:no-repeat}button{font:600 17px Signika;padding:12px 18px;background:#d9b66f;color:#102d32;border:0;border-radius:10px;cursor:pointer;margin:6px 0}button:focus-visible{outline:3px solid #f5ead2;outline-offset:4px}p{line-height:1.55}small{display:block;color:#c3d3cb;margin-top:16px}.notice{border-left:4px solid #f2a18d;padding:18px 24px;background:#183e43;margin-top:24px}.paused{color:#d9b66f}@media(max-width:800px){.grid{grid-template-columns:1fr}main{padding:20px}}</style><main><h1>Animações da fundação visual</h1><p class="sub">Geradas no AutoSprite · três folhas baixadas · prévias para avaliação</p><p id="motion-note"></p><div class="grid">'''+''.join(cards)+'''</div><div class="notice"><b>Recompensa / troféu</b><p>As três folhas estão disponíveis localmente. Saldo final mostrado na sessão atual: 10 créditos. Nenhuma compra realizada.</p></div><p class="sub">Os desenhos vêm das folhas exportadas. A prévia apenas seleciona e reproduz quadros; não redesenha a animação. As telas existentes do jogo permanecem sem alteração.</p></main><script>const definitions='''+json.dumps(animations)+''';const timers={};function play(id,original=false){clearInterval(timers[id]);const el=document.querySelector(`[data-id="${id}"]`);const d=definitions[id];const indices=original?Array.from({length:16},(_,i)=>i):d.indices;const fps=original?8:d.fps;let n=0;const show=()=>{const i=indices[n];el.style.backgroundPosition=`${-(i%4)*256}px ${-Math.floor(i/4)*256}px`;};show();timers[id]=setInterval(()=>{n++;if(n>=indices.length){if(!original&&d.loop)n=0;else{clearInterval(timers[id]);return;}}show();},1000/fps);}document.querySelectorAll('[data-play]').forEach(b=>b.onclick=()=>play(b.dataset.play));document.querySelectorAll('[data-original]').forEach(b=>b.onclick=()=>play(b.dataset.original,true));if(matchMedia('(prefers-reduced-motion: reduce)').matches){document.getElementById('motion-note').textContent='Movimento automático desativado pela preferência do sistema. Use Reproduzir para iniciar.';}else{Object.keys(definitions).forEach(id=>play(id));}</script></html>'''
    (REVIEW/'preview.html').write_text(page,encoding='utf-8')
    print('Packaged three original sheets and SpriteFrames. Current session used: 5; remaining: 10.')

if __name__=='__main__':main()
