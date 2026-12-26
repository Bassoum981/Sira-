import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/theme.dart';
import 'data/bareme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final bareme = await chargerBareme();
    runApp(
      ProviderScope(
        overrides: [baremeProvider.overrideWithValue(bareme)],
        child: const SiraApp(),
      ),
    );
  } catch (e, st) {
    FlutterError.reportError(FlutterErrorDetails(exception: e, stack: st));
    runApp(const _ErreurChargementApp());
  }
}

/// Affiché si le barème embarqué est illisible (build corrompu).
class _ErreurChargementApp extends StatelessWidget {
  const _ErreurChargementApp();

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildSiraTheme(),
    home: const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            "Impossible de lire le barème des amendes.\nRéinstallez l'application.",
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
}
