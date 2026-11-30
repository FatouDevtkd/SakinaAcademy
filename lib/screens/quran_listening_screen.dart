import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'media_player_screen.dart';
import 'tafsir_surahs.dart';

class QuranListeningScreen extends StatelessWidget {
  const QuranListeningScreen({super.key});

  static const title = 'Écouter le Coran';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(title)),
      body: ListView(
        children: [
          for (final (id, name) in [('hafs', 'Hafs'), ('warch', 'Warch')])
            ListTile(
              leading: const Icon(Icons.headphones_outlined),
              title: Text(name),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => _RecitersScreen(id: id, title: name),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RecitersScreen extends StatefulWidget {
  const _RecitersScreen({required this.id, required this.title});

  final String id;
  final String title;

  @override
  State<_RecitersScreen> createState() => _RecitersScreenState();
}

class _RecitersScreenState extends State<_RecitersScreen> {
  static const _alafasy = 'Mishary Rashid Alafasy';
  static const _initialReciters = {
    'hafs': ['Mahmoud Khalil Al-Hussary', _alafasy],
    'warch': ['Mahmoud Khalil Al-Hussary', 'Abdel Basset Abdessamad'],
  };

  late final _reciters = _loadReciters();

  Future<Map<String, Map<int, String>>> _loadReciters() async {
    final manifest = await AssetManifest.loadFromAssetBundle(
      DefaultAssetBundle.of(context),
    );
    // Example: assets/audios_clean/quran-hafs__Nom du réciteur__001.m4a
    final filename = RegExp(
      '^assets/audios_clean/quran-${widget.id}__(.+)__([0-9]{3})[.](m4a|mp3)\$',
    );
    final reciters = <String, Map<int, String>>{
      for (final name in _initialReciters[widget.id]!) name: {},
    };
    final paths = manifest.listAssets()..sort();
    for (final path in paths) {
      final match = filename.firstMatch(path);
      if (match == null) continue;
      final name = match[1]!.trim();
      final surah = int.parse(match[2]!);
      if (name.isEmpty || surah < 1 || surah > tafsirSurahs.length) continue;
      reciters.putIfAbsent(name, () => {}).putIfAbsent(surah, () => path);
    }
    if (widget.id == 'hafs') {
      final alafasy = reciters[_alafasy]!;
      for (var number = 1; number <= tafsirSurahs.length; number++) {
        final file = number.toString().padLeft(3, '0');
        alafasy.putIfAbsent(
          number,
          () => 'https://audio.coran-islam.com/arabe/$file.mp3',
        );
      }
    }
    return reciters;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FutureBuilder<Map<String, Map<int, String>>>(
        future: _reciters,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
                child: Text('Impossible de charger les récitations.'));
          }
          final reciters = snapshot.data;
          if (reciters == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final names = reciters.keys.toList()
            ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
          return ListView(
            children: [
              for (final name in names)
                ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(name),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => _RecitationsScreen(
                        title: name,
                        recordings: reciters[name]!,
                        creditLeCoran: widget.id == 'hafs' && name == _alafasy,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _RecitationsScreen extends StatelessWidget {
  const _RecitationsScreen({
    required this.title,
    required this.recordings,
    required this.creditLeCoran,
  });

  final String title;
  final Map<int, String> recordings;
  final bool creditLeCoran;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView.builder(
        itemCount: tafsirSurahs.length + (creditLeCoran ? 1 : 0),
        itemBuilder: (context, index) {
          if (creditLeCoran) {
            if (index == 0) {
              return ListTile(
                leading: const Icon(Icons.link),
                title: const Text('Source des récitations en ligne'),
                subtitle: const Text('Le-Coran.com'),
                onTap: () => launchUrl(
                  Uri.parse('https://www.le-coran.com/arabe/'),
                  mode: LaunchMode.externalApplication,
                ),
              );
            }
            index -= 1;
          }
          final number = index + 1;
          final (name, arabic) = tafsirSurahs[index];
          final audio = recordings[number];
          return ListTile(
            leading: CircleAvatar(child: Text('$number')),
            title: Text(name),
            subtitle: Text(audio == null ? '$arabic · Audio à venir' : arabic),
            trailing:
                audio == null ? null : const Icon(Icons.play_circle_outline),
            onTap: audio == null
                ? null
                : () => Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MediaPlayerScreen(
                          title: '$name · $title',
                          mediaUrl: audio,
                          isVideo: false,
                        ),
                      ),
                    ),
          );
        },
      ),
    );
  }
}
