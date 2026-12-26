import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/router.dart';
import '../../app/shell.dart';
import '../../core/montant.dart';
import '../../core/theme.dart';
import '../../data/bareme_provider.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';
import '../../widgets/tableau_montants.dart';

/// Écran 3 · Fiche d'une infraction. Sans véhicule (venant de la recherche),
/// l'utilisateur choisit le sien pour obtenir le montant applicable.
class FichePage extends ConsumerStatefulWidget {
  const FichePage({super.key, required this.infractionId, this.vehiculeId});

  final String infractionId;
  final String? vehiculeId;

  @override
  ConsumerState<FichePage> createState() => _FichePageState();
}

class _FichePageState extends ConsumerState<FichePage> {
  late String? _vehiculeId = widget.vehiculeId;

  @override
  Widget build(BuildContext context) {
    final bareme = ref.watch(baremeProvider);
    final infraction = bareme.infraction(widget.infractionId);
    if (infraction == null) return const IntrouvablePage();

    final candidat = _vehiculeId == null ? null : bareme.vehicule(_vehiculeId!);
    final vehicule = candidat != null && infraction.concerne(candidat)
        ? candidat
        : null;
    final sanction = vehicule == null
        ? null
        : infraction.sanctionPour(vehicule);
    final theme = bareme.themeLabel(infraction.theme);
    final reference = sanction ?? infraction.sanctions.first;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Retour',
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.accueil),
        ),
        centerTitle: true,
        title: Text(
          vehicule == null ? theme : '${vehicule.labelCourt} · $theme',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: SiraColors.gris,
          ),
        ),
        actions: [
          if (vehicule != null && sanction != null)
            IconButton(
              tooltip: 'Partager',
              icon: const Icon(Icons.ios_share),
              onPressed: () =>
                  _partager(context, infraction, vehicule, sanction),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(SiraRadius.carte),
                border: Border.all(color: SiraColors.bordure),
              ),
              child: Illustration(
                infraction.illustration,
                radius: SiraRadius.carte,
                semanticsLabel: infraction.libelle,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            infraction.libelle,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: SiraColors.actionClair,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Contravention de ${reference.classeLabel} · Art. ${reference.numeroArticle}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: SiraColors.action,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (vehicule != null && sanction != null)
            _CarteMontant(
              bareme: bareme,
              infraction: infraction,
              vehicule: vehicule,
              sanction: sanction,
            )
          else
            _ChoixVehicule(
              bareme: bareme,
              infraction: infraction,
              onChoisi: (v) => setState(() => _vehiculeId = v.id),
            ),
          const SizedBox(height: 16),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 18,
                color: SiraColors.gris,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Si vous payez sur place, demandez un reçu à l'agent.",
                  style: TextStyle(
                    fontSize: 14,
                    color: SiraColors.gris,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          if (infraction.aVerifier != null || vehicule?.aVerifier != null) ...[
            const SizedBox(height: 16),
            AvertissementBox(
              'À vérifier : ${[infraction.aVerifier, vehicule?.aVerifier].nonNulls.join(' ')}',
            ),
          ],
        ],
      ),
      bottomNavigationBar: vehicule == null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(18, 8, 18, 12),
              child: FilledButton.icon(
                icon: const Icon(Icons.fullscreen),
                label: const Text("Montrer à l'agent"),
                onPressed: () =>
                    context.push(Routes.controle(infraction.id, vehicule.id)),
              ),
            ),
    );
  }

  Future<void> _partager(
    BuildContext context,
    Infraction infraction,
    Vehicule vehicule,
    Sanction sanction,
  ) async {
    final texte =
        '${infraction.libelle} (${vehicule.labelCourt}) : ${formatMontant(sanction.montant)}.\n'
        'Art. ${sanction.numeroArticle}, contravention de ${sanction.classeLabel}.\n'
        'Barème des amendes forfaitaires, Mali · via Sira';
    final box = context.findRenderObject() as RenderBox?;
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: texte,
          subject: infraction.libelle,
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Partage indisponible sur cet appareil.')),
      );
    }
  }
}

class _CarteMontant extends StatelessWidget {
  const _CarteMontant({
    required this.bareme,
    required this.infraction,
    required this.vehicule,
    required this.sanction,
  });

  final Bareme bareme;
  final Infraction infraction;
  final Vehicule vehicule;
  final Sanction sanction;

  @override
  Widget build(BuildContext context) => SiraCard(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Amende forfaitaire · ${vehicule.labelCourt}',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: SiraColors.gris,
          ),
        ),
        const SizedBox(height: 2),
        Semantics(
          label: montantEnLettres(sanction.montant),
          excludeSemantics: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                formatNombre(sanction.montant),
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'FCFA',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        AutresMontants(
          bareme: bareme,
          infraction: infraction,
          vehicule: vehicule,
        ),
      ],
    ),
  );
}

class _ChoixVehicule extends StatelessWidget {
  const _ChoixVehicule({
    required this.bareme,
    required this.infraction,
    required this.onChoisi,
  });

  final Bareme bareme;
  final Infraction infraction;
  final ValueChanged<Vehicule> onChoisi;

  @override
  Widget build(BuildContext context) {
    final vehicules = bareme.vehicules.where(infraction.concerne).toList();
    return SiraCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Le montant dépend du véhicule',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: SiraColors.gris,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final v in vehicules)
                SiraChip(label: v.labelCourt, onTap: () => onChoisi(v)),
            ],
          ),
          const SizedBox(height: 12),
          TableauMontants(bareme: bareme, infraction: infraction),
        ],
      ),
    );
  }
}
