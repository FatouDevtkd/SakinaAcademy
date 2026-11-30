import 'package:flutter/material.dart';

import 'episode_course_screen.dart';
import 'teacher_introduction_card.dart';

class UlumHadithScreen extends StatelessWidget {
  const UlumHadithScreen({super.key});

  static const episodes = [
    {
      'title': 'Épisode 1 : Qu’est-ce qu’un hadith ?',
      'type': 'video',
      'url': 'https://example.com/hadith1.mp4'
    },
    {
      'title': 'Épisode 2 : Les types de hadiths',
      'type': 'audio',
      'url': 'https://example.com/types.mp3'
    },
    {
      'title': 'Épisode 3 : Les chaînes de transmission',
      'type': 'video',
      'url': 'https://example.com/sanad.mp4'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return EpisodeCourseScreen(
      title: 'Sciences du Hadith (Ulum al-Hadith)',
      courseId: 'ulum_hadith',
      episodes: episodes,
      introduction: const TeacherIntroductionCard(),
    );
  }
}
