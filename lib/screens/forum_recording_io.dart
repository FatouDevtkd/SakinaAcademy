import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

Future<String> newRecordingPath() async {
  final directory = await getTemporaryDirectory();
  return '${directory.path}${Platform.pathSeparator}forum-${const Uuid().v4()}.wav';
}

Future<void> removeRecording(String path) async {
  final file = File(path);
  if (await file.exists()) await file.delete();
}
