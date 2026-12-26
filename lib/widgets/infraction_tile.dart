import 'package:material_ui/material_ui.dart';

import '../core/montant.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'common.dart';

/// Ligne de la liste des infractions : vignette, libellé, article, montant.
class InfractionTile extends StatelessWidget {
  const InfractionTile({
    super.key,
    required this.infraction,
    required this.sanction,
    required this.onTap,
    this.aPartirDe = false,
  });

  final Infraction infraction;
  final Sanction sanction;
  final VoidCallback onTap;

  /// Affiche « dès » : le montant varie selon le véhicule (recherche globale).
  final bool aPartirDe;

  @override
  Widget build(BuildContext context) {
    final montant = formatNombre(sanction.montant);
    return Semantics(
      label:
          '${infraction.libelle}, ${aPartirDe ? 'à partir de ' : ''}$montant francs CFA',
      button: true,
      excludeSemantics: true,
      child: SiraCard(
        onTap: onTap,
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            SizedBox(
              width: 76,
              height: 60,
              child: Illustration(infraction.illustration),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    infraction.libelle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Art. ${sanction.numeroArticle} · ${sanction.classeLabel}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: SiraColors.gris,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (aPartirDe)
                  const Padding(
                    padding: EdgeInsets.only(right: 10, bottom: 2),
                    child: Text(
                      'dès',
                      style: TextStyle(fontSize: 12, color: SiraColors.gris),
                    ),
                  ),
                _PastilleMontant('$montant\u00A0F'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Montant en vert dans une pastille.
class _PastilleMontant extends StatelessWidget {
  const _PastilleMontant(this.texte);
  final String texte;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
    decoration: const ShapeDecoration(
      color: SiraColors.actionClair,
      shape: StadiumBorder(),
    ),
    child: Text(
      texte,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: SiraColors.action,
        fontFeatures: [FontFeature.tabularFigures()],
      ),
    ),
  );
}
