import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_ac/screens/course_editor_screen.dart';

void main() {
  testWidgets('Course editor exposes a written course and a direct link',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: CourseEditorScreen()));

    expect(find.text('Texte du cours'), findsOneWidget);
    await tester.tap(find.text('Créer le brouillon'));
    await tester.pumpAndSettle();
    expect(find.text('Saisissez un titre.'), findsOneWidget);
    expect(find.text('Ajoutez le contenu du cours.'), findsOneWidget);

    await tester.tap(find.text('Cours écrit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lien audio, vidéo ou PDF').last);
    await tester.pumpAndSettle();
    final link = find.widgetWithText(TextFormField, 'Lien HTTPS direct');
    await tester.enterText(link, 'http://example.org/cours.mp4');
    await tester.tap(find.text('Créer le brouillon'));
    await tester.pumpAndSettle();
    expect(find.text('Saisissez un lien HTTPS direct vers le média.'),
        findsOneWidget);
  });
}
