"""Create stage-two screen studies from existing art and editable vector layouts."""
from pathlib import Path
import json
import hashlib
import fitz
from PIL import Image
import BuildUIFoundationPreview as draw

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'art_review/ui/stage2_v1'
ART=ROOT/'assets'
TITLE_BACKGROUND=ART/'shared/ui/backgrounds/title_water_memory_v1.png'
PARK=ROOT/'.validation/act3/visual/pituacu_navigation_layout.png'
CLEAN_PARK=OUT/'pituacu_ui_clean_reference_v1.png'
ROD=ART/'acts/act_2/equipment/mare_mansa/rod_fabio_mare_mansa_v1.png'
WORM=ART/'acts/act_1/equipment/baits/worm_bait_v1.png'
DOUGH=ART/'acts/act_1/equipment/baits/dough_bait_v1.png'
PLUG=ART/'acts/act_2/equipment/fishing/midwater_plug_right_v1.png'

def asset(path,x,y,w,h):
    """Fit alpha bounds through SVG positioning; original pixels remain unchanged."""
    image=Image.open(path)
    bbox=image.getchannel('A').getbbox() if image.mode=='RGBA' else (0,0,*image.size)
    left,top,right,bottom=bbox
    scale=min(w/(right-left),h/(bottom-top))
    xpos=x+(w-(right-left)*scale)/2-left*scale
    ypos=y+(h-(bottom-top)*scale)/2-top*scale
    draw.embed(path,xpos,ypos,image.width*scale,image.height*scale)

def text(x,y,s,size=24,color='#F5EAD2',title=False,bold=False):
    draw.text(x,y,s,size,color,'title' if title else 'body',600 if title else 700 if bold else 400)

def panel(x,y,w,h,opacity=1,fill='#102D32'):
    draw.parts.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="20" fill="{fill}" opacity="{opacity}" stroke="#547277"/>')

def tag(x,y,label,color='#9FD8C1',width=150):
    draw.rect(x,y,width,36,'#183E43',18,color);text(x+15,y+25,label,20,color,bold=True)

def button(x,y,w,label,primary=False,icon=None,focus=False,h=64):
    if focus:draw.rect(x-6,y-6,w+12,h+12,'none',17,'#F5EAD2')
    draw.rect(x,y,w,h,'#D9B66F' if primary else '#183E43',12,'#D9B66F' if primary else '#547277')
    color='#102D32' if primary else '#F5EAD2'
    if icon:draw.icon(icon,x+22,y+(h-28)/2,28,color)
    text(x+(66 if icon else 24),y+h/2+9,label,26,color,bold=True)

def meter(x,y,w,label,value,color='#9FD8C1',status=None):
    text(x,y,label,24,bold=True)
    text(x+w-58,y,f'{value}%',22,color,bold=True)
    draw.rect(x,y+16,w,14,'#39565A',7)
    draw.rect(x,y+16,max(14,w*value/100),14,color,7)
    if status:text(x,y+64,status,20,'#C3D3CB')

def reset():draw.parts.clear()

def save(name):
    svg='<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080">'+''.join(draw.parts)+'</svg>'
    (OUT/f'{name}.svg').write_text(svg,encoding='utf-8')
    document=fitz.open(stream=svg.encode(),filetype='svg')
    document[0].get_pixmap().save(OUT/f'{name}.png')

def main_menu(has_save=True):
    reset();draw.embed(TITLE_BACKGROUND,0,0,1920,1080)
    panel(64,48,520,970,.94)
    draw.embed(ART/'shared/ui/brand/tempo_de_pesca_logo_v2.png',80,65,488,283)
    text(112,365,'Uma jornada sobre memórias',24,'#C3D3CB')
    y=416
    entries=[('Continuar','play',True),('Novo jogo',None,False),('Mapas','map',False),('Opções',None,False),('Sair',None,False)] if has_save else [('Novo jogo','play',True),('Opções',None,False),('Sair',None,False)]
    for i,(label,ic,primary) in enumerate(entries):button(112,y+i*84,424,label,primary,ic,i==0)
    if has_save:
        text(112,906,'SUA JORNADA',18,'#D9B66F',bold=True)
        text(112,945,'Continue de onde parou.',25)
    else:
        text(112,774,'Uma história para descobrir.',24)
        text(112,813,'O primeiro arremesso de Arthur.',24,'#C3D3CB')
    panel(64,1030,500,40,.96)
    text(82,1058,'↑ ↓ Navegar     Enter Confirmar',22)
    text(1574,1058,'Versão alpha',20)
    save('01_title_continue' if has_save else '01_title_new_game')

def fishing(fight=True,tutorial=False):
    reset()
    # Edited screenshot is a review backdrop only; never a runtime environment.
    draw.embed(CLEAN_PARK,0,0,1920,1080)
    # HUD lives entirely in the upper sky band. The lower 80% is unobstructed.
    if fight:
        panel(40,28,352,148,.45)
        for y,label,value,color in [(66,'Tensão da linha',64,'#D9B66F'),(128,'Resistência do peixe',38,'#9FD8C1')]:
            text(64,y,label,22)
            draw.rect(64,y+12,304,8,'#39565A',4)
            draw.rect(64,y+12,304*value/100,8,color,4)
    panel(1560,28,320,60,.42)
    asset(WORM,1576,38,32,40)
    text(1622,64,'Minhoca',18)
    draw.parts.append('<path d="M1754 42V74" stroke="#C3D3CB" stroke-opacity=".5"/>')
    draw.icon('pause',1782,44,28)
    text(1820,64,'Menu',18)
    if tutorial:
        panel(600,28,720,110,.48)
        text(628,66,'Recolha com W ou clique esquerdo.',25)
        text(628,106,'Desça com S ou clique direito.',25)
    save('02_fishing_tutorial' if tutorial else '02_fishing_fight' if fight else '02_fishing_wait')

def modal_base(title,sub):
    reset();draw.embed(PARK,0,0,1920,1080)
    draw.parts.append('<rect width="1920" height="1080" fill="#071C20" opacity=".76"/>')
    panel(112,72,1696,936,1,'#183E43')
    text(160,143,title,48,title=True)
    text(160,182,sub,24,'#C3D3CB')
    button(1588,106,168,'Voltar',False,'back',h=56)
    draw.parts.append('<path d="M160 215H1760" stroke="#547277"/>')

def equipment():
    modal_base('Equipamentos','Prepare sua próxima pescaria.')
    text(160,270,'VARA',20,'#D9B66F',bold=True)
    panel(160,296,928,300,1)
    text(192,346,'Maré Mansa',40,title=True)
    tag(868,314,'✓ Equipada',width=190)
    asset(ROD,192,385,864,148)
    text(192,570,'Presente de Fábio',24,'#C3D3CB')
    text(160,651,'ISCA',20,'#D9B66F',bold=True)
    for x,label,path,selected in [(160,'Minhoca',WORM,True),(478,'Massa',DOUGH,False),(796,'Plug de meia-água',PLUG,False)]:
        panel(x,677,292,234,1)
        if selected:draw.rect(x-4,673,300,242,'none',22,'#D9B66F')
        asset(path,x+34,694,224,112)
        text(x+24,840,label,27,title=True)
        text(x+24,882,'✓ Equipada' if selected else 'Disponível',22,'#9FD8C1' if selected else '#C3D3CB')
    panel(1140,256,620,655,1)
    text(1176,312,'Seu conjunto',36,title=True)
    draw.icon('rod',1176,347,28,'#D9B66F');text(1222,372,'Maré Mansa',28)
    draw.icon('float',1176,407,28,'#D9B66F');text(1222,432,'Minhoca',28)
    draw.parts.append('<path d="M1176 468H1724" stroke="#547277"/>')
    text(1176,522,'A escolha acompanha a pescaria.',28,title=True)
    text(1176,570,'Selecione uma isca disponível',25,'#C3D3CB')
    text(1176,608,'para trocar o equipamento.',25,'#C3D3CB')
    text(1176,685,'Outros equipamentos',28,title=True)
    draw.icon('lock',1176,717,26,'#C3D3CB')
    text(1220,740,'Disponíveis conforme a jornada.',23,'#C3D3CB')
    button(1176,810,548,'Manter este conjunto',True,'check')
    text(160,963,'← → Selecionar     Enter Equipar     Esc Voltar',24,'#C3D3CB')
    save('03_equipment')

def shop():
    modal_base('Loja','Iscas prontas para o próximo arremesso.')
    draw.icon('coin',1370,156,28,'#D9B66F');text(1414,180,'Saldo: 180',28,bold=True)
    text(160,272,'ISCAS',20,'#D9B66F',bold=True)
    items=[('Minhoca',WORM,'✓ Equipada','Já disponível',True),('Massa',DOUGH,'Disponível na loja','30 moedas',False),('Plug de meia-água',PLUG,'Disponível na loja','150 moedas',False)]
    for i,(label,path,status,price,owned) in enumerate(items):
        x=160+i*344;panel(x,300,320,566,1)
        asset(path,x+44,338,232,210)
        text(x+24,598,label,32,title=True)
        text(x+24,642,status,22,'#9FD8C1' if owned else '#C3D3CB')
        text(x+24,718,price,28,bold=True)
        button(x+24,766,272,'Equipada' if owned else 'Comprar',not owned,'check' if owned else None)
    panel(1228,256,532,610,1)
    text(1264,312,'Suas capturas',36,title=True)
    text(1264,364,'Tilápia',27,title=True);text(1584,364,'0,80 kg',24,'#C3D3CB')
    text(1264,404,'Carpa',27,title=True);text(1584,404,'1,20 kg',24,'#C3D3CB')
    draw.parts.append('<path d="M1264 440H1724" stroke="#547277"/>')
    text(1264,495,'Venda o inventário para comprar',24,'#C3D3CB')
    text(1264,533,'outras iscas.',24,'#C3D3CB')
    button(1264,766,460,'Vender capturas',True,'coin')
    text(160,963,'Os itens adquiridos ficam disponíveis em Equipamentos.',24,'#C3D3CB')
    save('03_shop')

def index_html():
    screens=[('01_title_continue','Tela inicial','Com salvamento'),('02_fishing_fight','Pesca','Indicadores de luta'),('03_equipment','Equipamentos','Conjunto e seleção'),('03_shop','Loja','Iscas e capturas')]
    thumbs=''.join(f'<button class="thumb" data-screen="{id}"><img src="{id}.png" alt=""><strong>{title}</strong><span>{sub}</span></button>' for id,title,sub in screens)
    # Screen buttons are a review navigator. They do not claim game functionality.
    return '''<!doctype html><html lang="pt-BR"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Tempo de Pesca · Composições de interface</title><style>@font-face{font-family:Signika;src:url('../../../assets/shared/ui/fonts/signika_variable.ttf')}@font-face{font-family:Grenze;src:url('../../../assets/shared/ui/fonts/grenze_variable.ttf')}*{box-sizing:border-box}body{margin:0;background:#091e22;color:#f5ead2;font:18px Signika,sans-serif}main{max-width:1560px;margin:auto;padding:28px 36px}header{display:flex;align-items:center;justify-content:space-between;gap:20px;border-bottom:1px solid #547277;padding-bottom:20px}h1{font:600 35px Grenze;margin:0}.tag{color:#d9b66f;font-size:14px}p{color:#c3d3cb;line-height:1.5}.thumbs{display:grid;grid-template-columns:repeat(4,1fr);gap:16px;margin:20px 0}.thumb{background:#183e43;color:#f5ead2;text-align:left;border:1px solid #547277;border-radius:12px;overflow:hidden;padding:0;cursor:pointer}.thumb img{width:100%;display:block}.thumb strong,.thumb span{display:block;margin:10px 14px}.thumb strong{font:600 23px Grenze}.thumb span{font:16px Signika;color:#c3d3cb;margin-bottom:14px}.thumb[aria-pressed=true]{outline:2px solid #d9b66f;outline-offset:3px}.stage img{width:100%;height:auto;display:block;border-radius:12px}.options{display:flex;align-items:center;gap:12px;flex-wrap:wrap;margin:18px 0}button.option{font:600 18px Signika;border:1px solid #d9b66f;background:#183e43;color:#f5ead2;padding:10px 18px;border-radius:10px;cursor:pointer}button:focus-visible{outline:3px solid #f5ead2;outline-offset:4px}.caption{border-left:3px solid #d9b66f;padding-left:18px}.pair{display:grid;grid-template-columns:1fr 1fr;gap:20px;margin-top:26px}.pair img{width:100%;border-radius:12px}footer{font-size:15px;color:#c3d3cb;margin-top:28px;border-top:1px solid #547277;padding-top:18px}a{color:#d9b66f}@media(max-width:800px){main{padding:20px}.thumbs{grid-template-columns:repeat(2,1fr)}.pair{grid-template-columns:1fr}header{display:block}}</style><main><header><h1>Tempo de Pesca · A interface encontra a paisagem</h1><span class="tag">ETAPA 2 / ESTUDO V3</span></header><p>Composições para avaliar a identidade antes de aplicá-la às telas do jogo. Valores e estados são exemplos de apresentação.</p><nav class="thumbs" aria-label="Composições">'''+thumbs+'''</nav><div class="options"><button class="option" id="save-mode">Tela inicial sem salvamento</button><button class="option" id="fight-mode">Pesca em espera</button><button class="option" id="tutorial-mode">Ver início da fase / tutorial</button><a href="../animation_autosprite_v1/preview.html">Ver animações do AutoSprite</a></div><div class="stage"><img id="screen" src="01_title_continue.png" alt="Composição da tela inicial"></div><p class="caption" id="caption"></p><div class="pair"><div><h2 style="font:600 28px Grenze">Do cenário à interface</h2><p>A abertura preserva a descoberta dos mapas: água, reflexos e vegetação sem local identificável. Uma área de contraste estável sustenta logo e comandos.</p></div><div><h2 style="font:600 28px Grenze">A informação entra no momento certo</h2><p>Espera e luta têm apresentações separadas. Força de arremesso, tensão e resistência pertencem a fases diferentes; não ficam todas na tela ao mesmo tempo.</p></div></div><footer>Grenze + Signika · fundo exclusivo da abertura e artes do projeto · sem geração adicional no AutoSprite · nenhuma tela do jogo substituída neste estudo</footer></main><script>const descriptions={"02_fishing_tutorial":"Início da fase / tutorial: dicas temporárias no céu, sem medidores de luta. Tensão e resistência aparecem exclusivamente durante a luta com um peixe.","01_title_continue":"Tela inicial com salvamento: Continuar recebe prioridade; Mapas permanece acessível. Ao iniciar outro jogo, a integração deverá confirmar a substituição do progresso.","01_title_new_game":"Tela inicial sem salvamento: Novo jogo é a ação principal. Continuar e Mapas não são apresentados neste estado.","02_fishing_fight":"HUD mínimo de luta: apenas tensão da linha e resistência do peixe no céu, isca e Menu no canto superior. Sem nome do mapa. Água, personagem e linha ficam sem sobreposição. Fundo de navegação; valores ilustrativos.","02_fishing_wait":"Espera: apenas a isca e o acesso ao Menu. Sem nome do mapa, medidores, avisos ou dicas permanentes. A área de pesca fica livre.","03_equipment":"Equipamentos: imagem da Maré Mansa, escolha de isca e confirmação de equipado. O conjunto exibido é ilustrativo; itens sem identidade definida não receberam nomes novos.","03_shop":"Loja: preços reais do cadastro para massa e plug; saldo e capturas são exemplos. O cálculo da venda será fornecido pelo jogo. Equipamentos e loja continuam sendo telas distintas."};let active='02_fishing_fight';function show(id){active=id;document.getElementById('screen').src=id+'.png';document.getElementById('screen').alt=descriptions[id];document.getElementById('caption').textContent=descriptions[id];document.querySelectorAll('[data-screen]').forEach(b=>b.setAttribute('aria-pressed',String(b.dataset.screen===id||(id==='01_title_new_game'&&b.dataset.screen==='01_title_continue')||(id==='02_fishing_wait'&&b.dataset.screen==='02_fishing_fight'))));document.getElementById('save-mode').hidden=!id.startsWith('01_');document.getElementById('fight-mode').hidden=!id.startsWith('02_');document.getElementById('tutorial-mode').hidden=!id.startsWith('02_');document.getElementById('save-mode').textContent=id==='01_title_new_game'?'Tela inicial com salvamento':'Tela inicial sem salvamento';document.getElementById('fight-mode').textContent=id==='02_fishing_wait'?'Pesca em luta':'Pesca em espera';}document.getElementById('tutorial-mode').onclick=()=>show('02_fishing_tutorial');document.querySelectorAll('[data-screen]').forEach(b=>b.onclick=()=>show(b.dataset.screen));document.getElementById('save-mode').onclick=()=>show(active==='01_title_new_game'?'01_title_continue':'01_title_new_game');document.getElementById('fight-mode').onclick=()=>show(active==='02_fishing_wait'?'02_fishing_fight':'02_fishing_wait');show(active);</script></html>'''

def main():
    OUT.mkdir(parents=True,exist_ok=True)
    main_menu(True);main_menu(False);fishing(True);fishing(False);fishing(False,True);equipment();shop()
    (OUT/'index.html').write_text(index_html(),encoding='utf-8')
    manifest={'status':'visual_studies_not_gameplay','canvas':[1920,1080],'fonts':['Grenze','Signika'],'sources':[str(p.relative_to(ROOT)) for p in [TITLE_BACKGROUND,PARK,CLEAN_PARK,ROD,WORM,DOUGH,PLUG]],'illustrative_data':{'shop_balance':180,'inventory':[{'species':'tilapia','weight':.8},{'species':'carpa','weight':1.2}],'fight_tension_percent':64,'fight_stamina_percent':38},'prices_from_GameState':{'massa':30,'artificial':150},'files':[]}
    for p in sorted(OUT.glob('*')):
        if p.suffix in ('.svg','.png','.html'):manifest['files'].append({'name':p.name,'bytes':p.stat().st_size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
    (OUT/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2),encoding='utf-8')
    print('Stage 2: seven compositions rendered; minimalist sky HUD and temporary tutorial.')

if __name__=='__main__':main()
