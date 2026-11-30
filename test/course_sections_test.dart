import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_ac/screens/al_akhdari_screen.dart';
import 'package:sakina_ac/screens/fiqh_maliki_screen.dart';
import 'package:sakina_ac/screens/histoires_prophetes_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('The prophets course opens the podcast series', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HistoireProphetesScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Podcast'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Sokhna Adama Mbacké Dabbo'), findsOneWidget);
    expect(find.textContaining('Mame Fatou NDoye PAYE'), findsOneWidget);
    expect(find.text('1. Introduction au podcast'), findsOneWidget);
    final finalEpisode = find.text('25. ‘Îsâ (Jésus)');
    await tester.scrollUntilVisible(finalEpisode, 400);
    expect(finalEpisode, findsOneWidget);
  });

  testWidgets('Fiqh Maliki opens the existing Al Akhdari course',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FiqhMalikiScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Al Akhdari'));
    await tester.pumpAndSettle();

    expect(find.byType(AlAkhdariScreen), findsOneWidget);
    expect(find.text('Oustaz Balxami'), findsOneWidget);
  });

  testWidgets('Fiqh Maliki opens the Muwatta space', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FiqhMalikiScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Muwatta de l’Imam Malick'));
    await tester.pumpAndSettle();

    expect(find.text('Oustaz Alioune'), findsOneWidget);
    expect(find.text('Les cours seront disponibles ici.'), findsOneWidget);
  });
}
