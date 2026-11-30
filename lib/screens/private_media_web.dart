import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';

Future<Uint8List?> readPrivateAttachment(
    Reference reference, int maxBytes) async {
  final token = await FirebaseAuth.instance.currentUser?.getIdToken();
  if (token == null) throw StateError('An authenticated account is required');
  final uri = Uri(
    scheme: 'https',
    host: 'firebasestorage.googleapis.com',
    pathSegments: ['v0', 'b', reference.bucket, 'o', reference.fullPath],
    queryParameters: {'alt': 'media'},
  );
  // The web Storage SDK's getData uses a shareable download URL.
  final client = http.Client();
  try {
    final request = http.Request('GET', uri)
      ..headers['Authorization'] = 'Firebase $token';
    final response = await client.send(request);
    if (response.statusCode != 200) throw StateError('Attachment unavailable');
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in response.stream) {
      if (bytes.length + chunk.length > maxBytes) return null;
      bytes.add(chunk);
    }
    return bytes.takeBytes();
  } finally {
    client.close();
  }
}

Future<(Uri, Future<void> Function())> preparePrivateMedia(
        Uint8List bytes, String mimeType, String fileName) async =>
    (Uri.dataFromBytes(bytes, mimeType: mimeType), () async {});

VideoPlayerController privateVideoController(
        Uri uri, VideoPlayerOptions options) =>
    VideoPlayerController.networkUrl(uri, videoPlayerOptions: options);
