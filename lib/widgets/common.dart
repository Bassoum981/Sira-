import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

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

/// Illustration SVG d'un véhicule ou d'une infraction (assets/illustrations).
class Illustration extends StatelessWidget {
  const Illustration(
    this.fichier, {
    super.key,
    this.fit = BoxFit.cover,
    this.radius = SiraRadius.vignette,
    this.semanticsLabel,
  });

  final String fichier;
  final BoxFit fit;
  final double radius;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: ColoredBox(
      color: SiraColors.illustrationFond,
      child: SvgPicture.asset(
        'assets/illustrations/$fichier',
        fit: fit,
        semanticsLabel: semanticsLabel,
        excludeFromSemantics: semanticsLabel == null,
        placeholderBuilder: (_) => const SizedBox.expand(),
      ),
    ),
  );
}

/// Carte blanche à bordure fine, éventuellement cliquable.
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

/// Ligne « libellé ……… montant » séparée par un filet.
class LigneMontant extends StatelessWidget {
  const LigneMontant({super.key, required this.libelle, required this.montant});
  final String libelle;
  final String montant;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: SiraColors.bordure)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
