from sira_illus import *
def vtile(fn,kind,width,**kw):
    v,_=place(fn,kind,width,(W-width)/2,196,**kw)
    return frame(rect(0,196,W,44,P['bg2'])+rect(0,192,W,4,P['curb'])+v)
VEHICULES={
 'vehicule-velo':('Vélo',vtile(velo,'velo',170)),
 'vehicule-cyclomoteur':('Cyclomoteur',vtile(cyclo,'cyclo',180)),
 'vehicule-moto':('Moto',vtile(moto,'moto',220)),
 'vehicule-tricycle':('Tricycle',vtile(tricycle,'tricycle',280)),
 'vehicule-voiture':('Voiture',vtile(car,'car',290)),
 'vehicule-taxi':('Taxi',vtile(taxi,'taxi',290)),
 'vehicule-sotrama':('Sotrama',vtile(sotrama,'sotrama',296)),
 'vehicule-benne':('Camion benne',vtile(benne,'benne',296)),
}
