import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_ac/screens/al_akhdari_screen.dart';
import 'package:sakina_ac/screens/admin_screen.dart';
import 'package:sakina_ac/screens/fiqh_maliki_screen.dart';
import 'package:sakina_ac/screens/histoires_prophetes_screen.dart';
import 'package:sakina_ac/screens/langue_arabe_screen.dart';
import 'package:sakina_ac/screens/sirah_nabawiyyah_screen.dart';
import 'package:sakina_ac/screens/tafsir_screen.dart';
import 'package:sakina_ac/screens/theologie_aqida_screen.dart';
import 'package:sakina_ac/screens/ulum_hadith_screen.dart';

void main() {
  testWidgets('Al Akhdari screen lists all 13 audio lessons',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AlAkhdariScreen()),
    );

    expect(AlAkhdariScreen.episodes, hasLength(13));
    expect(find.text('Oustaz Balxami'), findsOneWidget);
    expect(find.text('Écouter la présentation'), findsOneWidget);
    final assets = await tester.runAsync(
      () => AssetManifest.loadFromAssetBundle(rootBundle),
    );
    expect(
      assets?.listAssets(),
      containsAll([
        'assets/images/al-akhdari-professeur.jpg',
        'assets/audios_clean/al-akhdari-professeur.m4a',
      ]),
    );
    expect(find.byType(ListTile), findsAtLeastNWidgets(1));
    expect(find.text('Épisode 1 : Introduction à Al Akhdari'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Épisode 13 : Synthèse et révision'),
      500,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Épisode 13 : Synthèse et révision'), findsOneWidget);
  });

  testWidgets('Admin dashboard shows its available management sections',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AdminDashboard())),
    );

    expect(find.text('Administratrices autorisées'), findsOneWidget);
    expect(find.text('Déposer et publier des cours'), findsOneWidget);
    expect(find.text('Créer des questionnaires'), findsOneWidget);
  });

  testWidgets('Unconfigured teacher introductions appear before lessons',
      (WidgetTester tester) async {
    const disciplines = <Widget>[
      TheologieAqidaScreen(),
      HistoireProphetesScreen(),
      SirahNabawiyyahScreen(),
      TafsirScreen(),
      FiqhMalikiScreen(),
      UlumHadithScreen(),
      LangueArabeScreen(),
    ];

    for (final discipline in disciplines) {
      await tester.pumpWidget(MaterialApp(home: discipline));
      await tester.pumpAndSettle();

      final heading = find.text('Présentation du professeur');
      expect(heading, findsOneWidget);
      expect(find.text('Présentation à venir'), findsOneWidget);
      expect(find.text('Écouter la présentation'), findsNothing);
      expect(
        tester.getBottomLeft(heading).dy,
        lessThan(tester.getTopLeft(find.byType(ListTile).first).dy),
      );
    }
  });
}
