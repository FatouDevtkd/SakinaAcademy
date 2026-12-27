import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:sakina_ac/screens/media_player_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/student_progress.dart';
import 'course_editor_screen.dart';
import 'quiz_screen.dart';

IconData _courseIcon(Object? type) => switch (type) {
      'video' => Icons.video_library_outlined,
      'audio' => Icons.audiotrack,
      'text' => Icons.article_outlined,
      _ => Icons.picture_as_pdf_outlined,
    };

class CourseManagerScreen extends StatelessWidget {
  const CourseManagerScreen({super.key});

  CollectionReference<Map<String, dynamic>> get _courses =>
      FirebaseFirestore.instance.collection('courses');

  Future<void> _editCourse(
    BuildContext context, {
    QueryDocumentSnapshot<Map<String, dynamic>>? course,
  }) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CourseEditorScreen(course: course)),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(course == null
              ? 'Brouillon créé. Publiez-le pour le rendre visible aux élèves.'
              : 'Cours mis à jour.'),
        ),
      );
    }
  }

  Future<void> _setPublished(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> course,
    bool published,
  ) async {
    try {
      await course.reference.update({
        'published': published,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Impossible de modifier la publication : ${error.message ?? error.code}')),
        );
      }
    }
  }

  Future<void> _deleteCourse(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> course,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer ce cours ?'),
        content: const Text(
            'Le fichier et les questionnaires associés seront supprimés définitivement.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final quizzes = await course.reference.collection('quizzes').get();
      for (final quiz in quizzes.docs) {
        await quiz.reference.delete();
      }
      final path = course.data()['storagePath'] as String?;
      if (path != null && path.isNotEmpty) {
        await FirebaseStorage.instance.ref(path).delete();
      }
      await course.reference.delete();
    } on FirebaseException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Impossible de supprimer le cours : ${error.message ?? error.code}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gérer les cours')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editCourse(context),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un cours'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _courses.orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child:
                  Text('Impossible de charger les cours : ${snapshot.error}'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data!.docs.isEmpty) {
            return const Center(
                child: Text('Aucun cours. Déposez le premier.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final course = snapshot.data!.docs[index];
              final data = course.data();
              final published = data['published'] == true;
              final type = data['type'] as String? ?? '';
              return Card(
                child: ListTile(
                  leading: Icon(_courseIcon(type)),
                  onTap: () => _editCourse(context, course: course),
                  title: Text(data['title'] as String? ?? 'Cours sans titre'),
                  subtitle: Text(
                    '${type.toUpperCase()} · ${published ? 'Publié' : 'Brouillon'}',
                  ),
                  isThreeLine:
                      (data['description'] as String? ?? '').isNotEmpty,
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) {
                      if (action == 'publish') {
                        _setPublished(context, course, !published);
                      } else if (action == 'edit') {
                        _editCourse(context, course: course);
                      } else if (action == 'delete') {
                        _deleteCourse(context, course);
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Modifier ou remplacer le contenu'),
                      ),
                      PopupMenuItem(
                        value: 'publish',
                        child: Text(published ? 'Dépublier' : 'Publier'),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Supprimer'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class QuizManagerScreen extends StatelessWidget {
  const QuizManagerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Questionnaires de compréhension')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('courses')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, coursesSnapshot) {
          if (coursesSnapshot.hasError) {
            return Center(
              child: Text(
                  'Impossible de charger les cours : ${coursesSnapshot.error}'),
            );
          }
          if (!coursesSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final courses = coursesSnapshot.data!.docs;
          if (courses.isEmpty) {
            return const Center(child: Text('Déposez d’abord un cours.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final course in courses) _AdminCourseQuizzes(course: course),
            ],
          );
        },
      ),
    );
  }
}

class _AdminCourseQuizzes extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> course;

  const _AdminCourseQuizzes({required this.course});

  Future<void> _newQuiz(BuildContext context) async {
    final titleController = TextEditingController();
    final questions = [_QuestionDraft()];
    var publishing = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Créer un questionnaire'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Titre'),
                  ),
                  const SizedBox(height: 12),
                  for (var questionIndex = 0;
                      questionIndex < questions.length;
                      questionIndex++) ...[
                    const Divider(height: 28),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Question ${questionIndex + 1}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        if (questions.length > 1)
                          IconButton(
                            tooltip: 'Retirer la question',
                            onPressed: publishing
                                ? null
                                : () => setDialogState(
                                      () => questions.removeAt(questionIndex),
                                    ),
                            icon: const Icon(Icons.delete_outline),
                          ),
                      ],
                    ),
                    TextField(
                      controller: questions[questionIndex].prompt,
                      decoration: const InputDecoration(labelText: 'Question'),
                      maxLines: 2,
                    ),
                    for (var optionIndex = 0;
                        optionIndex < questions[questionIndex].options.length;
                        optionIndex++)
                      TextField(
                        controller:
                            questions[questionIndex].options[optionIndex],
                        decoration: InputDecoration(
                          labelText:
                              'Réponse ${String.fromCharCode(65 + optionIndex)}',
                        ),
                      ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      value: questions[questionIndex].correctOption,
                      decoration:
                          const InputDecoration(labelText: 'Bonne réponse'),
                      items: List.generate(
                        4,
                        (index) => DropdownMenuItem(
                          value: index,
                          child: Text(
                            'Réponse ${String.fromCharCode(65 + index)}',
                          ),
                        ),
                      ),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(
                            () =>
                                questions[questionIndex].correctOption = value,
                          );
                        }
                      },
                    ),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: publishing || questions.length >= 50
                        ? null
                        : () => setDialogState(
                              () => questions.add(_QuestionDraft()),
                            ),
                    icon: const Icon(Icons.add),
                    label: const Text('Ajouter une question'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: publishing ? null : () => Navigator.pop(dialogContext),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: publishing
                  ? null
                  : () async {
                      final title = titleController.text.trim();
                      if (title.isEmpty ||
                          questions.any(
                            (question) =>
                                question.prompt.text.trim().isEmpty ||
                                question.options.any(
                                  (option) => option.text.trim().isEmpty,
                                ),
                          )) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Complétez le titre, la question et les quatre réponses.'),
                          ),
                        );
                        return;
                      }
                      setDialogState(() => publishing = true);
                      try {
                        await course.reference.collection('quizzes').add({
                          'title': title,
                          'questions': questions
                              .map(
                                (question) => {
                                  'prompt': question.prompt.text.trim(),
                                  'options': question.options
                                      .map((option) => option.text.trim())
                                      .toList(),
                                  'correctOption': question.correctOption,
                                },
                              )
                              .toList(),
                          'published': false,
                          'createdBy': FirebaseAuth.instance.currentUser!.uid,
                          'createdAt': FieldValue.serverTimestamp(),
                        });
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext);
                        }
                      } on FirebaseException catch (error) {
                        if (dialogContext.mounted) {
                          setDialogState(() => publishing = false);
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Impossible de créer le questionnaire : ${error.message ?? error.code}'),
                            ),
                          );
                        }
                      }
                    },
              child: publishing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Créer le brouillon'),
            ),
          ],
        ),
      ),
    );
    titleController.dispose();
    for (final question in questions) {
      question.dispose();
    }
  }

  Future<void> _togglePublished(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> quiz,
  ) async {
    try {
      await quiz.reference.update({
        'published': quiz.data()['published'] != true,
      });
    } on FirebaseException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Impossible de modifier le questionnaire : ${error.message ?? error.code}'),
          ),
        );
      }
    }
  }

  Future<void> _deleteQuiz(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> quiz,
  ) async {
    try {
      await quiz.reference.delete();
    } on FirebaseException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Impossible de supprimer le questionnaire : ${error.message ?? error.code}',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final quizzes = course.reference
        .collection('quizzes')
        .orderBy('createdAt', descending: true)
        .snapshots();
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(course.data()['title'] as String? ?? 'Cours'),
              trailing: IconButton(
                tooltip: 'Ajouter un questionnaire',
                onPressed: () => _newQuiz(context),
                icon: const Icon(Icons.add_circle_outline),
              ),
            ),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: quizzes,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text('Erreur de chargement : ${snapshot.error}');
                }
                if (!snapshot.hasData) {
                  return const LinearProgressIndicator();
                }
                if (snapshot.data!.docs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('Aucun questionnaire pour ce cours.'),
                  );
                }
                return Column(
                  children: [
                    for (final quiz in snapshot.data!.docs)
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.quiz_outlined),
                        title: Text(
                            quiz.data()['title'] as String? ?? 'Questionnaire'),
                        subtitle: Text(
                          quiz.data()['published'] == true
                              ? 'Publié'
                              : 'Brouillon',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Switch(
                              value: quiz.data()['published'] == true,
                              onChanged: (_) => _togglePublished(context, quiz),
                            ),
                            IconButton(
                              tooltip: 'Supprimer',
                              onPressed: () => _deleteQuiz(context, quiz),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionDraft {
  final prompt = TextEditingController();
  final options = List.generate(4, (_) => TextEditingController());
  int correctOption = 0;

  void dispose() {
    prompt.dispose();
    for (final option in options) {
      option.dispose();
    }
  }
}

class PublishedCoursesSection extends StatelessWidget {
  const PublishedCoursesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('courses')
          .where('published', isEqualTo: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Card(
            child: ListTile(
              leading: const Icon(Icons.error_outline),
              title: Text(
                  'Impossible de charger les nouveaux cours : ${snapshot.error}'),
            ),
          );
        }
        final courses = snapshot.data?.docs
            .where((course) => course.data()['tafsirSurah'] == null);
        if (courses == null || courses.isEmpty) {
          return const SizedBox.shrink();
        }
        return Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(8, 20, 8, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Nouveaux cours',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            for (final course in courses)
              Card(
                child: ListTile(
                  leading: Icon(_courseIcon(course.data()['type'])),
                  title: Text(course.data()['title'] as String? ?? 'Cours'),
                  subtitle: Text(
                    course.data()['description'] as String? ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PublishedCourseScreen(course: course),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class PublishedCourseScreen extends StatefulWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> course;

  const PublishedCourseScreen({super.key, required this.course});

  static String readingProgressKey(
      String user, String courseId, String? revision) {
    final baseKey = 'published-course-reading.$user.$courseId';
    return revision == null ? baseKey : '$baseKey.$revision';
  }

  static String tafsirProgressKey(
          String user, String courseId, Object? revision) =>
      'tafsir-episode-completed.$user.$courseId.${revision ?? ''}';

  @override
  State<PublishedCourseScreen> createState() => _PublishedCourseScreenState();
}

class _PublishedCourseScreenState extends State<PublishedCourseScreen> {
  final _preferences = SharedPreferencesAsync();
  late final String _key;
  late final String _userId;
  late final String _progressEpisodeId;
  late Future<bool?> _reading;
  bool _openedPdf = false;

  @override
  void initState() {
    super.initState();
    _userId = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    final revision = widget.course.data()['contentRevision'] as String?;
    _key = PublishedCourseScreen.readingProgressKey(
        _userId, widget.course.id, revision);
    _progressEpisodeId =
        revision == null ? widget.course.id : '${widget.course.id}.$revision';
    _reading = _preferences.getBool(_key);
  }

  Future<void> _validateReading() async {
    try {
      await _preferences.setBool(_key, true);
      StudentProgress.record(
        userId: _userId,
        courseId: 'published',
        episodeId: _progressEpisodeId,
        quiz: false,
      );
      if (mounted) setState(() => _reading = Future.value(true));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Impossible d’enregistrer la lecture. Réessayez.')),
        );
      }
    }
  }

  Future<void> _openContent(BuildContext context, bool readingValidated) async {
    final data = widget.course.data();
    final type = data['type'] as String? ?? '';
    final url = data['downloadUrl'] as String? ?? '';
    if (type == 'video' || type == 'audio') {
      final completed = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => MediaPlayerScreen(
            title: data['title'] as String? ?? 'Cours',
            mediaUrl: url,
            isVideo: type == 'video',
            requireCompletion: !readingValidated,
          ),
        ),
      );
      if (mounted && completed == true) await _validateReading();
      return;
    }
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d’ouvrir le PDF.')),
        );
      }
    } else if (mounted) {
      setState(() => _openedPdf = true);
    }
  }

  Future<void> _openQuiz(
      QueryDocumentSnapshot<Map<String, dynamic>> quiz) async {
    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          title: quiz.data()['title'] as String? ?? 'Quiz',
          questions: (quiz.data()['questions'] as List? ?? [])
              .whereType<Map<String, dynamic>>()
              .toList(),
        ),
      ),
    );
    final data = widget.course.data();
    if (completed != true) return;
    StudentProgress.record(
      userId: _userId,
      courseId: 'published',
      episodeId: _progressEpisodeId,
      quiz: true,
    );
    if (data['tafsirSurah'] == null || !mounted) return;
    try {
      await _preferences.setBool(
        PublishedCourseScreen.tafsirProgressKey(
            _userId, widget.course.id, data['contentRevision']),
        true,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Impossible d’enregistrer la validation du quiz.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.course.data();
    final title = data['title'] as String? ?? 'Cours';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: FutureBuilder<bool?>(
        future: _reading,
        builder: (context, reading) {
          if (reading.hasError) {
            return Center(
              child: OutlinedButton(
                onPressed: () =>
                    setState(() => _reading = _preferences.getBool(_key)),
                child: const Text('Réessayer de charger la progression'),
              ),
            );
          }
          if (reading.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final readingValidated = reading.data == true;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(data['description'] as String? ?? ''),
              const SizedBox(height: 16),
              if (data['type'] == 'text') ...[
                SelectableText(data['body'] as String? ?? ''),
                if (!readingValidated) ...[
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _validateReading,
                    icon: const Icon(Icons.check),
                    label: const Text('Valider la lecture complète'),
                  ),
                ],
              ] else
                FilledButton.icon(
                  onPressed: () => _openContent(context, readingValidated),
                  icon: const Icon(Icons.play_arrow),
                  label: Text(data['type'] == 'pdf'
                      ? 'Ouvrir le PDF'
                      : 'Lire le cours'),
                ),
              if (_openedPdf && !readingValidated)
                OutlinedButton(
                  onPressed: _validateReading,
                  child: const Text('Confirmer que j’ai lu tout le PDF'),
                ),
              const SizedBox(height: 24),
              Text(
                'Questionnaires de compréhension',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (!readingValidated)
                const Text('Validez la lecture complète pour accéder au quiz.')
              else
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: widget.course.reference
                      .collection('quizzes')
                      .where('published', isEqualTo: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Text(
                          'Impossible de charger les questionnaires : ${snapshot.error}');
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.data!.docs.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child:
                            Text('Aucun questionnaire publié pour le moment.'),
                      );
                    }
                    return Column(
                      children: [
                        for (final quiz in snapshot.data!.docs)
                          Card(
                            child: ListTile(
                              leading: const Icon(Icons.quiz_outlined),
                              title: Text(quiz.data()['title'] as String? ??
                                  'Questionnaire'),
                              trailing:
                                  const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () => _openQuiz(quiz),
                            ),
                          ),
                      ],
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
