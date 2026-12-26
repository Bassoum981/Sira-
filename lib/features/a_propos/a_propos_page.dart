import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme.dart';
import '../../data/bareme_provider.dart';
import '../../widgets/common.dart';

/// Adresse de signalement, injectée au build :
/// `flutter run --dart-define=SIRA_CONTACT_EMAIL=contact@exemple.ml`
const _contactEmail = String.fromEnvironment('SIRA_CONTACT_EMAIL');

/// Écran 6 · À propos : sources officielles et avertissement.
class AProposPage extends ConsumerWidget {
  const AProposPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bareme = ref.watch(baremeProvider);
    final d = bareme.meta.transcritLe;
    final date =
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
        children: [
          Semantics(
            header: true,
            child: const Text(
              'À propos',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const SiraCard(
            child: Row(
              children: [
                SiraSymbole(width: 84),
                SizedBox(width: 16),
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
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        "Connaître le montant officiel d'une amende routière avant de payer.",
                        style: TextStyle(
                          fontSize: 14,
                          color: SiraColors.gris,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SectionLabel('Sources officielles'),
          const SizedBox(height: 10),
          SiraCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _Source(
                  icone: Icons.description_outlined,
                  titre: bareme.meta.decret,
                  texte: "Conditions d'usage des voies ouvertes à la circulation publique. JO du 29 septembre 2023.",
                ),
                const Divider(height: 1, color: SiraColors.bordure),
                _Source(
                  icone: Icons.description_outlined,
                  titre: 'Arrêté interministériel',
                  texte:
                      'Montants des amendes forfaitaires en matière de circulation routière. '
                      '${bareme.meta.arreteReference}',
                ),
                const Divider(height: 1, color: SiraColors.bordure),
                _Source(
                  icone: Icons.money_off,
                  titre: PaiementBox.titre,
                  texte:
                      '${PaiementBox.moyens} Communiqué du ministère de la '
                      'Sécurité et de la Protection civile, 17 décembre 2026.',
                ),
                const Divider(height: 1, color: SiraColors.bordure),
                _Source(
                  icone: Icons.wifi_off,
                  titre: 'Données hors ligne',
                  texte:
                      '${bareme.infractions.length} infractions, ${bareme.vehicules.length} types de véhicules. '
                      'Mise à jour du $date.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const AvertissementBox(
            "Sira est un outil d'information indépendant. En cas de doute, "
            'seul le texte publié au Journal officiel fait foi.',
          ),
          if (_contactEmail.isNotEmpty) ...[
            const SizedBox(height: 16),
            SiraCard(
              onTap: () => _signaler(context),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.flag_outlined, color: SiraColors.encre),
                  SizedBox(width: 12),
                  Text(
                    'Signaler une erreur de montant',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _signaler(BuildContext context) async {
    final uri = Uri(
      scheme: 'mailto',
      path: _contactEmail,
      query: 'subject=${Uri.encodeComponent('Sira · erreur de montant')}',
    );
    final ok = await launchUrl(uri).catchError((_) => false);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Aucune application e-mail. Écrivez à $_contactEmail'),
        ),
      );
    }
  }
}

class _Source extends StatelessWidget {
  const _Source({
    required this.icone,
    required this.titre,
    required this.texte,
  });

  final IconData icone;
  final String titre;
  final String texte;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconeTuile(icone),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titre,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                texte,
                style: const TextStyle(
                  fontSize: 14,
                  color: SiraColors.gris,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
