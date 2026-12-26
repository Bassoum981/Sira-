import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import 'router.dart';

class SiraApp extends StatefulWidget {
  const SiraApp({super.key, this.initialLocation = Routes.demarrage});

  final String initialLocation;

  @override
  State<SiraApp> createState() => _SiraAppState();
}

class _SiraAppState extends State<SiraApp> {
  late final GoRouter _router = buildRouter(
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Sira',
    debugShowCheckedModeBanner: false,
    theme: buildSiraTheme(),
    locale: const Locale('fr'),
    supportedLocales: const [Locale('fr')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    routerConfig: _router,
  );
}
