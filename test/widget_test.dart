import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sira/app/app.dart';
import 'package:sira/app/router.dart';
import 'package:sira/data/bareme_provider.dart';

import 'bareme_test.dart' show chargerFixture;

Widget _app(String location) => ProviderScope(
  overrides: [baremeProvider.overrideWithValue(chargerFixture())],
  child: SiraApp(initialLocation: location),
);

/// Écran de téléphone 390×844 (taille des maquettes).
void _telephone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('démarrage puis accueil', (tester) async {
    _telephone(tester);
    await tester.pumpWidget(_app(Routes.demarrage));
    expect(find.text('Amendes routières du Mali'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Choisissez votre véhicule'), findsOneWidget);
    expect(find.text('32 cas'), findsOneWidget);
  });

  testWidgets('moto → liste → fiche casque → mode contrôle', (tester) async {
    _telephone(tester);
    await tester.pumpWidget(_app(Routes.accueil));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Moto, 32 infractions'));
    await tester.pumpAndSettle();
    expect(find.text('32 infractions · catégorie M'), findsOneWidget);
    expect(find.text('LES PLUS FRÉQUENTES'), findsOneWidget);

    await tester.tap(find.text('Conduite sans casque'));
    await tester.pumpAndSettle();
    expect(find.text('Moto · Sécurité'), findsOneWidget);
    expect(find.text('Contravention de 2e classe · Art. 28'), findsOneWidget);
    expect(find.text('Paiement en espèces interdit'), findsOneWidget);
    expect(find.textContaining('reçu'), findsNothing);

    await tester.tap(find.text("Montrer à l'agent"));
    await tester.pumpAndSettle();
    expect(find.text('Cinq mille francs CFA'), findsOneWidget);
    expect(find.text('Véhicule : Moto (catégorie M)'), findsOneWidget);
    expect(find.text('Paiement en espèces interdit'), findsOneWidget);
  });

  testWidgets('recherche « téléphone »', (tester) async {
    _telephone(tester);
    await tester.pumpWidget(_app(Routes.recherche));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'téléphone');
    await tester.pumpAndSettle();
    expect(find.text('1 infraction trouvée · tous véhicules'), findsOneWidget);
    expect(find.text('Usage du téléphone en conduisant'), findsOneWidget);
  });

  testWidgets('lien vers une infraction inconnue', (tester) async {
    _telephone(tester);
    await tester.pumpWidget(_app('/infraction/inexistante'));
    await tester.pumpAndSettle();
    expect(find.text('Page introuvable'), findsOneWidget);
  });
}
