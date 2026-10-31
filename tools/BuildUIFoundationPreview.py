"""Render a static vector presentation, without a browser or installed fonts."""
from pathlib import Path
from functools import lru_cache
import base64
import json
import fitz
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.varLib.instancer import instantiateVariableFont
from BuildUIFoundation import ROOT, UI, REVIEW, COLORS, ICONS, icon_svg

@lru_cache(None)
def face(kind, weight):
    path = UI / ('fonts/grenze_variable.ttf' if kind == 'title' else 'fonts/signika_variable.ttf')
    f = TTFont(path)
    axes={'wght':weight}
    if kind == 'title': axes['wght']=600
    return instantiateVariableFont(f, axes,inplace=False)

parts=[]
def rect(x,y,w,h,fill='#183E43',radius=16,stroke=None):
    parts.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{radius}" fill="{fill}"'+(f' stroke="{stroke}"' if stroke else '')+'/>')

def text(x,y,s,size=20,color='#F5EAD2',kind='body',weight=400):
    f=face(kind,weight); glyphs=f.getGlyphSet(); cmap=f.getBestCmap(); scale=size/f['head'].unitsPerEm; cursor=0; path=[]
    for c in s:
        name=cmap.get(ord(c),cmap[32]); pen=SVGPathPen(glyphs); glyphs[name].draw(pen)
        path.append(f'<path transform="translate({cursor} 0)" d="{pen.getCommands()}"/>')
        cursor+=f['hmtx'][name][0]
    parts.append(f'<g fill="{color}" transform="translate({x} {y}) scale({scale} {-scale})">'+''.join(path)+'</g>')

def embed(path,x,y,w,h):
    if path.suffix=='.svg':
        import xml.etree.ElementTree as ET
        root=ET.fromstring(path.read_text(encoding='utf-8'))
        vw,vh=float(root.attrib['width']),float(root.attrib['height'])
        scale=min(w/vw,h/vh)
        inner=''.join(ET.tostring(child,encoding='unicode') for child in root)
        parts.append(f'<g transform="translate({x} {y}) scale({scale})">{inner}</g>')
        return
    mime='image/png' if path.suffix=='.png' else 'image/svg+xml'
    data=base64.b64encode(path.read_bytes()).decode()
    parts.append(f'<image x="{x}" y="{y}" width="{w}" height="{h}" href="data:{mime};base64,{data}"/>')

def icon(name,x,y,size=30,color='#F5EAD2'):
    import xml.etree.ElementTree as ET
    root=ET.fromstring(icon_svg(ICONS[name],color))
    inner=''.join(ET.tostring(child,encoding='unicode') for child in root)
    parts.append(f'<g transform="translate({x} {y}) scale({size/24})">{inner}</g>')

def button(x,y,w,label,state='normal'):
    fill={'normal':'#D9B66F','hover':'#E9CB8A','pressed':'#BE9956','disabled':'#183E43','secondary':'#183E43','focus':'#D9B66F'}[state]
    if state=='focus':rect(x-5,y-5,w+10,62,'none',16,'#F5EAD2')
    rect(x,y,w,52,fill,12,'#547277' if state=='disabled' else '#D9B66F' if state=='secondary' else None)
    text(x+18,y+34,label,20,'#F5EAD2' if state in ('secondary','disabled') else '#102D32',weight=700)

def section(n,label,x,y):
    text(x,y,n,15,'#D9B66F',weight=700); text(x+35,y,label,28,kind='title',weight=500)

def main():
    W,H=1600,1740
    rect(0,0,W,H,'#091E22',0)
    text(60,54,'TEMPO DE PESCA',18,weight=750)
    text(1160,54,'FUNDAÇÃO VISUAL · V2',14,'#D9B66F',weight=700)
    parts.append('<path d="M60 78H1540" stroke="#456166"/>')
    rect(60,110,850,400,'#102D32',24,'#547277')
    embed(UI/'brand/tempo_de_pesca_logo_v2.png',90,123,790,345)
    text(88,490,'MARCA PRINCIPAL · PINTURA, ÁGUA E MEMÓRIA',13,'#C3D3CB',weight=600)
    text(958,148,'DIREÇÃO DE ARTE / 21 OUT 2026',13,'#D9B66F',weight=700)
    text(956,211,'Memórias que',48,kind='title',weight=500)
    text(956,270,'seguem com a água.',48,kind='title',weight=500)
    text(958,318,'Uma identidade para acompanhar Arthur,',20,'#C3D3CB')
    text(958,348,'com calor na marca e clareza nos comandos.',20,'#C3D3CB')
    embed(UI/'brand/tempo_de_pesca_symbol_v1.svg',950,383,100,100)
    embed(UI/'brand/tempo_de_pesca_compact_v2.svg',1064,394,420,75)
    text(1076,482,'SÍMBOLO + ASSINATURA COMPACTA',12,'#D9B66F',weight=600)
    section('01','As cores da jornada',60,564)
    for i,(key,label) in enumerate([('deep_water','Água profunda'),('panel','Petróleo'),('sand','Areia'),('gold','Dourado'),('mint','Vitória'),('coral','Atenção')]):
        x=60+i*250
        rect(x,590,230,136,'#183E43',12,'#456166');rect(x+1,591,228,65,COLORS[key],11)
        text(x+16,682,label,17,weight=700);text(x+16,708,COLORS[key],14,'#C3D3CB')
    section('02','Voz e leitura',60,783);section('03','Botões e estados',820,783)
    rect(60,808,720,318,'#183E43',20,'#456166');rect(820,808,720,318,'#183E43',20,'#456166')
    text(86,847,'GRENZE / TÍTULOS',13,'#D9B66F',weight=700)
    text(86,904,'Cada pesca, uma história.',39,kind='title',weight=500)
    text(86,942,'Estreita, expressiva e com serifas marcantes.',18,'#C3D3CB')
    text(86,987,'Signika · Interface',28,weight=650)
    text(86,1027,'Água, Pituaçu, Maré Mansa, ação, tensão.',20,'#C3D3CB')
    text(86,1060,'Continue · Equipment · 0123456789',20,'#C3D3CB')
    text(86,1098,'Jogo: texto 24 px · título 40 px · legenda mínima 20 px',14,'#C3D3CB')
    text(846,847,'AÇÃO PRINCIPAL + AÇÃO SECUNDÁRIA',13,'#D9B66F',weight=700)
    button(846,872,220,'Continuar');button(1086,872,260,'Equipamentos','secondary')
    button(846,965,145,'Ponteiro','hover');button(1011,965,120,'Foco','focus');button(1151,965,165,'Pressionado','pressed');button(1336,965,178,'Indisponível','disabled')
    text(846,1056,'Contorno de foco visível para teclado e controle.',18,'#C3D3CB')
    text(846,1096,'Raio 12 px · altura mínima 56 px no jogo · margem 24 px',14,'#C3D3CB')
    section('04','Uma família de símbolos',60,1183);section('05','Painel e informação',820,1183)
    rect(60,1208,720,360,'#183E43',20,'#456166');rect(820,1208,720,360,'#183E43',20,'#456166')
    labels=['Jogar','Pausar','Voltar','Fechar','Confirmar','Bloqueado','Mapas','Vara','Peixe','Moeda','Boia','Troféu']
    for i,(name,label) in enumerate(zip(ICONS,labels)):
        x=86+(i%6)*112;y=1236+(i//6)*119
        rect(x,y,100,100,'#102D32',12);icon(name,x+33,y+18,34);text(x+10,y+80,label,13,'#C3D3CB')
    text(86,1529,'Grade 24 × 24 · traço 1,8 · pontas arredondadas',16,'#C3D3CB')
    text(846,1247,'MESMA ESTRUTURA / TRÊS AMBIENTES',13,'#D9B66F',weight=700)
    for i,(name,c) in enumerate([('Dique','#183E43'),('Itacimirim','#162E52'),('Pituaçu','#314E3E')]):
        x=846+i*220;rect(x,1264,206,40,c,10,'#547277');text(x+16,1291,name,17)
    rect(846,1328,668,148,'#102D32',16,'#547277')
    text(868,1372,'Pronto para pescar',30,kind='title',weight=500)
    icon('check',1340,1348,22,'#9FD8C1');text(1370,1367,'Equipado',17,'#9FD8C1')
    text(868,1410,'Tensão da linha',18,'#C3D3CB');text(1440,1410,'64%',18,'#C3D3CB')
    rect(868,1426,624,12,'#39565A',6);rect(868,1426,399,12,'#9FD8C1',6)
    text(868,1462,'[ E ] Equipamentos     [ Esc ] Voltar',14,'#C3D3CB')
    text(846,1511,'Animações: produção no AutoSprite.',19,'#D9B66F',weight=600)
    text(846,1542,'Esta prancha apresenta as bases estáticas.',17,'#C3D3CB')
    parts.append('<path d="M60 1620H1540" stroke="#456166"/>')
    text(60,1656,'ESTUDO V2 · IDENTIDADE PROPOSTA PARA AVALIAÇÃO',14,'#C3D3CB',weight=600)
    text(60,1690,'Fontes com licenças OFL incluídas · aplicação nas telas em etapa posterior',16,'#C3D3CB')
    text(1260,1690,'21 OUTUBRO 2026',14,'#D9B66F',weight=600)
    svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">'+''.join(parts)+'</svg>'
    (REVIEW/'foundation_board_v2.svg').write_text(svg,encoding='utf-8')
    doc=fitz.open(stream=svg.encode(),filetype='svg')
    doc[0].get_pixmap().save(REVIEW/'foundation_board_v2.png')
    print('Vector board and PNG rendered:',W,H)

if __name__=='__main__':main()
