import 'package:flutter/material.dart';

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
      introduction: const TeacherIntroductionCard(),
    );
  }
}
