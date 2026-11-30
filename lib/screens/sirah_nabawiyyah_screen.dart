import 'package:flutter/material.dart';

import 'episode_course_screen.dart';
import 'teacher_introduction_card.dart';

class SirahNabawiyyahScreen extends StatelessWidget {
  const SirahNabawiyyahScreen({super.key});

  static const episodes = [
    {
      'title': 'Épisode 1 : La naissance du Prophète',
      'type': 'video',
      'url': 'https://example.com/naissance.mp4'
    },
    {
      'title': 'Épisode 2 : La révélation',
      'type': 'audio',
      'url': 'https://example.com/revelation.mp3'
    },
    {
      'title': 'Épisode 3 : L’Hégire',
      'type': 'video',
      'url': 'https://example.com/hegire.mp4'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return EpisodeCourseScreen(
      title: 'Biographie du Prophète ﷺ (Sîrah Nabawiyyah)',
      courseId: 'sirah_nabawiyyah',
      episodes: episodes,
      introduction: const TeacherIntroductionCard(),
    );
  }
}
