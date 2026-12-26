import 'package:flutter_test/flutter_test.dart';
import 'package:sira/core/montant.dart';

void main() {
  group('formatMontant', () {
    test('sépare les milliers par une espace insécable', () {
      expect(formatNombre(500), '500');
      expect(formatNombre(5000), '5\u00A0000');
      expect(formatNombre(18000), '18\u00A0000');
      expect(formatNombre(1250000), '1\u00A0250\u00A0000');
      expect(formatMontant(15000), '15\u00A0000\u00A0FCFA');
    });
  });

  group('nombreEnLettres', () {
    const cas = {
      0: 'zéro',
      1: 'un',
      17: 'dix-sept',
      21: 'vingt et un',
      71: 'soixante et onze',
      77: 'soixante-dix-sept',
      80: 'quatre-vingts',
      81: 'quatre-vingt-un',
      99: 'quatre-vingt-dix-neuf',
      100: 'cent',
      200: 'deux cents',
      250: 'deux cent cinquante',
      500: 'cinq cents',
      1000: 'mille',
      5000: 'cinq mille',
      6500: 'six mille cinq cents',
      15000: 'quinze mille',
      18000: 'dix-huit mille',
      80000: 'quatre-vingt mille',
      200000: 'deux cent mille',
      1000000: 'un million',
      2000000: 'deux millions',
    };
    cas.forEach((n, attendu) {
      test('$n → $attendu', () => expect(nombreEnLettres(n), attendu));
    });

    test('hors bornes', () {
      expect(() => nombreEnLettres(-1), throwsRangeError);
    });
  });

  test('montantEnLettres', () {
    expect(montantEnLettres(5000), 'Cinq mille francs CFA');
    expect(montantEnLettres(1), 'Un franc CFA');
  });
}
