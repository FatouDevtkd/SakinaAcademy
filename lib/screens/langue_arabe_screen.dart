import 'package:flutter/material.dart';

import 'arabic_lessons.dart';
import 'episode_course_screen.dart';
import 'teacher_introduction_card.dart';

class LangueArabeScreen extends StatelessWidget {
  const LangueArabeScreen({super.key});

  // Keep the original three progression keys used by installed versions.
  static const _originalIds = [
    'https://example.com/alphabet.mp4',
    'https://example.com/voyelles.mp3',
    'https://example.com/lecture.mp4',
  ];

  static final episodes = [
    for (final (index, lesson) in arabicLessons.indexed)
      {
        'title': 'Épisode ${index + 1} : ${lesson.title}',
        'type': 'text',
        'id': index < _originalIds.length
            ? _originalIds[index]
            : 'arabic-${index + 1}',
        'text': lesson.text,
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
