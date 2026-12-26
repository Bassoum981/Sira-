<p align="center">
  <img src="assets/brand/icon-1024.png" alt="Logo de Sira" width="120">
</p>

# Sira

Application mobile **hors ligne** qui affiche le montant officiel d'une amende routière forfaitaire au Mali, selon l'infraction et le type de véhicule.

> Sira est un outil indépendant. Ce n'est pas une application de l'État malien.

<p align="center">
  <img src="docs/captures/01-accueil.png" alt="Accueil" width="200">
  <img src="docs/captures/02-liste.png" alt="Liste des infractions" width="200">
  <img src="docs/captures/03-fiche.png" alt="Fiche d'une infraction" width="200">
  <img src="docs/captures/04-controle.png" alt="Mode Contrôle" width="200">
</p>

<p align="center"><em>Accueil, liste des infractions, fiche et mode Contrôle sur iPhone</em></p>

## Fonctionnalités

- **Choix du véhicule** : moto, tricycle, cyclomoteur, vélo, voiture, taxi, Sotrama ou camion. Seules les infractions applicables sont listées.
- **Fiche détaillée** : montant, classe, article de référence et partage.
- **Mode Contrôle** : montant en très grand, en plein écran, à montrer à l'agent.
- **Recherche** sans tenir compte des accents, avec des synonymes courants.
- **Rappel sur le paiement** : les espèces sont interdites ; il se fait par TrésorPay, Orange Money ou Moov Money.
- **Hors ligne** : barème, illustrations et police sont embarqués.

## État des données

Le barème compte 72 infractions, transcrites à la main le 21 décembre 2026 depuis l'annexe à l'arrêté interministériel fixant les montants des amendes forfaitaires (décret n°2023-0509/PT-RM).

**Avant toute publication, il reste à :**

- [ ] relire la transcription ligne par ligne ;
- [ ] compléter le numéro et la date de l'arrêté (`meta.arrete_reference`) ;
- [ ] lever les incertitudes signalées par le champ `a_verifier` (13 infractions, et la catégorie du Sotrama) ;
- [ ] remplacer l'identifiant provisoire `com.example.sira`.

## Démarrage

Prérequis : Flutter 3.50 ou plus récent (Dart 3.14), Xcode et CocoaPods pour iOS, le SDK Android pour Android. L'app cible iOS 15 et Android 7 (API 24) au minimum.

```bash
flutter pub get
flutter devices            # trouver l'identifiant de l'appareil
flutter run -d <appareil>
```

Le bouton « Signaler une erreur » reste masqué sans adresse de contact :

```bash
flutter run --dart-define=SIRA_CONTACT_EMAIL=contact@exemple.ml
```

## Commandes utiles

| Commande | Rôle |
|---|---|
| `flutter analyze` | Analyse statique |
| `flutter test` | Tous les tests |
| `flutter run --release -d <appareil>` | Installer la version finale sur un appareil |
| `./tool/generer_icones.sh` | Régénérer les icônes iOS et Android (macOS) |
| `dart run flutter_native_splash:create` | Régénérer l'écran de lancement |

## Structure

```text
lib/
  app/        Navigation (go_router) et barre d'onglets
  core/       Thème et mise en forme des montants
  data/       Modèles, chargement du barème et recherche
  features/   Un dossier par écran
  widgets/    Composants partagés
assets/       Données, illustrations, logo et police embarqués
test/         Tests du barème, des montants et des écrans
docs/         Captures d’écran du README
Sira/         Spécification : données sources, identité, maquettes
```

Le barème est chargé et validé au démarrage, puis mis à disposition des écrans avec Riverpod.

## Modifier le barème

1. Modifier `Sira/01-donnees/infractions.json`, la source de vérité.
2. Copier le fichier dans l'app :
   ```bash
   cp Sira/01-donnees/infractions.json assets/data/infractions.json
   ```
3. Lancer `flutter test`. Les tests vérifient des valeurs exactes : les adapter si le changement est voulu.

Chaque véhicule correspond à une ou plusieurs catégories réglementaires (`M`, `VL`, `VPL`…). Le montant affiché vient de la sanction qui contient cette catégorie. Sans sanction correspondante, l'infraction n'apparaît pas pour ce véhicule.

## Dépannage iOS

- **Lancement bloqué après « Installing and launching… »** : arrêter avec `Ctrl+C`, redémarrer l'iPhone, puis relancer. Si le blocage persiste, supprimer l'app et la réinstaller.
- **L'app ne s'ouvre plus après quelques jours** : le profil de développement a probablement expiré (7 jours avec un compte Apple gratuit). Reconstruire et réinstaller l'app.

## Licences

La police Inter est distribuée sous sa propre licence : [`Inter-LICENSE.txt`](assets/fonts/Inter-LICENSE.txt). Aucune licence n'est encore définie pour le reste du projet.
