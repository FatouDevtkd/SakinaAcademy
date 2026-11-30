import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakina_ac/screens/quran_listening_screen.dart';

class _RecitationsBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    return const StandardMessageCodec().encodeMessage({
      for (final asset in [
        'assets/audios_clean/quran-hafs__Réciteur A__002.m4a',
        'assets/audios_clean/quran-hafs__Réciteur A__001.m4a',
        'assets/audios_clean/quran-warch__Réciteur B__001.m4a',
      ])
        asset: [
          {'asset': asset},
        ],
    })!;
  }
}

void main() {
  testWidgets('Each recitation tradition lists its own reciters and surahs',
      (tester) async {
    await tester.pumpWidget(DefaultAssetBundle(
      bundle: _RecitationsBundle(),
      child: const MaterialApp(home: QuranListeningScreen()),
    ));
    await tester.tap(find.text('Hafs'));
    await tester.pumpAndSettle();
    expect(find.text('Réciteur A'), findsOneWidget);
    expect(find.text('Mishary Rashid Alafasy'), findsOneWidget);
    expect(find.text('Abdel Basset Abdessamad'), findsNothing);
    expect(find.text('Réciteur B'), findsNothing);

    await tester.tap(find.text('Réciteur A'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Al-Fatihah')).dy,
      lessThan(tester.getTopLeft(find.text('Al-Baqarah')).dy),
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hafs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mishary Rashid Alafasy'));
    await tester.pumpAndSettle();
    expect(find.text('Le-Coran.com'), findsOneWidget);
    expect(find.text('Al-Fatihah'), findsOneWidget);
    expect(find.byIcon(Icons.play_circle_outline), findsWidgets);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Warch'));
    await tester.pumpAndSettle();
    expect(find.text('Réciteur B'), findsOneWidget);
    expect(find.text('Abdel Basset Abdessamad'), findsOneWidget);
    await tester.tap(find.text('Abdel Basset Abdessamad'));
    await tester.pumpAndSettle();
    expect(find.text('Al-Fatihah'), findsOneWidget);
    expect(find.textContaining('Audio à venir'), findsWidgets);
    expect(find.text('Réciteur A'), findsNothing);
  });
}
