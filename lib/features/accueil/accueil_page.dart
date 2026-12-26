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
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
            sliver: SliverList.list(
              children: [
                const _EnTete(),
                const SizedBox(height: 14),
                SiraSearchField(
                  hint: 'Casque, feu rouge, plaque…',
                  readOnly: true,
                  onTap: () {
                    ref.read(rechercheFocusProvider.notifier).demander();
                    context.go(Routes.recherche);
                  },
                ),
                const SizedBox(height: 18),
                Semantics(
                  header: true,
                  child: const Text(
                    'Choisissez votre véhicule',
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
                const SizedBox(height: 14),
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
                mainAxisExtent: 124,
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
      SiraSymbole(width: 66),
      SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sira',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                height: 1.15,
              ),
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
    child: SiraCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
      child: Column(
        children: [
          // L'image prend la place restante : si l'utilisateur agrandit les
          // textes, elle rétrécit au lieu de déborder.
          Expanded(child: Illustration(vehicule.illustration)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  vehicule.labelCourt,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$nombre cas',
                style: const TextStyle(fontSize: 13, color: SiraColors.gris),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
