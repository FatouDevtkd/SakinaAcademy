import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/student_progress.dart';
import '../teacher_space.dart';

class StudentProgressCard extends StatefulWidget {
  const StudentProgressCard({super.key, required this.userId});

  final String userId;

  @override
  State<StudentProgressCard> createState() => _StudentProgressCardState();
}

class _StudentProgressCardState extends State<StudentProgressCard> {
  late final _validations =
      StudentProgress.validations(widget.userId).snapshots();

  @override
  void initState() {
    super.initState();
    _import();
  }

  Future<void> _import() async {
    try {
      await StudentProgress.importLocal(widget.userId);
    } catch (_) {
      debugPrint('Progression : import local à réessayer.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _validations,
          builder: (context, snapshot) {
            final readings = <String, Set<String>>{};
            final quizzes = <String, Set<String>>{};
            for (final validation in snapshot.data?.docs ?? []) {
              final data = validation.data();
              final course = data['courseId'] as String;
              final episode = data['episodeId'] as String;
              final target = data['kind'] == 'quiz' ? quizzes : readings;
              target.putIfAbsent(course, () => {}).add(episode);
            }
            final readCount =
                readings.values.fold(0, (total, set) => total + set.length);
            final quizCount =
                quizzes.values.fold(0, (total, set) => total + set.length);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ma progression', style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                if (snapshot.hasError)
                  const Text('La progression est momentanément indisponible.')
                else if (!snapshot.hasData)
                  const LinearProgressIndicator()
                else ...[
                  Text(
                      '$readCount lectures validées · $quizCount quiz terminés'),
                  if (readCount == 0 && quizCount == 0)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child:
                          Text('Vos premières validations apparaîtront ici.'),
                    ),
                  for (final entry in {
                    ...teachingSubjects,
                    'published': 'Cours publiés'
                  }.entries)
                    if (readings.containsKey(entry.key) ||
                        quizzes.containsKey(entry.key))
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          '${entry.value} · ${readings[entry.key]?.length ?? 0} lectures · ${quizzes[entry.key]?.length ?? 0} quiz',
                        ),
                      ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class WeeklyProgressScreen extends StatelessWidget {
  const WeeklyProgressScreen({super.key});

  static final _dateFormat = RegExp(r'^([0-9]{4})-([0-9]{2})-([0-9]{2})$');

  static String _label(String isoDate) => isoDate.replaceFirstMapped(
      _dateFormat, (match) => '${match[3]}/${match[2]}/${match[1]}');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bilans hebdomadaires')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('weeklyProgressReports')
            .orderBy('start', descending: true)
            .limit(12)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
                child: Text('Impossible de charger les bilans.'));
          }
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final reports = snapshot.data!.docs;
          if (reports.isEmpty)
            return const Center(
                child: Text('Aucun bilan hebdomadaire disponible.'));
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final report in reports)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.summarize_outlined),
                    title: Text('Semaine du ${_label(report.id)}'),
                    subtitle: Text(
                        '${report.data()['totalStudents']} comptes inscrits'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => _WeeklyProgressDetails(
                          report: report.reference,
                          title: 'Semaine du ${_label(report.id)}',
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _WeeklyProgressDetails extends StatelessWidget {
  const _WeeklyProgressDetails({required this.report, required this.title});

  final DocumentReference<Map<String, dynamic>> report;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
        future: report.collection('students').orderBy('identifier').get(),
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return const Center(
                child: Text('Impossible de charger le détail du bilan.'));
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final students = snapshot.data!.docs;
          if (students.isEmpty)
            return const Center(child: Text('Aucun inscrit dans ce bilan.'));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index].data();
              final name = student['displayName'] as String;
              final identifier = student['identifier'] as String;
              return Card(
                child: ListTile(
                  title: Text(name.isEmpty ? identifier : name),
                  subtitle: Text([
                    if (name.isNotEmpty) identifier,
                    'Cette semaine : ${student['weeklyReadings']} lectures, ${student['weeklyQuizzes']} quiz',
                    'Depuis l’inscription : ${student['readings']} lectures, ${student['quizzes']} quiz enregistrés',
                  ].join('\n')),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
