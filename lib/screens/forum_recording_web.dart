import 'dart:js_interop';

@JS('URL.revokeObjectURL')
external void _revokeObjectUrl(JSString url);

Future<String> newRecordingPath() async => 'forum.wav';

Future<void> removeRecording(String path) async {
  if (path.startsWith('blob:')) _revokeObjectUrl(path.toJS);
}
