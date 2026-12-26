import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Palette Sira (voir Sira/README.md). Le tricolore est réservé au logo.
abstract final class SiraColors {
  static const vertMali = Color(0xFF14B53A);
  static const or = Color(0xFFFCD116);
  static const rouge = Color(0xFFCE1126);

  static const action = Color(0xFF0B7D3B);
  static const actionClair = Color(0xFFE6F4EB);
  static const encre = Color(0xFF1D2129);
  static const gris = Color(0xFF5B6270);
  static const grisClair = Color(0xFF7E8792);
  static const fond = Color(0xFFF6F7FB);
  static const surface = Color(0xFFFFFFFF);
  static const bordure = Color(0xFFE4E7EF);

  /// Ombre très légère des cartes blanches.
  static const ombre = Color(0x331D2129);

  static const avertissementFond = Color(0xFFFDF5E3);
  static const avertissementBordure = Color(0xFFF6E7B0);

  /// Bandeau « Paiement en espèces interdit ».
  static const interditFond = Color(0xFFFDECEA);
  static const interditBordure = Color(0xFFF6CFCB);
  static const interditTexte = Color(0xFF9A1F18);
}

abstract final class SiraRadius {
  static const carte = 18.0;

  /// Grande carte de la fiche et du mode Contrôle.
  static const grandeCarte = 24.0;
  static const champ = 18.0;
  static const vignette = 12.0;
  static const bouton = 16.0;
}

ThemeData buildSiraTheme() {
  const scheme = ColorScheme.light(
    primary: SiraColors.action,
    onPrimary: Colors.white,
    secondary: SiraColors.action,
    surface: SiraColors.surface,
    onSurface: SiraColors.encre,
    onSurfaceVariant: SiraColors.gris,
    outline: SiraColors.bordure,
    outlineVariant: SiraColors.bordure,
    error: SiraColors.rouge,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: SiraColors.fond,
    splashFactory: InkRipple.splashFactory,
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: SiraColors.encre,
      displayColor: SiraColors.encre,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: SiraColors.fond,
      foregroundColor: SiraColors.encre,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: SiraColors.surface,
      indicatorColor: SiraColors.actionClair,
      surfaceTintColor: Colors.transparent,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: states.contains(WidgetState.selected)
              ? SiraColors.action
              : SiraColors.gris,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 24,
          color: states.contains(WidgetState.selected)
              ? SiraColors.action
              : SiraColors.gris,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: SiraColors.action,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(54),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SiraRadius.bouton),
        ),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
