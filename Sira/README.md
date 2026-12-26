# Sira — Amendes routières du Mali

Application mobile qui donne le montant officiel d'une amende routière forfaitaire, selon l'infraction et le type de véhicule. Fonctionne sans internet.

Dossier de travail du 21/12/2026.

## Contenu

| Dossier | Contenu |
|---|---|
| `01-donnees/` | `infractions.json` : 72 infractions, montants par catégorie de véhicule, articles, classes, nom de l'illustration associée. `annexe-arrete-photos/` : les 5 photos de l'annexe à l'arrêté interministériel ayant servi à la transcription. |
| `02-identite/` | Logo « route tricolore » (SVG, PNG 512), icône iOS 1024 px, icône Play Store 512 px, et les deux pistes de logo non retenues. |
| `03-illustrations/` | 80 illustrations (8 véhicules, 72 infractions) en SVG (pour `flutter_svg`) et en PNG 960 px. |
| `04-maquettes/` | Les 7 écrans de l'app et la planche d'identité, en HTML autonome (s'ouvre dans un navigateur, liens entre écrans actifs) et en PNG. |
| `05-sources-generateurs/` | Scripts Python qui produisent les illustrations, le JSON et les écrans. Permettent de régénérer ou d'ajouter une infraction dans le même style. |

## Écrans

0. Démarrage · 1. Accueil (choix du véhicule) · 2. Liste des infractions · 3. Fiche infraction · 4. Mode Contrôle · 5. Rechercher · 6. À propos

## Modèle de données (`infractions.json`)

```json
{
  "id": "exces-vitesse",
  "libelle": "Excès de vitesse",
  "theme": "vitesse",
  "illustration": "infraction-exces-vitesse.svg",
  "sanctions": [
    { "classe": 2, "article": "art. 8", "categories": ["V","M","T","Q"], "montant": 5000 },
    { "classe": 3, "article": "art. 8", "categories": ["VL"], "montant": 15000 },
    { "classe": 3, "article": "art. 8", "categories": ["VPL"], "montant": 18000 }
  ]
}
```

Catégories : CYC vélo · CYM cyclomoteur · V vélomoteur · M motocyclette · T tricycle · Q quadricycle · VL véhicule léger · VPL poids lourd.
Le montant affiché = la sanction dont `categories` contient la catégorie du véhicule choisi (`vehicules_app`).

## Couleurs

Vert Mali `#14B53A` · Or `#FCD116` · Rouge `#CE1126` (logo) · Vert action `#0E7A3D` (boutons) · Encre `#1F2329` · Gris `#5B6470` · Fond `#F6F7F9`. Police : Inter.

## Sources

- Décret n°2023-0509/PT-RM fixant les conditions de l'usage des voies ouvertes à la circulation publique et de la mise en circulation des véhicules (Journal officiel du 29 septembre 2023).
- Annexe à l'arrêté interministériel fixant les montants des amendes forfaitaires en matière de circulation routière : **numéro et date à compléter**.

## À vérifier avant publication

- Relire chaque ligne de `infractions.json` contre les photos de l'annexe (transcription manuelle).
- Les entrées marquées `a_verifier` : catégories non précisées en 1re classe section II, sens de « transport en amazone », classement du Sotrama (VL ou VPL), ceinture et enfants.
- Numéro et date de l'arrêté.
- Sira est un outil indépendant : ne pas utiliser les armoiries ni la devise de l'État.

## Régénérer les illustrations

```bash
pip install cairosvg pillow
cd 05-sources-generateurs
python3 export.py   # adapter les chemins en tête de fichier
```
