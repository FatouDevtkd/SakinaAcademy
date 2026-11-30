import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

const _chunkSize = 512 * 1024;
const forumVoiceLimit = 6 * _chunkSize;

class ForumRoom {
  final String id;
  final User user;

  ForumRoom(this.id, this.user);

  CollectionReference<Map<String, dynamic>> get _messages =>
      FirebaseFirestore.instance
          .collection('forum')
          .doc(id)
          .collection('messages');

  Stream<QuerySnapshot<Map<String, dynamic>>> messages(int limit) =>
      _messages.orderBy('createdAt', descending: true).limit(limit).snapshots();

  Future<Uint8List> readVoice(String message, int chunkCount) async {
    if (chunkCount < 1 || chunkCount > 6) {
      throw StateError('Invalid voice chunk count');
    }
    final chunks = await Future.wait([
      for (var index = 0; index < chunkCount; index++)
        _messages.doc(message).collection('voice').doc('$index').get(),
    ]);
    final bytes = BytesBuilder(copy: false);
    for (final chunk in chunks) {
      final blob = chunk.data()?['bytes'];
      if (blob is! Blob || bytes.length + blob.bytes.length > forumVoiceLimit) {
        throw StateError('Invalid voice message');
      }
      bytes.add(blob.bytes);
    }
    return bytes.takeBytes();
  }

  Future<void> send({
    String text = '',
    Uint8List? audio,
    int seconds = 0,
  }) async {
    final claims = (await user.getIdTokenResult()).claims;
    final name = claims?['name'];
    final message = _messages.doc();
    final batch = FirebaseFirestore.instance.batch();
    final chunkCount =
        audio == null ? 0 : (audio.length + _chunkSize - 1) ~/ _chunkSize;
    if (audio != null &&
        (audio.length <= 44 || audio.length > forumVoiceLimit)) {
      throw ArgumentError('Invalid voice length');
    }
    batch.set(message, {
      'authorId': user.uid,
      'authorName': name is String && name.length <= 80 ? name : '',
      'text': text,
      'voiceSeconds': seconds,
      'voiceChunks': chunkCount,
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (audio != null) {
      for (var index = 0; index < chunkCount; index++) {
        final start = index * _chunkSize;
        final end = (start + _chunkSize).clamp(0, audio.length);
        batch.set(message.collection('voice').doc('$index'), {
          'bytes': Blob(Uint8List.sublistView(audio, start, end)),
        });
      }
    }
    await batch.commit();
  }

  Future<void> delete(
      QueryDocumentSnapshot<Map<String, dynamic>> message) async {
    final batch = FirebaseFirestore.instance.batch();
    final chunkCount = message.data()['voiceChunks'] as int;
    for (var index = 0; index < chunkCount; index++) {
      batch.delete(message.reference.collection('voice').doc('$index'));
    }
    batch.delete(message.reference);
    await batch.commit();
  }
}
