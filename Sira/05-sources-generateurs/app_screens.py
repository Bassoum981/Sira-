import json, re
from mali_identity import logo_tricolore, tricolor_bar, bogolan, G, Y, R as RED, GD, BROWN
R='/mnt/user-data/outputs/artifacts/ccdef35e-1a8f-4f63-9a08-6a1b7bace995/project'
SV='/home/claude/gen/sira-illustrations/svg/'
D=json.load(open('/home/claude/data/infractions.json'))
INF={i['id']:i for i in D['infractions']}
INK='#1F2329'; MUT='#5B6470'; LINE='#E3E6EA'; BG='#F6F7F9'; PRI='#0E7A3D'; PRI_BG='#E7F4EC'
def svg(fn, w='100%', radius=None):
    s=open(SV+fn).read()
    s=s.replace('xmlns="http://www.w3.org/2000/svg" width="320" height="240"',f'width="{w}"').replace('role="img"','style="display: block" role="img"')
    return s
def fmt(n): return f'{n:,}'.replace(',',' ')
def amount_for(inf, cat):
    for sa in inf['sanctions']:
        if cat in sa['categories']: return sa
    return None
ICON={
 'search':'<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" aria-hidden="true"><circle cx="11" cy="11" r="7"></circle><path d="M20 20 L16 16"></path></svg>',
 'home':'<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 11 L12 4 L20 11 V20 H14 V14 H10 V20 H4 Z"></path></svg>',
 'info':'<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><circle cx="12" cy="12" r="9"></circle><path d="M12 11v5M12 8h.01"></path></svg>',
 'back':'<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5 L8 12 L15 19"></path></svg>',
 'chev':'<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 5 L16 12 L9 19"></path></svg>',
 'close':'<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><path d="M6 6 L18 18 M18 6 L6 18"></path></svg>',
 'expand':'<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 9 V4 H9 M15 4 H20 V9 M20 15 V20 H15 M9 20 H4 V15"></path></svg>',
 'share':'<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 15 V4 M7 9 L12 4 L17 9 M5 14 V20 H19 V14"></path></svg>',
 'receipt':'<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M7 3 H17 V21 L14 19 L12 21 L10 19 L7 21 Z M10 8 H14 M10 12 H14"></path></svg>',
 'doc':'<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M7 3 H14 L19 8 V21 H7 Z M14 3 V8 H19 M10 13 H16 M10 17 H14"></path></svg>',
 'flag':'<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 21 V4 M5 4 H17 L15 8 L17 12 H5"></path></svg>',
 'offline':'<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3 V15 M7 10 L12 15 L17 10 M5 20 H19"></path></svg>',
}
LOGO=logo_tricolore(34)
def tabbar(active):
    items=[('Vehicule.dc.html','home','Accueil'),('Recherche.dc.html','search','Rechercher'),('Apropos.dc.html','info','À propos')]
    out=''
    for href,ic,lab in items:
        col=PRI if lab==active else MUT
        w='700' if lab==active else '600'
        out+=f'<a href="{href}" style="flex: 1; display: flex; flex-direction: column; align-items: center; gap: 3px; padding-top: 8px; color: {col}; font-size: 11.5px; font-weight: {w}">{ICON[ic]}<span>{lab}</span></a>'
    return f'<nav style="flex: none; height: 72px; box-sizing: border-box; border-top: 1px solid {LINE}; background: #FFFFFF; display: flex">{out}</nav>'
def page(title, body, h=844):
    return f'''<!doctype html>
<html lang="fr">
<head>
<meta charset="utf-8">
<title>{title}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&amp;display=swap" rel="stylesheet">
<style>
body{{margin:0}}
a{{color:inherit;text-decoration:none}}
input::placeholder{{color:#5B6470}}
</style>
</helmet>
{body}
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{{"$preview":{{"width":390,"height":{h}}}}}'>
class Component extends DCLogic {{
  renderVals() {{
    return {{}};
  }}
}}
</script>
</body>
</html>
'''
def phone(inner, bg=BG):
    return f'<div style="width: 390px; height: 844px; box-sizing: border-box; background: {bg}; color: {INK}; font-family: Inter, Arial, sans-serif; display: flex; flex-direction: column; overflow: hidden">{inner}</div>'
def searchbox(ph, value=''):
    v=f' value="{value}"' if value else ''
    return f'<label style="display: flex; align-items: center; gap: 10px; height: 50px; padding: 0 16px; border-radius: 14px; background: #FFFFFF; border: 1px solid {LINE}; color: {MUT}">{ICON["search"]}<span style="position: absolute; width: 1px; height: 1px; overflow: hidden">Rechercher une infraction</span><input type="search" placeholder="{ph}"{v} style="flex: 1; min-width: 0; border: 0; background: transparent; font: inherit; font-size: 16px; color: {INK}; outline: none"></label>'

# ---------------- 1. Accueil : choix du véhicule
tiles=''
for v in D['vehicules_app']:
    n=sum(1 for i in D['infractions'] if any(c in v['categories'] for sa in i['sanctions'] for c in sa['categories']))
    href='Liste.dc.html' if v['id']=='moto' else '#'
    tiles+=f'<a href="{href}" style="position: relative; background: #FFFFFF; border: 1px solid {LINE}; border-radius: 16px; overflow: hidden; display: flex; flex-direction: column">{svg(v["illustration"])}<span style="position: absolute; left: 0; right: 0; top: 0; padding: 8px 12px; display: flex; justify-content: space-between; align-items: baseline; gap: 6px"><strong style="font-size: 15px; font-weight: 700">{ {"sotrama":"Sotrama","camion":"Camion"}.get(v["id"], v["label"]) }</strong><span style="font-size: 12px; color: {MUT}; white-space: nowrap">{n} cas</span></span></a>'
accueil=phone(f'''
<div style="flex: 1; min-height: 0; overflow: hidden; padding: 18px 18px 0; display: flex; flex-direction: column; gap: 16px">
  <div style="display: flex; align-items: center; gap: 10px">{LOGO}<div style="display: flex; flex-direction: column"><strong style="font-size: 19px; font-weight: 800; letter-spacing: -0.3px">Sira</strong><span style="font-size: 12px; color: {MUT}">Amendes routières du Mali</span></div></div>
  {searchbox('Rechercher : casque, feu rouge, plaque…')}
  <div style="display: flex; flex-direction: column; gap: 2px"><h1 style="margin: 0; font-size: 22px; font-weight: 800; letter-spacing: -0.3px">Quel est votre véhicule&#160;?</h1><p style="margin: 0; font-size: 14px; color: {MUT}">Le montant de l'amende dépend de la catégorie.</p></div>
  <div style="display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 10px">{tiles}</div>
</div>
{tabbar('Accueil')}''')

# ---------------- 2. Liste moto
CAT='M'
moto_ids=['casque','telephone','feu-rouge','exces-vitesse','sens-interdit','priorite','transport-amazone','plaque-immatriculation','pieces-10-jours','refus-obtemperer']
total=sum(1 for i in D['infractions'] if any(CAT in sa['categories'] for sa in i['sanctions']))
rows=''
for k in moto_ids:
    i=INF[k]; sa=amount_for(i,CAT)
    href='Fiche.dc.html' if k=='casque' else '#'
    rows+=f'''<a href="{href}" style="display: flex; align-items: center; gap: 12px; padding: 10px 12px 10px 10px; background: #FFFFFF; border: 1px solid {LINE}; border-radius: 14px">
<span style="flex: none; width: 84px; border-radius: 10px; overflow: hidden">{svg(i["illustration"])}</span>
<span style="flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 3px"><strong style="font-size: 14.5px; font-weight: 700; line-height: 1.3">{i["libelle"]}</strong><span style="font-size: 12px; color: {MUT}">{sa["article"].capitalize()} · {sa["classe"]}{"re" if sa["classe"]==1 else "e"} classe</span></span>
<span style="flex: none; text-align: right; display: flex; flex-direction: column"><strong style="font-size: 16px; font-weight: 800; font-variant-numeric: tabular-nums; white-space: nowrap">{fmt(sa["montant"])}</strong><span style="font-size: 11px; color: {MUT}">FCFA</span></span></a>'''
chips=''.join(f'<button style="flex: none; height: 36px; padding: 0 14px; border-radius: 18px; border: 1px solid {PRI if a else LINE}; background: {PRI if a else "#FFFFFF"}; color: {"#FFFFFF" if a else INK}; font: inherit; font-size: 13.5px; font-weight: 600">{t}</button>' for t,a in [('Toutes',True),('Sécurité',False),('Circulation',False),('Papiers',False),('État du véhicule',False)])
liste=phone(f'''
<div style="flex: none; background: #FFFFFF; border-bottom: 1px solid {LINE}; padding: 12px 18px 12px; display: flex; flex-direction: column; gap: 12px">
  <div style="display: flex; align-items: center; gap: 10px">
    <a href="Vehicule.dc.html" aria-label="Retour au choix du véhicule" style="width: 44px; height: 44px; margin-left: -10px; display: flex; align-items: center; justify-content: center">{ICON["back"]}</a>
    <span style="flex: none; width: 62px; border-radius: 8px; overflow: hidden">{svg("vehicule-moto.svg")}</span>
    <div style="flex: 1; display: flex; flex-direction: column"><h1 style="margin: 0; font-size: 20px; font-weight: 800">Moto</h1><span style="font-size: 12.5px; color: {MUT}">{total} infractions · catégorie M</span></div>
  </div>
  {searchbox('Rechercher dans Moto')}
  <div style="display: flex; gap: 8px; overflow: hidden">{chips}</div>
</div>
<div style="flex: 1; min-height: 0; overflow: hidden; padding: 14px 18px; display: flex; flex-direction: column; gap: 8px">
  <span style="font-size: 12px; font-weight: 700; letter-spacing: 0.6px; text-transform: uppercase; color: {MUT}">Les plus fréquentes</span>
  {rows}
</div>
{tabbar('Accueil')}''')

# ---------------- 3. Fiche casque
i=INF['casque']; sa=amount_for(i,CAT)
others=''.join(f'<div style="display: flex; justify-content: space-between; padding: 10px 0; border-top: 1px solid {LINE}"><span style="font-size: 14px">{D["categories_vehicule"][c]}</span><strong style="font-size: 14px; font-variant-numeric: tabular-nums">{fmt(s["montant"])} FCFA</strong></div>' for s in i['sanctions'] for c in s['categories'] if c!=CAT)
fiche=phone(f'''
<div style="flex: none; display: flex; align-items: center; justify-content: space-between; padding: 8px 8px 0">
  <a href="Liste.dc.html" aria-label="Retour à la liste" style="width: 44px; height: 44px; display: flex; align-items: center; justify-content: center">{ICON["back"]}</a>
  <span style="font-size: 14px; font-weight: 600; color: {MUT}">Moto · Sécurité</span>
  <button aria-label="Partager la fiche" style="width: 44px; height: 44px; border: 0; background: transparent; color: {INK}; display: flex; align-items: center; justify-content: center">{ICON["share"]}</button>
</div>
<div style="flex: 1; min-height: 0; overflow: hidden; padding: 4px 18px 0; display: flex; flex-direction: column; gap: 14px">
  <div style="border-radius: 16px; overflow: hidden; border: 1px solid {LINE}">{svg(i["illustration"])}</div>
  <div style="display: flex; flex-direction: column; gap: 6px">
    <h1 style="margin: 0; font-size: 24px; font-weight: 800; letter-spacing: -0.3px">{i["libelle"]}</h1>
    <span style="align-self: flex-start; background: {PRI_BG}; color: {PRI}; border-radius: 8px; padding: 4px 9px; font-size: 12.5px; font-weight: 700">Contravention de 2e classe · Art. 28</span>
  </div>
  <div style="background: #FFFFFF; border: 1px solid {LINE}; border-radius: 16px; padding: 14px 16px 4px">
    <span style="font-size: 13px; font-weight: 600; color: {MUT}">Amende forfaitaire · Moto</span>
    <div style="display: flex; align-items: baseline; gap: 8px; margin: 2px 0 8px"><strong style="font-size: 44px; line-height: 1.1; font-weight: 800; letter-spacing: -1px; font-variant-numeric: tabular-nums">{fmt(sa["montant"])}</strong><span style="font-size: 18px; font-weight: 700">FCFA</span></div>
    {others}
  </div>
  <div style="display: flex; gap: 10px; align-items: flex-start; color: {MUT}">{ICON["receipt"]}<span style="font-size: 13.5px; line-height: 1.45">Si vous payez sur place, demandez un reçu à l'agent.</span></div>
</div>
<div style="flex: none; padding: 12px 18px 22px">
  <a href="Controle.dc.html" style="height: 54px; border-radius: 14px; background: {PRI}; color: #FFFFFF; display: flex; align-items: center; justify-content: center; gap: 10px; font-size: 16px; font-weight: 700">{ICON["expand"]}Montrer à l'agent</a>
</div>''')

# ---------------- 4. Mode Contrôle
controle=phone(f'''
<div style="flex: none; background: {PRI}; color: #FFFFFF; padding: 14px 18px; display: flex; align-items: center; justify-content: space-between">
  <div style="display: flex; flex-direction: column"><strong style="font-size: 15px">Montant selon le barème officiel</strong><span style="font-size: 12px; opacity: 0.9">Circulation routière · Mali</span></div>
  <a href="Fiche.dc.html" aria-label="Fermer le mode Contrôle" style="width: 44px; height: 44px; border-radius: 22px; background: rgba(255,255,255,0.16); display: flex; align-items: center; justify-content: center">{ICON["close"]}</a>
</div>
<div style="flex: 1; padding: 22px 22px; display: flex; flex-direction: column; gap: 18px">
  <div style="display: flex; flex-direction: column; gap: 4px"><span style="font-size: 14px; font-weight: 600; color: {MUT}">Infraction</span><h1 style="margin: 0; font-size: 30px; line-height: 1.15; font-weight: 800">Conduite sans casque</h1><span style="font-size: 16px; font-weight: 600">Véhicule : Moto (catégorie M)</span></div>
  <div style="border: 3px solid {INK}; border-radius: 20px; padding: 18px 18px 16px; display: flex; flex-direction: column; gap: 2px">
    <span style="font-size: 15px; font-weight: 700">Montant de l'amende forfaitaire</span>
    <div style="display: flex; align-items: baseline; gap: 10px; font-variant-numeric: tabular-nums"><strong style="font-size: 76px; line-height: 1.05; font-weight: 800; letter-spacing: -2px">5 000</strong><span style="font-size: 26px; font-weight: 800">FCFA</span></div>
    <span style="font-size: 15px; font-weight: 600; color: {MUT}">Cinq mille francs CFA</span>
  </div>
  <div style="display: flex; flex-direction: column; gap: 10px">
    <div style="display: flex; gap: 10px">{ICON["doc"]}<span style="font-size: 15px; line-height: 1.45"><strong>Article 28</strong> du Décret n°2023-0509/PT-RM · contravention de 2e classe</span></div>
    <div style="display: flex; gap: 10px">{ICON["doc"]}<span style="font-size: 15px; line-height: 1.45">Annexe à l'arrêté interministériel fixant les montants des amendes forfaitaires</span></div>
  </div>
  <span style="margin-top: auto; font-size: 12.5px; line-height: 1.5; color: {MUT}; text-align: center">Information indicative. Seul le texte officiel fait foi.<br>Données du 21/12/2026 · consultables sans internet</span>
</div>''', bg='#FFFFFF')

# ---------------- 5. Recherche
t=INF['telephone']
amt_rows=''
for s in t['sanctions']:
    lab=', '.join(D['categories_vehicule'][c] for c in s['categories'])
    lab={'Vélomoteur, Motocyclette, Tricycle, Quadricycle':'Moto, tricycle, quadricycle'}.get(lab,lab)
    amt_rows+=f'<div style="display: flex; justify-content: space-between; gap: 10px; padding: 9px 0; border-top: 1px solid {LINE}"><span style="font-size: 13.5px">{lab}</span><strong style="font-size: 14px; font-variant-numeric: tabular-nums; white-space: nowrap">{fmt(s["montant"])} FCFA</strong></div>'
f=INF['feu-rouge']; fr=''.join(f'<span style="font-size: 12.5px; color: {MUT}">{", ".join(D["categories_vehicule"][c] for c in s["categories"])[:28]}…</span>' for s in f['sanctions'][:0])
recherche=phone(f'''
<div style="flex: 1; min-height: 0; overflow: hidden; padding: 18px 18px 0; display: flex; flex-direction: column; gap: 14px">
  <h1 style="margin: 0; font-size: 22px; font-weight: 800">Rechercher</h1>
  {searchbox('Rechercher une infraction', 'téléphone')}
  <span style="font-size: 13px; color: {MUT}">1 infraction trouvée · tous véhicules</span>
  <a href="#" style="background: #FFFFFF; border: 1px solid {LINE}; border-radius: 16px; overflow: hidden; display: flex; flex-direction: column">
    {svg(t["illustration"])}
    <div style="padding: 12px 16px 8px; display: flex; flex-direction: column; gap: 4px">
      <div style="display: flex; justify-content: space-between; align-items: center; gap: 8px"><strong style="font-size: 17px; font-weight: 800">{t["libelle"]}</strong><span style="color: {MUT}">{ICON["chev"]}</span></div>
      <span style="font-size: 12.5px; color: {MUT}; margin-bottom: 4px">Art. 120 · le montant change selon le véhicule</span>
      {amt_rows}
    </div>
  </a>
  <span style="font-size: 12px; font-weight: 700; letter-spacing: 0.6px; text-transform: uppercase; color: {MUT}">Recherches fréquentes</span>
  <div style="display: flex; flex-wrap: wrap; gap: 8px">{"".join(f'<button style="height: 36px; padding: 0 14px; border-radius: 18px; border: 1px solid {LINE}; background: #FFFFFF; color: {INK}; font: inherit; font-size: 13.5px; font-weight: 600">{x}</button>' for x in ["Casque","Feu rouge","Ceinture","Plaque","Excès de vitesse","Carte grise"])}</div>
</div>
{tabbar('Rechercher')}''')

# ---------------- 6. À propos
def item(ic,title,sub):
    return f'<div style="display: flex; gap: 12px; padding: 14px 16px; border-top: 1px solid {LINE}"><span style="flex: none; color: {PRI}">{ICON[ic]}</span><span style="display: flex; flex-direction: column; gap: 2px"><strong style="font-size: 14.5px">{title}</strong><span style="font-size: 13px; line-height: 1.45; color: {MUT}">{sub}</span></span></div>'
apropos=phone(f'''
<div style="flex: 1; min-height: 0; overflow: hidden; padding: 18px 18px 0; display: flex; flex-direction: column; gap: 16px">
  <h1 style="margin: 0; font-size: 22px; font-weight: 800">À propos</h1>
  <div style="background: #FFFFFF; border: 1px solid {LINE}; border-radius: 16px; padding: 16px; display: flex; gap: 12px; align-items: center">{LOGO}<div style="display: flex; flex-direction: column; gap: 2px"><strong style="font-size: 16px">Sira</strong><span style="font-size: 13px; line-height: 1.45; color: {MUT}">Connaître le montant officiel d'une amende routière avant de payer.</span></div></div>
  <span style="font-size: 12px; font-weight: 700; letter-spacing: 0.6px; text-transform: uppercase; color: {MUT}">Sources officielles</span>
  <div style="background: #FFFFFF; border: 1px solid {LINE}; border-radius: 16px; overflow: hidden; margin-top: -8px">
    {item('doc','Décret n°2023-0509/PT-RM','Conditions d\'usage des voies ouvertes à la circulation publique. JO du 29 septembre 2023.').replace(f'border-top: 1px solid {LINE}','',1)}
    {item('doc','Arrêté interministériel','Montants des amendes forfaitaires en matière de circulation routière. [N° ET DATE À COMPLÉTER]')}
    {item('offline','Données hors ligne','72 infractions, 8 types de véhicules. Mise à jour du 21/12/2026.')}
  </div>
  <div style="background: #FFF7E6; border: 1px solid #F1D9A6; border-radius: 14px; padding: 14px 16px; font-size: 13px; line-height: 1.5">Sira est un outil d'information indépendant. En cas de doute, seul le texte publié au Journal officiel fait foi.</div>
  <a href="#" style="height: 50px; border-radius: 14px; border: 1px solid {LINE}; background: #FFFFFF; display: flex; align-items: center; justify-content: center; gap: 10px; font-size: 15px; font-weight: 700">{ICON["flag"]}Signaler une erreur de montant</a>
</div>
{tabbar('À propos')}''')

splash=phone(f'''<div style="flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 20px">
{logo_tricolore(120)}
<div style="display: flex; flex-direction: column; align-items: center; gap: 4px"><strong style="font-size: 36px; font-weight: 800; letter-spacing: -0.8px">Sira</strong><span style="font-size: 15px; color: {MUT}">Amendes routières du Mali</span></div>
</div>
<span style="flex: none; padding-bottom: 34px; text-align: center; font-size: 12px; color: {MUT}">Montants issus du barème officiel · sans internet</span>''', bg='#FFFFFF')
out={'Splash.dc.html':('Écran de démarrage',splash),'Vehicule.dc.html':('Accueil · choix du véhicule',accueil),'Liste.dc.html':('Infractions moto',liste),'Fiche.dc.html':('Fiche · conduite sans casque',fiche),
     'Controle.dc.html':('Mode Contrôle',controle),'Recherche.dc.html':('Rechercher',recherche),'Apropos.dc.html':('À propos',apropos)}
for n,(title,body) in out.items():
    open(f'{R}/{n}','w').write(page(title,body)); print(n,len(page(title,body)))
cj=json.load(open(f'{R}/canvas.json'))
titles={'Splash.dc.html':'0 · Démarrage','Vehicule.dc.html':'1 · Accueil','Liste.dc.html':'2 · Infractions (moto)','Fiche.dc.html':'3 · Fiche infraction','Controle.dc.html':'4 · Mode Contrôle','Recherche.dc.html':'5 · Rechercher','Apropos.dc.html':'6 · À propos'}
for k,n in enumerate(titles):
    cj['boards'][n]={"x":k*470,"y":1020,"w":390,"h":844,"title":titles[n],"is_interactive":True}
    if n not in cj['order']: cj['order'].insert(1, n)
json.dump(cj,open(f'{R}/canvas.json','w'),ensure_ascii=False)
print(cj['order'])
