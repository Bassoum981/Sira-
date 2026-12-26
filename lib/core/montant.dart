/// Formatage des montants en francs CFA.
library;

const _espace = '\u00A0'; // espace insécable

/// 15000 → « 15 000 ».
String formatNombre(int n) {
  final negatif = n < 0;
  final chiffres = n.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < chiffres.length; i++) {
    if (i > 0 && (chiffres.length - i) % 3 == 0) buffer.write(_espace);
    buffer.write(chiffres[i]);
  }
  return negatif ? '-$buffer' : buffer.toString();
}

/// 15000 → « 15 000 FCFA ».
String formatMontant(int n) => '${formatNombre(n)}${_espace}FCFA';

const _unites = [
  'zéro',
  'un',
  'deux',
  'trois',
  'quatre',
  'cinq',
  'six',
  'sept',
  'huit',
  'neuf',
  'dix',
  'onze',
  'douze',
  'treize',
  'quatorze',
  'quinze',
  'seize',
  'dix-sept',
  'dix-huit',
  'dix-neuf',
];
const _dizaines = [
  '',
  '',
  'vingt',
  'trente',
  'quarante',
  'cinquante',
  'soixante',
];

/// 0–99, orthographe traditionnelle (« vingt et un », « quatre-vingts »).
String _moinsDeCent(int n, {required bool finale}) {
  if (n < 20) return _unites[n];
  if (n < 70) {
    final d = _dizaines[n ~/ 10];
    final u = n % 10;
    if (u == 0) return d;
    if (u == 1) return '$d et un';
    return '$d-${_unites[u]}';
  }
  if (n < 80) {
    final r = n - 60;
    return r == 11 ? 'soixante et onze' : 'soixante-${_unites[r]}';
  }
  final r = n - 80;
  if (r == 0) return finale ? 'quatre-vingts' : 'quatre-vingt';
  return 'quatre-vingt-${_unites[r]}';
}

/// 0–999.
String _moinsDeMille(int n, {required bool finale}) {
  final c = n ~/ 100;
  final reste = n % 100;
  final parts = <String>[];
  if (c == 1) {
    parts.add('cent');
  } else if (c > 1) {
    parts.add(
      reste == 0 && finale ? '${_unites[c]} cents' : '${_unites[c]} cent',
    );
  }
  if (reste > 0 || c == 0) parts.add(_moinsDeCent(reste, finale: finale));
  return parts.join(' ');
}

/// Écrit un entier positif en lettres (jusqu'à 999 999 999).
String nombreEnLettres(int n) {
  if (n < 0 || n > 999999999) {
    throw RangeError.range(n, 0, 999999999, 'n');
  }
  if (n == 0) return 'zéro';
  final millions = n ~/ 1000000;
  final milliers = (n % 1000000) ~/ 1000;
  final reste = n % 1000;
  final parts = <String>[];
  if (millions > 0) {
    final m = _moinsDeMille(millions, finale: true);
    parts.add(millions == 1 ? 'un million' : '$m millions');
  }
  if (milliers > 0) {
    // « mille » est invariable et « cent/vingt » ne prennent pas de s devant.
    parts.add(
      milliers == 1
          ? 'mille'
          : '${_moinsDeMille(milliers, finale: false)} mille',
    );
  }
  if (reste > 0) parts.add(_moinsDeMille(reste, finale: true));
  return parts.join(' ');
}

/// 5000 → « Cinq mille francs CFA ».
String montantEnLettres(int n) {
  final lettres = nombreEnLettres(n);
  final unite = n > 1 ? 'francs CFA' : 'franc CFA';
  return '${lettres[0].toUpperCase()}${lettres.substring(1)} $unite';
}
