import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_selector/file_selector.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../teacher_space.dart';
import 'media_player_screen.dart';
import 'private_media_web.dart' if (dart.library.io) 'private_media_io.dart';

class TeacherSubmissionsScreen extends StatefulWidget {
  final User user;
  final String subjectId;
  final List<String> lessons;
  final String? teacherId;

  const TeacherSubmissionsScreen({
    super.key,
    required this.user,
    required this.subjectId,
    this.lessons = const [],
    this.teacherId,
  });

  @override
  State<TeacherSubmissionsScreen> createState() =>
      _TeacherSubmissionsScreenState();
}

class _TeacherSubmissionsScreenState extends State<TeacherSubmissionsScreen> {
  final _space = TeacherSpace();
  late final _submissions = _space.submissions
      .where(
        widget.teacherId == null ? 'studentId' : 'teacherId',
        isEqualTo: widget.teacherId ?? widget.user.uid,
      )
      .where('subjectId', isEqualTo: widget.subjectId)
      .snapshots();

  @override
  Widget build(BuildContext context) {
    final isTeacher = widget.teacherId != null;
    final subject = teachingSubjects[widget.subjectId]!;
    return Scaffold(
      appBar: AppBar(
        title:
            Text(isTeacher ? 'Réception · $subject' : 'Mes envois · $subject'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _submissions,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
                child: Text('Impossible de charger les envois.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final entries = [...snapshot.data!.docs]..sort((a, b) {
              final first = a.data()['createdAt'] as Timestamp?;
              final second = b.data()['createdAt'] as Timestamp?;
              return (second?.millisecondsSinceEpoch ?? 0)
                  .compareTo(first?.millisecondsSinceEpoch ?? 0);
            });
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (!isTeacher)
                FilledButton.icon(
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Envoyer un exercice ou une question'),
                  onPressed: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => _ComposeSubmission(
                        student: widget.user,
                        lessons: widget.lessons,
                        subjectId: widget.subjectId,
                      ),
                    ),
                  ),
                ),
              if (entries.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text('Aucun envoi pour le moment.'),
                ),
              for (final entry in entries)
                Card(
                  child: ListTile(
                    leading: Icon(entry.data()['kind'] == 'exercise'
                        ? Icons.assignment_outlined
                        : Icons.question_answer_outlined),
                    title: Text(_submissionTitle(entry.data())),
                    subtitle: Text([
                      if (isTeacher) entry.data()['studentEmail'] as String,
                      if (entry.data()['reply'] != null)
                        'Réponse reçue'
                      else
                        'En attente de réponse',
                    ].join(' · ')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => _SubmissionDetail(
                          entry: entry.reference,
                          isTeacher: isTeacher,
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

String _submissionTitle(Map<String, dynamic> data) {
  final kind = data['kind'] == 'exercise' ? 'Exercice' : 'Question';
  final lesson = data['lesson'];
  return lesson == 0 ? kind : '$kind · Épisode $lesson';
}

class _ComposeSubmission extends StatefulWidget {
  final User student;
  final List<String> lessons;

  final String subjectId;

  const _ComposeSubmission({
    required this.student,
    required this.lessons,
    required this.subjectId,
  });

  @override
  State<_ComposeSubmission> createState() => _ComposeSubmissionState();
}

class _ComposeSubmissionState extends State<_ComposeSubmission> {
  final _space = TeacherSpace();
  final _message = TextEditingController();
  late final _teachers = _space.teachers
      .where('subjects', arrayContains: widget.subjectId)
      .snapshots();
  String? _teacher;
  String _kind = 'exercise';
  int _lesson = 0;
  XFile? _file;
  String? _fileType;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      final file = await openFile(acceptedTypeGroups: [
        XTypeGroup(
          label: 'Photo, audio ou vidéo',
          extensions: teacherAttachmentTypes.keys.toList(),
          mimeTypes: teacherAttachmentTypes.values.toSet().toList(),
          uniformTypeIdentifiers: const [
            'public.image',
            'public.audio',
            'public.movie'
          ],
        ),
      ]);
      if (file == null) return;
      final mimeType =
          teacherAttachmentTypes[file.name.split('.').last.toLowerCase()];
      final length = await file.length();
      if (!mounted) return;
      if (mimeType == null ||
          length <= 0 ||
          length > teacherAttachmentLimit ||
          file.name.length > 200) {
        setState(() =>
            _error = 'Choisissez un fichier compatible de 20 Mo maximum.');
        return;
      }
      setState(() {
        _file = file;
        _fileType = mimeType;
        _error = null;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Impossible de sélectionner ce fichier.');
      }
    }
  }

  Future<void> _send(String teacherId) async {
    final message = _message.text.trim();
    final file = _file;
    if (message.isEmpty && (_kind == 'question' || file == null)) {
      setState(() => _error = _kind == 'question'
          ? 'Écrivez votre question.'
          : 'Écrivez votre réponse ou joignez un fichier.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final bytes = await file?.readAsBytes();
      if (bytes != null &&
          (bytes.isEmpty || bytes.length > teacherAttachmentLimit)) {
        setState(
            () => _error = 'Le fichier doit faire entre 1 octet et 20 Mo.');
        return;
      }
      await _space.submit(
        student: widget.student,
        teacherId: teacherId,
        subjectId: widget.subjectId,
        kind: _kind,
        lesson: _lesson,
        message: message,
        fileName: file?.name ?? '',
        fileType: _fileType ?? '',
        bytes: bytes,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Envoi transmis au professeur.')),
        );
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        setState(
            () => _error = 'Impossible d’envoyer votre message. Réessayez.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: const Text('Écrire au professeur')),
        body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _teachers,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                  child: Text('Impossible de charger les professeurs.'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final teachers = [...snapshot.data!.docs]..sort((a, b) =>
                (a.data()['name'] as String)
                    .compareTo(b.data()['name'] as String));
            if (teachers.isEmpty) {
              return const Center(
                  child: Text(
                      'Aucun professeur n’est encore affecté à cette matière.'));
            }
            final teacher =
                teachers.any((entry) => entry.id == _teacher) ? _teacher : null;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButton<String>(
                  isExpanded: true,
                  hint: const Text('Choisir le professeur destinataire'),
                  value: teacher,
                  items: [
                    for (final entry in teachers)
                      DropdownMenuItem(
                        value: entry.id,
                        child: Text(entry.data()['name'] as String,
                            overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _teacher = value),
                ),
                DropdownButton<String>(
                  value: _kind,
                  items: const [
                    DropdownMenuItem(
                        value: 'exercise',
                        child: Text('Réponse à un exercice')),
                    DropdownMenuItem(
                        value: 'question',
                        child: Text('Question au professeur')),
                  ],
                  onChanged:
                      _busy ? null : (value) => setState(() => _kind = value!),
                ),
                DropdownButton<int>(
                  isExpanded: true,
                  value: _lesson,
                  items: [
                    const DropdownMenuItem(
                        value: 0, child: Text('Aucun épisode associé')),
                    for (final (index, title) in widget.lessons.indexed)
                      DropdownMenuItem(
                        value: index + 1,
                        child: Text(title, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _lesson = value!),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _message,
                  enabled: !_busy,
                  maxLines: 5,
                  maxLength: 4000,
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    labelText: _kind == 'question'
                        ? 'Votre question'
                        : 'Votre réponse',
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _pickFile,
                  icon: const Icon(Icons.attach_file),
                  label: const Text('Joindre une photo, un audio ou une vidéo'),
                ),
                if (_file != null)
                  ListTile(
                    title: Text(_file!.name, overflow: TextOverflow.ellipsis),
                    trailing: IconButton(
                      tooltip: 'Retirer la pièce jointe',
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                                _file = null;
                                _fileType = null;
                                _error = null;
                              }),
                      icon: const Icon(Icons.close),
                    ),
                  )
                else
                  const Text('Un seul fichier, 20 Mo maximum.'),
                if (_error != null)
                  Text(_error!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error)),
                const SizedBox(height: 16),
                if (_busy) const LinearProgressIndicator(),
                FilledButton(
                  onPressed:
                      _busy || teacher == null ? null : () => _send(teacher),
                  child: const Text('Envoyer au professeur'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SubmissionDetail extends StatefulWidget {
  final DocumentReference<Map<String, dynamic>> entry;
  final bool isTeacher;

  const _SubmissionDetail({required this.entry, required this.isTeacher});

  @override
  State<_SubmissionDetail> createState() => _SubmissionDetailState();
}

class _SubmissionDetailState extends State<_SubmissionDetail> {
  final _reply = TextEditingController();
  late final _entry = widget.entry.snapshots();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  Future<void> _sendReply() async {
    final reply = _reply.text.trim();
    if (reply.isEmpty) {
      setState(() => _error = 'Écrivez une réponse.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.entry.update({
        'reply': reply,
        'repliedAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Impossible d’envoyer la réponse. Réessayez.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Envoi au professeur')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _entry,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
                child: Text('Impossible d’accéder à cet envoi.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data!.data();
          if (data == null) {
            return const Center(child: Text('Cet envoi est indisponible.'));
          }
          final fileName = data['fileName'] as String;
          final reply = data['reply'] as String?;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(_submissionTitle(data),
                  style: Theme.of(context).textTheme.titleLarge),
              if (widget.isTeacher) Text(data['studentEmail'] as String),
              const SizedBox(height: 16),
              if ((data['message'] as String).isNotEmpty)
                SelectableText(data['message'] as String),
              if (fileName.isNotEmpty)
                OutlinedButton.icon(
                  icon: const Icon(Icons.attachment),
                  label: Text(fileName, overflow: TextOverflow.ellipsis),
                  onPressed: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => _PrivateAttachment(
                        studentId: data['studentId'] as String,
                        submissionId: widget.entry.id,
                        fileName: fileName,
                        fileType: data['fileType'] as String,
                      ),
                    ),
                  ),
                ),
              const Divider(height: 32),
              if (reply != null) ...[
                Text('Réponse du professeur',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                SelectableText(reply),
              ] else if (widget.isTeacher) ...[
                TextField(
                  controller: _reply,
                  enabled: !_busy,
                  maxLines: 5,
                  maxLength: 4000,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Votre réponse à l’élève',
                  ),
                ),
                if (_error != null)
                  Text(_error!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error)),
                FilledButton(
                  onPressed: _busy ? null : _sendReply,
                  child: Text(_busy ? 'Envoi en cours…' : 'Envoyer la réponse'),
                ),
              ] else
                const Text('En attente de la réponse du professeur.'),
            ],
          );
        },
      ),
    );
  }
}

class _PrivateAttachment extends StatefulWidget {
  final String studentId;
  final String submissionId;
  final String fileName;
  final String fileType;

  const _PrivateAttachment({
    required this.studentId,
    required this.submissionId,
    required this.fileName,
    required this.fileType,
  });

  @override
  State<_PrivateAttachment> createState() => _PrivateAttachmentState();
}

class _PrivateAttachmentState extends State<_PrivateAttachment> {
  late final _content = _load();
  Future<void> Function()? _cleanup;

  Future<({Uint8List? image, Uri? media})> _load() async {
    final reference =
        TeacherSpace().attachment(widget.studentId, widget.submissionId);
    final bytes =
        await readPrivateAttachment(reference, teacherAttachmentLimit);
    if (bytes == null || bytes.isEmpty) throw StateError('Missing attachment');
    if (widget.fileType.startsWith('image/')) {
      return (image: bytes, media: null);
    }
    if (!mounted) return (image: null, media: null);
    final (uri, cleanup) =
        await preparePrivateMedia(bytes, widget.fileType, widget.fileName);
    if (mounted) {
      _cleanup = cleanup;
    } else {
      await cleanup();
    }
    return (image: null, media: uri);
  }

  @override
  void dispose() {
    final cleanup = _cleanup;
    if (cleanup != null) unawaited(cleanup().catchError((Object _) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _content,
      builder: (context, snapshot) {
        final content = snapshot.data;
        if (content?.media != null) {
          return MediaPlayerScreen(
            title: widget.fileName,
            mediaUrl: '',
            privateSource: content!.media,
            isVideo: widget.fileType.startsWith('video/'),
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text(widget.fileName)),
          body: Center(
            child: snapshot.hasError
                ? const Text('Impossible de charger cette pièce jointe.')
                : content?.image != null
                    ? InteractiveViewer(
                        child: Image.memory(
                          content!.image!,
                          errorBuilder: (_, __, ___) =>
                              const Text('Impossible de lire cette photo.'),
                        ),
                      )
                    : const CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}
