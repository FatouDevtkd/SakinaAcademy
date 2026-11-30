import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

Future<Uint8List?> readPrivateAttachment(Reference reference, int maxBytes) =>
    reference.getData(maxBytes);

Future<(Uri, Future<void> Function())> preparePrivateMedia(
    Uint8List bytes, String mimeType, String fileName) async {
  final directory = await (await getTemporaryDirectory()).createTemp('sakina-');
  final extension =
      RegExp(r'\.[a-zA-Z0-9]{1,5}$').firstMatch(fileName)?.group(0) ?? '';
  final file =
      File('${directory.path}${Platform.pathSeparator}attachment$extension');
  Future<void> cleanup() => directory.delete(recursive: true);
  try {
    await file.writeAsBytes(bytes);
    return (file.uri, cleanup);
  } catch (_) {
    await cleanup();
    rethrow;
  }
}

VideoPlayerController privateVideoController(
        Uri uri, VideoPlayerOptions options) =>
    VideoPlayerController.file(File.fromUri(uri), videoPlayerOptions: options);
