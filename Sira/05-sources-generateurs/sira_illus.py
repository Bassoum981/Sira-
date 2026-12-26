"""Sira — bibliothèque d'illustrations (style technique, vectoriel plat, sobre).

Deux familles :
  - vue de profil : véhicules détaillés, zone fautive cerclée de rouge
  - vue de dessus : schémas de circulation comme dans les manuels d'auto-école
Toutes les images : 320 x 240, fond neutre, coins arrondis.
"""
import math, os, json

W, H = 320, 240
P = dict(
    bg='#EDF0F3', bg2='#E3E7EC', asph='#5C636D', asph2='#4E555E', line='#F4F5F6', curb='#C9CED5',
    lat='#D9C4A1', lat2='#CDB48C', grass='#B9C7A4',
    tire='#22262C', tire_in='#2E333A', rim='#C3C9D1', rim2='#8F98A3', metal='#AEB5BE', metal2='#7E8792',
    dark='#1F2329', seat='#24282E', glass='#9DB8CF', glass2='#86A5C0',
    red='#B8312C', red2='#8F2420', blue='#2F5F99', blue2='#244A78', yel='#E3B33B', yel2='#C2952A',
    green='#2F7A4F', green2='#235C3B', white='#F3F4F5', white2='#D6DADF', orange='#D9822B', orange2='#B4691F',
    light='#F6E7B0', tail='#D9423C', amber='#E9A23B',
    skin='#6B4630', shirt='#40618C', shirt2='#6E7F57', shirt3='#8A5A44', shirt4='#5B5F8A', pants='#2E343D',
    uniform='#2E3E5C', fault='#D92D20', ok='#2E8B57', ink='#1F2329', muted='#6B7280',
)


def el(tag, **a):
    s = ' '.join(f'{k.rstrip("_").replace("_", "-")}="{v}"' for k, v in a.items())
    return f'<{tag} {s}></{tag}>'


def path(d, fill, **a): return el('path', d=d, fill=fill, **a)
def rect(x, y, w, h, fill, rx=0, **a): return el('rect', x=x, y=y, width=w, height=h, rx=rx, fill=fill, **a)
def circ(cx, cy, r, fill, **a): return el('circle', cx=cx, cy=cy, r=r, fill=fill, **a)
def stroke(d, color, w, **a): return el('path', d=d, fill='none', stroke=color, stroke_width=w, stroke_linecap='round', stroke_linejoin='round', **a)
def text(x, y, t, size, fill, weight=700, anchor='middle'):
    return f'<text x="{x}" y="{y}" text-anchor="{anchor}" font-family="Arial, Helvetica, sans-serif" font-size="{size}" font-weight="{weight}" fill="{fill}">{t}</text>'
def g(inner, x=0, y=0, s=1.0, rot=0, flip=False):
    sx = -s if flip else s
    r = f' rotate({rot})' if rot else ''
    return f'<g transform="translate({round(x,2)} {round(y,2)}){r} scale({round(sx,4)} {round(s,4)})">{inner}</g>'


# ------------------------------------------------------------------ roues
def wheel_spoke(cx, cy, r):
    s = circ(cx, cy, r, P['tire']) + circ(cx, cy, r * .8, P['rim']) + circ(cx, cy, r * .72, P['tire_in'])
    for i in range(12):
        a = i * math.pi / 6
        s += stroke(f'M{cx} {cy} L{cx + math.cos(a) * r * .72:.1f} {cy + math.sin(a) * r * .72:.1f}', P['metal'], 1.2)
    return s + circ(cx, cy, r * .26, P['metal2']) + circ(cx, cy, r * .1, P['dark'])


def wheel_car(cx, cy, r):
    s = circ(cx, cy, r, P['tire']) + circ(cx, cy, r * .62, P['rim']) + circ(cx, cy, r * .5, P['rim2'])
    for i in range(5):
        a = i * 2 * math.pi / 5 - math.pi / 2
        s += circ(cx + math.cos(a) * r * .3, cy + math.sin(a) * r * .3, r * .1, P['rim'])
    return s + circ(cx, cy, r * .1, P['dark'])


# ------------------------------------------------------------------ véhicules de profil (sol y=0, face à droite)
VEH = {}


def moto(body='red'):
    """Moto type CG / Jakarta 110 : 1 m = 100 px, roues de 60 cm, selle à 80 cm."""
    b, b2 = P[body], P[body + '2']
    s = wheel_spoke(34, -30, 30) + wheel_spoke(156, -30, 30)
    s += stroke('M8 -44 Q12 -64 34 -65 Q50 -65 56 -58', b2, 5)
    s += stroke('M34 -30 L80 -38', P['dark'], 7)
    s += path('M38 -36 L80 -44 L82 -37 L40 -29 Z', P['dark'])
    s += stroke('M54 -76 L42 -38', P['metal'], 5) + stroke('M51 -68 L45 -46', P['metal2'], 2)
    s += rect(6, -36, 60, 12, '#C6CCD3', 6) + stroke('M100 -22 Q92 -18 84 -22 Q74 -28 66 -30', '#C6CCD3', 5)
    s += path('M68 -30 Q66 -56 88 -60 H108 Q118 -60 116 -50 L110 -26 Q106 -18 96 -18 H78 Q70 -18 68 -30 Z', '#7A838E')
    s += stroke('M100 -58 L114 -56 M100 -52 L115 -50 M100 -46 L114 -44', '#5D656F', 2)
    s += stroke('M128 -86 L112 -46', P['dark'], 6)
    s += path('M58 -72 H92 L88 -52 Q74 -48 62 -52 Z', b2)
    s += path('M4 -80 Q10 -86 24 -84 L32 -74 Q20 -72 12 -70 Q4 -70 4 -80 Z', b)
    s += path('M18 -82 Q20 -90 32 -89 H96 Q100 -87 98 -80 L96 -74 H24 Q18 -74 18 -82 Z', P['seat'])
    s += path('M86 -78 Q90 -98 110 -98 H124 Q134 -96 134 -86 L131 -74 Q120 -70 104 -71 Q90 -72 86 -78 Z', b)
    s += stroke('M98 -91 H124', '#FFFFFF', 2, opacity='0.35')
    s += stroke('M14 -92 H44', P['metal'], 3)
    s += rect(0, -84, 9, 7, P['tail'], 3) + rect(2, -72, 4, 14, P['dark'], 1) + rect(2, -66, 4, 6, P['tail'], 1)
    s += rect(6, -90, 8, 5, P['amber'], 2)
    s += stroke('M134 -92 L156 -30', P['metal'], 6)
    s += stroke('M136 -54 Q156 -64 176 -50', b, 5)
    s += circ(145, -86, 11, P['dark']) + circ(147, -86, 8, P['light'])
    s += rect(150, -98, 8, 5, P['amber'], 2)
    s += stroke('M116 -106 Q124 -102 136 -101', P['dark'], 4) + stroke('M124 -104 L120 -116', P['dark'], 2) + el('ellipse', cx=119, cy=-119, rx=5, ry=3.5, fill=P['dark'])
    s += rect(86, -34, 12, 4, P['dark'], 2)
    return s


def cyclo():
    s = wheel_spoke(30, -28, 28) + wheel_spoke(142, -28, 28)
    s += stroke('M30 -28 L70 -40', P['dark'], 5)
    s += stroke('M56 -76 L70 -40 L114 -76', P['blue'], 7)
    s += stroke('M114 -78 L142 -28', P['metal'], 5)
    s += path('M60 -54 Q60 -70 76 -72 H94 Q102 -72 100 -62 L96 -48 Q92 -42 84 -42 H70 Q60 -42 60 -54 Z', '#7A838E')
    s += circ(76, -46, 10, 'none', stroke=P['dark'], stroke_width=3) + stroke('M76 -46 L86 -34 M76 -46 L66 -58', P['dark'], 3)
    s += rect(4, -38, 56, 10, '#C6CCD3', 5)
    s += path('M38 -86 Q40 -94 52 -92 H72 Q76 -90 74 -84 L72 -80 H42 Q38 -80 38 -86 Z', P['seat'])
    s += stroke('M56 -80 L56 -74', P['dark'], 4)
    s += path('M6 -62 Q12 -72 34 -70 L40 -62 Z', P['blue2']) + rect(2, -68, 8, 6, P['tail'], 2)
    s += stroke('M104 -94 Q112 -90 122 -90', P['dark'], 4) + circ(126, -80, 9, P['dark']) + circ(128, -80, 6, P['light'])
    s += stroke('M120 -62 Q142 -70 162 -56', P['blue2'], 4)
    return s


def velo():
    s = wheel_spoke(34, -34, 34) + wheel_spoke(146, -34, 34)
    s += stroke('M34 -34 L76 -36 L64 -96 L34 -34 M76 -36 L128 -92 L64 -96 M128 -92 L146 -34', P['green'], 5)
    s += stroke('M64 -96 L60 -106', P['dark'], 4) + path('M48 -110 Q50 -114 58 -113 H72 Q74 -111 72 -108 H50 Z', P['seat'])
    s += stroke('M128 -92 L124 -112 Q130 -116 140 -112', P['dark'], 4)
    s += circ(76, -36, 8, 'none', stroke=P['dark'], stroke_width=3) + stroke('M70 -26 L82 -46', P['dark'], 3)
    s += stroke('M16 -58 Q34 -76 52 -60', P['metal'], 3)
    return s


def car(body='blue', occupants=''):
    b, b2 = P[body], P[body + '2']
    s = circ(92, -30, 44, P['dark']) + circ(346, -30, 44, P['dark'])
    s += path('M6 -40 Q4 -66 18 -72 L96 -86 L150 -134 Q158 -140 172 -140 H272 Q288 -140 300 -130 L346 -90 L404 -80 Q426 -76 428 -56 L430 -40 Q430 -30 420 -30 H392 A46 46 0 0 0 300 -30 H138 A46 46 0 0 0 46 -30 H14 Q6 -30 6 -40 Z', b)
    s += path('M112 -90 L156 -128 Q160 -131 168 -131 H216 V-90 Z', P['glass']) + path('M224 -90 V-131 H270 Q282 -131 290 -124 L330 -90 Z', P['glass'])
    s += path('M112 -90 L140 -114 H150 L126 -90 Z', '#FFFFFF', opacity='0.18') + path('M224 -90 L250 -131 H258 L232 -90 Z', '#FFFFFF', opacity='0.18')
    s += occupants
    s += stroke('M220 -88 V-36 M124 -88 Q120 -60 126 -36 M322 -86 Q316 -60 318 -40', b2, 1.6)
    s += rect(190, -80, 16, 4, b2, 2) + rect(292, -80, 16, 4, b2, 2)
    s += path('M318 -96 H334 V-88 H320 Z', b2)
    s += path('M404 -76 L426 -70 L425 -60 L404 -64 Z', P['light']) + path('M8 -72 L22 -74 L22 -60 L8 -58 Z', P['tail'])
    s += path('M398 -46 H429 V-38 Q429 -32 422 -32 H402 Z', '#3A4048') + path('M6 -46 H34 L32 -32 H12 Q6 -32 6 -38 Z', '#3A4048')
    s += rect(140, -44, 158, 6, b2, 3)
    return s + wheel_car(92, -32, 31) + wheel_car(346, -32, 31)


def taxi():
    s = rect(196, -156, 46, 16, P['dark'], 4) + text(219, -144, 'TAXI', 12, P['yel'])
    return s + car('yel')


def tricycle():
    s = wheel_car(104, -30, 29) + wheel_spoke(92, -31, 31) + wheel_spoke(286, -31, 31)
    s += stroke('M60 -70 Q62 -92 92 -94 Q120 -94 124 -72', P['dark'], 5)
    s += rect(0, -60, 184, 10, P['dark'], 2)
    s += rect(0, -96, 176, 38, P['blue'], 3)
    s += rect(0, -120, 6, 62, P['blue2'], 2) + rect(170, -120, 6, 62, P['blue2'], 2)
    for x in (44, 88, 132):
        s += rect(x - 2.5, -120, 5, 26, P['blue2'], 2)
    s += rect(0, -122, 176, 6, P['blue2'], 3) + rect(0, -108, 176, 4, P['blue2'], 2)
    s += stroke('M8 -88 H168 M8 -72 H168', P['blue2'], 2)
    s += rect(0, -92, 8, 8, P['tail'], 2)
    s += stroke('M176 -58 H226 M226 -58 L258 -96', P['dark'], 7)
    s += path('M194 -30 Q192 -54 212 -58 H234 Q242 -58 240 -48 L234 -26 Q230 -20 222 -20 H204 Q196 -20 194 -30 Z', '#7A838E')
    s += path('M184 -84 Q186 -92 198 -91 H234 Q238 -89 236 -82 L234 -76 H190 Q184 -76 184 -84 Z', P['seat'])
    s += path('M222 -80 Q226 -100 244 -100 H256 Q266 -98 266 -88 L262 -76 Q250 -72 236 -73 Q224 -74 222 -80 Z', P['red'])
    s += path('M192 -76 H228 L224 -58 Q212 -54 198 -58 Z', P['red2'])
    s += stroke('M264 -94 L286 -31', P['metal'], 6) + stroke('M266 -56 Q286 -66 306 -52', P['red'], 5)
    s += circ(276, -88, 11, P['dark']) + circ(278, -88, 8, P['light'])
    s += stroke('M246 -108 Q254 -104 266 -103', P['dark'], 4) + stroke('M254 -106 L250 -118', P['dark'], 2) + el('ellipse', cx=249, cy=-121, rx=5, ry=3.5, fill=P['dark'])
    s += rect(184, -34, 40, 10, '#C6CCD3', 5)
    return s


def sotrama(load=True, people=''):
    s = ''
    if load:
        s += stroke('M40 -186 V-198 M390 -186 V-198 M40 -198 H390', P['dark'], 4)
        s += rect(60, -222, 70, 26, P['orange'], 4) + rect(136, -216, 52, 20, '#8A6A4A', 4) + rect(196, -226, 44, 30, P['blue'], 4) + rect(246, -214, 80, 18, '#B9A27A', 4)
    s += circ(92, -26, 44, P['dark']) + circ(392, -26, 44, P['dark'])
    s += path('M8 -36 V-168 Q8 -186 26 -186 H400 Q420 -186 432 -170 L468 -112 Q478 -104 478 -86 V-36 Q478 -26 468 -26 H438 A46 46 0 0 0 346 -26 H138 A46 46 0 0 0 46 -26 H18 Q8 -26 8 -36 Z', P['green'])
    for x, w in ((22, 54), (84, 70), (162, 70), (240, 70), (318, 70)):
        s += rect(x, -172, w, 50, P['glass'], 6)
    s += people
    s += path('M398 -172 H418 Q426 -172 432 -164 L456 -122 H398 Z', P['glass'])
    s += rect(8, -104, 470, 10, P['yel'])
    s += stroke('M238 -118 V-36 M314 -118 V-36', P['green2'], 2)
    s += path('M470 -100 L478 -96 V-84 L470 -86 Z', P['light']) + rect(8, -88, 8, 16, P['tail'], 2)
    s += rect(436, -50, 42, 12, '#3A4048', 5) + rect(8, -50, 30, 12, '#3A4048', 5)
    return s + wheel_car(92, -30, 33) + wheel_car(392, -30, 33)


def benne(load=''):
    s = rect(20, -98, 620, 24, P['dark'], 4)
    s += path('M24 -98 L40 -232 H490 V-98 Z', P['yel']) + rect(40, -240, 452, 12, P['yel2'], 3)
    for x in (120, 200, 280, 360, 440):
        s += rect(x - 4, -228, 8, 130, P['yel2'], 2)
    s += load
    s += path('M500 -60 V-234 Q500 -250 516 -250 H600 Q622 -250 628 -230 L640 -150 V-60 Z', P['white'])
    s += path('M548 -238 H598 Q610 -238 614 -226 L624 -172 H548 Z', P['glass'])
    s += stroke('M542 -230 V-80', P['white2'], 2) + rect(552, -150, 18, 5, P['white2'], 2)
    s += rect(626, -96, 14, 20, P['light'], 3) + rect(20, -110, 10, 14, P['tail'], 2)
    s += rect(492, -276, 8, 40, P['metal2'], 3) + rect(640, -204, 5, 44, P['dark'], 2) + rect(644, -206, 10, 26, P['dark'], 3)
    s += rect(178, -78, 12, 44, P['dark'], 2)
    s += rect(560, -62, 80, 14, '#3A4048', 5)
    return s + wheel_car(120, -48, 46) + wheel_car(224, -48, 46) + wheel_car(574, -48, 46)


LEN = dict(moto=186, cyclo=170, velo=182, car=432, taxi=432, tricycle=316, sotrama=480, benne=652)


# ------------------------------------------------------------------ personnages (pictogrammes, sans visage)
def limb(pts, color, w):
    d = 'M' + ' L'.join(f'{x} {y}' for x, y in pts)
    return stroke(d, color, w)


def head(x, y, r=12, helmet=False, cap=False):
    s = circ(x, y, r, P['skin'])
    if helmet:
        s += path(f'M{x - r - 2} {y + 2} Q{x - r - 2} {y - r - 4} {x} {y - r - 4} Q{x + r + 3} {y - r - 4} {x + r + 3} {y} L{x + r + 3} {y + 3} H{x - r - 2} Z', P['dark'])
        s += rect(x + 2, y - 5, r + 1, 7, P['glass'], 3)
    if cap:
        s += path(f'M{x - r} {y - 2} Q{x - r} {y - r - 3} {x} {y - r - 3} Q{x + r} {y - r - 3} {x + r} {y - 2} Z', P['uniform']) + rect(x, y - 5, r + 7, 4, P['dark'], 2)
    return s


def rider_on(hip, shoulder, hand, knee, foot, shirt='shirt', helmet=True, hr=12):
    hx, hy = hip; sx, sy = shoulder
    s = limb([hip, knee, foot], P['pants'], 13)
    s += limb([hip, shoulder], P[shirt], 24)
    s += limb([(sx + 2, sy + 4), ((sx + hand[0]) / 2, (sy + hand[1]) / 2 + 12), hand], P[shirt], 9)
    s += head(sx + 5, sy - 20, hr, helmet)
    return s


def standing(x, ground, color='shirt', raise_arm=False, cap=False, phone=False):
    s = limb([(x - 6, ground), (x - 4, ground - 46), (x, ground - 80)], P['pants'], 12) + limb([(x + 6, ground), (x + 4, ground - 46), (x, ground - 80)], P['pants'], 12)
    s += limb([(x, ground - 82), (x, ground - 126)], P[color], 26)
    if raise_arm:
        s += limb([(x + 8, ground - 124), (x + 24, ground - 140), (x + 28, ground - 168)], P[color], 9) + circ(x + 28, ground - 172, 6, P['white'])
    else:
        s += limb([(x + 8, ground - 124), (x + 14, ground - 100), (x + 12, ground - 80)], P[color], 9)
    s += head(x, ground - 152, 13, cap=cap)
    return s


def occ(x, base, shirt='shirt', child=False, belt=None):
    """occupant visible dans une vitre de voiture (base = bas de la vitre)."""
    r = 9 if child else 12
    t = 18 if child else 24
    s = rect(x - 14, base - t, 28, t, P[shirt], 10) + circ(x + 2, base - t - r + 2, r, P['skin'])
    if belt == 'on':
        s += stroke(f'M{x - 10} {base - t + 2} L{x + 12} {base - 2}', P['dark'], 4)
    return s


# ------------------------------------------------------------------ panneaux officiels
def post(x, top, ground): return rect(x - 3, top, 6, ground - top, P['metal2'], 2)


def sign_ban(x, y, r, inner=''):
    return circ(x, y, r, '#C8102E') + circ(x, y, r * .78, '#FFFFFF') + inner


def sign_speed(x, y, r, n): return sign_ban(x, y, r, text(x, y + r * .3, n, r * .82, P['ink']))
def sign_no_entry(x, y, r): return circ(x, y, r, '#C8102E') + rect(x - r * .64, y - r * .17, r * 1.28, r * .34, '#FFFFFF', 2)
def sign_no_stop(x, y, r):
    return (circ(x, y, r, '#C8102E') + circ(x, y, r * .78, '#1F5BB5')
            + stroke(f'M{x - r * .55} {y - r * .55} L{x + r * .55} {y + r * .55} M{x + r * .55} {y - r * .55} L{x - r * .55} {y + r * .55}', '#C8102E', r * .2))
def sign_no_parking(x, y, r):
    return circ(x, y, r, '#C8102E') + circ(x, y, r * .78, '#1F5BB5') + stroke(f'M{x - r * .55} {y - r * .55} L{x + r * .55} {y + r * .55}', '#C8102E', r * .2)
def sign_yield(x, y, r):
    return path(f'M{x - r} {y - r * .72} H{x + r} L{x} {y + r} Z', '#C8102E', stroke='#C8102E', stroke_width=3, stroke_linejoin='round') + path(f'M{x - r * .6} {y - r * .47} H{x + r * .6} L{x} {y + r * .5} Z', '#FFFFFF')
def sign_stop(x, y, r):
    pts = ' '.join(f'{x + r * math.cos(math.pi / 8 + i * math.pi / 4):.1f},{y + r * math.sin(math.pi / 8 + i * math.pi / 4):.1f}' for i in range(8))
    return el('polygon', points=pts, fill='#C8102E', stroke='#FFFFFF', stroke_width=2) + text(x, y + r * .22, 'STOP', r * .56, '#FFFFFF')
def sign_danger(x, y, r, inner=''):
    return path(f'M{x} {y - r} L{x + r * 1.05} {y + r * .78} H{x - r * 1.05} Z', '#C8102E', stroke='#C8102E', stroke_width=3, stroke_linejoin='round') + path(f'M{x} {y - r * .55} L{x + r * .68} {y + r * .55} H{x - r * .68} Z', '#FFFFFF') + inner
def sign_blue(x, y, r, inner=''): return circ(x, y, r, '#1F5BB5') + inner
def sign_no_truck(x, y, r):
    t = rect(x - r * .5, y - r * .22, r * .62, r * .4, P['ink'], 1) + rect(x + r * .14, y - r * .12, r * .3, r * .3, P['ink'], 1) + circ(x - r * .3, y + r * .24, r * .1, P['ink']) + circ(x + r * .28, y + r * .24, r * .1, P['ink'])
    return sign_ban(x, y, r, t)
def sign_no_overtake(x, y, r):
    c = lambda cx, col: rect(cx - r * .17, y - r * .3, r * .34, r * .55, col, r * .1)
    return sign_ban(x, y, r, c(x - r * .25, '#C8102E') + c(x + r * .25, P['ink']))


def traffic_light(x, top, ground, active='red'):
    s = post(x, top + 60, ground) + rect(x - 13, top, 26, 66, P['dark'], 6)
    for i, c in enumerate(('red', 'amber', 'green')):
        col = {'red': '#E5484D', 'amber': '#F2B53A', 'green': '#3DBA6F'}[c]
        s += circ(x, top + 12 + i * 21, 8, col if c == active else '#3B4048')
    return s


# ------------------------------------------------------------------ marqueurs
def ring(x, y, r):
    return circ(x, y, r, P['fault'], opacity='0.14') + circ(x, y, r, 'none', stroke=P['fault'], stroke_width=3.5)


def badge(x, y, r=13):
    return (circ(x, y, r + 3, '#FFFFFF') + circ(x, y, r, P['fault'])
            + stroke(f'M{x - r * .38} {y - r * .38} L{x + r * .38} {y + r * .38} M{x + r * .38} {y - r * .38} L{x - r * .38} {y + r * .38}', '#FFFFFF', 3.4))


def mark(x, y, r=22, bx=None, by=None):
    bx = x + r * .75 if bx is None else bx
    by = y - r * .75 if by is None else by
    return ring(x, y, r) + badge(bx, by)


# ------------------------------------------------------------------ décors
GROUND = 206


def frame(inner, bg='bg'):
    return rect(0, 0, W, H, P[bg], 20) + inner


def road_profile(curb=False):
    s = path(f'M0 {GROUND - 6} H{W} V{H - 20} Q{W} {H} {W - 20} {H} H20 Q0 {H} 0 {H - 20} Z', P['asph'])
    s += rect(0, GROUND - 8, W, 4, P['curb'])
    for x in range(8, W, 56):
        s += rect(x, GROUND + 16, 30, 4, P['line'], 2)
    return s


def place(vfn, kind, width, x, ground=GROUND, flip=False, **kw):
    sc = width / LEN[kind]
    inner = vfn(**kw) if kw else vfn()
    shadow = el('ellipse', cx=round(x + width / 2, 1), cy=ground + 1, rx=round(width * .48, 1), ry=4, fill='#000000', opacity='0.18')
    if flip:
        return shadow + g(inner, x + width, ground, sc, flip=True), sc
    return shadow + g(inner, x, ground, sc), sc


def at(x, ground, sc, ax, ay, flip=False, width=None):
    if flip:
        return x + width - ax * sc, ground + ay * sc
    return x + ax * sc, ground + ay * sc


# ---- vue de dessus
def top_road_v(x, w, lanes=2, solid=False):
    s = rect(x, 0, w, H, P['asph'])
    s += rect(x - 4, 0, 4, H, P['curb']) + rect(x + w, 0, 4, H, P['curb'])
    cx = x + w / 2
    if solid:
        s += rect(cx - 2, 0, 4, H, P['line'])
    else:
        for y in range(-10, H, 36):
            s += rect(cx - 2, y, 4, 20, P['line'], 1)
    return s


def top_road_h(y, h, solid=False):
    s = rect(0, y, W, h, P['asph']) + rect(0, y - 4, W, 4, P['curb']) + rect(0, y + h, W, 4, P['curb'])
    cy = y + h / 2
    if solid:
        s += rect(0, cy - 2, W, 4, P['line'])
    else:
        for x in range(-10, W, 36):
            s += rect(x, cy - 2, 20, 4, P['line'], 1)
    return s


def tcar(x, y, rot=0, color='blue', L=74, Wd=35):
    b, b2 = P[color], P[color + '2']
    s = rect(-Wd / 2 - 2, -L / 2 + 8, 4, 10, P['dark'], 1) + rect(Wd / 2 - 2, -L / 2 + 8, 4, 10, P['dark'], 1)
    s += rect(-Wd / 2 - 2, L / 2 - 18, 4, 10, P['dark'], 1) + rect(Wd / 2 - 2, L / 2 - 18, 4, 10, P['dark'], 1)
    s += rect(-Wd / 2, -L / 2, Wd, L, b, 8)
    s += path(f'M{-Wd / 2 + 3} {-L / 2 + 14} Q0 {-L / 2 + 10} {Wd / 2 - 3} {-L / 2 + 14} L{Wd / 2 - 5} {-L / 2 + 22} H{-Wd / 2 + 5} Z', P['glass'])
    s += rect(-Wd / 2 + 4, -L / 2 + 23, Wd - 8, L * .3, b2, 4)
    s += path(f'M{-Wd / 2 + 5} {L / 2 - 12} H{Wd / 2 - 5} L{Wd / 2 - 3} {L / 2 - 6} H{-Wd / 2 + 3} Z', P['glass2'])
    s += rect(-Wd / 2 + 2, -L / 2 - 1, 6, 3, P['light'], 1) + rect(Wd / 2 - 8, -L / 2 - 1, 6, 3, P['light'], 1)
    return g(s, x, y, 1, rot)


def _unused():
    pass


def ttruck(x, y, rot=0):
    s = rect(-16, -46, 32, 24, P['white'], 5) + rect(-13, -44, 26, 7, P['glass'], 2) + rect(-17, -20, 34, 66, P['yel'], 3) + stroke('M-17 0 H17 M-17 20 H17', P['yel2'], 2)
    return g(s, x, y, 1, rot)


def tmoto(x, y, rot=0, color='red', helmet=True):
    s = rect(-3, -24, 6, 12, P['dark'], 2) + rect(-3, 14, 6, 12, P['dark'], 2) + rect(-6, -14, 12, 30, P[color], 5)
    s += stroke('M-11 -14 H11', P['dark'], 3) + circ(0, 2, 7, P['dark'] if helmet else P['skin']) + rect(-9, 4, 18, 10, P['shirt'], 5)
    return g(s, x, y, 1.35, rot)


def arrow(d, color=None, dash=True, w=4):
    color = color or P['fault']
    a = dict(stroke_dasharray='9 7') if dash else {}
    return stroke(d, color, w, **a)


def head_arrow(x, y, ang, color=None):
    color = color or P['fault']
    a = math.radians(ang)
    p1 = (x - 12 * math.cos(a) + 7 * math.sin(a), y - 12 * math.sin(a) - 7 * math.cos(a))
    p2 = (x - 12 * math.cos(a) - 7 * math.sin(a), y - 12 * math.sin(a) + 7 * math.cos(a))
    return path(f'M{x} {y} L{p1[0]:.1f} {p1[1]:.1f} L{p2[0]:.1f} {p2[1]:.1f} Z', color)


# ------------------------------------------------------------------ documents
def doc_carte_grise(x, y, s=1.0, revendu=False):
    d = rect(0, 0, 150, 100, '#E8ECEF', 6, stroke='#B8C0C8', stroke_width=1.5) + rect(0, 0, 150, 22, '#4D6A8A', 6) + rect(0, 16, 150, 6, '#4D6A8A')
    d += text(75, 15, 'CERTIFICAT D\'IMMATRICULATION', 7.5, '#FFFFFF')
    for i, w in enumerate((90, 70, 110, 60)):
        d += rect(12, 32 + i * 14, w, 5, '#AEB7C1', 2.5)
    if revendu:
        d += text(12, 94, 'Revendu le ...... à ......', 8, P['ink'], 400, 'start')
    return g(d, x, y, s)


def doc_permis(x, y, s=1.0):
    d = rect(0, 0, 130, 82, '#F1D9DC', 8, stroke='#D4AEB3', stroke_width=1.5) + rect(10, 16, 34, 44, '#C9D3DC', 4) + circ(27, 32, 8, P['skin']) + rect(17, 42, 20, 14, P['shirt'], 6)
    d += text(65, 12, 'PERMIS DE CONDUIRE', 8, '#8F3A47') + rect(54, 24, 62, 5, '#C9A1A8', 2.5) + rect(54, 36, 48, 5, '#C9A1A8', 2.5) + rect(54, 48, 56, 5, '#C9A1A8', 2.5)
    return g(d, x, y, s)


def doc_assurance(x, y, s=1.0):
    d = rect(0, 0, 110, 72, '#E3EEE4', 6, stroke='#B5C9B8', stroke_width=1.5) + rect(0, 0, 110, 18, P['green'], 6) + rect(0, 12, 110, 6, P['green'])
    d += text(55, 13, 'ASSURANCE', 8, '#FFFFFF') + rect(10, 28, 70, 5, '#A9BFAC', 2.5) + rect(10, 40, 56, 5, '#A9BFAC', 2.5) + rect(10, 52, 80, 5, '#A9BFAC', 2.5)
    return g(d, x, y, s)


def stamp(x, y, t, rot=-12):
    return g(rect(-50, -15, 100, 30, 'none', 5, stroke=P['fault'], stroke_width=3) + text(0, 6, t, 15, P['fault'], 800), x, y, 1, rot)


def calendar(x, y, n='10'):
    s = rect(0, 0, 70, 70, '#FFFFFF', 8, stroke=P['white2'], stroke_width=2) + rect(0, 0, 70, 20, P['fault'], 8) + rect(0, 12, 70, 8, P['fault'])
    s += rect(16, -6, 5, 14, P['dark'], 2) + rect(49, -6, 5, 14, P['dark'], 2) + text(35, 56, n, 30, P['ink'], 800)
    return g(s, x, y)


def clock(x, y, r):
    return circ(x, y, r, '#FFFFFF', stroke=P['dark'], stroke_width=4) + stroke(f'M{x} {y} V{y - r * .6} M{x} {y} L{x + r * .45} {y + r * .2}', P['dark'], 4) + circ(x, y, 3, P['dark'])


def gauge(x, y, r, broken=False):
    s = circ(x, y, r, P['dark']) + circ(x, y, r * .86, '#2B3038')
    for i in range(9):
        a = math.radians(150 + i * 30)
        s += stroke(f'M{x + math.cos(a) * r * .62:.1f} {y + math.sin(a) * r * .62:.1f} L{x + math.cos(a) * r * .76:.1f} {y + math.sin(a) * r * .76:.1f}', '#E8EAED', 2.5)
    a = math.radians(330 if not broken else 150)
    s += stroke(f'M{x} {y} L{x + math.cos(a) * r * .6:.1f} {y + math.sin(a) * r * .6:.1f}', '#E5484D', 3.5) + circ(x, y, 5, '#E8EAED')
    s += text(x, y + r * .5, 'km/h', r * .16, '#B9BFC7', 600)
    return s


def steering(x, y, r):
    return circ(x, y, r, 'none', stroke=P['dark'], stroke_width=r * .18) + circ(x, y, r * .28, P['dark']) + stroke(f'M{x - r} {y} H{x + r} M{x} {y} V{y + r}', P['dark'], r * .16)


def smoke(x, y, n=3, col='#6B7280'):
    s = ''
    for i in range(n):
        s += circ(x - i * 18, y - i * 10, 10 + i * 5, col, opacity=str(round(0.55 - i * .12, 2)))
    return s


def waves(x, y, n=3, col=None):
    col = col or P['fault']
    return ''.join(stroke(f'M{x + i * 9} {y - 8 - i * 6} Q{x + 8 + i * 9} {y} {x + i * 9} {y + 8 + i * 6}', col, 3) for i in range(n))
