import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../teacher_space.dart';

class TeacherAccessManager extends StatefulWidget {
  const TeacherAccessManager({super.key});

  @override
  State<TeacherAccessManager> createState() => _TeacherAccessManagerState();
}

class _TeacherAccessManagerState extends State<TeacherAccessManager> {
  final _space = TeacherSpace();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _scroll = ScrollController();
  final _subjects = <String>{};
  late final _access = _space.access.orderBy('name').snapshots();
  String? _editingEmail;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _reset() {
    _editingEmail = null;
    _name.clear();
    _email.clear();
    _subjects.clear();
    _error = null;
  }

  void _edit(QueryDocumentSnapshot<Map<String, dynamic>> entry) {
    setState(() {
      _editingEmail = entry.id;
      _name.text = entry.data()['name'] as String;
      _email.text = entry.id;
      _subjects
        ..clear()
        ..addAll((entry.data()['subjects'] as List).whereType<String>());
      _error = null;
    });
    _scroll.animateTo(0,
        duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  Future<void> _save() async {
    final email = _email.text.trim().toLowerCase();
    final name = _name.text.trim();
    if (name.isEmpty ||
        email.length > 254 ||
        !RegExp(r'^[^\s/@]+@[^\s/@]+\.[^\s/@]+$').hasMatch(email)) {
      setState(() => _error = 'Saisissez un nom et une adresse e-mail valide.');
      return;
    }
    if (_editingEmail == null && _subjects.isEmpty) {
      setState(() => _error = 'Choisissez au moins une matière.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _space.setTeacher(email, name, subjects: {..._subjects});
      if (mounted) setState(_reset);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Impossible de modifier l’accès. Réessayez.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Accès des professeurs')),
      body: ListView(
        controller: _scroll,
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
              'Associez l’adresse e-mail vérifiée du professeur à ses matières.'),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            enabled: !_busy,
            maxLength: 100,
            decoration:
                const InputDecoration(labelText: 'Nom affiché aux élèves'),
          ),
          TextField(
            controller: _email,
            enabled: !_busy,
            readOnly: _editingEmail != null,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: const InputDecoration(
                labelText: 'Adresse du compte professeur'),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final subject in teachingSubjects.entries)
                FilterChip(
                  label: Text(subject.value),
                  selected: _subjects.contains(subject.key),
                  onSelected: _busy
                      ? null
                      : (selected) => setState(() {
                            if (selected) {
                              _subjects.add(subject.key);
                            } else {
                              _subjects.remove(subject.key);
                            }
                          }),
                ),
            ],
          ),
          if (_error != null)
            Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: Text(_editingEmail == null
                ? 'Enregistrer l’accès'
                : _subjects.isEmpty
                    ? 'Retirer tous les accès'
                    : 'Enregistrer les matières'),
          ),
          if (_editingEmail != null)
            TextButton(
                onPressed: _busy ? null : () => setState(_reset),
                child: const Text('Annuler la modification')),
          const Divider(height: 32),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _access,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Text('Impossible de charger les accès.');
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.data!.docs.isEmpty) {
                return const Text('Aucun accès professeur configuré.');
              }
              return Column(
                children: [
                  for (final entry in snapshot.data!.docs)
                    ListTile(
                      title: Text(entry.data()['name'] as String),
                      subtitle: Text([
                        entry.id,
                        _subjectsLabel(entry.data()['subjects'] as List),
                      ].join('\n')),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: _busy ? null : () => _edit(entry),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  String _subjectsLabel(List<dynamic> subjects) {
    final names =
        subjects.map((id) => teachingSubjects[id]).whereType<String>();
    return names.isEmpty ? 'Accès désactivé' : names.join(' · ');
  }
}
