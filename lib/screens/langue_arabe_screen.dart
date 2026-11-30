import 'package:flutter/material.dart';

import 'episode_course_screen.dart';
import 'teacher_introduction_card.dart';

class LangueArabeScreen extends StatelessWidget {
  const LangueArabeScreen({super.key});

  static const episodes = [
    {
      'title': 'Épisode 1 : L’alphabet arabe',
      'type': 'video',
      'url': 'https://example.com/alphabet.mp4',
    },
    {
      'title': 'Épisode 2 : Les voyelles courtes',
      'type': 'audio',
      'url': 'https://example.com/voyelles.mp3',
    },
    {
      'title': 'Épisode 3 : Lecture de mots simples',
      'type': 'video',
      'url': 'https://example.com/lecture.mp4',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return EpisodeCourseScreen(
      title: 'Langue Arabe (débutants)',
      courseId: 'langue_arabe',
      episodes: episodes,
      introduction: const TeacherIntroductionCard(),
    );
  }
}
