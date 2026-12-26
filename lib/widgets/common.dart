import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// Logo carré sur fond blanc arrondi (démarrage, mode Contrôle).
class SiraLogo extends StatelessWidget {
  const SiraLogo({super.key, this.size = 48});
  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/brand/logo-sira.svg',
    width: size,
    height: size,
    semanticsLabel: 'Logo Sira',
  );
}

/// Symbole seul, sans fond : la route en S, l'arc tricolore et la loupe.
class SiraSymbole extends StatelessWidget {
  const SiraSymbole({super.key, this.width = 66});
  final double width;

  /// Proportions du fichier SVG (720 × 507).
  static const _ratio = 720 / 507;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/brand/symbole-sira.svg',
    width: width,
    height: width / _ratio,
    semanticsLabel: 'Logo Sira',
  );
}

/// Rendu d'un véhicule ou d'une infraction (assets/rendus, WebP transparent 4:3).
///
/// L'image est toujours affichée en entier : c'est le parent qui fixe la taille
/// et, si besoin, la couleur de fond (voir [CadreIllustration]).
class Illustration extends StatelessWidget {
  const Illustration(this.fichier, {super.key, this.semanticsLabel});

  final String fichier;

  /// Sans libellé, l'image est décorative et ignorée par les lecteurs d'écran.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/rendus/$fichier',
    fit: BoxFit.contain,
    // Les rendus sont affichés bien plus petits que leur taille réelle.
    filterQuality: FilterQuality.medium,
    semanticLabel: semanticsLabel,
    excludeFromSemantics: semanticsLabel == null,
    // Une image manquante ne doit jamais masquer le montant.
    errorBuilder: (_, _, _) => const SizedBox.expand(),
  );
}

/// Cadre gris clair qui met en valeur un ou plusieurs rendus.
class CadreIllustration extends StatelessWidget {
  const CadreIllustration({super.key, required this.child, this.height = 156});

  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: SiraColors.fond,
      borderRadius: BorderRadius.circular(SiraRadius.bouton),
    ),
    child: child,
  );
}

/// Icône verte dans un carré arrondi vert clair.
class IconeTuile extends StatelessWidget {
  const IconeTuile(this.icone, {super.key});
  final IconData icone;

  @override
  Widget build(BuildContext context) => Container(
    width: 42,
    height: 42,
    decoration: BoxDecoration(
      color: SiraColors.actionClair,
      borderRadius: BorderRadius.circular(SiraRadius.vignette),
    ),
    child: Icon(icone, color: SiraColors.action, size: 22),
  );
}

/// Rappel de la règle de paiement : espèces interdites, voie numérique seule.
///
/// Source : communiqué du ministère de la Sécurité et de la Protection civile
/// du 17 décembre 2026 (Orange Money, Moov Money ou TrésorPay).
class PaiementBox extends StatelessWidget {
  const PaiementBox({super.key});

  static const titre = 'Paiement en espèces interdit';
  static const moyens = 'Payez par TrésorPay, Orange Money ou Moov Money.';

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: SiraColors.interditFond,
        borderRadius: BorderRadius.circular(SiraRadius.carte),
        border: Border.all(color: SiraColors.interditBordure),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: SiraColors.surface,
              borderRadius: BorderRadius.circular(SiraRadius.vignette),
            ),
            child: const Icon(
              Icons.money_off,
              color: SiraColors.interditTexte,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titre,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: SiraColors.interditTexte,
                  ),
                ),
                SizedBox(height: 2),
                Text(moyens, style: TextStyle(fontSize: 14, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Carte blanche à bordure fine et ombre légère, éventuellement cliquable.
class SiraCard extends StatelessWidget {
  const SiraCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.radius = SiraRadius.carte,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: const BorderSide(color: SiraColors.bordure),
    );
    return Material(
      color: SiraColors.surface,
      elevation: 1,
      shadowColor: SiraColors.ombre,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Titre de section en petites capitales grises.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.texte, {super.key});
  final String texte;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      texte.toUpperCase(),
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: SiraColors.gris,
      ),
    ),
  );
}

/// Champ de recherche arrondi. En mode [readOnly], sert de bouton vers la recherche.
class SiraSearchField extends StatelessWidget {
  const SiraSearchField({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.autofocus = false,
    this.focusNode,
  });

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool readOnly;
  final bool autofocus;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(SiraRadius.champ),
      borderSide: const BorderSide(color: SiraColors.bordure),
    );
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onTap: onTap,
      readOnly: readOnly,
      autofocus: autofocus,
      textInputAction: TextInputAction.search,
      style: const TextStyle(fontSize: 16, color: SiraColors.encre),
      decoration: InputDecoration(
        hintText: hint,
        hintMaxLines: 1,
        hintStyle: const TextStyle(fontSize: 16, color: SiraColors.gris),
        filled: true,
        fillColor: SiraColors.surface,
        prefixIcon: const Padding(
          padding: EdgeInsets.only(left: 16, right: 10),
          child: Icon(Icons.search, color: SiraColors.gris, size: 24),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 50),
        suffixIcon: controller == null
            ? null
            : ListenableBuilder(
                listenable: controller!,
                builder: (context, _) => controller!.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        tooltip: 'Effacer',
                        icon: const Icon(Icons.close, color: SiraColors.gris),
                        onPressed: () {
                          controller!.clear();
                          onChanged?.call('');
                        },
                      ),
              ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: SiraColors.action, width: 1.5),
        ),
      ),
    );
  }
}

/// Puce de filtre / suggestion.
class SiraChip extends StatelessWidget {
  const SiraChip({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected ? SiraColors.action : SiraColors.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? SiraColors.action : SiraColors.bordure,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : SiraColors.encre,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Ligne « libellé ……… montant » séparée par un filet, avec un rendu facultatif.
class LigneMontant extends StatelessWidget {
  const LigneMontant({
    super.key,
    required this.libelle,
    required this.montant,
    this.illustration,
    this.filet = true,
  });

  final String libelle;
  final String montant;

  /// Fichier du rendu affiché à gauche du libellé.
  final String? illustration;

  /// Filet de séparation au-dessus de la ligne.
  final bool filet;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: filet
          ? const Border(top: BorderSide(color: SiraColors.bordure))
          : null,
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: illustration == null ? 10 : 5),
      child: Row(
        children: [
          if (illustration != null) ...[
            SizedBox(width: 56, height: 36, child: Illustration(illustration!)),
            const SizedBox(width: 12),
          ],
          Expanded(child: Text(libelle, style: const TextStyle(fontSize: 14))),
          const SizedBox(width: 12),
          Text(
            montant,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Bandeau d'avertissement pour les lignes à vérifier.
class AvertissementBox extends StatelessWidget {
  const AvertissementBox(this.texte, {super.key});
  final String texte;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: SiraColors.avertissementFond,
      borderRadius: BorderRadius.circular(SiraRadius.carte),
      border: Border.all(color: SiraColors.avertissementBordure),
    ),
    child: Text(texte, style: const TextStyle(fontSize: 14, height: 1.45)),
  );
}
