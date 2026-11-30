import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_ac/screens/quiz_screen.dart';

void main() {
  testWidgets('Le quiz renvoie une validation après toutes les réponses',
      (tester) async {
    bool? completed;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              completed = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (_) => const QuizScreen(
                    title: 'Quiz',
                    questions: [
                      {
                        'prompt': 'Première question',
                        'options': ['A', 'B'],
                        'correctOption': 0,
                      },
                      {
                        'prompt': 'Deuxième question',
                        'options': ['C', 'D'],
                        'correctOption': 1,
                      },
                    ],
                  ),
                ),
              );
            },
            child: const Text('Ouvrir'),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
    final submit = find.widgetWithText(FilledButton, 'Voir mon résultat');
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);

    await tester.tap(find.text('B'));
    await tester.pump();
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);

    await tester.tap(find.text('D'));
    await tester.pump();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Résultat : 1 / 2'), findsOneWidget);
    expect(completed, isNull);

    await tester.tap(find.text('Terminer le quiz'));
    await tester.pumpAndSettle();
    expect(completed, isTrue);
  });
}
