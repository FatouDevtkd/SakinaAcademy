import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'media_player_screen.dart';

class ProphetsPodcastScreen extends StatefulWidget {
  const ProphetsPodcastScreen({super.key});

  @override
  State<ProphetsPodcastScreen> createState() => _ProphetsPodcastScreenState();
}

class _ProphetsPodcastScreenState extends State<ProphetsPodcastScreen> {
  static const _episodes = [
    ('introduction', 'Introduction au podcast'),
    ('adam', 'Adam'),
    ('idris', 'Idris'),
    ('nuh', 'Nûh (Noé)'),
    ('hud', 'Hûd'),
    ('salih', 'Sâlih'),
    ('ibrahim', 'Ibrâhîm (Abraham)'),
    ('lut', 'Lût (Lot)'),
    ('ismail', 'Ismâ‘îl (Ismaël)'),
    ('ishaq', 'Ishâq (Isaac)'),
    ('yaqub', 'Ya‘qûb (Jacob)'),
    ('yusuf', 'Yûsuf (Joseph)'),
    ('ayyub', 'Ayyûb (Job)'),
    ('shuayb', 'Shu‘ayb'),
    ('musa', 'Mûsâ (Moïse)'),
    ('harun', 'Hârûn (Aaron)'),
    ('dhul-kifl', 'Dhû al-Kifl'),
    ('dawud', 'Dâwûd (David)'),
    ('sulayman', 'Sulaymân (Salomon)'),
    ('ilyas', 'Ilyâs (Élie)'),
    ('al-yasa', 'Al-Yasa‘ (Élisée)'),
    ('yunus', 'Yûnus (Jonas)'),
    ('zakariyya', 'Zakariyyâ (Zacharie)'),
    ('yahya', 'Yahyâ (Jean)'),
    ('isa', '‘Îsâ (Jésus)'),
  ];

  late final _assets = AssetManifest.loadFromAssetBundle(rootBundle);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Podcast · Histoire des prophètes')),
      body: FutureBuilder<AssetManifest>(
        future: _assets,
        builder: (context, snapshot) {
          final assets = snapshot.data?.listAssets().toSet() ?? {};
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _episodes.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    'Présenté par Sokhna Adama Mbacké Dabbo et Mame Fatou NDoye PAYE',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                );
              }
              final (id, name) = _episodes[index - 1];
              final title = '$index. $name';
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
