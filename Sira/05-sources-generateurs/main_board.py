from app_screens import svg, INK, MUT, LINE, BG, PRI, PRI_BG, page
from mali_identity import *
R_='/mnt/user-data/outputs/artifacts/ccdef35e-1a8f-4f63-9a08-6a1b7bace995/project'
T_ICON="Icône sur l'écran d'accueil"
H2=lambda t: f'<h2 style="margin: 0; font-size: 13px; font-weight: 700; letter-spacing: 1px; text-transform: uppercase; color: {MUT}">{t}</h2>'
def prop(svgl, name, desc, rec=False):
    tag=f'<span style="align-self: flex-start; background: {PRI}; color: #FFFFFF; border-radius: 6px; padding: 3px 8px; font-size: 11.5px; font-weight: 700">Recommandé</span>' if rec else ''
    return f'<div style="background: #FFFFFF; border: {"2px solid "+PRI if rec else "1px solid "+LINE}; border-radius: 18px; padding: 20px; display: flex; flex-direction: column; gap: 12px">{tag}<div style="display: flex; justify-content: center">{svgl}</div><strong style="font-size: 16px">{name}</strong><span style="font-size: 13px; line-height: 1.5; color: {MUT}">{desc}</span></div>'
props=(prop(logo_tricolore(120),'Route tricolore','Les trois bandes du drapeau traversées par une route. Reconnaissable de loin, même en petit sur l\'écran d\'accueil.',True)
 +prop(logo_bogolan(120),'Panneau bogolan','Un panneau routier posé sur un motif bogolan. Plus artisanal et chaleureux, moins lisible en très petit.')
 +prop(logo_s(120),'S comme Sira','Le S du nom dessiné comme une route, sur fond or avec coins vert et rouge. Plus « marque », moins explicite.'))
# écran d'accueil du téléphone
icons=''
for k in range(12):
    if k==5:
        icons+=f'<div style="display: flex; flex-direction: column; align-items: center; gap: 6px">{logo_tricolore(60)}<span style="font-size: 11px; color: #FFFFFF">Sira</span></div>'
    else:
        icons+=f'<div style="display: flex; flex-direction: column; align-items: center; gap: 6px"><span style="width: 60px; height: 60px; border-radius: 14px; background: rgba(255,255,255,0.18)"></span><span style="width: 34px; height: 6px; border-radius: 3px; background: rgba(255,255,255,0.3)"></span></div>'
home=f'<div style="width: 300px; height: 300px; border-radius: 28px; background: #2B3A4A; padding: 26px 22px; box-sizing: border-box; display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 18px 8px">{icons}</div>'
def _ic(s,round_):
    inner=f'<span style="width: {s}px; height: {s}px; border-radius: 50%; overflow: hidden; display: block">{logo_tricolore(s, 0)}</span>' if round_ else logo_tricolore(s)
    return f'<div style="display: flex; flex-direction: column; align-items: center; gap: 6px">{inner}<span style="font-size: 11px; color: {MUT}">{s} px</span></div>'
android='<div style="display: flex; gap: 16px; align-items: flex-end">'+''.join(_ic(s,True) for s in (72,48,32))+''.join(_ic(s,False) for s in (72,48,32))+'</div>'
flag=''.join(f'<div style="display: flex; flex-direction: column; gap: 6px"><div style="height: 56px; border-radius: 10px; background: {c}; border: 1px solid #00000012"></div><strong style="font-size: 13px">{n}</strong><span style="font-size: 12px; color: {MUT}">{c} · {u}</span></div>' for n,c,u in [
 ('Vert Mali',G,'Drapeau, logo'),('Or',Y,'Drapeau, logo'),('Rouge',R,'Drapeau, logo'),('Vert action',GD,'Boutons, liens'),('Encre',INK,'Textes, montants')])
body=f'''<div style="width: 1600px; height: 820px; box-sizing: border-box; background: {BG}; color: {INK}; font-family: Inter, Arial, sans-serif; display: flex; flex-direction: column">
<div style="flex: 1; padding: 48px 64px; display: grid; grid-template-columns: minmax(0, 1.25fr) minmax(0, 1fr); gap: 56px">
<div style="display: flex; flex-direction: column; gap: 28px">
  <div style="display: flex; align-items: center; gap: 20px">{logo_tricolore(96)}<div style="display: flex; flex-direction: column; gap: 4px"><h1 style="margin: 0; font-size: 56px; line-height: 1; font-weight: 800; letter-spacing: -1.5px">Sira</h1><p style="margin: 0; font-size: 18px; color: {MUT}">Amendes routières du Mali · le montant officiel, avant de payer</p></div></div>
  <div style="display: flex; flex-direction: column; gap: 12px">{H2('Trois pistes de logo')}<div style="display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 14px">{props}</div></div>
  <div style="display: flex; flex-direction: column; gap: 12px">{H2('Couleurs')}<div style="display: grid; grid-template-columns: repeat(5, minmax(0, 1fr)); gap: 12px">{flag}</div>
  <p style="margin: 0; font-size: 13px; line-height: 1.5; color: {MUT}">Le vert du drapeau (#14B53A) est trop clair pour du texte blanc : les boutons utilisent un vert plus profond (#0E7A3D, contraste 5,3:1). Le rouge reste réservé aux fautes dans les illustrations.</p></div>
</div>
<div style="display: flex; flex-direction: column; gap: 28px">
  <div style="display: flex; flex-direction: column; gap: 12px">{H2(T_ICON)}{home}</div>
  <div style="display: flex; flex-direction: column; gap: 12px">{H2('Android (rond) et iOS (arrondi)')}{android}</div>
</div>
</div></div>'''
h=page('Identité Sira · Mali',body).replace('"width":390,"height":844','"width":1600,"height":820')
open(f'{R_}/Main.dc.html','w').write(h); print(len(h))
