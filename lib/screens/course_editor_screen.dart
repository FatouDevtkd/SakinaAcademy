import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_selector/file_selector.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../admin_access.dart';
import 'tafsir_surahs.dart';

enum _Source { keep, text, link, upload }

const _formats = {
  'video': {
    'mp4': 'video/mp4',
    'mov': 'video/quicktime',
    'm4v': 'video/mp4',
    'webm': 'video/webm',
  },
  'audio': {
    'mp3': 'audio/mpeg',
    'm4a': 'audio/mp4',
    'aac': 'audio/aac',
    'wav': 'audio/wav',
    'ogg': 'audio/ogg',
  },
  'pdf': {'pdf': 'application/pdf'},
};

class CourseEditorScreen extends StatefulWidget {
  final DocumentSnapshot<Map<String, dynamic>>? course;

  const CourseEditorScreen({super.key, this.course});

  @override
  State<CourseEditorScreen> createState() => _CourseEditorScreenState();
}

class _CourseEditorScreenState extends State<CourseEditorScreen> {
  static const _maxUploadBytes = 100 * 1024 * 1024;
  final _form = GlobalKey<FormState>();
  late int _surah = _original?['tafsirSurah'] as int? ?? 0;
  late final _episodePosition = TextEditingController(
    text: (_original?['tafsirPosition'] as int?)?.toString() ?? '',
  );
  late final _original = widget.course?.data();
  late final _title =
      TextEditingController(text: _original?['title'] as String?);
  late final _description =
      TextEditingController(text: _original?['description'] as String?);
  late final _body = TextEditingController(text: _original?['body'] as String?);
  late final _link = TextEditingController(
    text: (_original?['storagePath'] as String? ?? '').isEmpty
        ? (_original?['downloadUrl'] as String?)
        : '',
  );
  late _Source _source = widget.course == null ? _Source.text : _Source.keep;
  late String _type = _formats.containsKey(_original?['type'])
      ? _original!['type'] as String
      : 'video';
  XFile? _file;
  bool _saving = false;
  double? _progress;
  String? _error;

  @override
  void dispose() {
    _episodePosition.dispose();
    _title.dispose();
    _description.dispose();
    _body.dispose();
    _link.dispose();
    super.dispose();
  }

  String _extension(XFile file) => file.name.split('.').last.toLowerCase();

  Future<void> _chooseFile() async {
    final format = _type;
    final options = _formats[format]!;
    try {
      final file = await openFile(acceptedTypeGroups: [
        XTypeGroup(
          label: format,
          extensions: options.keys.toList(),
          mimeTypes: options.values.toSet().toList(),
          uniformTypeIdentifiers: [
            switch (format) {
              'video' => 'public.movie',
              'audio' => 'public.audio',
              _ => 'com.adobe.pdf',
            }
          ],
        ),
      ]);
      if (file == null ||
          !mounted ||
          format != _type ||
          _source != _Source.upload) {
        return;
      }
      final size = await file.length();
      if (!mounted || format != _type || _source != _Source.upload) return;
      setState(() {
        final valid = options.containsKey(_extension(file)) &&
            size > 0 &&
            size <= _maxUploadBytes;
        _file = valid ? file : null;
        _error = valid
            ? null
            : 'Choisissez un fichier du format indiqué, de 100 Mo maximum.';
      });
    } catch (_) {
      if (mounted) {
        setState(
            () => _error = 'Impossible d’ouvrir le sélecteur de fichiers.');
      }
    }
  }

  String? _validateLink(String? value) {
    final uri = Uri.tryParse(value?.trim() ?? '');
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return 'Saisissez un lien HTTPS direct vers le média.';
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    final user = FirebaseAuth.instance.currentUser;
    if (!isSakinaAdmin(user)) {
      setState(() => _error = 'Connectez-vous avec un compte admin vérifié.');
      return;
    }
    final file = _file;
    if (_source == _Source.upload && file == null) {
      setState(() => _error = 'Choisissez le fichier à déposer.');
      return;
    }
    setState(() {
      _saving = true;
      _progress = null;
      _error = null;
    });

    final db = FirebaseFirestore.instance;
    final original = _original;
    final course = widget.course?.reference ?? db.collection('courses').doc();
    final revision = const Uuid().v4();
    Reference? uploaded;
    try {
      final values = <String, dynamic>{
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (_surah > 0) {
        values['tafsirSurah'] = _surah;
        values['tafsirPosition'] = int.parse(_episodePosition.text.trim());
      } else if (original?['tafsirSurah'] != null) {
        values['tafsirSurah'] = FieldValue.delete();
        values['tafsirPosition'] = FieldValue.delete();
      }
      if (_source != _Source.keep) {
        values.addAll({
          'type': _source == _Source.text ? 'text' : _type,
          'body': _source == _Source.text ? _body.text.trim() : '',
          'storagePath': '',
          'downloadUrl': _source == _Source.link ? _link.text.trim() : '',
          'contentRevision': revision,
        });
      }
      if (_source == _Source.upload && file != null) {
        final extension = _extension(file);
        final bytes = await file.readAsBytes();
        if (bytes.isEmpty || bytes.length > _maxUploadBytes) {
          throw const FormatException(
              'Le fichier doit faire entre 1 octet et 100 Mo.');
        }
        final storagePath = 'courses/${course.id}/$revision.$extension';
        uploaded = FirebaseStorage.instance.ref(storagePath);
        final task = uploaded.putData(
            bytes, SettableMetadata(contentType: _formats[_type]![extension]!));
        await for (final snapshot in task.snapshotEvents) {
          if (mounted && snapshot.totalBytes > 0) {
            setState(() =>
                _progress = snapshot.bytesTransferred / snapshot.totalBytes);
          }
        }
        await task;
        values['downloadUrl'] = await uploaded.getDownloadURL();
        values['storagePath'] = storagePath;
      }
      if (original == null) {
        await course.set({
          ...values,
          'published': false,
          'createdBy': user!.uid,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await db.runTransaction((transaction) async {
          final current = (await transaction.get(course)).data();
          if (current == null ||
              current['updatedAt'] != original['updatedAt']) {
            throw const FormatException(
                'Le cours a changé. Fermez l’éditeur et rouvrez-le pour actualiser.');
          }
          transaction.update(course, values);
        });
      }
    } catch (error) {
      if (uploaded != null) await _removeUpload(uploaded);
      if (mounted) {
        setState(() {
          _saving = false;
          _progress = null;
          _error = switch (error) {
            FormatException() => error.message,
            FirebaseException(plugin: 'firebase_storage') =>
              'Le dépôt a échoué (${error.code}). Vous pouvez utiliser un lien HTTPS ou un cours écrit.',
            FirebaseException() =>
              'Impossible d’enregistrer le cours (${error.code}).',
            _ => 'Impossible d’enregistrer le cours. Réessayez.',
          };
        });
      }
      return;
    }

    final oldPath = original?['storagePath'] as String?;
    if (_source != _Source.keep && oldPath != null && oldPath.isNotEmpty) {
      await _removeUpload(FirebaseStorage.instance.ref(oldPath));
    }
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _removeUpload(Reference file) async {
    try {
      await file.delete();
    } on FirebaseException catch (error) {
      debugPrint('Course file cleanup: ${error.code}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.course != null;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
            title: Text(editing ? 'Modifier le cours' : 'Ajouter un cours')),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _title,
                enabled: !_saving,
                maxLength: 160,
                decoration: const InputDecoration(labelText: 'Titre du cours'),
                validator: (value) => (value?.trim().isEmpty ?? true)
                    ? 'Saisissez un titre.'
                    : null,
              ),
              TextFormField(
                controller: _description,
                enabled: !_saving,
                maxLines: 3,
                maxLength: 4000,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: _surah,
                isExpanded: true,
                decoration:
                    const InputDecoration(labelText: 'Sourate du Tafsir'),
                items: [
                  const DropdownMenuItem(
                      value: 0, child: Text('Aucune sourate')),
                  for (final (index, surah) in tafsirSurahs.indexed)
                    DropdownMenuItem(
                      value: index + 1,
                      child: Text('${index + 1}. ${surah.$1}'),
                    ),
                ],
                onChanged:
                    _saving ? null : (value) => setState(() => _surah = value!),
              ),
              if (_surah > 0) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _episodePosition,
                  enabled: !_saving,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Numéro de l’épisode'),
                  validator: (value) {
                    final position = int.tryParse(value?.trim() ?? '');
                    return position == null || position < 1 || position > 9999
                        ? 'Saisissez un numéro entre 1 et 9999.'
                        : null;
                  },
                ),
              ],
              const SizedBox(height: 12),
              DropdownButtonFormField<_Source>(
                value: _source,
                decoration:
                    const InputDecoration(labelText: 'Contenu du cours'),
                items: [
                  if (editing)
                    const DropdownMenuItem(
                        value: _Source.keep,
                        child: Text('Conserver le contenu actuel')),
                  const DropdownMenuItem(
                      value: _Source.text, child: Text('Cours écrit')),
                  const DropdownMenuItem(
                      value: _Source.link,
                      child: Text('Lien audio, vidéo ou PDF')),
                  const DropdownMenuItem(
                      value: _Source.upload, child: Text('Déposer un fichier')),
                ],
                onChanged: _saving
                    ? null
                    : (value) => setState(() {
                          _source = value!;
                          _file = null;
                          _error = null;
                        }),
              ),
              const SizedBox(height: 12),
              if (_source == _Source.text)
                TextFormField(
                  controller: _body,
                  enabled: !_saving,
                  minLines: 6,
                  maxLines: 16,
                  maxLength: 40000,
                  decoration: const InputDecoration(
                      labelText: 'Texte du cours', alignLabelWithHint: true),
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Ajoutez le contenu du cours.'
                      : null,
                ),
              if (_source == _Source.link || _source == _Source.upload) ...[
                DropdownButtonFormField<String>(
                  value: _type,
                  decoration: const InputDecoration(labelText: 'Format'),
                  items: const [
                    DropdownMenuItem(value: 'video', child: Text('Vidéo')),
                    DropdownMenuItem(value: 'audio', child: Text('Audio')),
                    DropdownMenuItem(value: 'pdf', child: Text('PDF')),
                  ],
                  onChanged: _saving
                      ? null
                      : (value) => setState(() {
                            _type = value!;
                            _file = null;
                            _error = null;
                          }),
                ),
                const SizedBox(height: 12),
                if (_source == _Source.link)
                  TextFormField(
                    controller: _link,
                    enabled: !_saving,
                    maxLength: 2048,
                    keyboardType: TextInputType.url,
                    decoration:
                        const InputDecoration(labelText: 'Lien HTTPS direct'),
                    validator: _validateLink,
                  ),
                if (_source == _Source.upload)
                  OutlinedButton.icon(
                    onPressed: _saving ? null : _chooseFile,
                    icon: const Icon(Icons.attach_file),
                    label: Text(
                        _file?.name ?? 'Choisir le fichier · 100 Mo maximum'),
                  ),
              ],
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(_error!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error)),
                ),
              const SizedBox(height: 12),
              if (_saving) LinearProgressIndicator(value: _progress),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(editing ? 'Enregistrer' : 'Créer le brouillon'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
