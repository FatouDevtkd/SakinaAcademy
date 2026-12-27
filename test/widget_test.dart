import 'package:shared_preferences/shared_preferences.dart';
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
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Al Akhdari screen lists all 13 audio lessons',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AlAkhdariScreen()),
    );

    await tester.pumpAndSettle();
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

  testWidgets('Al Akhdari unlocks the next episode after reading alone',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'episode-progress.guest.al_akhdari.assets/audios_clean/Al akhdari Intro.m4a':
          1,
    });
    await tester.pumpWidget(const MaterialApp(home: AlAkhdariScreen()));
    await tester.pumpAndSettle();

    final nextEpisode = find.widgetWithText(
        ListTile, 'Épisode 2 : Les actes de purification (I)');
    expect(tester.widget<ListTile>(nextEpisode).onTap, isNotNull);

    await tester.tap(find.text('Faire le quiz').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('La purification et la prière'));
    await tester.pump();
    await tester.tap(find.text('Voir mon résultat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminer le quiz'));
    await tester.pumpAndSettle();

    expect(tester.widget<ListTile>(nextEpisode).onTap, isNotNull);
    final preferences = await SharedPreferences.getInstance();
    expect(
        preferences.getInt(
            'episode-progress.guest.al_akhdari.assets/audios_clean/Al akhdari Intro.m4a'),
        2);
  });

  testWidgets(
      'Aqida includes the teacher presentation and audio for the three episodes',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: TheologieAqidaScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Ustaz Tafsîr Khayar Diop'), findsOneWidget);
    expect(find.text('Écouter la présentation'), findsOneWidget);
    final assets = await tester.runAsync(
      () => AssetManifest.loadFromAssetBundle(rootBundle),
    );
    expect(
        assets?.listAssets(),
        containsAll([
          'assets/images/aqida-khayar-diop.jpg',
          'assets/audios_clean/aqida-presentation-khayar-diop.m4a',
          'assets/audios_clean/aqida-episode-01.m4a',
          'assets/audios_clean/aqida-episode-02.m4a',
          'assets/audios_clean/aqida-episode-03.m4a',
          'assets/audios_clean/aqida-synthese.m4a',
        ]));
    expect(TheologieAqidaScreen.episodes.map((episode) => episode['type']),
        everyElement('audio'));

    await tester.tap(find.text('Lire le texte'));
    await tester.pumpAndSettle();
    expect(find.textContaining('L’Aqida (العقيدة)'), findsOneWidget);
    expect(find.text('Valider la lecture complète'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    final nextLesson =
        find.widgetWithText(ListTile, 'Épisode 2 : Tawhid et Shirk (partie 1)');
    expect(tester.widget<ListTile>(nextLesson).onTap, isNull);
  });

  testWidgets('Aqida opens its final summary after three validated episodes',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const title = 'Épisode 4 : Synthèse d’Aqida';
    final summary = find.widgetWithText(ListTile, title);

    await tester.pumpWidget(const MaterialApp(home: TheologieAqidaScreen()));
    await tester.pumpAndSettle();
    expect(tester.widget<ListTile>(summary).onTap, isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    SharedPreferences.setMockInitialValues({
      for (final episode in TheologieAqidaScreen.episodes)
        'episode-progress.guest.theologie_aqida.${episode['id']}': 2,
    });
    await tester.pumpWidget(const MaterialApp(home: TheologieAqidaScreen()));
    await tester.pumpAndSettle();

    expect(tester.widget<ListTile>(summary).onTap, isNotNull);
    final summaryText = find.descendant(
      of: find.ancestor(of: summary, matching: find.byType(Card)),
      matching: find.text('Lire le texte'),
    );
    await tester.ensureVisible(summaryText);
    await tester.tap(summaryText);
    await tester.pumpAndSettle();
    expect(find.textContaining('Les six fondements de la foi'), findsOneWidget);
    expect(find.text('Valider la lecture compl?te'), findsNothing);
  });

  testWidgets('The Arabic summary follows the episode progression',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const title = 'Épisode 31 : Synthèse du cours';
    final summary = find.widgetWithText(ListTile, title);

    await tester.pumpWidget(const MaterialApp(home: LangueArabeScreen()));
    await tester.pumpAndSettle();
    expect(LangueArabeScreen.episodes, hasLength(30));
    await tester.scrollUntilVisible(summary, 1100, maxScrolls: 60);
    expect(tester.widget<ListTile>(summary).onTap, isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    SharedPreferences.setMockInitialValues({
      for (final episode in LangueArabeScreen.episodes)
        'episode-progress.guest.langue_arabe.${episode['id']}': 2,
    });
    await tester.pumpWidget(const MaterialApp(home: LangueArabeScreen()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(summary, 1100, maxScrolls: 60);
    final quiz = find.ancestor(
      of: find.text('Faire le quiz'),
      matching: find.byWidgetPredicate((widget) => widget is OutlinedButton),
    );
    expect(tester.widget<OutlinedButton>(quiz).onPressed, isNull);
    await tester.tap(summary);
    await tester.pumpAndSettle();
    expect(find.textContaining('La fatha donne le son'), findsOneWidget);

    final validate = find.text('Valider la lecture complète');
    await tester.ensureVisible(validate);
    await tester.tap(validate);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(summary, 1100, maxScrolls: 60);
    expect(tester.widget<OutlinedButton>(quiz).onPressed, isNotNull);

    await tester.ensureVisible(quiz);
    await tester.tap(quiz);
    await tester.pumpAndSettle();
    expect(find.text('Quiz · $title'), findsOneWidget);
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
