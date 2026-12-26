import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/theme.dart';
import '../../data/bareme_provider.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';
import '../recherche/recherche_state.dart';

/// Écran 1 · Accueil : choix du véhicule.
class AccueilPage extends ConsumerWidget {
  const AccueilPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bareme = ref.watch(baremeProvider);
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
            sliver: SliverList.list(
              children: [
                const _EnTete(),
                const SizedBox(height: 18),
                SiraSearchField(
                  hint: 'Rechercher : casque, feu rouge, plaque…',
                  readOnly: true,
                  onTap: () {
                    ref.read(rechercheFocusProvider.notifier).demander();
                    context.go(Routes.recherche);
                  },
                ),
                const SizedBox(height: 22),
                Semantics(
                  header: true,
                  child: const Text(
                    'Quel est votre véhicule ?',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Le montant de l'amende dépend de la catégorie.",
                  style: TextStyle(fontSize: 15, color: SiraColors.gris),
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
            sliver: SliverGrid.builder(
              itemCount: bareme.vehicules.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 171 / 129,
              ),
              itemBuilder: (context, i) {
                final v = bareme.vehicules[i];
                return _CarteVehicule(
                  vehicule: v,
                  nombre: bareme.infractionsPour(v).length,
                  onTap: () => context.go(Routes.liste(v.id)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EnTete extends StatelessWidget {
  const _EnTete();

  @override
  Widget build(BuildContext context) => const Row(
    children: [
      SiraLogo(size: 34),
      SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sira',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            Text(
              'Amendes routières du Mali',
              style: TextStyle(fontSize: 13, color: SiraColors.gris),
            ),
          ],
        ),
      ),
    ],
  );
}

class _CarteVehicule extends StatelessWidget {
  const _CarteVehicule({
    required this.vehicule,
    required this.nombre,
    required this.onTap,
  });

  final Vehicule vehicule;
  final int nombre;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${vehicule.labelCourt}, $nombre infractions',
    excludeSemantics: true,
    child: Material(
      color: SiraColors.illustrationFond,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SiraRadius.carte),
        side: const BorderSide(color: SiraColors.bordure),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Les SVG véhicules sont en 4:3, comme la carte : le titre se pose
            // dans la zone de ciel prévue en haut de l'illustration.
            Positioned.fill(
              child: Illustration(vehicule.illustration, radius: 0),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      vehicule.labelCourt,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '$nombre cas',
                    style: const TextStyle(
                      fontSize: 12,
                      color: SiraColors.gris,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
