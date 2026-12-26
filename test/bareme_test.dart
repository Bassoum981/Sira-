import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sira/data/models.dart';
import 'package:sira/data/recherche.dart';

Bareme chargerFixture() => Bareme.fromJson(
  jsonDecode(File('assets/data/infractions.json').readAsStringSync())
      as Map<String, dynamic>,
);

void main() {
  late Bareme bareme;
  setUpAll(() => bareme = chargerFixture());

  group('barème embarqué', () {
    test('charge les 72 infractions et 8 véhicules', () {
      expect(bareme.infractions, hasLength(72));
      expect(bareme.vehicules, hasLength(8));
    });

    test('chaque illustration référencée existe', () {
      final fichiers = [
        ...bareme.infractions.map((i) => i.illustration),
        ...bareme.vehicules.map((v) => v.illustration),
      ];
      for (final f in fichiers) {
        expect(File('assets/rendus/$f').existsSync(), isTrue, reason: f);
      }
    });

    test('chaque thème et catégorie utilisés sont déclarés', () {
      for (final i in bareme.infractions) {
        expect(bareme.themes, contains(i.theme), reason: i.id);
        for (final s in i.sanctions) {
          for (final c in s.categories) {
            expect(bareme.categories, contains(c), reason: '${i.id} / $c');
          }
        }
      }
    });

    test(
      'aucune catégorie ne reçoit deux montants pour une même infraction',
      () {
        for (final i in bareme.infractions) {
          final cats = i.sanctions.expand((s) => s.categories).toList();
          expect(cats.toSet().length, cats.length, reason: i.id);
        }
      },
    );

    test('les fréquentes existent', () {
      expect(bareme.frequentes, isNotEmpty);
      for (final id in bareme.frequentes) {
        expect(bareme.infraction(id), isNotNull, reason: id);
      }
    });
  });

  group('sanctionPour', () {
    test('casque : 5 000 pour une moto, rien pour une voiture', () {
      final casque = bareme.infraction('casque')!;
      expect(casque.sanctionPour(bareme.vehicule('moto')!)!.montant, 5000);
      expect(casque.sanctionPour(bareme.vehicule('voiture')!), isNull);
    });

    test('téléphone : le montant dépend de la catégorie', () {
      final tel = bareme.infraction('telephone')!;
      expect(tel.sanctionPour(bareme.vehicule('moto')!)!.montant, 5000);
      expect(tel.sanctionPour(bareme.vehicule('voiture')!)!.montant, 15000);
      expect(tel.sanctionPour(bareme.vehicule('camion')!)!.montant, 18000);
      expect(tel.montantVariable, isTrue);
    });

    test('feu rouge : 5 000 moto et katakatani, 15 000 voiture, 18 000 camion', () {
      final feu = bareme.infraction('feu-rouge')!;
      int montant(String id) =>
          feu.sanctionPour(bareme.vehicule(id)!)!.montant;
      expect(montant('moto'), 5000);
      expect(montant('tricycle'), 5000);
      expect(montant('voiture'), 15000);
      expect(montant('camion'), 18000);
    });

    test('nombre de cas par véhicule (maquette accueil)', () {
      int nb(String id) => bareme.infractionsPour(bareme.vehicule(id)!).length;
      expect(nb('velo'), 6);
      expect(nb('cyclomoteur'), 12);
      expect(nb('moto'), 32);
      expect(nb('voiture'), 59);
      expect(nb('camion'), 60);
    });
  });

  group('Sanction', () {
    test('libellés de classe et d\'article', () {
      const s = Sanction(
        classe: 1,
        article: 'art. 77',
        categories: ['CYC'],
        montant: 500,
      );
      expect(s.classeLabel, '1re classe');
      expect(s.numeroArticle, '77');
      expect(
        const Sanction(
          classe: 3,
          article: 'art. 8',
          categories: [],
          montant: 0,
        ).classeLabel,
        '3e classe',
      );
    });
  });

  group('rechercher', () {
    test('insensible aux accents et à la casse', () {
      final r = rechercher(bareme, 'TELEPHONE');
      expect(r.map((i) => i.id), contains('telephone'));
    });

    test('synonyme « feu rouge »', () {
      expect(
        rechercher(bareme, 'feu rouge').map((i) => i.id),
        contains('feu-rouge'),
      );
    });

    test('requête vide', () {
      expect(rechercher(bareme, '   '), isEmpty);
    });

    test('restreinte à un sous-ensemble', () {
      final moto = bareme.infractionsPour(bareme.vehicule('moto')!);
      expect(rechercher(bareme, 'ceinture', parmi: moto), isEmpty);
    });
  });

  test('JSON invalide → BaremeFormatException', () {
    expect(
      () => Bareme.fromJson({'meta': {}}),
      throwsA(isA<BaremeFormatException>()),
    );
  });
}
