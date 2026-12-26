# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Projet

Sira : application Flutter hors ligne qui affiche le montant officiel d'une amende routière forfaitaire au Mali, selon l'infraction et le type de véhicule. Interface et données en français.

Les maquettes, données et illustrations de `Sira/` sont la spécification. `assets/` en contient des copies embarquées dans l'app : `assets/data/infractions.json` doit rester synchronisé avec `Sira/01-donnees/infractions.json`.

## Commandes

```bash
flutter pub get
flutter run                                   # choisir le device avec -d
flutter analyze                               # lints : package:flutter_lints/flutter.yaml
flutter test                                  # tous les tests
flutter test test/widget_test.dart            # un fichier
flutter test --plain-name "nom du test"       # un test précis
```

SDK Dart `^3.14.0` (Flutter 3.50.x). Le code utilise la syntaxe dot-shorthand (`.fromSeed(...)`).
Les widgets Material sont importés via le package `material_ui` (`import 'package:material_ui/material_ui.dart';`), pas `package:flutter/material.dart`.

## Architecture de l'app

- `lib/main.dart` charge le barème (`chargerBareme`) avant `runApp`, puis l'injecte via `baremeProvider.overrideWithValue`. Partout ailleurs, il se lit de façon synchrone avec `ref.watch(baremeProvider)`. Les tests utilisent le même override.
- `lib/data/` : modèles typés avec validation (`BaremeFormatException`), la règle `Infraction.sanctionPour(vehicule)` et la recherche sans accents (`rechercher`).
- `lib/app/router.dart` : go_router. Les onglets Accueil (avec la liste en sous-route), Rechercher et À propos utilisent un `StatefulShellRoute`. La fiche (`/infraction/:id?vehicule=`) et le Mode Contrôle s'ouvrent sur le navigateur racine, sans barre d'onglets. Les chemins passent toujours par la classe `Routes`.
- `lib/features/<écran>/` : un dossier par maquette. `lib/widgets/` : composants partagés. `lib/core/` : thème (`SiraColors`) et montants (`formatMontant`, `montantEnLettres`).
- La police Inter est embarquée dans `assets/fonts` pour que l'app fonctionne hors ligne. Ne pas utiliser google_fonts.
- `SIRA_CONTACT_EMAIL` (via `--dart-define`) active le bouton « Signaler une erreur ». Sans cette variable, le bouton est masqué.
- Les tests widget fixent une taille de téléphone (`_telephone`), sinon la grille de l'accueil ne construit pas toutes les cartes.

## Dossier `Sira/` (spécification et assets)

- `01-donnees/infractions.json` : source de vérité des données (72 infractions). Clés racine : `meta`, `categories_vehicule`, `vehicules_app`, `themes`, `frequentes` (ids mis en avant dans la liste, ajouté à la main et non produit par `build.py`), `infractions`.
- `02-identite/` : logo et icônes (iOS 1024, Play Store 512). Les deux autres pistes `piste-*.svg` n'ont pas été retenues.
- `03-illustrations/svg|png/` : 80 illustrations (`vehicule-*.svg`, `infraction-<id>.svg`), prévues pour `flutter_svg`.
- `04-maquettes/html|png/` : les 7 écrans cibles (0 Démarrage, 1 Accueil/choix du véhicule, 2 Liste des infractions, 3 Fiche infraction, 4 Mode Contrôle « Montrer à l'agent », 5 Rechercher, 6 À propos). Les HTML sont autonomes et servent de référence visuelle.
- `05-sources-generateurs/` : scripts Python (cairosvg, pillow) qui génèrent le JSON (`build.py`), les illustrations (`scenes.py`, `vehicles.py`, `render.py`, `export.py`) et les maquettes (`app_screens.py`). Leurs chemins sont codés en dur sur un autre environnement (`/home/claude/...`, `/mnt/user-data/...`) : il faut les adapter avant de les lancer.

## Règle métier centrale

Un véhicule de l'app (`vehicules_app[]`) correspond à une ou plusieurs catégories réglementaires (`CYC`, `CYM`, `V`, `M`, `T`, `Q`, `VL`, `VPL`, `ANIMAUX`). Pour une infraction, le montant affiché vient de la `sanctions[]` dont `categories` contient la catégorie du véhicule choisi. Si aucune sanction ne correspond, l'infraction ne s'applique pas à ce véhicule et ne doit pas figurer dans sa liste. Chaque sanction porte aussi `classe` et `article`. Montants en XOF.

Un champ `a_verifier` (sur une infraction ou un véhicule, par ex. Sotrama VL/VPL) signale une transcription incertaine. Ce champ est à conserver et peut être signalé dans l'UI. Le numéro et la date de l'arrêté (`meta.arrete_reference`) restent à compléter.

## Identité visuelle

Vert Mali `#14B53A`, Or `#FCD116`, Rouge `#CE1126` (réservés au logo), Vert action `#0E7A3D` (boutons), Encre `#1F2329`, Gris `#5B6470`, Fond `#F6F7F9`. Police : Inter.
Sira est un outil indépendant : ne jamais utiliser les armoiries ni la devise de l'État malien.
