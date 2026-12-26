from sira_illus import *

S = {}


def V(kind):
    return {'moto': moto, 'cyclo': cyclo, 'velo': velo, 'car': car, 'taxi': taxi, 'tricycle': tricycle, 'sotrama': sotrama, 'benne': benne}[kind]


def prof(kind, width, x=None, marks=(), pre='', post='', flip=False, road=True, bg='bg', **kw):
    x = (W - width) / 2 if x is None else x
    v, sc = place(V(kind), kind, width, x, GROUND, flip=flip, **kw)
    m = ''
    for mk in marks:
        ax, ay, r = mk[:3]
        px, py = at(x, GROUND, sc, ax, ay, flip, width)
        m += mark(px, py, r)
    return frame((road_profile() if road else '') + pre + v + post + m, bg)


def top(inner, bg='lat'):
    return frame(rect(0, 0, W, H, P[bg], 20) + inner)


def clipframe(inner):
    """Vue de dessus : la route peut déborder, le cadre arrondi est redessiné par-dessus."""
    corner = ''.join(path(d, '#FFFFFF') for d in (
        f'M0 0 H20 Q0 0 0 20 Z', f'M{W} 0 H{W - 20} Q{W} 0 {W} 20 Z', f'M0 {H} H20 Q0 {H} 0 {H - 20} Z', f'M{W} {H} H{W - 20} Q{W} {H} {W} {H - 20} Z'))
    return inner + corner


def speedlines(x, y, n=3, length=40, color='#9AA3AD'):
    return ''.join(stroke(f'M{x} {y + i * 12} H{x - length + i * 8}', color, 3) for i in range(n))


# ======================================================= deux-roues : équipement
MOTO_W, MOTO_X = 230, 45
S['equipement-pneus'] = ('Pneumatiques en mauvais état', prof('moto', MOTO_W, MOTO_X, [(34, -30, 33)]))
S['equipement-freinage'] = ('Dispositif de freinage défectueux', prof('moto', MOTO_W, MOTO_X, [(156, -30, 22)]))
S['equipement-eclairage'] = ('Éclairage avant défectueux', prof('moto', MOTO_W, MOTO_X, [(146, -86, 20)]))
S['equipement-feu-arriere'] = ('Feu rouge arrière défectueux', prof('moto', MOTO_W, MOTO_X, [(4, -80, 16)]))
S['equipement-catadioptre'] = ('Catadioptre rouge arrière absent', prof('moto', MOTO_W, MOTO_X, [(4, -63, 16)]))
S['equipement-clignotants'] = ('Feu stop ou clignotants défectueux', prof('moto', MOTO_W, MOTO_X, [(10, -88, 14), (154, -96, 14)]))
S['equipement-avertisseur'] = ('Avertisseur sonore défectueux', prof('moto', MOTO_W, MOTO_X, [(140, -72, 16)]))
S['equipement-echappement'] = ('Échappement bruyant ou inefficace', prof('moto', MOTO_W, MOTO_X + 20, [(30, -30, 24)], pre=smoke(52, 168, 3) + waves(30, 150, 3, P['muted'])))
S['plaque-proprietaire'] = ('Plaque du propriétaire absente', prof('velo', 210, 55, [(50, -70, 22)]))

# ======================================================= voiture / poids lourd : équipement
CAR_W, CAR_X = 270, 25
S['vehicule-pneus-vl'] = ('Pneumatique en mauvais état', prof('car', CAR_W, CAR_X, [(346, -32, 36)]))
S['vehicule-fumees'] = ('Émission excessive de fumées', prof('car', CAR_W, CAR_X + 30, [(10, -36, 22)], pre=smoke(52, 176, 4, '#4B5563')))
S['vehicule-bruit'] = ('Bruit excessif du véhicule', prof('car', CAR_W, CAR_X + 20, [(10, -36, 22)], pre=waves(18, 172, 3)))
S['vehicule-direction'] = ('Organe de direction en mauvais état', frame(circ(160, 116, 92, P['bg2']) + steering(160, 116, 66) + mark(160, 116, 74, 228, 52)))
S['vehicule-essuie-glace'] = ('Essuie-glace absent ou défectueux', prof('car', CAR_W, CAR_X, [(300, -110, 28)], post=''))
S['vehicule-retroviseurs'] = ('Rétroviseur absent ou défectueux', prof('car', CAR_W, CAR_X, [(326, -92, 20)]))
S['vehicule-feux-vl'] = ('Feux ou clignotants défectueux', prof('car', CAR_W, CAR_X, [(415, -68, 20), (15, -66, 20)]))


def car_rear(color='blue', plate=True, lights=('tail', 'tail'), text_plate='AA 1234 MD'):
    b, b2 = P[color], P[color + '2']
    s = rect(-96, -36, 28, 36, P['tire'], 6) + rect(68, -36, 28, 36, P['tire'], 6)
    s += path('M-104 -40 V-84 Q-104 -96 -92 -100 L-72 -152 Q-68 -160 -56 -160 H56 Q68 -160 72 -152 L92 -100 Q104 -96 104 -84 V-40 Z', b)
    s += path('M-60 -148 H60 L76 -106 H-76 Z', P['glass'])
    s += rect(-100, -94, 30, 16, P[lights[0]] if lights[0] in P else lights[0], 4) + rect(70, -94, 30, 16, P[lights[1]] if lights[1] in P else lights[1], 4)
    if plate:
        s += rect(-36, -78, 72, 20, '#FFFFFF', 3, stroke=P['dark'], stroke_width=1.5) + text(0, -63, text_plate, 11, P['ink'])
    else:
        s += rect(-36, -78, 72, 20, 'none', 3, stroke='#FFFFFF', stroke_width=2.5, stroke_dasharray='6 5')
    s += rect(-106, -50, 212, 14, '#3A4048', 6)
    return s


def rear_scene(plate=True, lights=('tail', 'tail'), marks=()):
    s = road_profile() + el('ellipse', cx=160, cy=GROUND + 1, rx=110, ry=5, fill='#000000', opacity='0.18') + g(car_rear('blue', plate, lights), 160, GROUND, 1.05)
    for x, y, r in marks:
        s += mark(x, y, r)
    return frame(s)


S['vehicule-feux-couleurs'] = ('Feux de même fonction de couleurs différentes', rear_scene(lights=('tail', '#F2F2F2'), marks=[(249, 112, 24)]))
S['plaque-immatriculation'] = ("Absence de plaque d'immatriculation", rear_scene(plate=False, marks=[(160, 134, 40)]))

BEN_W, BEN_X = 296, 12
S['vehicule-plaque-constructeur'] = ('Plaque du constructeur absente', prof('benne', BEN_W, BEN_X, [(520, -84, 20)]))
S['vehicule-indications-poids'] = ('Indications de poids absentes', prof('benne', BEN_W, BEN_X, [(582, -110, 22)]))
S['vehicule-anti-projections'] = ('Dispositif anti-projections absent', prof('benne', BEN_W, BEN_X, [(184, -56, 22)]))
S['indicateur-vitesse'] = ('Défaut d\'indicateur de vitesse', frame(rect(40, 52, 240, 150, P['dark'], 24) + gauge(118, 128, 54, broken=True) + gauge(222, 128, 38) + mark(118, 128, 62, 172, 74)))
S['freins-vl'] = ('Freins absents ou défectueux', prof('car', CAR_W, CAR_X, [(346, -32, 22), (92, -32, 22)]))
S['vitres-teintees'] = ('Film opaque sur les vitres', '')
S['surcharge-transport-public'] = ('Surcharge d\'un transport public', '')

# ======================================================= sécurité, passagers
def driver_moto(shirt='shirt', helmet=True):
    return rider_on((70, -88), (86, -134), (118, -106), (104, -84), (94, -34), shirt, helmet)


def passenger_moto(dx, shirt, helmet=False):
    return rider_on((70 - dx, -88), (78 - dx, -132), (86 - dx + 8, -110), (98 - dx, -82), (92 - dx, -36), shirt, helmet)


def moto_people(people):
    return lambda: moto() + people


def prof_custom(fn, kind, width, x, marks=(), pre='', post=''):
    sc = width / LEN[kind]
    shadow = el('ellipse', cx=x + width / 2, cy=GROUND + 1, rx=width * .48, ry=4, fill='#000000', opacity='0.18')
    m = ''.join(mark(*at(x, GROUND, sc, ax, ay), r) for ax, ay, r in marks)
    return frame(road_profile() + pre + shadow + g(fn(), x, GROUND, sc) + post + m)


S['casque'] = ('Conduite sans casque', prof_custom(moto_people(driver_moto('shirt', False)), 'moto', 176, 50, [(91, -154, 22)],
                                                   post=post(276, 70, GROUND) + sign_blue(276, 56, 22, head(276, 60, 10, helmet=True))))
S['transport-amazone'] = ('Transport en amazone', prof_custom(moto_people(passenger_moto(46, 'shirt3') + passenger_moto(24, 'shirt2') + driver_moto()), 'moto', 176, 66, [(56, -120, 40)]))
S['transport-califourchon'] = ('Passager à califourchon sans dispositif', prof_custom(moto_people(driver_moto() + rider_on((100, -94), (106, -122), (120, -106), (114, -90), (110, -70), 'shirt3', False, 9)), 'moto', 176, 66, [(111, -136, 24)]))


def car_occ(occupants, color='blue'):
    return lambda: car(color, occupants)


S['ceinture'] = ('Conduite sans ceinture', prof_custom(car_occ(occ(262, -90, 'shirt')), 'car', CAR_W, CAR_X, [(262, -116, 30)]))
S['siege-enfant'] = ('Enfant sans siège homologué', prof_custom(car_occ(occ(262, -90, 'shirt', belt='on') + occ(176, -90, 'shirt3', child=True)), 'car', CAR_W, CAR_X, [(176, -108, 28)]))
S['enfant-avant'] = ('Enfant de moins de 10 ans à l\'avant', prof_custom(car_occ(occ(262, -90, 'shirt', child=True)), 'car', CAR_W, CAR_X, [(262, -106, 28)]))
S['telephone'] = ('Téléphone en conduisant', prof_custom(car_occ(occ(262, -90, 'shirt') + rect(270, -128, 9, 18, P['dark'], 2) + stroke('M262 -96 L272 -114', P['skin'], 6)), 'car', CAR_W, CAR_X, [(268, -118, 28)]))
S['poste-conduite-encombre'] = ('Poste de conduite encombré', prof_custom(car_occ(occ(262, -90, 'shirt') + rect(286, -106, 26, 16, '#B98B57', 2) + rect(296, -122, 18, 16, '#8C6B4A', 2) + rect(276, -100, 14, 10, '#C9A27A', 2)), 'car', CAR_W, CAR_X, [(296, -108, 30)]))
S['vitres-teintees'] = ('Film opaque sur les vitres', prof_custom(lambda: car('blue').replace(P['glass'], '#1E252E'), 'car', CAR_W, CAR_X, [(220, -110, 40)]))


def sotrama_over():
    people = ''.join(occ(x, -122, sh) for x, sh in ((48, 'shirt'), (100, 'shirt3'), (134, 'shirt2'), (180, 'shirt4'), (212, 'shirt'), (352, 'shirt2')))
    s = sotrama(True, people)
    s += rect(60, -262, 260, 40, '#8A6A4A', 6) + rect(90, -290, 120, 30, P['orange'], 5)
    s += limb([(252, -60), (258, -110), (262, -150)], P['shirt3'], 16) + head(266, -170, 12)
    return s


S['surcharge-transport-public'] = ('Surcharge d\'un transport public de personnes', prof_custom(sotrama_over, 'sotrama', 280, 20, [(180, -250, 46), (262, -120, 34)]))

# ======================================================= papiers
def docs_scene(inner):
    return frame(inner)


S['pieces-perimees'] = ('Pièces administratives périmées', docs_scene(doc_assurance(40, 50, 1.1) + doc_carte_grise(130, 96, 1.05) + stamp(200, 170, 'PÉRIMÉ') + badge(270, 40, 15)))
S['permis-non-proroge'] = ('Permis non prorogé', docs_scene(doc_permis(60, 52, 1.55) + stamp(196, 170, 'EXPIRÉ') + badge(268, 44, 15)))
S['pieces-10-jours'] = ('Pièces non présentées sous 10 jours', docs_scene(calendar(36, 70, '10') + doc_carte_grise(126, 60, .95) + doc_permis(150, 136, .8) + badge(272, 44, 15)))
S['vente-sans-carte-grise'] = ('Vente d\'un véhicule sans carte grise', prof('car', CAR_W, CAR_X, [], post=rect(150, 96, 74, 26, '#FFFFFF', 3, stroke=P['dark'], stroke_width=2) + text(187, 114, 'À VENDRE', 12, P['fault']) + g(doc_carte_grise(0, 0) + stroke('M0 0 L150 100 M150 0 L0 100', P['fault'], 8), 222, 18, .55) + badge(296, 22, 13)))
S['carte-grise-revendu'] = ('Carte grise sans mention « revendu »', docs_scene(doc_carte_grise(30, 44, 1.75, revendu=True) + ring(118, 204, 0).replace('r="0"', 'r="0"') + el('rect', x=46, y=190, width=200, height=24, rx=8, fill=P['fault'], opacity='0.14', stroke=P['fault'], stroke_width=3) + badge(260, 186, 14)))

# ======================================================= contrôle
S['refus-obtemperer'] = ("Refus d'obtempérer", frame(road_profile() + standing(52, GROUND, 'uniform', raise_arm=True, cap=True) + speedlines(150, 150, 3, 50)
                                                         + place(lambda: moto() + driver_moto(), 'moto', 160, 150, GROUND)[0] + mark(232, 122, 50, 274, 76)))
S['refus-verifications'] = ('Refus des vérifications légales', frame(road_profile() + place(lambda: car('blue', occ(262, -90, 'shirt')), 'car', 230, 80, GROUND)[0] + standing(46, GROUND, 'uniform', raise_arm=True, cap=True) + mark(222, 112, 26)))
S['injonctions-agents'] = ('Refus des injonctions des agents', frame(road_profile() + place(lambda: car('blue', occ(262, -90, 'shirt')), 'car', 230, 80, GROUND)[0] + standing(46, GROUND, 'uniform', raise_arm=True, cap=True) + rect(150, 98, 70, 16, '#8C6B4A', 3) + rect(164, 80, 40, 20, '#B98B57', 3) + mark(184, 98, 34)))
S['maintien-sur-place'] = ('Véhicule non maintenu sur place', frame(road_profile() + standing(48, GROUND, 'uniform', raise_arm=True, cap=True) + speedlines(120, 160, 3, 44) + place(car, 'car', 190, 122, GROUND)[0] + mark(216, 160, 40, 262, 116)))

# ======================================================= circulation : vue de dessus
def dash_v(x, y0=-10, y1=H, solid=False):
    if solid:
        return rect(x - 2, 0, 4, H, P['line'])
    return ''.join(rect(x - 2, y, 4, 20, P['line'], 1) for y in range(y0, y1, 36))


def road_v(x0, x1, center=None, solid=False, arrows=None):
    s = rect(x0 - 5, 0, 5, H, P['curb']) + rect(x1, 0, 5, H, P['curb']) + rect(x0, 0, x1 - x0, H, P['asph'])
    if center is not False:
        s += dash_v((x0 + x1) / 2, solid=solid)
    return s


def mk_top(inner):
    return clipframe(rect(0, 0, W, H, P['lat']) + inner)


S['sens-interdit'] = ('Non-respect du sens interdit', mk_top(road_v(110, 210, center=False) + ''.join(path(f'M160 {y} l-10 -14 h6 v-16 h8 v16 h6 Z', P['line']) for y in (60,))
                                                             + tcar(160, 196, 0) + head_arrow(160, 120, -90) + arrow('M160 166 V126') + post(240, 160, 208) + sign_no_entry(240, 150, 18) + badge(190, 176)))
S['depassement-droite'] = ('Dépassement par la droite', mk_top(road_v(100, 220) + tcar(130, 110, 0, 'white') + tcar(190, 178, 0) + arrow('M190 146 V60') + head_arrow(190, 56, -90) + badge(214, 150)))
S['serrer-droite'] = ('Refus de serrer à droite', mk_top(road_v(100, 220) + tcar(170, 110, 0, 'white') + tcar(130, 180, 0) + arrow('M130 148 V70') + head_arrow(130, 66, -90) + arrow('M170 80 Q176 60 196 50', P['ok']) + badge(196, 104)))
S['rabattement-premature'] = ('Rabattement prématuré', mk_top(road_v(100, 220) + tcar(190, 160, 0, 'white') + tcar(186, 92, 0) + arrow('M130 200 V140 Q130 116 178 112') + head_arrow(182, 111, -10) + badge(220, 82)))
S['acceleration-depasse'] = ('Accélérer en étant dépassé', mk_top(road_v(100, 220) + tcar(190, 120, 0, 'white') + tcar(130, 150, 0) + arrow('M190 160 V178 M182 172 V196 M198 172 V196', '#9AA3AD', False, 3) + path('M190 70 l-12 18 h8 v14 h8 v-14 h8 Z', P['fault']) + badge(222, 96)))


def curve_road(solid=False):
    d = 'M-20 210 C 120 210 200 160 200 -20'
    s = stroke(d, P['curb'], 112) + stroke(d, P['asph'], 102)
    s += stroke(d, P['line'], 4, **({} if solid else dict(stroke_dasharray='20 16')))
    return s


S['depassement-visibilite'] = ('Dépassement sans visibilité', mk_top(curve_road() + rect(232, 0, 88, 120, P['grass']) + circ(270, 60, 30, '#8FA67A') + circ(250, 100, 22, '#8FA67A')
                                                                   + tcar(176, 22, 200, 'white') + tcar(124, 190, -76) + tcar(96, 166, -62, 'yel') + arrow('M70 176 Q120 156 150 120') + head_arrow(152, 116, -60) + badge(60, 150)))
S['depassement-voie-ferree'] = ('Dépassement à un passage à niveau', mk_top(road_v(110, 210) + rect(0, 100, W, 40, '#8A8F96') + ''.join(rect(x, 100, 8, 40, '#6E5640') for x in range(4, W, 18)) + rect(0, 108, W, 5, '#C9CED5') + rect(0, 127, W, 5, '#C9CED5')
                                                                   + tcar(185, 176, 0, 'white') + tcar(135, 200, 0) + arrow('M135 168 V60') + head_arrow(135, 56, -90) + post(250, 190, 228) + sign_danger(250, 172, 22, rect(240, 172, 20, 10, P['ink'], 2)) + badge(160, 214)))
S['depassement-intersection'] = ('Dépassement à une intersection', mk_top(road_v(110, 210) + rect(210, 90, 120, 70, P['asph']) + rect(210, 85, 120, 5, P['curb']) + rect(210, 160, 120, 5, P['curb'])
                                                                         + tcar(185, 150, 0, 'white') + tcar(135, 200, 0) + arrow('M135 168 V60') + head_arrow(135, 56, -90) + tcar(270, 124, -90, 'yel') + badge(110, 150)))
S['ligne-continue'] = ('Chevauchement d\'une ligne continue', mk_top(road_v(100, 220, solid=True) + tcar(160, 120, -10) + mark(160, 120, 40, 200, 80)))
S['priorite'] = ('Non-respect des règles de priorité', mk_top(road_v(120, 200) + rect(0, 90, 120, 64, P['asph']) + rect(0, 85, 120, 5, P['curb']) + rect(0, 154, 120, 5, P['curb'])
                                                             + rect(116, 90, 6, 64, P['line']) + tcar(140, 196, 0, 'white') + tcar(84, 108, 90) + arrow('M110 108 H150 Q160 108 162 96') + post(96, 40, 84) + sign_yield(96, 30, 18) + badge(70, 140)))
S['changement-direction'] = ('Changement de direction dangereux', mk_top(road_v(100, 220) + tcar(130, 70, 0, 'white') + tcar(190, 186, 0, 'white') + tcar(160, 128, -28) + arrow('M190 160 Q190 140 150 110 Q130 96 130 80', P['fault']) + badge(206, 112)))
S['terre-plein'] = ('Circulation sur la bande centrale', mk_top(road_v(60, 140, center=False) + road_v(180, 260, center=False) + rect(140, 0, 40, H, P['grass']) + rect(140, 0, 3, H, P['curb']) + rect(177, 0, 3, H, P['curb']) + tcar(160, 120, 0) + mark(160, 120, 40, 200, 80)))
S['restriction-itineraire'] = ('Non-respect d\'une restriction d\'itinéraire', mk_top(road_v(110, 210) + ttruck(160, 140, 0) + post(244, 70, 112) + sign_no_truck(244, 56, 22) + badge(186, 96)))
S['restriction-course'] = ('Non-respect des restrictions de course', mk_top(road_v(110, 210, center=False) + ''.join(rect(x, 92, 10, 8, '#C8102E' if (x // 10) % 2 == 0 else '#FFFFFF') for x in range(100, 220, 10)) + tcar(160, 150, 0) + tmoto(140, 40, 0, 'blue') + tmoto(180, 54, 0, 'yel') + badge(186, 124)))
S['arret-visibilite'] = ('Arrêt sans visibilité', mk_top(curve_road() + rect(232, 0, 88, 120, P['grass']) + circ(270, 60, 30, '#8FA67A') + tcar(150, 132, -48, 'yel') + tcar(180, 30, 200, 'white') + mark(150, 132, 40, 184, 96)))
S['rupture-cortege'] = ('Rupture d\'un cortège', mk_top(road_v(100, 220) + tcar(130, 30, 0, 'green') + tcar(130, 104, 0, 'green') + tcar(130, 200, 0, 'green') + tcar(190, 190, 0, 'red') + arrow('M190 160 Q190 150 140 140') + head_arrow(140, 140, 190) + badge(222, 160)))
S['feu-rouge'] = ('Non-respect du feu rouge', mk_top(road_v(110, 210) + rect(110, 120, 100, 6, P['line']) + tcar(185, 96, 0) + traffic_light(240, 90, 200) + badge(214, 64)))


def cow(x, y, s=1.0, col='#8B5E3C'):
    c = rect(-40, -60, 80, 40, col, 18) + rect(-36, -24, 9, 24, col, 3) + rect(-20, -24, 9, 24, col, 3) + rect(14, -24, 9, 24, col, 3) + rect(28, -24, 9, 24, col, 3)
    c += path('M34 -58 Q48 -70 62 -60 L64 -44 Q56 -38 46 -42 Z', col) + stroke('M46 -64 Q42 -78 52 -80 M56 -62 Q66 -74 74 -70', '#E9E0D0', 4) + circ(-6, -44, 10, '#E9E0D0', opacity='0.5')
    c += stroke('M-40 -54 Q-50 -48 -48 -34', col, 4)
    return g(c, x, y, s)


S['conduite-animaux'] = ('Conduite des animaux', frame(road_profile() + cow(86, GROUND, 1.0) + cow(196, GROUND, .92, '#5E4430') + standing(274, GROUND, 'shirt2') + stroke(f'M286 {GROUND - 130} L304 {GROUND}', '#8C6B4A', 4) + badge(150, 112)))
S['klaxon-abusif'] = ('Usage abusif de l\'avertisseur', prof('car', 236, 20, [], post=waves(262, 166, 3) + badge(292, 132)))
S['objet-sur-voie'] = ('Objet gênant sur la voie', frame(road_profile() + path(f'M196 {GROUND + 12} Q230 {GROUND - 40} 270 {GROUND + 12} Z', '#C9A574') + rect(214, GROUND - 6, 20, 14, '#A7472F', 2) + rect(238, GROUND - 2, 20, 12, '#A7472F', 2)
                                                       + place(car, 'car', 160, 14, GROUND)[0] + mark(234, GROUND - 6, 40)))
S['croisement-montagne'] = ('Refus de céder le passage en pente', frame(path(f'M0 230 L{W} 120 V{H - 20} Q{W} {H} {W - 20} {H} H20 Q0 {H} 0 {H - 20} Z', P['asph']) + path(f'M0 222 L{W} 112 L{W} 118 L0 228 Z', P['curb'])
                                                                       + g(car('white'), 30, 218, .32, rot=-19) + g(g(car('blue'), 0, 0, 1, flip=True), 300, 128, .32, rot=-19) + post(260, 60, 120) + sign_danger(260, 46, 20, path('M246 56 L274 34 V56 Z', P['ink'])) + badge(260, 160)))
S['barrieres-pluie'] = ('Non-respect d\'une barrière de pluie', frame(path(f'M0 {GROUND - 6} H{W} V{H - 20} Q{W} {H} {W - 20} {H} H20 Q0 {H} 0 {H - 20} Z', P['lat2']) + rect(170, 120, 10, 86, P['dark'], 2)
                                                                      + ''.join(rect(180 + i * 20, 124, 20, 10, '#C8102E' if i % 2 == 0 else '#FFFFFF') for i in range(7)) + place(benne, 'benne', 150, 10, GROUND)[0] + mark(200, 130, 34)))
S['bac'] = ('Non-respect des règles des bacs', frame(rect(0, 150, W, 90, '#6E9BC2', 0) + path(f'M0 {H - 20} Q0 {H} 20 {H} H{W - 20} Q{W} {H} {W} {H - 20} V150 H0 Z', '#6E9BC2') + rect(0, 140, 110, 16, P['lat2']) + rect(150, 150, 160, 22, '#7C858F', 4) + rect(150, 146, 160, 6, '#5F6871', 2)
                                                 + g(car('blue'), 176, 146, .27) + g(car('yel'), 90, 140, .27) + mark(126, 116, 30)))
S['course-sans-autorisation'] = ('Course sans autorisation', frame(road_profile() + speedlines(70, 140, 3, 40) + place(lambda: moto() + driver_moto('shirt'), 'moto', 130, 64, GROUND)[0] + place(lambda: moto('blue') + driver_moto('shirt3'), 'moto', 130, 180, GROUND)[0]
                                                                  + ''.join(rect(20 + (i % 4) * 10, 30 + (i // 4) * 10, 10, 10, P['dark'] if (i + i // 4) % 2 == 0 else '#FFFFFF') for i in range(12)) + stroke('M20 30 V110', P['dark'], 4) + badge(290, 40)))
S['arret-transport-urbain'] = ('Arrêt d\'un transport urbain non autorisé', prof('sotrama', 250, 10, [(276, -80, 34)], post=post(292, 70, GROUND) + sign_no_stop(292, 56, 20)))
S['feux-route'] = ('Feux de route face aux autres conducteurs', frame(rect(0, 0, W, H, '#28303C', 20) + road_profile() + path(f'M150 160 L300 120 V200 Z', '#F6E7B0', opacity='0.45') + place(car, 'car', 150, 10, GROUND)[0] + place(car, 'car', 120, 250, GROUND, flip=True, body='white')[0] + mark(148, 168, 22)))
S['exces-vitesse'] = ('Excès de vitesse', frame(road_profile() + speedlines(70, 160, 3, 56) + place(car, 'car', 190, 70, GROUND)[0] + post(286, 70, GROUND) + sign_speed(286, 54, 22, '50') + badge(250, 110)))
S['vitesse-non-reduite'] = ('Vitesse non réduite', frame(road_profile() + speedlines(70, 160, 3, 56) + place(car, 'car', 170, 66, GROUND)[0] + post(280, 74, GROUND) + sign_danger(280, 58, 24, limb([(272, 72), (276, 58)], P['ink'], 4) + limb([(286, 72), (284, 58)], P['ink'], 4) + circ(276, 52, 4, P['ink']) + circ(285, 52, 4, P['ink'])) + badge(232, 120)))
S['temps-conduite'] = ('Temps de conduite et de repos non respecté', frame(road_profile() + place(benne, 'benne', 250, 10, GROUND)[0] + circ(250, 64, 40, '#FFFFFF') + clock(250, 64, 34) + badge(286, 34)))

S['vehicule-vehicule-transforme'] = ('Véhicule transformé sans réception', prof_custom(lambda: car('blue') + path('M150 -140 L160 -170 H300 L310 -140 Z', P['metal2']) + rect(170, -186, 120, 18, '#8A6A4A', 4), 'car', CAR_W, CAR_X, [(230, -168, 34)]))

ORDER = json.load(open('/home/claude/data/infractions.json'))['infractions']
missing = [i['id'] for i in ORDER if i['id'] not in S or not S[i['id']][1]]
