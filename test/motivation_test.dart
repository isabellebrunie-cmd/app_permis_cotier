import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permis_cotier/main.dart';
import 'package:permis_cotier/services/suivi.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<Suivi> ouvrir(WidgetTester tester, String progres) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    rootBundle.clear(); // chaque test relit le JSON
    SharedPreferences.setMockInitialValues({'progres': progres});
    final suivi = await Suivi.charger();
    await tester.pumpWidget(PermisCotierApp(suivi));
    await tester.pumpAndSettle();
    return suivi;
  }

  Future<void> toucher(WidgetTester tester, Finder cible) async {
    await tester.scrollUntilVisible(
      cible,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(cible);
    await tester.pumpAndSettle();
  }

  testWidgets('la révision ne pose que les questions ratées', (tester) async {
    final suivi = await ouvrir(
      tester,
      '{"aRevoir":["bal-01","bal-02"],"meilleurScore":8}',
    );
    await toucher(tester, find.text('Revoir mes erreurs (2)'));
    for (var i = 1; i <= 2; i++) {
      expect(find.text('Question $i/2'), findsOneWidget);
      await toucher(tester, find.byType(ListTile).first);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('/2'), findsOneWidget);
    expect(suivi.progres.meilleurScore, 8);
    // Les réponses données sont bien enregistrées sur le téléphone.
    expect((await Suivi.charger()).progres.toJson(), suivi.progres.toJson());
    expect(suivi.progres.jours.length, 1);
  });

  testWidgets('une partie de jeu dure 60 secondes', (tester) async {
    final suivi = await ouvrir(tester, '{"recordJeu":1}');
    await toucher(tester, find.text('Jouer à Balises chrono'));
    await tester.tap(find.text('Commencer'));
    await tester.pump();
    expect(find.text('60 s'), findsOneWidget);
    await tester.tap(find.byType(ListTile).first);
    await tester.pump(const Duration(seconds: 59));
    expect(find.text('1 s'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Rejouer'), findsOneWidget);
    expect(suivi.progres.jours.length, 1);
  });

  testWidgets('quitter le jeu en cours ne provoque pas d\'erreur', (
    tester,
  ) async {
    await ouvrir(tester, '{}');
    await toucher(tester, find.text('Jouer à Balises chrono'));
    await tester.tap(find.text('Commencer'));
    await tester.pump();
    await tester.tap(find.byType(ListTile).first);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Permis côtier'), findsOneWidget);
  });
}
