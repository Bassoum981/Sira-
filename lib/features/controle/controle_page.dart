import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/shell.dart';
import '../../core/montant.dart';
import '../../core/theme.dart';
import '../../data/bareme_provider.dart';

/// Écran 4 · Mode Contrôle : montant en très grand, à montrer à l'agent.
class ControlePage extends ConsumerStatefulWidget {
  const ControlePage({
    super.key,
    required this.infractionId,
    required this.vehiculeId,
  });

  final String infractionId;
  final String vehiculeId;

  @override
  ConsumerState<ControlePage> createState() => _ControlePageState();
}

class _ControlePageState extends ConsumerState<ControlePage> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bareme = ref.watch(baremeProvider);
    final infraction = bareme.infraction(widget.infractionId);
    final vehicule = bareme.vehicule(widget.vehiculeId);
    final sanction = vehicule == null
        ? null
        : infraction?.sanctionPour(vehicule);
    if (infraction == null || vehicule == null || sanction == null) {
      return const IntrouvablePage();
    }
    final date = bareme.meta.transcritLe;
    final dateTexte =
        '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: SiraColors.surface,
        body: Column(
          children: [
            ColoredBox(
              color: SiraColors.action,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 12, 14, 12),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Montant selon le barème officiel',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Circulation routière · Mali',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Fermer le mode Contrôle',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.16),
                          fixedSize: const Size(44, 44),
                        ),
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => context.canPop()
                            ? context.pop()
                            : context.go(Routes.accueil),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(22, 26, 22, 0),
                      sliver: SliverList.list(
                        children: [
                          const Text(
                            'Infraction',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: SiraColors.gris,
                            ),
                          ),
                          Text(
                            infraction.libelle,
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Véhicule : ${vehicule.labelCourt} (catégorie ${vehicule.categories.join(', ')})',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Container(
                            padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: SiraColors.encre,
                                width: 2.5,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Montant de l'amende forfaitaire",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        formatNombre(sanction.montant),
                                        style: const TextStyle(
                                          fontSize: 76,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -2,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      const Text(
                                        'FCFA',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  montantEnLettres(sanction.montant),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: SiraColors.gris,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),
                          _Reference(
                            texte: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Article ${sanction.numeroArticle}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(
                                  text:
                                      ' du ${bareme.meta.decret} · contravention de ${sanction.classeLabel}',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          const _Reference(
                            texte: TextSpan(
                              text: "Annexe à l'arrêté interministériel fixant les montants des amendes forfaitaires",
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Mention ancrée en bas de l'écran, sous le contenu s'il déborde.
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(22, 32, 22, 20),
                          child: Text(
                            'Information indicative. Seul le texte officiel fait foi.\n'
                            'Données du $dateTexte · consultables sans internet',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              color: SiraColors.gris,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Reference extends StatelessWidget {
  const _Reference({required this.texte});
  final TextSpan texte;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.only(top: 2),
        child: Icon(
          Icons.description_outlined,
          size: 16,
          color: SiraColors.encre,
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text.rich(
          texte,
          style: const TextStyle(
            fontSize: 15,
            height: 1.45,
            color: SiraColors.encre,
          ),
        ),
      ),
    ],
  );
}
