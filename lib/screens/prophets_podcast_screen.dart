import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'media_player_screen.dart';

class ProphetsPodcastScreen extends StatefulWidget {
  const ProphetsPodcastScreen({
    super.key,
    required this.title,
    required this.header,
  });

  final String title;
  final List<Widget> header;

  @override
  State<ProphetsPodcastScreen> createState() => _ProphetsPodcastScreenState();
}

class _ProphetsPodcastScreenState extends State<ProphetsPodcastScreen> {
  // Ordre et noms usuels repris de la liste de Qissah.
  static const _episodes = [
    ('introduction', 'Introduction au podcast'),
    ('adam', 'Adam'),
    ('idris', 'Idris'),
    ('nuh', 'Nouh'),
    ('hud', 'Houd'),
    ('salih', 'Saleh'),
    ('ibrahim', 'Ibrahim'),
    ('lut', 'Lout'),
    ('ismail', 'Ismail'),
    ('ishaq', 'Ishaq'),
    ('yaqub', 'Yaqoub'),
    ('yusuf', 'Youssouf'),
    ('shuayb', 'Chouaib'),
    ('ayyub', 'Ayyoub'),
    ('dhul-kifl', 'Dhoul-Kifl'),
    ('musa', 'Moussa'),
    ('harun', 'Haroun'),
    ('dawud', 'Daoud'),
    ('sulayman', 'Souleyman'),
    ('ilyas', 'Ilyas'),
    ('al-yasa', 'Al-Yasa'),
    ('yunus', 'Younous'),
    ('zakariyya', 'Zakariya'),
    ('yahya', 'Yahya'),
    ('isa', 'Issa'),
  ];

  late final _assets = AssetManifest.loadFromAssetBundle(rootBundle);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FutureBuilder<AssetManifest>(
        future: _assets,
        builder: (context, snapshot) {
          final assets = snapshot.data?.listAssets().toSet() ?? {};
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: widget.header.length + _episodes.length + 1,
            itemBuilder: (context, index) {
              if (index < widget.header.length) return widget.header[index];
              final episodeNumber = index - widget.header.length;
              if (episodeNumber == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Podcast',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 4),
                      const Text(
                        'Présenté par Sokhna Adama Mbacké Dabbo et Mame Fatou NDoye PAYE',
                      ),
                    ],
                  ),
                );
              }
              final (id, name) = _episodes[episodeNumber - 1];
              final title = '$episodeNumber. $name';
              final audio = 'assets/audios_clean/podcast-prophetes-$id.m4a';
              final available = assets.contains(audio);
              return ListTile(
                enabled: available,
                leading: Icon(available
                    ? Icons.play_circle_outline
                    : Icons.headphones_outlined),
                title: Text(title),
                subtitle: Text(available ? 'Écouter' : 'Audio à venir'),
                onTap: available
                    ? () => Navigator.push<void>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MediaPlayerScreen(
                              title: title,
                              mediaUrl: audio,
                              isVideo: false,
                            ),
                          ),
                        )
                    : null,
              );
            },
          );
        },
      ),
    );
  }
}
