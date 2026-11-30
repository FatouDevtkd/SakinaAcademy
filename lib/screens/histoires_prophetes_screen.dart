import 'package:flutter/material.dart';

import 'episode_course_screen.dart';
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
    return EpisodeCourseScreen(
      title: 'Histoire des prophètes (Qasas Al-Anbiya)',
      courseId: 'histoires_prophetes',
      episodes: episodes,
      introduction: const TeacherIntroductionCard(),
    );
  }
}
