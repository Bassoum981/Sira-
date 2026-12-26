import 'package:material_ui/material_ui.dart';

import '../core/montant.dart';
import '../data/models.dart';
import 'common.dart';

/// « Moto, tricycle, quadricycle » à partir des codes de catégorie.
String libelleCategories(Bareme bareme, Iterable<String> codes) {
  final labels = codes.map(bareme.categorieLabel).toList();
  if (labels.isEmpty) return '';
  return [
    labels.first,
    ...labels.skip(1).map((l) => l[0].toLowerCase() + l.substring(1)),
  ].join(', ');
}

/// Une ligne par sanction : catégories concernées et montant.
class TableauMontants extends StatelessWidget {
  const TableauMontants({
    super.key,
    required this.bareme,
    required this.infraction,
  });

  final Bareme bareme;
  final Infraction infraction;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final s in infraction.sanctions)
        LigneMontant(
          libelle: libelleCategories(bareme, s.categories),
          montant: formatMontant(s.montant),
        ),
    ],
  );
}

/// Montants des autres catégories, une ligne par catégorie
/// (en excluant celles du véhicule choisi).
class AutresMontants extends StatelessWidget {
  const AutresMontants({
    super.key,
    required this.bareme,
    required this.infraction,
    required this.vehicule,
  });

  final Bareme bareme;
  final Infraction infraction;
  final Vehicule vehicule;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final s in infraction.sanctions)
        for (final c in s.categories)
          if (!vehicule.categories.contains(c))
            LigneMontant(
              libelle: bareme.categorieLabel(c),
              montant: formatMontant(s.montant),
            ),
    ],
  );
}
