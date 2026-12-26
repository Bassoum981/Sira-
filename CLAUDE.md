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
flutter run --dart-define=SIRA_CONTACT_EMAIL=…  # active « Signaler une erreur » (masqué sinon)
./tool/generer_icones.sh                      # icônes iOS + Android (macOS, sips)
dart run flutter_native_splash:create         # écran de lancement natif, configuré dans pubspec.yaml
```

SDK Dart `^3.14.0` (Flutter 3.50.x). Le code utilise la syntaxe dot-shorthand (`.fromSeed(...)`).
Les widgets Material sont importés via le package `material_ui` (`import 'package:material_ui/material_ui.dart';`), pas `package:flutter/material.dart`.

## Architecture de l'app

- `lib/main.dart` charge le barème (`chargerBareme`) avant `runApp`, puis l'injecte via `baremeProvider.overrideWithValue`. Partout ailleurs, il se lit de façon synchrone avec `ref.watch(baremeProvider)`. Les tests utilisent le même override.
- `lib/data/` : modèles typés avec validation (`BaremeFormatException`), la règle `Infraction.sanctionPour(vehicule)` et la recherche sans accents (`rechercher`).
- `lib/app/router.dart` : go_router. Les onglets Accueil (avec la liste en sous-route), Rechercher et À propos utilisent un `StatefulShellRoute`. La fiche (`/infraction/:id?vehicule=`) et le Mode Contrôle s'ouvrent sur le navigateur racine, sans barre d'onglets. Les chemins passent toujours par la classe `Routes`.
- `lib/features/<écran>/` : un dossier par maquette. `lib/widgets/` : composants partagés. `lib/core/` : thème (`SiraColors`) et montants (`formatMontant`, `montantEnLettres`).
- La police Inter est embarquée dans `assets/fonts` pour que l'app fonctionne hors ligne. Ne pas utiliser google_fonts.
- Icônes : ne pas ajouter `flutter_launcher_icons`, incompatible avec `flutter_svg` (conflit `cli_util`). Le script lit `assets/brand/icon-1024.png` (iOS, Android classique) et `icon-android-1024.png` (calque adaptatif, symbole réduit).
- Illustrations : `Illustration(fichier)` affiche `assets/rendus/<fichier>` (WebP), où `fichier` est le champ `illustration` du JSON. `assets/illustrations/` (SVG v1) n'est plus embarqué. `flutter_svg` ne sert plus qu'au logo.
- Les tests widget fixent une taille de téléphone (`_telephone`), sinon la grille de l'accueil ne construit pas toutes les cartes.
- Les tests lisent le vrai `assets/data/infractions.json` et vérifient des valeurs exactes (72 infractions, nombre de cas par véhicule, montants, existence des rendus) : toute modification du barème peut demander de les mettre à jour.

## Dossier `Sira/` (spécification et assets)

- `01-donnees/infractions.json` : source de vérité des données (72 infractions). Clés racine : `meta`, `categories_vehicule`, `vehicules_app`, `themes`, `frequentes` (ids mis en avant dans la liste, ajouté à la main et non produit par `build.py`), `infractions`.
- Version actuelle (v2) : `02-identite/v2/` (logo route en S, arc tricolore, loupe, et icônes), `03-illustrations/rendus-v2/` (80 rendus PNG, sources des WebP de `assets/rendus/`), `04-maquettes/png-v2/` (écrans cibles).
- Ancienne version (v1), à ne pas prendre comme référence visuelle : le reste de `02-identite/`, `03-illustrations/svg|png/`, `04-maquettes/html|png/`. Les couleurs de `Sira/README.md` datent aussi de la v1 : celles de `lib/core/theme.dart` font foi.
- `05-sources-generateurs/` : scripts Python (cairosvg, pillow) qui génèrent le JSON (`build.py`), les illustrations (`scenes.py`, `vehicles.py`, `render.py`, `export.py`) et les maquettes (`app_screens.py`). Leurs chemins sont codés en dur sur un autre environnement (`/home/claude/...`, `/mnt/user-data/...`) : il faut les adapter avant de les lancer.

## Règle métier centrale

Un véhicule de l'app (`vehicules_app[]`) correspond à une ou plusieurs catégories réglementaires (`CYC`, `CYM`, `V`, `M`, `T`, `Q`, `VL`, `VPL`, `ANIMAUX`). Pour une infraction, le montant affiché vient de la `sanctions[]` dont `categories` contient la catégorie du véhicule choisi. Si aucune sanction ne correspond, l'infraction ne s'applique pas à ce véhicule et ne doit pas figurer dans sa liste. Chaque sanction porte aussi `classe` et `article`. Montants en XOF.

Un champ `a_verifier` (sur une infraction ou un véhicule, par ex. Sotrama VL/VPL) signale une transcription incertaine. Ce champ est à conserver et peut être signalé dans l'UI. Le numéro et la date de l'arrêté (`meta.arrete_reference`) restent à compléter.

## Paiement

Le paiement en espèces est interdit : TrésorPay, Orange Money ou Moov Money (communiqué du ministère de la Sécurité et de la Protection civile, 17 décembre 2026). Ce rappel (`PaiementBox`) figure sur la fiche et le mode Contrôle. Ne jamais proposer de payer en espèces contre un reçu.

## Identité visuelle

Vert Mali `#14B53A`, Or `#FCD116`, Rouge `#CE1126` (réservés au logo), Vert action `#0B7D3B` (boutons), Encre `#1D2129`, Gris `#5B6270`, Fond `#F6F7FB`. Police : Inter.
Sira est un outil indépendant : ne jamais utiliser les armoiries ni la devise de l'État malien.
