import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/a_propos/a_propos_page.dart';
import '../features/accueil/accueil_page.dart';
import '../features/controle/controle_page.dart';
import '../features/demarrage/demarrage_page.dart';
import '../features/fiche/fiche_page.dart';
import '../features/liste/liste_page.dart';
import '../features/recherche/recherche_page.dart';
import 'shell.dart';

/// Chemins de l'app, centralisés pour éviter les chaînes en dur dans les écrans.
abstract final class Routes {
  static const demarrage = '/';
  static const accueil = '/accueil';
  static const recherche = '/recherche';
  static const aPropos = '/a-propos';

  static String liste(String vehiculeId) => '/accueil/vehicule/$vehiculeId';

  static String fiche(String infractionId, {String? vehiculeId}) => Uri(
    path: '/infraction/$infractionId',
    queryParameters: vehiculeId == null ? null : {'vehicule': vehiculeId},
  ).toString();

  static String controle(String infractionId, String vehiculeId) =>
      '/controle/$infractionId/$vehiculeId';
}

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

GoRouter buildRouter({String initialLocation = Routes.demarrage}) => GoRouter(
  navigatorKey: _rootKey,
  initialLocation: initialLocation,
  routes: [
    GoRoute(
      path: Routes.demarrage,
      builder: (context, state) => const DemarragePage(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => SiraShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.accueil,
              builder: (context, state) => const AccueilPage(),
              routes: [
                GoRoute(
                  path: 'vehicule/:vehicule',
                  builder: (context, state) =>
                      ListePage(vehiculeId: state.pathParameters['vehicule']!),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.recherche,
              builder: (context, state) => const RecherchePage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.aPropos,
              builder: (context, state) => const AProposPage(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      parentNavigatorKey: _rootKey,
      path: '/infraction/:infraction',
      builder: (context, state) => FichePage(
        infractionId: state.pathParameters['infraction']!,
        vehiculeId: state.uri.queryParameters['vehicule'],
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootKey,
      path: '/controle/:infraction/:vehicule',
      pageBuilder: (context, state) => MaterialPage(
        fullscreenDialog: true,
        child: ControlePage(
          infractionId: state.pathParameters['infraction']!,
          vehiculeId: state.pathParameters['vehicule']!,
        ),
      ),
    ),
  ],
  errorBuilder: (context, state) => const IntrouvablePage(),
);
