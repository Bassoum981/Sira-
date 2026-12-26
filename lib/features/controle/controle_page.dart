import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/shell.dart';
import '../../core/montant.dart';
import '../../core/theme.dart';
import '../../data/bareme_provider.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';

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
        backgroundColor: SiraColors.fond,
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
                      const SiraLogo(size: 40),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Montant à payer',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Selon le barème officiel · Mali',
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
                    SliverToBoxAdapter(
                      child: Stack(
                        children: [
                          // Le vert de l'en-tête se prolonge derrière la carte
                          // et défile avec elle.
                          const Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 190,
                            child: ColoredBox(color: SiraColors.action),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
                            child: _CarteMontant(
                              infraction: infraction,
                              vehicule: vehicule,
                              sanction: sanction,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                      sliver: SliverList.list(
                        children: [
                          SiraCard(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const IconeTuile(Icons.description_outlined),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Article ${sanction.numeroArticle} · ${sanction.classeLabel}',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        "${bareme.meta.decret} et annexe de l'arrêté sur les amendes forfaitaires",
                                        style: const TextStyle(
                                          fontSize: 14,
                                          height: 1.4,
                                          color: SiraColors.gris,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          const PaiementBox(),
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

/// Carte centrale : rendus, infraction et montant en très grand.
class _CarteMontant extends StatelessWidget {
  const _CarteMontant({
    required this.infraction,
    required this.vehicule,
    required this.sanction,
  });

  final Infraction infraction;
  final Vehicule vehicule;
  final Sanction sanction;

  @override
  Widget build(BuildContext context) => SiraCard(
    radius: SiraRadius.grandeCarte,
    padding: const EdgeInsets.all(18),
    child: Column(
      children: [
        CadreIllustration(
          height: 122,
          child: Row(
            children: [
              Expanded(child: Illustration(infraction.illustration)),
              const SizedBox(width: 12),
              Expanded(child: Illustration(vehicule.illustration)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          infraction.libelle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Véhicule : ${vehicule.labelCourt} (catégorie ${vehicule.categories.join(', ')})',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, color: SiraColors.gris),
        ),
        const SizedBox(height: 14),
        const Divider(height: 1, color: SiraColors.bordure),
        const SizedBox(height: 14),
        const Text(
          'Amende forfaitaire',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: SiraColors.gris,
          ),
        ),
        // Réduit le montant sur les petits écrans au lieu de le couper.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                formatNombre(sanction.montant),
                style: const TextStyle(
                  fontSize: 76,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -3,
                  height: 1.15,
                  color: SiraColors.action,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'FCFA',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: SiraColors.action,
                ),
              ),
            ],
          ),
        ),
        Text(
          montantEnLettres(sanction.montant),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}
