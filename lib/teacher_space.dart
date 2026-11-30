import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

const teachingSubjects = {
  'theologie_aqida': 'Théologie (Aqida)',
  'histoires_prophetes': 'Histoires des prophètes',
  'sirah_nabawiyyah': 'Vie du Prophète (Sirah)',
  'tafsir': 'Coran et exégèse (Tafsir)',
  'fiqh_maliki': 'Jurisprudence malikite (Fiqh Maliki)',
  'ulum_hadith': 'Sciences du hadith',
  'langue_arabe': 'Langue arabe',
  'al_akhdari': 'Al Akhdari',
};

const teacherAttachmentLimit = 20 * 1024 * 1024;
const teacherAttachmentTypes = {
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'png': 'image/png',
  'webp': 'image/webp',
  'mp3': 'audio/mpeg',
  'm4a': 'audio/mp4',
  'aac': 'audio/aac',
  'wav': 'audio/wav',
  'ogg': 'audio/ogg',
  'mp4': 'video/mp4',
  'm4v': 'video/mp4',
  'mov': 'video/quicktime',
  'webm': 'video/webm',
};

class TeacherSpace {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get teachers =>
      _db.collection('teacherDirectory');
  CollectionReference<Map<String, dynamic>> get access =>
      _db.collection('teacherAccess');
  CollectionReference<Map<String, dynamic>> get submissions =>
      _db.collection('teacherSubmissions');

  Reference attachment(String studentId, String submissionId) =>
      FirebaseStorage.instance
          .ref('teacherSubmissions/$studentId/$submissionId/attachment');

  Future<void> setTeacher(String email, String name,
      {required Set<String> subjects}) async {
    final account = access.doc(email);
    final newTeacher = teachers.doc();
    await _db.runTransaction((transaction) async {
      final previous = (await transaction.get(account)).data();
      final teacherId = previous?['teacherId'] as String? ?? newTeacher.id;
      final directoryEntry = teachers.doc(teacherId);
      transaction.set(account, {
        'teacherId': teacherId,
        'name': name,
        'subjects': subjects.toList(),
      });
      if (subjects.isNotEmpty) {
        transaction.set(directoryEntry, {
          'name': name,
          'subjects': subjects.toList(),
        });
      } else {
        transaction.delete(directoryEntry);
      }
    });
  }

  Future<void> submit({
    required User student,
    required String teacherId,
    required String subjectId,
    required String kind,
    required int lesson,
    required String message,
    required String fileName,
    required String fileType,
    required Uint8List? bytes,
  }) async {
    final email = student.email;
    if (email == null) throw StateError('The student account has no email');
    final document = submissions.doc();
    final file = attachment(student.uid, document.id);
    try {
      if (bytes != null) {
        await file.putData(bytes, SettableMetadata(contentType: fileType));
      }
      await document.set({
        'studentId': student.uid,
        'studentEmail': email,
        'teacherId': teacherId,
        'subjectId': subjectId,
        'kind': kind,
        'lesson': lesson,
        'message': message,
        'fileName': fileName,
        'fileType': fileType,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      if (bytes != null) {
        try {
          await file.delete();
        } on FirebaseException {
          // Storage rejects deletion after the submission has been saved.
        }
      }
      rethrow;
    }
  }
}
