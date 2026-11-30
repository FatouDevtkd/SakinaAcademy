import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_ac/screens/home_screen.dart';
import 'package:sakina_ac/screens/tafsir_screen.dart';
import 'package:sakina_ac/screens/tafsir_surahs.dart';

void main() {
  test('Tafsir has all 114 surahs in Quran order', () {
    expect(tafsirSurahs, hasLength(114));
    expect(tafsirSurahs.first.$1, 'Al-Fatihah');
    expect(tafsirSurahs[1].$1, 'Al-Baqarah');
    expect(tafsirSurahs.last.$1, 'An-Nas');
    expect(tafsirSurahs.map((surah) => surah.$2).toSet(), hasLength(114));
  });

  testWidgets('Sakina Bayan opens directly below the original Tafsir',
      (tester) async {
    final subjects = HomeScreen.subjects;
    final original = subjects
        .indexWhere((subject) => subject.title == TafsirScreen.tafsirTitle);
    expect(original, isNonNegative);
    final bayan = subjects[original + 1];
    expect(bayan.title, TafsirScreen.sakinaBayanTitle);
    await tester.pumpWidget(MaterialApp(home: Builder(builder: bayan.builder)));
    expect(find.text(TafsirScreen.sakinaBayanTitle), findsOneWidget);
  });

  testWidgets('Searching a surah opens its own episode screen', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TafsirScreen()));
    await tester.enterText(find.byType(TextField), '114');
    await tester.pump();

    expect(find.text('An-Nas'), findsOneWidget);
    expect(find.text('Al-Fatihah'), findsNothing);

    await tester.tap(find.text('An-Nas'));
    await tester.pumpAndSettle();
    expect(find.text('114. An-Nas'), findsOneWidget);
  });
}
