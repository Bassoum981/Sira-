import json, os, cairosvg
import scenes, vehicles
from render import svgdoc
out='/home/claude/gen/sira-illustrations'
os.makedirs(out+'/svg',exist_ok=True); os.makedirs(out+'/png',exist_ok=True)
allitems={}
for k,(label,inner) in vehicles.VEHICULES.items(): allitems[k]=(label,inner)
for i in scenes.ORDER:
    label,inner=scenes.S[i['id']]
    allitems['infraction-'+i['id']]=(label,inner)
for k,(label,inner) in allitems.items():
    s=svgdoc(inner,label)
    open(f'{out}/svg/{k}.svg','w').write(s)
    cairosvg.svg2png(bytestring=s.encode(),write_to=f'{out}/png/{k}.png',output_width=960)
# update json
d=json.load(open('/home/claude/data/infractions.json'))
for i in d['infractions']: i['illustration']=f'infraction-{i["id"]}.svg'
for v in d['vehicules_app']:
    v['illustration']={'velo':'vehicule-velo','cyclomoteur':'vehicule-cyclomoteur','moto':'vehicule-moto','tricycle':'vehicule-tricycle','voiture':'vehicule-voiture','taxi':'vehicule-taxi','sotrama':'vehicule-sotrama','camion':'vehicule-benne'}[v['id']]+'.svg'
json.dump(d,open('/home/claude/data/infractions.json','w'),ensure_ascii=False,indent=2)
print(len(allitems))
