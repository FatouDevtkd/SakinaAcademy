import 'package:flutter/material.dart';

import 'media_player_screen.dart';

class TeacherIntroductionCard extends StatelessWidget {
  const TeacherIntroductionCard({
    super.key,
    this.name,
    this.portrait,
    this.recording,
  });

  static const title = 'Présentation du professeur';

  final String? name;
  final String? portrait;
  final String? recording;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      margin: const EdgeInsets.all(16),
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            if (portrait case final photo?)
              ClipOval(
                child: Image.asset(
                  photo,
                  width: 96,
                  height: 96,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  semanticLabel: name,
                ),
              )
            else
              CircleAvatar(
                radius: 28,
                backgroundColor: colors.surface,
                foregroundColor: colors.primary,
                child: const Icon(Icons.person_outline),
              ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              name ?? 'Présentation à venir',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onPrimaryContainer,
              ),
            ),
            if (recording case final audio?) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MediaPlayerScreen(
                      title: title,
                      mediaUrl: audio,
                      isVideo: false,
                    ),
                  ),
                ),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Écouter la présentation'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
