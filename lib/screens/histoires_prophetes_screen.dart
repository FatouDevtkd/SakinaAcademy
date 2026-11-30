import 'package:flutter/material.dart';

import 'episode_course_screen.dart';
import 'prophets_podcast_screen.dart';
import 'teacher_introduction_card.dart';

class HistoireProphetesScreen extends StatelessWidget {
  const HistoireProphetesScreen({super.key});

  static const episodes = [
    {
      'title': 'Épisode 1 : Adam et la création',
      'type': 'video',
      'url': 'https://example.com/adam.mp4'
    },
    {
      'title': 'Épisode 2 : Noé et le Déluge',
      'type': 'audio',
      'url': 'https://example.com/noe.mp3'
    },
    {
      'title': 'Épisode 3 : Abraham et la foi',
      'type': 'video',
      'url': 'https://example.com/abraham.mp4'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ProphetsPodcastScreen(
      title: 'Histoire des prophètes (Qasas Al-Anbiya)',
      header: [
        const TeacherIntroductionCard(),
        ListTile(
          leading: const Icon(Icons.menu_book_outlined),
          title: const Text('Cours, exercices et synthèse'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push<void>(
            context,
            MaterialPageRoute(
              builder: (_) => const EpisodeCourseScreen(
                title: 'Cours et synthèse',
                courseId: 'histoires_prophetes',
                episodes: episodes,
                introduction: SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
