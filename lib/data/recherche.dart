import 'models.dart';

const _accents = {
  'à': 'a',
  'â': 'a',
  'ä': 'a',
  'á': 'a',
  'ç': 'c',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'î': 'i',
  'ï': 'i',
  'í': 'i',
  'ô': 'o',
  'ö': 'o',
  'ó': 'o',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ú': 'u',
  'ÿ': 'y',
  'œ': 'oe',
  'æ': 'ae',
  '’': "'",
};

/// Minuscules, sans accents, espaces normalisés.
String normaliser(String texte) {
  final buffer = StringBuffer();
  for (final rune in texte.toLowerCase().runes) {
    final c = String.fromCharCode(rune);
    buffer.write(_accents[c] ?? c);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Synonymes courants → termes du barème.
const _synonymes = {
  'feu rouge': 'feux',
  'portable': 'telephone',
  'vitesse': 'vitesse',
  'papiers': 'carte grise',
};

/// Filtre les infractions dont le libellé ou le thème contient tous les mots
/// de la requête (insensible à la casse et aux accents).
List<Infraction> rechercher(
  Bareme bareme,
  String requete, {
  Iterable<Infraction>? parmi,
}) {
  var q = normaliser(requete);
  if (q.isEmpty) return const [];
  q = _synonymes[q] ?? q;
  final mots = q.split(' ');
  return (parmi ?? bareme.infractions)
      .where((i) {
        final cible = normaliser('${i.libelle} ${bareme.themeLabel(i.theme)}');
        return mots.every(cible.contains);
      })
      .toList(growable: false);
}
