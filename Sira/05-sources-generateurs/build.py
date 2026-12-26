import json
ALL2=["V","M","T","Q"]
def s(classe, art, cats, montant): return {"classe":classe,"article":f"art. {art}","categories":cats,"montant":montant}
def vlvpl(classe, art, vl, vpl): return [s(classe,art,["VL"],vl), s(classe,art,["VPL"],vpl)]
def c2(art, vmtq=True): # 2e classe triple
    out=[s(2,art,ALL2,5000)] if vmtq else []
    return out+vlvpl(2,art,6000,6500)
def c23(art, cats2=ALL2): # 2e classe deux-roues/tricycles + 3e classe VL/VPL
    return [s(2,art,cats2,5000)]+vlvpl(3,art,15000,18000)

I=[]
def add(id,libelle,theme,sanctions,note=None):
    d={"id":id,"libelle":libelle,"theme":theme,"sanctions":sanctions}
    if note: d["a_verifier"]=note
    I.append(d)

# ---- 1re classe I.a cycles (500) / I.b cyclomoteurs (500) / I.c V,M,T,Q (1000)
eq=[("pneus","Pneumatiques en mauvais état",127,127,63),
    ("freinage","Dispositif de freinage défectueux",77,77,67),
    ("eclairage","Système d'éclairage / projecteur défectueux",77,77,68),
    ("feu-arriere","Feu rouge arrière défectueux",None,77,68),
    ("catadioptre","Dispositif réfléchissant rouge arrière absent",77,77,68),
    ("clignotants","Signal de freinage ou clignotants défectueux",None,77,67),
    ("avertisseur","Avertisseur sonore absent ou défectueux",77,77,69),
    ("echappement","Échappement non silencieux ou inefficace",None,77,34)]
for id,lib,a_cyc,a_cym,a_m in eq:
    sa=[]
    if a_cyc: sa.append(s(1,a_cyc,["CYC"],500))
    sa.append(s(1,a_cym,["CYM"],500)); sa.append(s(1,a_m,ALL2,1000))
    add("equipement-"+id,lib,"equipement",sa)
add("plaque-proprietaire","Plaque métallique avec nom et adresse du propriétaire absente","equipement",[s(1,77,["CYC","CYM"],500)])
add("plaque-immatriculation","Absence de plaque d'immatriculation","papiers",
    [s(1,77,["CYM"],500), s(1,70,ALL2,1000)]+vlvpl(3,129,15000,18000),
    "Cyclomoteurs : uniquement ceux de plus de 2 roues carrossés (art. 77).")
# ---- 1re classe II (1000, catégories non précisées dans l'annexe)
n1="Catégories de véhicules non précisées dans l'annexe pour cette ligne (1re classe, section II)."
add("poste-conduite-encombre","Encombrement du poste de conduite","conduite",[s(1,6,ALL2+["VL","VPL"],1000)],n1)
add("ligne-continue","Chevauchement d'une ligne continue","conduite",[s(1,6,ALL2+["VL","VPL"],1000)],n1)
add("rupture-cortege","Rupture d'une colonne ou d'un cortège en marche","conduite",[s(1,6,ALL2+["VL","VPL"],1000)],n1)
add("arret-transport-urbain","Arrêt ou stationnement d'un transport urbain de passagers à un point non autorisé","stationnement",[s(1,17,["VL","VPL"],1000)],n1)
add("klaxon-abusif","Usage interdit ou abusif de l'avertisseur sonore","conduite",[s(1,121,ALL2+["VL","VPL"],1000)],n1)
add("transport-amazone","Transport en amazone (deux personnes et plus)","passagers",[s(1,120,ALL2,1000)],n1+" Sens exact de « en amazone » à confirmer.")
add("transport-califourchon","Passager à califourchon devant ou derrière le conducteur sans dispositif spécial","passagers",[s(1,28,["CYM","V","M"],1000)],n1)
add("conduite-animaux","Conduite des animaux","conduite",[s(1,121,["ANIMAUX"],1000), s(2,121,["VL","VPL"],5000)],"Ligne présente en 1re classe (1 000) et en 2e classe (VL/VPL 5 000).")
# ---- 2e classe I (VL 6000 / VPL 6500)
for id,lib,art in [("pneus-vl","Pneumatique en mauvais état",31),("fumees","Émission excessive de fumées ou de gaz toxique, corrosif ou odorant",34),
    ("bruit","Émission de bruits gênants pour les usagers et les riverains",34),("direction","Organe de direction en mauvais état",34),
    ("essuie-glace","Essuie-glace absent ou défectueux",35),("retroviseurs","Rétroviseurs, antivol, anti-encastrement ou indicateur de vitesse absent ou défectueux",35),
    ("feux-vl","Feux, catadioptres, clignotants, éclairage de plaque ou avertisseur absent ou défectueux",38),("feux-couleurs","Feux de même fonction et même direction de couleurs différentes",38),
    ("plaque-constructeur","Plaque du constructeur absente (remorque ou PTAC > 7 500 kg)",40),("indications-poids","Indications de poids et de dimensions absentes (transport de marchandises)",40),
    ("anti-projections","Dispositifs anti-projections absents (marchandises > 3,5 t)",42),("vehicule-transforme","Véhicule transformé non soumis à une réception",43)]:
    add("vehicule-"+id,lib,"equipement",vlvpl(2,art,6000,6500))
# ---- 2e classe II
add("sens-interdit","Non-respect du sens imposé à la circulation","circulation",c2(120))
add("depassement-droite","Dépassement à droite interdit","depassement",vlvpl(2,120,6000,6500))
add("serrer-droite","Refus de serrer à droite lors d'un dépassement","depassement",vlvpl(2,10,6000,6500),"Ligne présente deux fois dans l'annexe, même montant.")
add("depassement-visibilite","Dépassement par la gauche sans visibilité suffisante (virage, sommet de côte…)","depassement",vlvpl(2,10,6000,6500))
add("depassement-voie-ferree","Dépassement à une traversée de voie ferrée non gardée","depassement",vlvpl(2,15,6000,6500))
add("depassement-intersection","Dépassement à une intersection sans priorité","depassement",vlvpl(2,10,6000,6500))
add("casque","Conduite sans casque","securite",[s(2,28,["CYM","V","M"],5000)])
add("ceinture","Conduite sans ceinture de sécurité","securite",[s(2,121,["VL","VPL"],5000)],"Catégories non précisées ; appliqué aux véhicules équipés de ceintures.")
add("siege-enfant","Enfant non retenu par un système homologué","securite",[s(2,121,["VL","VPL"],5000)],"Catégories non précisées.")
add("enfant-avant","Enfant de moins de 10 ans à l'avant","securite",[s(2,121,["VL","VPL"],5000)],"Catégories non précisées. Sauf impossibilité de faire autrement.")
add("rabattement-premature","Retour à droite prématuré après un dépassement","depassement",vlvpl(2,120,6000,6500))
add("acceleration-depasse","Accélérer quand on est sur le point d'être dépassé","depassement",vlvpl(2,10,6000,6500))
add("croisement-montagne","Refus de céder le passage au véhicule montant (route à forte pente)","circulation",vlvpl(2,10,6000,6500))
add("vitesse-non-reduite","Vitesse non réduite quand elle doit l'être","vitesse",c2(9))
add("priorite","Non-respect des règles de priorité","circulation",c2(14))
add("changement-direction","Changement de direction dangereux","circulation",c2(7))
add("arret-visibilite","Arrêt ou stationnement sur la chaussée sans visibilité (intersection, virage, nuit)","stationnement",vlvpl(2,17,6000,6500))
add("feux-route","Feux de route face aux autres conducteurs","circulation",c2(21))
add("restriction-itineraire","Non-respect des restrictions de circulation sur certains itinéraires","circulation",c2(120))
add("terre-plein","Circulation ou arrêt sur la bande centrale séparative","circulation",c2(22))
add("restriction-course","Non-respect des restrictions lors des courses sportives","circulation",c2(27))
add("maintien-sur-place","Ne pas laisser le véhicule sur place après une infraction","controle",vlvpl(2,110,6000,6500))
add("injonctions-agents","Refus d'observer les injonctions des agents (parasites radio, objets dangereux, dégradations de la route)","controle",[s(2,117,["T","Q"],5000)]+vlvpl(2,117,6000,6500))
add("objet-sur-voie","Trouble à la circulation par un objet placé sur la voie","circulation",[s(2,124,["T","Q"],5000)]+vlvpl(2,124,6000,6500))
add("refus-obtemperer","Refus d'obtempérer à une sommation d'un agent","controle",c2(119))
add("refus-verifications","Refus de se soumettre aux vérifications légales","controle",c2(119))
# ---- 2e classe (V,M,T,Q) + 3e classe (VL/VPL) mêmes infractions
add("pieces-perimees","Autorisations ou pièces administratives périmées ou annulées","papiers",c23(129,["M","T","Q"]))
add("permis-non-proroge","Permis ou autorisation non prorogé ou conditions de validité non respectées","papiers",c23(129,["T","Q"]))
add("course-sans-autorisation","Organisation d'une course sans autorisation","circulation",[s(2,113,ALL2,5000)]+vlvpl(3,113,15000,18000))
add("pieces-10-jours","Pièces (art. 45) non justifiées dans les 10 jours après un contrôle","papiers",c23(128))
add("telephone","Usage du téléphone en conduisant","securite",c23(120))
add("feu-rouge","Non-respect des feux, signaux lumineux ou marquages","circulation",c23(3))
add("indicateur-vitesse","Défaut d'indicateur de vitesse","equipement",[s(2,126,["T","Q"],5000)]+vlvpl(3,126,15000,18000))
add("exces-vitesse","Excès de vitesse","vitesse",c23(8))
# ---- 3e classe seule
add("barrieres-pluie","Non-respect des barrières de pluie ou du passage des ponts","circulation",vlvpl(3,122,15000,18000))
add("vente-sans-carte-grise","Mise en vente d'un véhicule ou d'une pièce sans carte grise","papiers",vlvpl(3,118,15000,18000))
add("carte-grise-revendu","Carte grise remise sans la mention « revendu le… à… » signée","papiers",vlvpl(3,44,15000,18000))
add("bac","Non-respect des règles de passage des bacs","circulation",vlvpl(3,123,15000,18000))
add("freins-vl","Freins absents ou défectueux (hors motos)","equipement",vlvpl(3,126,15000,18000))
add("surcharge-transport-public","Surcharge d'un véhicule de transport public de personnes","passagers",vlvpl(3,126,15000,18000))
add("vitres-teintees","Film sur les vitres qui les obscurcit","equipement",vlvpl(3,120,15000,18000))
add("temps-conduite","Non-respect du temps de conduite et de repos","conduite",[s(3,120,["VPL"],18000)])

data={
 "meta":{
  "source":"Annexe à l'arrêté interministériel fixant les montants des amendes forfaitaires en matière de circulation routière",
  "decret":"Décret n°2023-0509/PT-RM",
  "arrete_reference":"[NUMÉRO ET DATE DE L'ARRÊTÉ À COMPLÉTER]",
  "devise":"XOF",
  "transcrit_le":"2026-12-21",
  "statut":"Transcription manuelle de photos, à relire ligne par ligne avant publication"
 },
 "categories_vehicule":{"CYC":"Cycle (vélo)","CYM":"Cyclomoteur","V":"Vélomoteur","M":"Motocyclette","T":"Tricycle","Q":"Quadricycle","VL":"Véhicule léger","VPL":"Véhicule poids lourd","ANIMAUX":"Conducteur d'animaux"},
 "vehicules_app":[
  {"id":"velo","label":"Vélo","categories":["CYC"]},
  {"id":"cyclomoteur","label":"Cyclomoteur","categories":["CYM"]},
  {"id":"moto","label":"Moto","categories":["M"]},
  {"id":"tricycle","label":"Tricycle","categories":["T"]},
  {"id":"voiture","label":"Voiture","categories":["VL"]},
  {"id":"taxi","label":"Taxi","categories":["VL"]},
  {"id":"sotrama","label":"Sotrama / minibus","categories":["VL"],"a_verifier":"VL ou VPL selon le PTAC"},
  {"id":"camion","label":"Camion / benne","categories":["VPL"]}
 ],
 "themes":{"papiers":"Papiers","securite":"Sécurité","circulation":"Circulation","vitesse":"Vitesse","depassement":"Dépassement","stationnement":"Stationnement","passagers":"Passagers","equipement":"État du véhicule","conduite":"Conduite","controle":"Contrôle"},
 "infractions":I
}
json.dump(data,open('/home/claude/data/infractions.json','w'),ensure_ascii=False,indent=2)
ids=[i['id'] for i in I]; assert len(ids)==len(set(ids))
for v in data['vehicules_app']:
    n=sum(1 for i in I if any(c in v['categories'] for sa in i['sanctions'] for c in sa['categories']))
    print(v['id'],n)
print('total',len(I))
moto=[(i['libelle'],[sa['montant'] for sa in i['sanctions'] if 'M' in sa['categories']]) for i in I]
for l,m in moto:
    if m: print(' ',m[0],l)
