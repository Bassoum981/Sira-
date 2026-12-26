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
          // Carte principale : rendu, libellé, classe et montant.
          SiraCard(
            radius: SiraRadius.grandeCarte,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CadreIllustration(
                  child: Illustration(
                    infraction.illustration,
                    semanticsLabel: infraction.libelle,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  infraction.libelle,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Contravention de ${reference.classeLabel} · Art. ${reference.numeroArticle}',
                  style: const TextStyle(fontSize: 14, color: SiraColors.gris),
                ),
                if (vehicule != null && sanction != null) ...[
                  const SizedBox(height: 14),
                  _BandeauMontant(vehicule: vehicule, sanction: sanction),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (vehicule == null)
            _ChoixVehicule(
              bareme: bareme,
              infraction: infraction,
              onChoisi: (v) => setState(() => _vehiculeId = v.id),
            )
          else if (AutresMontants.existe(infraction, vehicule))
            SiraCard(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Autres véhicules',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  AutresMontants(
                    bareme: bareme,
                    infraction: infraction,
                    vehicule: vehicule,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          const PaiementBox(),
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
        '${PaiementBox.titre}. ${PaiementBox.moyens}\n'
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

/// Bandeau vert : le montant applicable au véhicule choisi.
class _BandeauMontant extends StatelessWidget {
  const _BandeauMontant({required this.vehicule, required this.sanction});

  final Vehicule vehicule;
  final Sanction sanction;

  @override
  Widget build(BuildContext context) => Semantics(
    // Lu en toutes lettres : « Amende, Moto : Cinq mille francs CFA ».
    label:
        'Amende, ${vehicule.labelCourt} : ${montantEnLettres(sanction.montant)}',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: SiraColors.actionClair,
        borderRadius: BorderRadius.circular(SiraRadius.bouton),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Amende · ${vehicule.labelCourt}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: SiraColors.action,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Réduit le montant au lieu de déborder avec de très gros textes.
          Flexible(
            flex: 2,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    formatNombre(sanction.montant),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      color: SiraColors.action,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'FCFA',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: SiraColors.action,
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
