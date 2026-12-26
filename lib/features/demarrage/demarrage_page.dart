import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';

/// Écran 0 · Démarrage. Le barème est déjà chargé dans `main()` :
/// l'écran ne sert qu'à afficher l'identité brièvement.
class DemarragePage extends StatefulWidget {
  const DemarragePage({
    super.key,
    this.duree = const Duration(milliseconds: 900),
  });

  final Duration duree;

  @override
  State<DemarragePage> createState() => _DemarragePageState();
}

class _DemarragePageState extends State<DemarragePage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duree, () {
      if (mounted) context.go(Routes.accueil);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Taille du logo de l'écran de lancement natif (720 px en 4x, cf. pubspec).
  static const _tailleLogo = 180.0;

  /// En dessous, les véhicules toucheraient le texte : on ne les affiche pas.
  static const _hauteurMinVehicules = 680.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: SiraColors.surface,
    // Pas de SafeArea autour du logo : il est centré sur l'écran entier, comme
    // l'écran natif, pour que la transition soit invisible.
    body: LayoutBuilder(
      builder: (context, box) => Stack(
        children: [
          const Center(child: SiraLogo(size: _tailleLogo)),
          Positioned(
            left: 24,
            right: 24,
            // Le symbole laisse environ 40 px vides sous lui dans son carré.
            top: box.maxHeight / 2 + _tailleLogo / 2 - 18,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 350),
              builder: (context, t, child) => Opacity(opacity: t, child: child),
              child: const Column(
                children: [
                  Text(
                    'Sira',
                    style: TextStyle(
                      fontSize: 46,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.4,
                      height: 1.1,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Amendes routières du Mali',
                    style: TextStyle(fontSize: 17, color: SiraColors.gris),
                  ),
                ],
              ),
            ),
          ),
          if (box.maxHeight >= _hauteurMinVehicules)
            const Positioned(
              left: 24,
              right: 24,
              bottom: 104,
              height: 72,
              child: Row(
                children: [
                  Expanded(child: Illustration('vehicule-moto.webp')),
                  SizedBox(width: 10),
                  Expanded(child: Illustration('vehicule-sotrama.webp')),
                  SizedBox(width: 10),
                  Expanded(child: Illustration('vehicule-tricycle.webp')),
                ],
              ),
            ),
          const Positioned(
            left: 24,
            right: 24,
            bottom: 0,
            child: SafeArea(
              top: false,
              minimum: EdgeInsets.only(bottom: 24),
              child: Text(
                'Barème officiel · fonctionne sans internet',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: SiraColors.action,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
