import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import 'router.dart';

/// Barre de navigation à 3 onglets : Accueil, Rechercher, À propos.
class SiraShell extends StatelessWidget {
  const SiraShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: shell,
    bottomNavigationBar: DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: SiraColors.bordure)),
      ),
      child: NavigationBar(
        selectedIndex: shell.currentIndex,
        // Un second appui sur l'onglet actif revient à sa racine.
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Accueil',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Rechercher'),
          NavigationDestination(
            icon: Icon(Icons.info_outline),
            label: 'À propos',
          ),
        ],
      ),
    ),
  );
}

/// Lien invalide (infraction ou véhicule inconnu).
class IntrouvablePage extends StatelessWidget {
  const IntrouvablePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Page introuvable',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              "Cette infraction ou ce véhicule n'existe pas dans le barème.",
              textAlign: TextAlign.center,
              style: TextStyle(color: SiraColors.gris),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.go(Routes.accueil),
              child: const Text("Retour à l'accueil"),
            ),
          ],
        ),
      ),
    ),
  );
}
