import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_selector/file_selector.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:record/record.dart';

import '../admin_access.dart';
import '../forum_room.dart';
import '../teacher_space.dart' show teachingSubjects;
import 'forum_recording_web.dart'
    if (dart.library.io) 'forum_recording_io.dart';
import 'private_media_web.dart' if (dart.library.io) 'private_media_io.dart';

class ForumScreen extends StatelessWidget {
  final User user;

  const ForumScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    const rooms = {'general': 'Discussion générale', ...teachingSubjects};
    return Scaffold(
      appBar: AppBar(
        title: const Text('Forum'),
        actions: [
          IconButton(
            tooltip: 'Utilisateurs bloqués',
            icon: const Icon(Icons.block),
            onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => _ForumManagement(user: user, rooms: rooms),
                )),
          ),
          if (isSakinaAdmin(user))
            IconButton(
              tooltip: 'Signalements',
              icon: const Icon(Icons.flag_outlined),
              onPressed: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => _ForumManagement(
                        user: user, rooms: rooms, moderation: true),
                  )),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          for (final room in rooms.entries)
            Card(
              child: ListTile(
                leading: Icon(room.key == 'general'
                    ? Icons.forum_outlined
                    : Icons.menu_book_outlined),
                title: Text(room.value),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => _ForumConversation(
                      room: ForumRoom(room.key, user),
                      title: room.value,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ForumManagement extends StatefulWidget {
  const _ForumManagement({
    required this.user,
    required this.rooms,
    this.moderation = false,
  });

  final User user;
  final Map<String, String> rooms;
  final bool moderation;

  @override
  State<_ForumManagement> createState() => _ForumManagementState();
}

class _ForumManagementState extends State<_ForumManagement> {
  late final _entries = widget.moderation
      ? ForumRoom.reports.orderBy('createdAt', descending: true).snapshots()
      : ForumRoom.blockedUsers(widget.user);

  Future<void> _remove(DocumentReference<Map<String, dynamic>> entry) async {
    try {
      await entry.delete();
    } on FirebaseException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Impossible de mettre à jour la liste.'),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: Text(
                widget.moderation ? 'Signalements' : 'Utilisateurs bloqués')),
        body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _entries,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                  child: Text('Impossible de charger la liste.'));
            }
            final entries = snapshot.data?.docs;
            if (entries == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (entries.isEmpty) {
              return Center(
                  child: Text(widget.moderation
                      ? 'Aucun signalement en attente.'
                      : 'Aucun utilisateur bloqué.'));
            }
            return ListView(
              children: [
                for (final entry in entries) _entry(entry),
              ],
            );
          },
        ),
      );

  Widget _entry(QueryDocumentSnapshot<Map<String, dynamic>> entry) {
    final data = entry.data();
    if (!widget.moderation) {
      final name = data['name'] as String;
      return ListTile(
        title: Text(name.isEmpty ? 'Membre du forum' : name),
        trailing: TextButton(
          onPressed: () => _remove(entry.reference),
          child: const Text('Débloquer'),
        ),
      );
    }
    final room = data['room'] as String;
    return ListTile(
      title: Text(data['reason'] as String),
      subtitle: Text(widget.rooms[room] ?? room),
      onTap: () => Navigator.push<void>(
          context,
          MaterialPageRoute(
            builder: (_) => _ForumConversation(
              room: ForumRoom(room, widget.user),
              title: 'Message signalé',
              messageId: data['messageId'] as String,
            ),
          )),
      trailing: TextButton(
        onPressed: () => _remove(entry.reference),
        child: const Text('Clore'),
      ),
    );
  }
}

enum _ForumAction { report, block, delete }

class _ForumConversation extends StatefulWidget {
  final ForumRoom room;
  final String title;

  final String? messageId;

  const _ForumConversation(
      {required this.room, required this.title, this.messageId});

  @override
  State<_ForumConversation> createState() => _ForumConversationState();
}

class _ForumConversationState extends State<_ForumConversation> {
  static const _pageSize = 50;
  final _composer = TextEditingController();
  final _scroll = ScrollController();
  final _recorder = AudioRecorder();
  final _player = AudioPlayer();
  final _elapsed = Stopwatch();
  late final AppLifecycleListener _lifecycle;
  late var _messages =
      widget.room.messages(_pageSize, messageId: widget.messageId);
  late final _blockedUsers = ForumRoom.blockedUsers(widget.room.user);
  int _limit = _pageSize;
  int _seconds = 0;
  Timer? _ticker;
  ({Uint8List bytes, int seconds})? _draft;
  Future<void> Function()? _cleanUpPlayback;
  String? _playing;
  bool _loadingVoice = false;
  bool _recording = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () {
        if (_recording && !_busy) unawaited(_finishRecording());
      },
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _lifecycle.dispose();
    _composer.dispose();
    _scroll.dispose();
    unawaited(_disposeRecorder().catchError((Object _) {}));
    unawaited(_disposePlayback());
    super.dispose();
  }

  Future<void> _disposeRecorder() async {
    try {
      if (_recording) await _recorder.cancel();
    } finally {
      await _recorder.dispose();
    }
  }

  Future<void> _disposePlayback() async {
    await _player.dispose();
    await _removePlaybackFile();
  }

  void _notify(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _startRecording() async {
    if (_busy || _loadingVoice) return;
    setState(() => _busy = true);
    try {
      // On the web, let getUserMedia request access directly. An embedded
      // browser can reject the preliminary Permissions API query.
      if (!kIsWeb && !await _recorder.hasPermission()) {
        _notify('Autorisez le micro pour enregistrer un vocal.');
        return;
      }
      if (!mounted) return;
      if (_playing != null) await _stopPlayback();
      final path = await newRecordingPath();
      if (!mounted) return;
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: path,
      );
      if (!mounted) return;
      final lifecycleState = WidgetsBinding.instance.lifecycleState;
      if (lifecycleState == AppLifecycleState.hidden ||
          lifecycleState == AppLifecycleState.paused) {
        await _recorder.cancel();
        return;
      }
      _elapsed
        ..reset()
        ..start();
      setState(() {
        _seconds = 0;
        _recording = true;
      });
      _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
        final seconds = _elapsed.elapsed.inSeconds;
        if (seconds >= 60) {
          unawaited(_finishRecording());
        } else if (seconds != _seconds && mounted) {
          setState(() => _seconds = seconds);
        }
      });
    } catch (error) {
      debugPrint('Forum recording start failed: $error');
      final reason = error.toString();
      if (reason.contains('NotFoundError') ||
          reason.contains('DevicesNotFound')) {
        _notify(
            'Aucun microphone détecté. Vérifiez le micro de votre appareil.');
      } else if (reason.contains('NotReadableError')) {
        _notify(
            'Le microphone est indisponible. Vérifiez qu’il est accessible.');
      } else if (kIsWeb) {
        _notify(
            'Micro inaccessible. Autorisez-le pour Sakina ou ouvrez le forum dans Chrome, Edge ou Safari.');
      } else {
        _notify('Impossible de commencer l’enregistrement.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _finishRecording({bool discard = false}) async {
    if (!_recording || _busy) return;
    _ticker?.cancel();
    _elapsed.stop();
    final seconds = _elapsed.elapsed.inSeconds.clamp(1, 60);
    setState(() {
      _recording = false;
      _busy = true;
    });
    String? path;
    try {
      if (discard) {
        await _recorder.cancel();
        return;
      }
      path = await _recorder.stop();
      if (!mounted) return;
      if (path == null) {
        _notify('Aucun son n’a été enregistré.');
        return;
      }
      final file = XFile(path);
      final length = await file.length();
      if (length <= 44 || length > forumVoiceLimit) {
        _notify('Le vocal est vide ou trop volumineux.');
        return;
      }
      final bytes = await file.readAsBytes();
      if (mounted) setState(() => _draft = (bytes: bytes, seconds: seconds));
    } catch (_) {
      _notify('Impossible de récupérer l’enregistrement.');
    } finally {
      if (path != null) {
        await removeRecording(path).catchError((Object _) {});
      }
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send() async {
    if (_busy || _recording || _loadingVoice) return;
    final draft = _draft;
    final text = draft == null ? _composer.text.trim() : '';
    if (draft == null && text.isEmpty) return;
    setState(() => _busy = true);
    try {
      if (draft != null) await _stopPlayback();
      await widget.room
          .send(text: text, audio: draft?.bytes, seconds: draft?.seconds ?? 0);
      if (!mounted) return;
      if (draft == null) _composer.clear();
      setState(() => _draft = null);
      if (_scroll.hasClients) {
        unawaited(_scroll.animateTo(0,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut));
      }
    } catch (_) {
      _notify('Échec de l’envoi. Votre message est toujours disponible.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _removePlaybackFile() async {
    final cleanup = _cleanUpPlayback;
    _cleanUpPlayback = null;
    if (cleanup != null) await cleanup().catchError((Object _) {});
  }

  Future<void> _stopPlayback() async {
    await _player.stop();
    await _removePlaybackFile();
    if (mounted) setState(() => _playing = null);
  }

  Future<void> _togglePlayback(
      String id, Future<Uint8List?> Function() load) async {
    if (_loadingVoice || _recording || _busy) return;
    if (_playing == id) {
      await _playOrPause();
      return;
    }
    setState(() => _loadingVoice = true);
    try {
      await _stopPlayback();
      if (!mounted) return;
      setState(() => _playing = id);
      final bytes = await load();
      if (!mounted) return;
      if (bytes == null) throw StateError('Missing voice message');
      final (uri, cleanup) =
          await preparePrivateMedia(bytes, 'audio/wav', 'voice.wav');
      if (!mounted) {
        await cleanup();
        return;
      }
      _cleanUpPlayback = cleanup;
      await _player.setAudioSource(AudioSource.uri(uri));
      if (mounted) {
        setState(() => _loadingVoice = false);
        await _playOrPause();
      }
    } catch (_) {
      if (mounted && _playing == id) {
        setState(() => _playing = null);
        _notify('Impossible de lire ce vocal.');
      }
    } finally {
      if (mounted && _playing == id && _loadingVoice) {
        setState(() => _loadingVoice = false);
      } else if (mounted && _playing == null && _loadingVoice) {
        setState(() => _loadingVoice = false);
      }
    }
  }

  Future<void> _playOrPause() async {
    try {
      if (_player.processingState == ProcessingState.completed) {
        await _player.seek(Duration.zero);
      } else if (_player.playing) {
        await _player.pause();
        return;
      }
      await _player.play();
    } catch (_) {
      if (mounted) {
        await _player.pause().catchError((Object _) {});
        _notify('Réessayez en appuyant sur Écouter.');
      }
    }
  }

  Future<void> _delete(
      QueryDocumentSnapshot<Map<String, dynamic>> message) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le message ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      if (_playing == message.id && !_loadingVoice) await _stopPlayback();
      await widget.room.delete(message);
    } catch (_) {
      _notify('Impossible de supprimer le message.');
    }
  }

  Future<void> _moderate(
    _ForumAction action,
    QueryDocumentSnapshot<Map<String, dynamic>> message,
  ) async {
    switch (action) {
      case _ForumAction.delete:
        await _delete(message);
      case _ForumAction.report:
        final reason = await showDialog<String>(
          context: context,
          builder: (context) => SimpleDialog(
            title: const Text('Motif du signalement'),
            children: [
              for (final reason in [
                'Abus ou harcèlement',
                'Contenu inapproprié',
                'Autre',
              ])
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, reason),
                  child: Text(reason),
                ),
            ],
          ),
        );
        if (reason == null || !mounted) return;
        try {
          await widget.room.report(message, reason);
          _notify('Signalement transmis à l’équipe de modération.');
        } on FirebaseException {
          _notify(
              'Impossible de transmettre le signalement. Il a peut-être déjà été envoyé.');
        }
      case _ForumAction.block:
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Bloquer cet utilisateur ?'),
            content:
                const Text('Ses messages seront masqués dans tous tes salons.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Bloquer'),
              ),
            ],
          ),
        );
        if (confirmed != true || !mounted) return;
        try {
          if (_playing != null && !_loadingVoice) await _stopPlayback();
          await widget.room.block(
            message.data()['authorId'] as String,
            message.data()['authorName'] as String,
          );
          _notify('Utilisateur bloqué.');
        } on FirebaseException {
          _notify('Impossible de bloquer cet utilisateur.');
        }
    }
  }

  String _time(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  Widget _voiceButton(
      String id, int seconds, Future<Uint8List?> Function() load) {
    return StreamBuilder<PlayerState>(
      stream: _player.playerStateStream,
      builder: (context, snapshot) {
        final active = _playing == id;
        final playing = active &&
            snapshot.data?.playing == true &&
            snapshot.data?.processingState != ProcessingState.completed;
        return TextButton.icon(
          onPressed: _loadingVoice || _recording || _busy
              ? null
              : () => _togglePlayback(id, load),
          icon: active && _loadingVoice
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(playing ? Icons.pause : Icons.play_arrow),
          label: Text('${playing ? 'Pause' : 'Écouter'} · ${_time(seconds)}'),
        );
      },
    );
  }

  Widget _bubble(QueryDocumentSnapshot<Map<String, dynamic>> message) {
    final data = message.data();
    final author = data['authorId'] as String;
    final name = data['authorName'] as String;
    final mine = author == widget.room.user.uid;
    final canDelete = mine || isSakinaAdmin(widget.room.user);
    final seconds = data['voiceSeconds'] as int;
    final timestamp = data['createdAt'] as Timestamp?;
    final colors = Theme.of(context).colorScheme;
    final time = timestamp == null
        ? 'Envoi en cours…'
        : MaterialLocalizations.of(context)
            .formatTimeOfDay(TimeOfDay.fromDateTime(timestamp.toDate()));
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: .85,
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Align(
          alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color:
                  mine ? colors.primaryContainer : colors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                          child: Text(
                              mine
                                  ? 'Vous'
                                  : name.isEmpty
                                      ? 'Membre ${author.substring(0, author.length.clamp(0, 5))}'
                                      : name,
                              style: Theme.of(context).textTheme.labelMedium)),
                      if (canDelete || !mine)
                        PopupMenuButton<_ForumAction>(
                          padding: EdgeInsets.zero,
                          tooltip: 'Actions sur le message',
                          icon: const Icon(Icons.more_horiz),
                          enabled: !message.metadata.hasPendingWrites,
                          onSelected: (action) => _moderate(action, message),
                          itemBuilder: (_) => [
                            if (!mine && widget.messageId == null) ...[
                              const PopupMenuItem(
                                value: _ForumAction.report,
                                child: Text('Signaler'),
                              ),
                              const PopupMenuItem(
                                value: _ForumAction.block,
                                child: Text('Bloquer l’utilisateur'),
                              ),
                            ],
                            if (canDelete)
                              const PopupMenuItem(
                                value: _ForumAction.delete,
                                child: Text('Supprimer'),
                              ),
                          ],
                        ),
                    ],
                  ),
                  if (seconds > 0)
                    _voiceButton(
                        message.id,
                        seconds,
                        () => widget.room
                            .readVoice(message.id, data['voiceChunks'] as int))
                  else
                    SelectableText(data['text'] as String),
                  Text(time, style: Theme.of(context).textTheme.labelSmall),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _input() {
    final draft = _draft;
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: _recording
              ? Row(
                  children: [
                    IconButton(
                      tooltip: 'Annuler l’enregistrement',
                      onPressed: () => _finishRecording(discard: true),
                      icon: const Icon(Icons.delete_outline),
                    ),
                    Expanded(
                        child:
                            Text('Enregistrement · ${_time(_seconds)} / 1:00')),
                    IconButton.filled(
                      tooltip: 'Arrêter l’enregistrement',
                      onPressed: _finishRecording,
                      icon: const Icon(Icons.stop),
                    ),
                  ],
                )
              : draft != null
                  ? Row(
                      children: [
                        IconButton(
                          tooltip: 'Supprimer le brouillon vocal',
                          onPressed: _busy || _loadingVoice
                              ? null
                              : () async {
                                  if (_playing == 'draft') {
                                    await _stopPlayback();
                                  }
                                  if (mounted) setState(() => _draft = null);
                                },
                          icon: const Icon(Icons.delete_outline),
                        ),
                        Expanded(
                            child: _voiceButton('draft', draft.seconds,
                                () async => draft.bytes)),
                        IconButton.filled(
                          tooltip: 'Envoyer le vocal',
                          onPressed: _busy || _loadingVoice ? null : _send,
                          icon: _busy
                              ? const SizedBox.square(
                                  dimension: 16,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.send),
                        ),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _composer,
                            enabled: !_busy,
                            minLines: 1,
                            maxLines: 4,
                            maxLength: 2000,
                            decoration: const InputDecoration(
                              hintText: 'Écrire un message',
                              border: OutlineInputBorder(),
                              counterText: '',
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Enregistrer un vocal',
                          onPressed:
                              _busy || _loadingVoice ? null : _startRecording,
                          icon: const Icon(Icons.mic_none),
                        ),
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _composer,
                          builder: (context, value, _) => IconButton.filled(
                            tooltip: 'Envoyer le message',
                            onPressed: _busy ||
                                    _loadingVoice ||
                                    value.text.trim().isEmpty
                                ? null
                                : _send,
                            icon: const Icon(Icons.send),
                          ),
                        ),
                      ],
                    ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Expanded(
            child: widget.messageId != null
                ? _messageList(const {})
                : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: _blockedUsers,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(
                          child: Text(
                              'Impossible de charger les utilisateurs bloqués.'),
                        );
                      }
                      final blocks = snapshot.data?.docs;
                      if (blocks == null) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return _messageList({
                        for (final block in blocks)
                          block.data()['author'] as String,
                      });
                    },
                  ),
          ),
          if (_busy) const LinearProgressIndicator(),
          if (widget.messageId == null) _input(),
        ],
      ),
    );
  }

  Widget _messageList(Set<String> blocked) =>
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _messages,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
                child: Text('Impossible de charger la discussion.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final allMessages = snapshot.data!.docs;
          final messages = allMessages
              .where(
                (message) => !blocked.contains(message.data()['authorId']),
              )
              .toList();
          final canLoadMore =
              widget.messageId == null && allMessages.length == _limit;
          if (messages.isEmpty && !canLoadMore) {
            return Center(
                child: Text(widget.messageId != null
                    ? 'Ce message a été supprimé ou est indisponible.'
                    : allMessages.isEmpty
                        ? 'Commencez la discussion.'
                        : 'Aucun message visible.'));
          }
          return ListView.builder(
            controller: _scroll,
            reverse: true,
            padding: const EdgeInsets.all(12),
            itemCount: messages.length + (canLoadMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == messages.length) {
                return TextButton(
                  onPressed: () => setState(() {
                    _limit += _pageSize;
                    _messages = widget.room.messages(_limit);
                  }),
                  child: const Text('Afficher les messages précédents'),
                );
              }
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: _bubble(messages[index]),
              );
            },
          );
        },
      );
}
