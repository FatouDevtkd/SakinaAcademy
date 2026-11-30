import 'package:flutter/material.dart';

import 'episode_course_screen.dart';
import 'teacher_introduction_card.dart';

class TafsirScreen extends StatelessWidget {
  const TafsirScreen({super.key});

  static const episodes = [
    {
      'title': 'Épisode 1 : Introduction au Tafsir',
      'type': 'video',
      'url': 'https://example.com/tafsir1.mp4'
    },
    {
      'title': 'Épisode 2 : Sourate Al-Fatiha',
      'type': 'audio',
      'url': 'https://example.com/fatiha.mp3'
    },
    {
      'title': 'Épisode 3 : Sourate Al-Baqara',
      'type': 'video',
      'url': 'https://example.com/baqara.mp4'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return EpisodeCourseScreen(
      title: 'Coran et Exégèse (Tafsir)',
      courseId: 'tafsir',
      episodes: episodes,
      introduction: const TeacherIntroductionCard(),
    );
  }
}
