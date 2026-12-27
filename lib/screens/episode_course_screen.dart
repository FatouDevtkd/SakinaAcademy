import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/student_progress.dart';
import 'course_summaries.dart';
import 'episode_questions.dart';
import 'media_player_screen.dart';
import 'quiz_screen.dart';
import 'teacher_submissions_screen.dart';

class EpisodeCourseScreen extends StatefulWidget {
  final String title;
  final String courseId;
  final List<Map<String, String>> episodes;
  final Widget introduction;
  final String summaryTitle;
  final String? summaryAudio;

  const EpisodeCourseScreen({
    super.key,
    required this.title,
    required this.courseId,
    required this.episodes,
    required this.introduction,
    this.summaryAudio,
    this.summaryTitle = 'Synthèse du cours',
  });

  @override
  State<EpisodeCourseScreen> createState() => _EpisodeCourseScreenState();
}

class _EpisodeCourseScreenState extends State<EpisodeCourseScreen> {
  Future<SharedPreferences> get _preferences => SharedPreferences.getInstance();
  late final _summary = courseSummaries[widget.courseId];
  late final _episodes = [
    ...widget.episodes,
    if (_summary != null)
      {
        'title':
            'Épisode ${widget.episodes.length + 1} : ${widget.summaryTitle}',
        'type': widget.summaryAudio == null ? 'text' : 'audio',
        if (widget.summaryAudio case final audio?) 'url': audio,
        'id': 'summary',
        'text': _summary!,
      },
  ];
  late final String _prefix;
  late final String _userId;
  late Future<List<int>> _progress;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _userId = Firebase.apps.isEmpty
        ? 'guest'
        : FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    _prefix = 'episode-progress.$_userId.${widget.courseId}';
    _progress = _load();
  }

  String _key(int index) {
    final episode = _episodes[index];
    return '$_prefix.${episode['id'] ?? episode['url']}';
  }

  Future<List<int>> _load() async {
    final preferences = await _preferences;
    return [
      for (var index = 0; index < _episodes.length; index++)
        preferences.getInt(_key(index)) ?? 0,
    ];
  }

  Future<void> _open(int index, int progress, {required bool quiz}) async {
    setState(() => _busy = true);
    final episode = _episodes[index];
    final isText = episode['type'] == 'text';
    final title = episode['title']!;
    try {
      final completed = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) {
            if (quiz) {
              return QuizScreen(
                title: 'Quiz · $title',
                questions: index == widget.episodes.length
                    ? [
                        for (var i = 0; i < widget.episodes.length; i++)
                          ...episodeQuestions(widget.courseId, i),
                      ]
                    : episodeQuestions(widget.courseId, index),
              );
            }
            if (isText) {
              return _WrittenEpisodeScreen(
                title: title,
                text: episode['text']!,
                requireCompletion: progress == 0,
              );
            }
            return MediaPlayerScreen(
              title: title,
              mediaUrl: episode['url']!,
              isVideo: episode['type'] == 'video',
              requireCompletion: progress == 0,
            );
          },
        ),
      );
      if (completed == true && progress < (quiz ? 2 : 1)) {
        final preferences = await _preferences;
        if (!await preferences.setInt(_key(index), quiz ? 2 : 1)) {
          await preferences.reload();
          throw StateError('Unable to save episode progress');
        }
        StudentProgress.record(
          userId: _userId,
          courseId: widget.courseId,
          episodeId: (episode['id'] ?? episode['url'])!,
          quiz: quiz,
        );
        if (mounted) setState(() => _progress = _load());
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('Impossible d’enregistrer la progression. Réessayez.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openTeacherSpace() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => TeacherSubmissionsScreen(
          user: user,
          subjectId: widget.courseId,
          lessons: [for (final episode in _episodes) episode['title']!],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), backgroundColor: Colors.teal),
      body: FutureBuilder<List<int>>(
        future: _progress,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: OutlinedButton(
                onPressed: () => setState(() => _progress = _load()),
                child: const Text('Réessayer de charger la progression'),
              ),
            );
          }
          final progress = snapshot.data;
          if (progress == null ||
              snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            key: PageStorageKey('episodes.${widget.courseId}'),
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              widget.introduction,
              if (Firebase.apps.isNotEmpty &&
                  FirebaseAuth.instance.currentUser != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  child: ListTile(
                    leading: const Icon(Icons.assignment_outlined),
                    title: const Text('Exercices et questions au professeur'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _openTeacherSpace,
                  ),
                ),
              for (var index = 0; index < _episodes.length; index++)
                _episodeCard(index, progress),
            ],
          );
        },
      ),
    );
  }

  Widget _episodeCard(int index, List<int> progress) {
    final episode = _episodes[index];
    final locked = progress.take(index).any((status) => status < 1);
    final isText = episode['type'] == 'text';
    final unavailable =
        !isText && Uri.tryParse(episode['url']!)?.host == 'example.com';
    final status = progress[index];
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              locked
                  ? Icons.lock_outline
                  : status == 2
                      ? Icons.check_circle_outline
                      : isText
                          ? Icons.menu_book_outlined
                          : episode['type'] == 'video'
                              ? Icons.play_circle_outline
                              : Icons.audiotrack,
            ),
            title: Text(episode['title']!),
            subtitle: Text(
              locked
                  ? 'Validez la lecture des épisodes précédents.'
                  : unavailable
                      ? 'Média à venir'
                      : status == 2
                          ? 'Épisode terminé'
                          : status == 1
                              ? 'Lecture validée'
                              : isText
                                  ? 'Lisez le texte puis validez la lecture.'
                                  : 'Lisez le média jusqu’à la fin.',
            ),
            onTap: locked || unavailable || _busy
                ? null
                : () => _open(index, status, quiz: false),
          ),
          if (!locked && !isText && episode['text'] != null)
            TextButton.icon(
              onPressed: _busy
                  ? null
                  : () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => _WrittenEpisodeScreen(
                            title: episode['title']!,
                            text: episode['text']!,
                            requireCompletion: false,
                          ),
                        ),
                      ),
              icon: const Icon(Icons.menu_book_outlined),
              label: const Text('Lire le texte'),
            ),
          if (!locked && !unavailable)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton.icon(
                onPressed: status == 0 || _busy
                    ? null
                    : () => _open(index, status, quiz: true),
                icon: const Icon(Icons.quiz_outlined),
                label: Text(status == 2 ? 'Refaire le quiz' : 'Faire le quiz'),
              ),
            ),
        ],
      ),
    );
  }
}

class _WrittenEpisodeScreen extends StatelessWidget {
  final String title;
  final String text;
  final bool requireCompletion;

  const _WrittenEpisodeScreen({
    required this.title,
    required this.text,
    required this.requireCompletion,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), backgroundColor: Colors.teal),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              text.trim(),
              style:
                  Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.55),
            ),
            if (requireCompletion) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context, true),
                icon: const Icon(Icons.check),
                label: const Text('Valider la lecture complète'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
