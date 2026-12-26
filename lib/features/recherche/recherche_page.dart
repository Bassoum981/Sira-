import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/theme.dart';
import '../../data/bareme_provider.dart';
import '../../data/models.dart';
import '../../data/recherche.dart';
import '../../widgets/common.dart';
import '../../widgets/infraction_tile.dart';
import '../../widgets/tableau_montants.dart';
import 'recherche_state.dart';

const _suggestions = [
  'Casque',
  'Feu rouge',
  'Ceinture',
  'Plaque',
  'Excès de vitesse',
  'Carte grise',
];

/// Écran 5 · Recherche sur tous les véhicules.
class RecherchePage extends ConsumerStatefulWidget {
  const RecherchePage({super.key});

  @override
  ConsumerState<RecherchePage> createState() => _RecherchePageState();
}

class _RecherchePageState extends ConsumerState<RecherchePage> {
  late final _controller = TextEditingController(
    text: ref.read(rechercheQueryProvider),
  );
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _definir(String valeur) {
    _controller.value = TextEditingValue(
      text: valeur,
      selection: TextSelection.collapsed(offset: valeur.length),
    );
    ref.read(rechercheQueryProvider.notifier).definir(valeur);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(rechercheFocusProvider, (_, _) => _focus.requestFocus());
    final bareme = ref.watch(baremeProvider);
    final requete = ref.watch(rechercheQueryProvider);
    final resultats = rechercher(bareme, requete);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          Semantics(
            header: true,
            child: const Text(
              'Rechercher',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
              ),
            ),
          ),
          const SizedBox(height: 14),
          SiraSearchField(
            hint: 'Casque, feu rouge, plaque…',
            controller: _controller,
            focusNode: _focus,
            // Premier affichage déclenché par la barre de l'accueil.
            autofocus: ref.read(rechercheFocusProvider) > 0,
            onChanged: ref.read(rechercheQueryProvider.notifier).definir,
          ),
          if (requete.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              '${resultats.length} infraction${resultats.length > 1 ? 's' : ''} trouvée${resultats.length > 1 ? 's' : ''} · tous véhicules',
              style: const TextStyle(fontSize: 13, color: SiraColors.gris),
            ),
            const SizedBox(height: 12),
            ..._resultats(context, bareme, resultats),
          ],
          const SizedBox(height: 24),
          const SectionLabel('Recherches fréquentes'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in _suggestions)
                SiraChip(label: s, onTap: () => _definir(s)),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _resultats(
    BuildContext context,
    Bareme bareme,
    List<Infraction> resultats,
  ) {
    void ouvrir(Infraction i) => context.push(Routes.fiche(i.id));

    // Un résultat unique est détaillé en grand ; au-delà, liste compacte.
    if (resultats.length == 1) {
      return [
        _CarteResultat(
          bareme: bareme,
          infraction: resultats.first,
          onTap: () => ouvrir(resultats.first),
        ),
      ];
    }
    return [
      for (final i in resultats)
        Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: InfractionTile(
            infraction: i,
            sanction: i.sanctions.reduce(
              (a, b) => a.montant <= b.montant ? a : b,
            ),
            aPartirDe: i.montantVariable,
            onTap: () => ouvrir(i),
          ),
        ),
    ];
  }
}

class _CarteResultat extends StatelessWidget {
  const _CarteResultat({
    required this.bareme,
    required this.infraction,
    required this.onTap,
  });

  final Bareme bareme;
  final Infraction infraction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final articles = infraction.sanctions
        .map((s) => s.numeroArticle)
        .toSet()
        .join(', ');
    return SiraCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: CadreIllustration(
              child: Illustration(infraction.illustration),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        infraction.libelle,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: SiraColors.gris),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Art. $articles'
                  '${infraction.montantVariable ? ' · le montant change selon le véhicule' : ''}',
                  style: const TextStyle(fontSize: 13, color: SiraColors.gris),
                ),
                const SizedBox(height: 8),
                TableauMontants(bareme: bareme, infraction: infraction),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
