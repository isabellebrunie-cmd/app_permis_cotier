import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permis_cotier/main.dart';
import 'package:permis_cotier/services/suivi.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('leçon puis quiz jusqu\'au score', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(PermisCotierApp(await Suivi.charger()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lire la leçon'));
    await tester.pumpAndSettle();
    while (find.text('Suivant').evaluate().isNotEmpty) {
      await tester.tap(find.text('Suivant'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Passer au quiz'));
    await tester.pumpAndSettle();

    for (var i = 1; i <= 10; i++) {
      expect(find.text('Question $i/10'), findsOneWidget);
      await tester.tap(find.byType(ListTile).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('/10'), findsOneWidget);
    await tester.tap(find.text('Recommencer'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1/10'), findsOneWidget);
  });
}
