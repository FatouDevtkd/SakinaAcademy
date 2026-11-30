import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'course_admin_screen.dart';
import 'episode_course_screen.dart';
import 'tafsir_surahs.dart';
import 'teacher_introduction_card.dart';

class TafsirScreen extends StatefulWidget {
  const TafsirScreen({super.key, this.title = tafsirTitle});

  static const tafsirTitle = 'Coran et Exégèse (Tafsir)';
  static const sakinaBayanTitle = 'Coran et Exégèse Sakina Bayan';

  final String title;

  @override
  State<TafsirScreen> createState() => _TafsirScreenState();
}

class _TafsirScreenState extends State<TafsirScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final number = int.tryParse(_search);
    final results = [
      for (final (index, surah) in tafsirSurahs.indexed)
        if (number == null
            ? '${surah.$1.toLowerCase()} ${surah.$2}'.contains(_search)
            : index + 1 == number)
          (index + 1, surah),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                labelText: 'Rechercher une sourate par nom ou numéro',
              ),
              onChanged: (value) =>
                  setState(() => _search = value.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? const Center(child: Text('Aucune sourate trouvée.'))
                : ListView.builder(
                    itemCount: results.length + (_search.isEmpty ? 2 : 0),
                    itemBuilder: (context, index) {
                      if (_search.isEmpty) {
                        if (index == 0) return const TeacherIntroductionCard();
                        if (index == 1) {
                          return ListTile(
                            leading: const Icon(Icons.menu_book_outlined),
                            title: const Text('Introduction au Tafsir'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.push<void>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const EpisodeCourseScreen(
                                  title: 'Introduction au Tafsir',
                                  courseId: 'tafsir',
                                  introduction: SizedBox.shrink(),
                                  episodes: [
                                    {
                                      'title': 'Introduction au Tafsir',
                                      'type': 'video',
                                      'url': 'https://example.com/tafsir1.mp4',
                                    },
                                  ],
                                ),
                              ),
                            ),
                          );
                        }
                        index -= 2;
                      }
                      final (number, surah) = results[index];
                      return ListTile(
                        leading: CircleAvatar(child: Text('$number')),
                        title: Text(surah.$1),
                        subtitle: Text(surah.$2,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.left),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push<void>(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                _SurahScreen(number: number, title: surah.$1),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SurahScreen extends StatelessWidget {
  const _SurahScreen({required this.number, required this.title});

  final int number;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$number. $title')),
      body: Firebase.apps.isEmpty
          ? const Center(
              child: Text('Connectez-vous pour accéder aux épisodes.'))
          : StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, session) {
                if (session.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final user = session.data;
                if (user == null) {
                  return const Center(
                      child: Text('Connectez-vous pour accéder aux épisodes.'));
                }
                return _SurahEpisodes(
                  key: ValueKey(user.uid),
                  number: number,
                  userId: user.uid,
                );
              },
            ),
    );
  }
}

class _SurahEpisodes extends StatefulWidget {
  const _SurahEpisodes({super.key, required this.number, required this.userId});

  final int number;
  final String userId;

  @override
  State<_SurahEpisodes> createState() => _SurahEpisodesState();
}

class _SurahEpisodesState extends State<_SurahEpisodes> {
  late final _episodes = FirebaseFirestore.instance
      .collection('courses')
      .where('published', isEqualTo: true)
      .where('tafsirSurah', isEqualTo: widget.number)
      .snapshots();
  final _preferences = SharedPreferencesAsync();
  late Future<Set<String>> _progress = _loadProgress();

  Future<Set<String>> _loadProgress() => _preferences.getKeys();

  Future<void> _open(
      QueryDocumentSnapshot<Map<String, dynamic>> episode) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => PublishedCourseScreen(course: episode)),
    );
    if (mounted) setState(() => _progress = _loadProgress());
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _episodes,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
              child: Text('Impossible de charger les épisodes.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final episodes = [...snapshot.data!.docs]..sort((first, second) {
            final order = (first.data()['tafsirPosition'] as int)
                .compareTo(second.data()['tafsirPosition'] as int);
            return order == 0 ? first.id.compareTo(second.id) : order;
          });
        if (episodes.isEmpty) {
          return const Center(
              child: Text('Aucun épisode publié pour cette sourate.'));
        }
        return FutureBuilder<Set<String>>(
          future: _progress,
          builder: (context, progress) {
            if (progress.hasError) {
              return Center(
                child: OutlinedButton(
                  onPressed: () => setState(() => _progress = _loadProgress()),
                  child: const Text('Réessayer de charger la progression'),
                ),
              );
            }
            if (progress.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            var unlocked = true;
            final tiles = <Widget>[];
            for (final episode in episodes) {
              final completed = progress.data!.contains(
                PublishedCourseScreen.tafsirProgressKey(
                  widget.userId,
                  episode.id,
                  episode.data()['contentRevision'],
                ),
              );
              tiles.add(_episodeTile(episode,
                  unlocked: unlocked, completed: completed));
              unlocked = unlocked && completed;
            }
            return ListView(children: tiles);
          },
        );
      },
    );
  }

  Widget _episodeTile(
    QueryDocumentSnapshot<Map<String, dynamic>> episode, {
    required bool unlocked,
    required bool completed,
  }) {
    final data = episode.data();
    return ListTile(
      leading: Icon(
        !unlocked
            ? Icons.lock_outline
            : completed
                ? Icons.check_circle_outline
                : Icons.play_circle_outline,
      ),
      title: Text('${data['tafsirPosition']}. ${data['title']}'),
      subtitle: unlocked
          ? null
          : const Text(
              'Validez la lecture et le quiz des épisodes précédents.'),
      trailing: unlocked ? const Icon(Icons.chevron_right) : null,
      onTap: unlocked ? () => _open(episode) : null,
    );
  }
}
