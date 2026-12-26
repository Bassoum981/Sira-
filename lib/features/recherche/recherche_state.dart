import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Requête courante de l'onglet Rechercher (conservée entre les onglets).
class RechercheQuery extends Notifier<String> {
  @override
  String build() => '';

  void definir(String valeur) => state = valeur;
}

final rechercheQueryProvider = NotifierProvider<RechercheQuery, String>(
  RechercheQuery.new,
);

/// Compteur incrémenté pour demander le focus du champ de recherche
/// (appui sur la barre de recherche de l'accueil).
class RechercheFocus extends Notifier<int> {
  @override
  int build() => 0;

  void demander() => state++;
}

final rechercheFocusProvider = NotifierProvider<RechercheFocus, int>(
  RechercheFocus.new,
);
