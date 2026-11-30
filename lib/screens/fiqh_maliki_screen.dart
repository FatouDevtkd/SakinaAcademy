import 'package:flutter/material.dart';

import 'al_akhdari_screen.dart';
import 'episode_course_screen.dart';
import 'teacher_introduction_card.dart';

class FiqhMalikiScreen extends StatelessWidget {
  const FiqhMalikiScreen({super.key});

  static const episodes = [
    {
      'title': 'Épisode 1 : Les sources du droit',
      'type': 'video',
      'url': 'https://example.com/fiqh1.mp4',
    },
    {
      'title': 'Épisode 2 : La purification',
      'type': 'audio',
      'url': 'https://example.com/purification.mp3',
    },
    {
      'title': 'Épisode 3 : La prière',
      'type': 'video',
      'url': 'https://example.com/priere.mp4',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return EpisodeCourseScreen(
      title: 'Jurisprudence Malikite (Fiqh Maliki)',
      courseId: 'fiqh_maliki',
      episodes: episodes,
      introduction: Column(
        children: [
          const TeacherIntroductionCard(),
          Card(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 0),
            child: ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: const Text('Al Akhdari'),
              subtitle: const Text('Par Oustaz Balxami'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(builder: (_) => const AlAkhdariScreen()),
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: const Text('Muwatta de l’Imam Malick'),
              subtitle: const Text('Par Oustaz Alioune'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(builder: (_) => const _MuwattaScreen()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MuwattaScreen extends StatelessWidget {
  const _MuwattaScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Muwatta de l’Imam Malick')),
      body: ListView(
        children: const [
          TeacherIntroductionCard(name: 'Oustaz Alioune'),
          Padding(
            padding: EdgeInsets.all(16),
            child: Text('Les cours seront disponibles ici.'),
          ),
        ],
      ),
    );
  }
}
