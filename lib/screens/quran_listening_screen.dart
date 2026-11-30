import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  late final _reciters = _loadReciters();

  Future<Map<String, Map<int, String>>> _loadReciters() async {
    final manifest = await AssetManifest.loadFromAssetBundle(
      DefaultAssetBundle.of(context),
    );
    // Example: assets/audios_clean/quran-hafs__Nom du réciteur__001.m4a
    final filename = RegExp(
      '^assets/audios_clean/quran-${widget.id}__(.+)__([0-9]{3})[.](m4a|mp3)\$',
    );
    final reciters = <String, Map<int, String>>{};
    final paths = manifest.listAssets()..sort();
    for (final path in paths) {
      final match = filename.firstMatch(path);
      if (match == null) continue;
      final name = match[1]!.trim();
      final surah = int.parse(match[2]!);
      if (name.isEmpty || surah < 1 || surah > tafsirSurahs.length) continue;
      reciters.putIfAbsent(name, () => {}).putIfAbsent(surah, () => path);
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
          if (reciters.isEmpty) {
            return const Center(
                child: Text('Les récitations seront disponibles ici.'));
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
  const _RecitationsScreen({required this.title, required this.recordings});

  final String title;
  final Map<int, String> recordings;

  @override
  Widget build(BuildContext context) {
    final numbers = recordings.keys.toList()..sort();
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView.builder(
        itemCount: numbers.length,
        itemBuilder: (context, index) {
          final number = numbers[index];
          final (name, arabic) = tafsirSurahs[number - 1];
          return ListTile(
            leading: CircleAvatar(child: Text('$number')),
            title: Text(name),
            subtitle: Text(arabic),
            trailing: const Icon(Icons.play_circle_outline),
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) => MediaPlayerScreen(
                  title: '$name · $title',
                  mediaUrl: recordings[number]!,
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
