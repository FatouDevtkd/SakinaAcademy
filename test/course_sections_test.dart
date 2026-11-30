import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_ac/screens/al_akhdari_screen.dart';
import 'package:sakina_ac/screens/episode_questions.dart';
import 'package:sakina_ac/screens/fiqh_maliki_screen.dart';
import 'package:sakina_ac/screens/histoires_prophetes_screen.dart';
import 'package:sakina_ac/screens/sirah_nabawiyyah_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('The Sîrah has thirteen written episodes with matching quizzes', () {
    final episodes = SirahNabawiyyahScreen.episodes;
    expect(episodes, hasLength(13));
    expect(episodes.map((episode) => episode['id']).toSet(), hasLength(13));
    for (final (index, episode) in episodes.indexed) {
      expect(episode['type'], 'text');
      expect(episode['text'], isNotEmpty);
      final quiz = episodeQuestions('sirah_nabawiyyah', index);
      expect(quiz, isNotEmpty);
    }
  });

  testWidgets('The prophets page displays the entire podcast catalogue',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HistoireProphetesScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Podcast'), findsOneWidget);

    expect(find.textContaining('Sokhna Adama Mbacké Dabbo'), findsOneWidget);
    expect(find.textContaining('Mame Fatou NDoye PAYE'), findsOneWidget);
    final introduction = find.text('1. Introduction au podcast');
    await tester.scrollUntilVisible(introduction, 150);
    expect(introduction, findsOneWidget);
    final chouaib = find.text('13. Chouaib');
    await tester.scrollUntilVisible(chouaib, 300);
    expect(chouaib, findsOneWidget);
    final dhoulKifl = find.text('15. Dhoul-Kifl');
    await tester.scrollUntilVisible(dhoulKifl, 300);
    expect(dhoulKifl, findsOneWidget);
    final finalEpisode = find.text('25. Issa');
    await tester.scrollUntilVisible(finalEpisode, 400);
    expect(finalEpisode, findsOneWidget);
  });

  testWidgets('Fiqh Maliki opens the existing Al Akhdari course',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FiqhMalikiScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^Épisode')), findsNothing);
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
