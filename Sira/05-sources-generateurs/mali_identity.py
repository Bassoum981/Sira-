import random
G,Y,R='#14B53A','#FCD116','#CE1126'   # couleurs du drapeau malien (vert, or, rouge)
GD='#0E7A3D'                          # vert d'action, contraste 5.3:1 sur blanc
ASPH='#1F2329'; CREAM='#F3E9D2'; BROWN='#3B2A1E'; OCHRE='#B8742A'

def logo_tricolore(size=100, rx=22):
    s=(f'<path d="M{rx} 0 H33.4 V100 H{rx} Q0 100 0 {100-rx} V{rx} Q0 0 {rx} 0 Z" fill="{G}"></path>'
       f'<rect x="33.3" y="0" width="33.4" height="100" fill="{Y}"></rect>'
       f'<path d="M66.6 0 H{100-rx} Q100 0 100 {rx} V{100-rx} Q100 100 {100-rx} 100 H66.6 Z" fill="{R}"></path>'
       f'<path d="M27 100 L45.5 22 H54.5 L73 100 Z" fill="{ASPH}"></path>'
       f'<path d="M30.5 100 L46.4 26 M69.5 100 L53.6 26" stroke="#FFFFFF" stroke-width="1.6"></path>'
       f'<path d="M50 96 V84 M50 74 V64 M50 55 V47 M50 40 V34 M50 29 V25" stroke="#FFFFFF" stroke-width="3" stroke-linecap="round"></path>')
    return f'<svg width="{size}" height="{size}" viewBox="0 0 100 100" aria-hidden="true">{s}</svg>'

def bogolan(w,h,cell=26,seed=3,bg=BROWN,fg=CREAM):
    rnd=random.Random(seed); s=f'<rect width="{w}" height="{h}" fill="{bg}"></rect>'
    for j,y in enumerate(range(0,h,cell)):
        for i,x in enumerate(range(0,w,cell)):
            k=(i+j*2)%4
            cx,cy=x+cell/2,y+cell/2
            if k==0: s+=f'<path d="M{x+4} {cy+4} L{x+9} {cy-4} L{x+14} {cy+4} L{x+19} {cy-4} L{x+23} {cy+4}" fill="none" stroke="{fg}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"></path>'
            elif k==1: s+=''.join(f'<circle cx="{cx+dx}" cy="{cy+dy}" r="1.8" fill="{fg}"></circle>' for dx,dy in((-6,-6),(6,-6),(0,0),(-6,6),(6,6)))
            elif k==2: s+=f'<path d="M{cx-7} {cy} H{cx+7} M{cx} {cy-7} V{cy+7}" stroke="{fg}" stroke-width="2.2" stroke-linecap="round"></path>'
            else: s+=f'<rect x="{cx-6}" y="{cy-6}" width="12" height="12" fill="none" stroke="{fg}" stroke-width="2"></rect><circle cx="{cx}" cy="{cy}" r="2" fill="{fg}"></circle>'
    return s

def logo_bogolan(size=100):
    s=f'<rect width="100" height="100" rx="22" fill="{BROWN}"></rect>'
    pat=bogolan(84,84,21,bg=BROWN,fg='#7A6048').replace('<rect width="84" height="84" fill="#3B2A1E"></rect>','')
    s+=f'<g transform="translate(8 8)">{pat}</g>'
    s+=f'<circle cx="50" cy="50" r="31" fill="#FFFFFF"></circle><circle cx="50" cy="50" r="31" fill="none" stroke="{R}" stroke-width="6"></circle>'
    s+=f'<path d="M40 70 L47.5 32 H52.5 L60 70 Z" fill="{ASPH}"></path><path d="M50 66 V60 M50 54 V48 M50 43 V38" stroke="{Y}" stroke-width="2.4" stroke-linecap="round"></path>'
    return f'<svg width="{size}" height="{size}" viewBox="0 0 100 100" aria-hidden="true">{s}</svg>'


def logo_s(size=100):
    s=f'<rect width="100" height="100" rx="22" fill="{Y}"></rect>'
    s+=f'<path d="M22 0 H40 L0 40 V22 Q0 0 22 0 Z" fill="{G}"></path><path d="M78 100 H60 L100 60 V78 Q100 100 78 100 Z" fill="{R}"></path>'
    d='M70 28 Q66 18 50 18 Q30 18 30 34 Q30 48 50 50 Q70 52 70 66 Q70 82 50 82 Q34 82 30 72'
    s+=f'<path d="{d}" fill="none" stroke="{ASPH}" stroke-width="15" stroke-linecap="round"></path>'
    s+=f'<path d="{d}" fill="none" stroke="#FFFFFF" stroke-width="2.4" stroke-dasharray="5 5" stroke-linecap="round"></path>'
    return f'<svg width="{size}" height="{size}" viewBox="0 0 100 100" aria-hidden="true">{s}</svg>'

def tricolor_bar(h=4):
    return f'<div style="flex: none; height: {h}px; display: flex"><span style="flex: 1; background: {G}"></span><span style="flex: 1; background: {Y}"></span><span style="flex: 1; background: {R}"></span></div>'
