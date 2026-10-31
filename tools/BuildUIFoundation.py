"""Build editable stage-one UI identity assets. Does not alter game scenes."""
from pathlib import Path
import json
import html
import hashlib

ROOT = Path(__file__).resolve().parents[1]
UI = ROOT / 'assets/shared/ui'
REVIEW = ROOT / 'art_review/ui/foundation_v1'
COLORS = {
    'deep_water': '#102D32', 'panel': '#183E43', 'raised': '#235159',
    'sand': '#F5EAD2', 'muted': '#C3D3CB', 'gold': '#D9B66F',
    'gold_hover': '#E9CB8A', 'gold_pressed': '#BE9956',
    'mint': '#9FD8C1', 'coral': '#F2A18D', 'disabled': '#547277',
    'night': '#162E52', 'grove': '#314E3E',
}

ICONS = {
    'play': '<path d="M9 5l11 7-11 7z"/>',
    'pause': '<path d="M8 5v14M16 5v14"/>',
    'back': '<path d="M14 5l-7 7 7 7M7 12h14"/>',
    'close': '<path d="M6 6l12 12M18 6L6 18"/>',
    'check': '<path d="M5 12l4 4L19 6"/>',
    'lock': '<rect x="5" y="10" width="14" height="10" rx="3"/><path d="M8 10V7a4 4 0 018 0v3M12 14v2"/>',
    'map': '<path d="M3 6l6-3 6 3 6-3v15l-6 3-6-3-6 3zM9 3v15M15 6v15"/>',
    'rod': '<path d="M4 21L16 4q3-3 4 1v10"/><circle cx="20" cy="17" r="2"/><path d="M7 17l2 2"/>',
    'fish': '<path d="M3 12q8-12 15 0-7 12-15 0zM18 12l4-5v10z"/><circle cx="8" cy="11" r=".7"/><path d="M11 5l3-2 1 4"/>',
    'coin': '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="6"/><path d="M12 8v8M10 9h3a2 2 0 010 4h-2a2 2 0 000 3h3"/>',
    'float': '<path d="M12 2v5M12 17v5"/><ellipse cx="12" cy="12" rx="4" ry="6"/><path d="M8 12h8"/>',
    'trophy': '<path d="M7 4h10v6a5 5 0 01-10 0zM7 6H3v3a4 4 0 004 4M17 6h4v3a4 4 0 01-4 4M12 15v5M8 21h8"/>',
}

def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding='utf-8')

def icon_svg(body, color=COLORS['sand']):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"><g fill="none" stroke="{color}" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">{body}</g></svg>'

def symbol_svg(background=False):
    bg = '<rect x="4" y="4" width="120" height="120" rx="28" fill="#102D32"/>' if background else ''
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">{bg}
<g fill="none" stroke-linecap="round" stroke-linejoin="round">
<path d="M31 57C12 24 85 11 88 38c2 14-15 14-18 27" stroke="#D9B66F" stroke-width="4"/>
<path d="M43 99c-25-11 8-23 30-19s34 16 10 21M37 109c17 9 48 7 60-2" stroke="#9FD8C1" stroke-width="4"/>
<g transform="rotate(24 67 74)"><path d="M67 48v9M67 91v9" stroke="#F5EAD2" stroke-width="3"/>
<ellipse cx="67" cy="74" rx="10" ry="19" fill="#F5EAD2" stroke="#D9B66F" stroke-width="2"/>
<path d="M57 74h20q0 19-10 19T57 74" fill="#F2A18D" stroke="none"/></g></g></svg>'''

def rgba(hex_value, alpha=1):
    return 'Color(' + ', '.join([f'{int(hex_value[i:i+2],16)/255:.6f}' for i in (1,3,5)] + [str(alpha)]) + ')'

def make_theme():
    blocks = []
    def style(name, fill, border=None, width=1, radius=12, margin=20):
        props = [f'[sub_resource type="StyleBoxFlat" id="{name}"]',
                 f'bg_color = {rgba(fill)}']
        for edge in ('left','top','right','bottom'):
            props += [f'content_margin_{edge} = {float(margin if edge in ("left","right") else 12)}']
            if border: props += [f'border_width_{edge} = {width}']
        if border: props += [f'border_color = {rgba(border)}']
        props += [f'corner_radius_{c} = {radius}' for c in ('top_left','top_right','bottom_left','bottom_right')]
        blocks.append('\n'.join(props))
    style('primary',COLORS['gold'])
    style('hover',COLORS['gold_hover'])
    style('pressed',COLORS['gold_pressed'])
    style('disabled',COLORS['panel'],COLORS['disabled'])
    style('secondary',COLORS['panel'],COLORS['gold'])
    style('secondary_hover',COLORS['raised'],COLORS['gold_hover'])
    style('secondary_pressed',COLORS['deep_water'],COLORS['gold'])
    style('panel',COLORS['panel'],COLORS['disabled'],radius=20,margin=28)
    style('track',COLORS['deep_water'],COLORS['disabled'],radius=8,margin=0)
    style('fill',COLORS['mint'],radius=8,margin=0)
    blocks.append('[sub_resource type="StyleBoxFlat" id="focus"]\nbg_color = Color(0, 0, 0, 0)\ndraw_center = false\nborder_color = '+rgba(COLORS['sand'])+'\n'+ '\n'.join(f'border_width_{e} = 3\nexpand_margin_{e} = 5.0' for e in ('left','top','right','bottom'))+'\n'+ '\n'.join(f'corner_radius_{c} = 16' for c in ('top_left','top_right','bottom_left','bottom_right')))
    blocks += [
        '[sub_resource type="FontVariation" id="body_regular"]\nbase_font = ExtResource("1_body")\nvariation_opentype = {"wght": 400.0}',
        '[sub_resource type="FontVariation" id="body_bold"]\nbase_font = ExtResource("1_body")\nvariation_opentype = {"wght": 700.0}',
        '[sub_resource type="FontVariation" id="title_semibold"]\nbase_font = ExtResource("2_title")\nvariation_opentype = {"wght": 600.0}',
    ]
    resources = '\n\n'.join(blocks)
    props = ['[resource]', 'default_font = SubResource("body_regular")','default_font_size = 24']
    for typ in ('Button','SecondaryButton'):
        props.append(f'{typ}/fonts/font = SubResource("body_bold")')
        if typ == 'SecondaryButton': props.append('SecondaryButton/base_type = &"Button"')
        for state in ('normal','hover','pressed','disabled','focus'):
            id_ = {'normal':'primary','hover':'hover','pressed':'pressed','disabled':'disabled','focus':'focus'}[state]
            if typ == 'SecondaryButton' and state in ('normal','hover','pressed'):
                id_ = {'normal':'secondary','hover':'secondary_hover','pressed':'secondary_pressed'}[state]
            props.append(f'{typ}/styles/{state} = SubResource("{id_}")')
        for state in ('font_color','font_hover_color','font_pressed_color','font_focus_color'):
            props.append(f'{typ}/colors/{state} = {rgba(COLORS["deep_water" if typ == "Button" else "sand"])}')
        props += [f'{typ}/colors/font_disabled_color = {rgba(COLORS["muted"])}',f'{typ}/constants/outline_size = 0']
    props += ['PanelContainer/styles/panel = SubResource("panel")',
              'Label/colors/font_color = '+rgba(COLORS['sand']),
              'Title/base_type = &"Label"','Title/fonts/font = SubResource("title_semibold")','Title/font_sizes/font_size = 40',
              'Title/colors/font_color = '+rgba(COLORS['sand']),
              'ProgressBar/styles/background = SubResource("track")','ProgressBar/styles/fill = SubResource("fill")',
              'VBoxContainer/constants/separation = 16','HBoxContainer/constants/separation = 16']
    return f'''[gd_resource type="Theme" load_steps={len(blocks)+3} format=3]

[ext_resource type="FontFile" path="res://assets/shared/ui/fonts/signika_variable.ttf" id="1_body"]
[ext_resource type="FontFile" path="res://assets/shared/ui/fonts/grenze_variable.ttf" id="2_title"]

{resources}

''' + '\n'.join(props) + '\n'

def build_html():
    swatches = ''.join(f'<div class="swatch"><div style="background:{COLORS[k]}"></div><b>{n}</b><code>{COLORS[k]}</code></div>' for k,n in [('deep_water','Água profunda'),('panel','Petróleo'),('sand','Areia'),('gold','Dourado'),('mint','Vitória'),('coral','Atenção')])
    icons = ''.join(f'<div class="icon-sample">{icon_svg(body)}<span>{name}</span></div>' for name,body in ICONS.items())
    return '''<!doctype html><html lang="pt-BR"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Tempo de Pesca · Fundação visual v1</title>
<style>
@font-face{font-family:Signika;src:url('../../../assets/shared/ui/fonts/signika_variable.ttf');font-weight:200 900}
@font-face{font-family:Grenze;src:url('../../../assets/shared/ui/fonts/grenze_variable.ttf');font-weight:100 900}
:root{--ink:#102d32;--panel:#183e43;--raised:#235159;--sand:#f5ead2;--gold:#d9b66f;--muted:#c3d3cb;--mint:#9fd8c1;--coral:#f2a18d}
*{box-sizing:border-box}body{margin:0;background:#091e22;color:var(--sand);font:16px Signika,sans-serif}main{max-width:1440px;margin:auto;padding:40px 52px 48px}header{display:flex;justify-content:space-between;align-items:center;padding-bottom:24px;border-bottom:1px solid #456166}header strong{font-weight:750;letter-spacing:2px;font-size:13px}.tag,.eyebrow{font-size:11px;letter-spacing:2px;text-transform:uppercase;color:var(--gold)}.tag{padding:8px 12px;border:1px solid #456166;border-radius:30px}.hero{display:grid;grid-template-columns:1.4fr 1fr;gap:32px;margin:28px 0}.hero-art{position:relative;min-height:370px;border-radius:24px;overflow:hidden;background:linear-gradient(0deg,#102d32b8,#102d3240),url('../../../assets/acts/act_1/landscape/dique/reference/preview/composite_preview.png') center/cover;display:grid;place-items:center;border:1px solid #547277}.hero-art img{width:86%;max-height:315px;object-fit:contain;filter:drop-shadow(0 8px 14px #071c20aa)}.hero-art small{position:absolute;bottom:16px;left:22px;font-size:11px;letter-spacing:1px;color:#f5ead2}.intro{padding:25px 10px}h1{font:500 47px/1.12 Grenze,serif;margin:14px 0 18px;letter-spacing:-1px}p{line-height:1.65;color:var(--muted)}.marks{display:flex;align-items:center;gap:20px;margin-top:22px}.marks img{width:72px;height:72px}.compact{font:600 26px/1 Grenze,serif}.compact small{display:block;font:12px Signika;margin-top:10px;letter-spacing:1.5px;color:var(--gold)}.section-title{display:flex;align-items:baseline;gap:12px;margin:26px 0 16px}.section-title span{font:12px Signika;color:var(--gold)}h2{font:500 25px Grenze;margin:0}.palette{display:grid;grid-template-columns:repeat(6,1fr);gap:12px}.swatch{background:var(--panel);border:1px solid #456166;border-radius:12px;overflow:hidden}.swatch>div{height:56px}.swatch b,.swatch code{display:block;margin:8px 12px}.swatch b{font-size:13px}.swatch code{font-size:11px;color:var(--muted);margin-bottom:12px}.twocol{display:grid;grid-template-columns:1fr 1fr;gap:28px}.card{border:1px solid #456166;background:var(--panel);border-radius:20px;padding:24px}.type-title{font:500 38px/1.2 Grenze;margin:10px 0}.type-body{font-size:23px;margin:16px 0 8px}.caption{font-size:12px;color:var(--muted)}.button-row{display:flex;gap:14px;align-items:center;flex-wrap:wrap;margin-top:16px}button{font:750 16px Signika;min-height:48px;padding:10px 24px;background:var(--gold);color:var(--ink);border:1px solid transparent;border-radius:12px;cursor:pointer;transition:background .14s,transform .14s}button:hover{background:#e9cb8a}button:active{background:#be9956;transform:translateY(1px)}button:focus-visible,button.focus{outline:3px solid var(--sand);outline-offset:5px}.secondary{background:transparent;border-color:var(--gold);color:var(--sand)}.secondary:hover{background:var(--raised)}button:disabled{background:#183e43;color:var(--muted);border-color:#547277;cursor:default;transform:none}.label{font-size:11px;letter-spacing:1px;color:var(--muted);margin-top:9px}.mini-state{display:inline-grid;justify-items:center;gap:5px}.mini-state button{min-height:40px;font-size:13px;padding:8px 16px}.icons{display:grid;grid-template-columns:repeat(6,1fr);gap:9px}.icon-sample{display:grid;place-items:center;padding:12px 3px;background:var(--ink);border-radius:10px;gap:8px}.icon-sample svg{width:26px;height:26px}.icon-sample span{font-size:10px;color:var(--muted)}.sample-panel{background:var(--ink);border:1px solid #547277;border-radius:16px;padding:20px;margin-top:16px}.panel-heading{display:flex;justify-content:space-between;align-items:center}.panel-heading b{font:500 26px Grenze}.chip{font-size:11px;color:var(--mint);border:1px solid #9fd8c166;border-radius:20px;padding:5px 10px}.meter{height:10px;background:#39565a;border-radius:10px;overflow:hidden;margin:10px 0}.meter i{display:block;width:64%;height:100%;background:var(--mint);border-radius:10px}.notice{border-left:3px solid var(--gold);padding:10px 14px;background:#d9b66f12;font-size:13px;color:var(--sand);margin-top:14px}.key{display:inline-grid;place-items:center;min-width:28px;min-height:28px;border:1px solid #7c9797;border-bottom-width:3px;border-radius:6px;padding:0 5px;color:var(--sand);font-size:12px}footer{display:flex;justify-content:space-between;gap:20px;border-top:1px solid #456166;margin-top:28px;padding-top:18px;color:var(--muted);font-size:12px}.themes{display:flex;gap:10px;margin:14px 0}.themes button{min-height:34px;font-size:12px;padding:6px 14px}.themes button[aria-pressed=true]{outline:2px solid var(--sand);outline-offset:3px}.night{background:#162e52}.grove{background:#314e3e}.toast{min-height:24px;color:var(--mint);font-size:13px;margin-top:16px}body.reduced *{transition:none!important}@media(max-width:850px){main{padding:24px}.hero,.twocol{grid-template-columns:1fr}.palette{grid-template-columns:repeat(3,1fr)}h1{font-size:36px}.hero-art{min-height:300px}footer{flex-direction:column}}@media(prefers-reduced-motion:reduce){*{transition:none!important}}
</style><main>
<header><strong>TEMPO DE PESCA</strong><span class="tag">Fundação visual · v2</span></header>
<section class="hero"><div class="hero-art"><img src="../../../assets/shared/ui/brand/tempo_de_pesca_logo_v2.png" alt="Logotipo ilustrado Tempo de Pesca"><small>MARCA PRINCIPAL · APLICAÇÃO SOBRE A ARTE DO DIQUE</small></div><div class="intro"><div class="eyebrow">Direção de arte / 21 outubro 2026</div><h1>Memórias que<br>seguem com a água.</h1><p>Uma identidade acolhedora para acompanhar o crescimento de Arthur. Pintura na marca, clareza nos comandos e espaço para a paisagem respirar.</p><div class="marks"><img src="../../../assets/shared/ui/brand/tempo_de_pesca_symbol_v1.svg" alt="Símbolo da boia e ondulações"><div class="compact">Tempo de Pesca<small>ASSINATURA COMPACTA + SÍMBOLO</small></div></div></div></section>
<div class="section-title"><span>01</span><h2>As cores da jornada</h2></div><section class="palette">''' + swatches + '''</section>
<div class="twocol"><section><div class="section-title"><span>02</span><h2>Voz e leitura</h2></div><div class="card"><div class="eyebrow">Grenze / títulos</div><div class="type-title">Cada pesca, uma história.</div><div class="caption">Letras estreitas e serifas marcantes · títulos curtos · peso 600</div><div class="type-body">Signika · Interface</div><p style="margin:8px 0">Equipamento pronto. Escolha a isca e encontre seu próximo ponto de pesca.</p><div class="caption">Leitura / 24 px no jogo · comandos / 24 px · números / 0123456789</div><div class="notice">Português: Água, Pituaçu, Maré Mansa, ação, tensão · English: Continue, Equipment, Fishing</div></div></section>
<section><div class="section-title"><span>03</span><h2>Botões e estados</h2></div><div class="card"><div class="eyebrow">Ação principal + ação secundária</div><div class="button-row"><button data-feedback="Ação principal selecionada.">Continuar</button><button class="secondary" data-feedback="Ação secundária selecionada.">Equipamentos</button></div><div class="button-row"><div class="mini-state"><button>Normal</button><span class="label">PADRÃO</span></div><div class="mini-state"><button style="background:#e9cb8a">Ponteiro</button><span class="label">DESTAQUE</span></div><div class="mini-state"><button class="focus">Foco</button><span class="label">CONTROLE</span></div><div class="mini-state"><button disabled>Indisponível</button><span class="label">DESABILITADO</span></div></div><div class="toast" role="status" id="feedback">Use Tab para conferir o foco dos comandos.</div><div class="caption">Raio 12 px · alvo mínimo 48 px na prancha / 56 px no jogo</div></div></section></div>
<div class="twocol"><section><div class="section-title"><span>04</span><h2>Uma família de símbolos</h2></div><div class="card"><div class="icons">''' + icons + '''</div><p class="caption" style="margin-bottom:0">Grade 24 × 24 · traço 1,8 · pontas arredondadas · ampliação proporcional</p></div></section>
<section><div class="section-title"><span>05</span><h2>Painel e informação</h2></div><div class="card" id="theme-card"><div class="eyebrow">Mesma estrutura / três ambientes</div><div class="themes"><button aria-pressed="true" data-theme="dique">Dique</button><button class="secondary" aria-pressed="false" data-theme="night">Itacimirim</button><button class="secondary" aria-pressed="false" data-theme="grove">Pituaçu</button></div><div class="sample-panel"><div class="panel-heading"><b>Pronto para pescar</b><span class="chip">✓ Equipado</span></div><p style="font-size:14px;margin:12px 0 0">Tensão da linha <span style="float:right">64%</span></p><div class="meter"><i></i></div><div class="caption"><span class="key">E</span> Equipamentos &nbsp; <span class="key">Esc</span> Voltar</div></div><div class="notice">Animações: produção no AutoSprite.<br>Esta prancha apresenta as bases estáticas.</div></div></section></div>
<footer><span>Estudo v2 · identidade proposta para avaliação · sem alteração das telas do jogo</span><span>Grenze + Signika / licenças OFL incluídas</span></footer></main>
<script>document.querySelectorAll('[data-feedback]').forEach(b=>b.onclick=()=>{document.getElementById('feedback').textContent=b.dataset.feedback});document.querySelectorAll('[data-theme]').forEach(b=>b.onclick=()=>{document.querySelectorAll('[data-theme]').forEach(x=>x.setAttribute('aria-pressed',String(x===b)));document.getElementById('theme-card').style.background={dique:'#183e43',night:'#162e52',grove:'#314e3e'}[b.dataset.theme]});</script></html>'''

def main():
    write(UI/'tokens_v2.json',json.dumps({'version':2,'status':'proposal','colors':COLORS,'spacing':[8,12,16,24,32,48,64], 'radii':{'button':12,'panel':20,'card':16},'icon':{'grid':24,'stroke':1.8,'sizes':[24,32,48]},'typography':{'title':{'family':'Grenze','size':40,'weight':600},'body':{'family':'Signika','size':24,'weight':400},'button':{'family':'Signika','size':24,'weight':700},'minimum_informative':20},'animation_production':'AutoSprite · https://www.autosprite.io/app'},indent=2,ensure_ascii=False))
    for name,body in ICONS.items(): write(UI/f'icons/{name}_v1.svg',icon_svg(body))
    write(UI/'brand/tempo_de_pesca_symbol_v1.svg',symbol_svg())
    write(UI/'brand/tempo_de_pesca_app_icon_v1.svg',symbol_svg(True))
    # Compact mark keeps exact font shapes as paths; no installed-font dependency.
    from fontTools.ttLib import TTFont
    from fontTools.pens.svgPathPen import SVGPathPen
    from fontTools.varLib.instancer import instantiateVariableFont
    font = TTFont(UI/'fonts/grenze_variable.ttf')
    font = instantiateVariableFont(font,{'wght':600},inplace=False)
    glyphs=font.getGlyphSet(); cmap=font.getBestCmap(); units=font['head'].unitsPerEm
    cursor=0; paths=[]
    for char in 'Tempo de Pesca':
        name=cmap[ord(char)]; pen=SVGPathPen(glyphs); glyphs[name].draw(pen)
        paths.append(f'<path transform="translate({cursor} 0)" d="{pen.getCommands()}"/>')
        cursor+=font['hmtx'][name][0]
    scale=58/units
    width=round(cursor*scale+24)
    write(UI/'brand/tempo_de_pesca_compact_v2.svg',f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="88" viewBox="0 0 {width} 88"><g transform="translate(12 64) scale({scale} {-scale})" fill="{COLORS["sand"]}">{"".join(paths)}</g></svg>')
    write(UI/'themes/tempo_de_pesca_v2.tres',make_theme())
    write(REVIEW/'index.html',build_html())
    manifest=[]
    for p in sorted(UI.rglob('*')):
        if p.is_file() and not p.name.endswith('.import'):
            manifest.append({'path':p.relative_to(ROOT).as_posix(),'bytes':p.stat().st_size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
    write(REVIEW/'manifest.json',json.dumps(manifest,indent=2))
    print(f'Foundation generated: {len(manifest)} assets; review: {REVIEW / "index.html"}')

if __name__ == '__main__': main()
