import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StudentProgress {
  static CollectionReference<Map<String, dynamic>> validations(String userId) =>
      FirebaseFirestore.instance
          .collection('studentProgress')
          .doc(userId)
          .collection('validations');

  static void record({
    required String userId,
    required String courseId,
    required String episodeId,
    required bool quiz,
  }) {
    if (userId == 'guest' || Firebase.apps.isEmpty) return;
    unawaited(_save(userId, courseId, episodeId, quiz, dated: true)
        .catchError((Object error) =>
            _save(userId, courseId, episodeId, quiz, dated: false))
        .catchError(
          (Object error) =>
              debugPrint('Progression : synchronisation indisponible.'),
        ));
  }

  static Future<void> _save(
    String userId,
    String courseId,
    String episodeId,
    bool quiz, {
    required bool dated,
  }) async {
    final kind = quiz ? 'quiz' : 'reading';
    final id = base64Url.encode(utf8.encode('$courseId|$episodeId|$kind'));
    final doc = validations(userId).doc(id);
    final data = {
      'courseId': courseId,
      'episodeId': episodeId,
      'kind': kind,
    };
    if (!dated) {
      // Merge without a date preserves the true date when an event already exists.
      await doc.set(data, SetOptions(merge: true));
      return;
    }
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final current = (await transaction.get(doc)).data();
      if (current?['recordedAt'] != null) return;
      transaction.set(doc, {
        ...data,
        'recordedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  static Future<void> importLocal(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    final imported = 'progress-import-v1.$userId';
    if (preferences.getBool(imported) == true) return;
    final prefix = 'episode-progress.$userId.';
    final tasks = <Future<void> Function()>[];
    for (final key
        in preferences.getKeys().where((key) => key.startsWith(prefix))) {
      final entry = key.substring(prefix.length);
      final separator = entry.indexOf('.');
      if (separator <= 0 || separator == entry.length - 1) continue;
      final courseId = entry.substring(0, separator);
      final episodeId = entry.substring(separator + 1);
      final status = preferences.getInt(key) ?? 0;
      if (status > 0) {
        tasks
            .add(() => _save(userId, courseId, episodeId, false, dated: false));
      }
      if (status > 1) {
        tasks.add(() => _save(userId, courseId, episodeId, true, dated: false));
      }
    }

    final current = SharedPreferencesAsync();
    final readingPrefix = 'published-course-reading.$userId.';
    final quizPrefix = 'tafsir-episode-completed.$userId.';
    for (final key in await current.getKeys()) {
      if (key.startsWith(readingPrefix) && await current.getBool(key) == true) {
        final episodeId = key.substring(readingPrefix.length);
        tasks.add(
            () => _save(userId, 'published', episodeId, false, dated: false));
      } else if (key.startsWith(quizPrefix) &&
          await current.getBool(key) == true) {
        final episodeId =
            key.substring(quizPrefix.length).replaceFirst(RegExp(r'[.]$'), '');
        tasks.add(
            () => _save(userId, 'published', episodeId, true, dated: false));
      }
    }
    for (var index = 0; index < tasks.length; index += 20) {
      await Future.wait(tasks.skip(index).take(20).map((run) => run()));
    }
    await preferences.setBool(imported, true);
  }
}
