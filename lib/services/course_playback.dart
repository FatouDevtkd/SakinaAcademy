import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';

class CoursePlayback extends BaseAudioHandler {
  static CoursePlayback? instance;

  static Future<void> initialize() async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return;
    }
    instance = await AudioService.init(
      builder: CoursePlayback.new,
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.sakinaacademy.app.course_playback',
        androidNotificationChannelName: 'Lecture des cours',
        androidStopForegroundOnPause: false,
      ),
    );
  }

  Object? _owner;
  Future<void> Function()? _play;
  Future<void> Function()? _pause;

  void attach(
    Object owner, {
    required String title,
    required Future<void> Function() play,
    required Future<void> Function() pause,
  }) {
    _owner = owner;
    _play = play;
    _pause = pause;
    mediaItem.add(MediaItem(id: 'sakina-course', title: title));
  }

  void update(Object owner, {required bool playing, required bool finished}) {
    if (_owner != owner) return;
    final previous = playbackState.value;
    if (finished ||
        (!playing && previous.processingState == AudioProcessingState.idle)) {
      if (previous.processingState != AudioProcessingState.idle) {
        playbackState.add(PlaybackState());
      }
      return;
    }
    if (previous.processingState == AudioProcessingState.ready &&
        previous.playing == playing) {
      return;
    }
    playbackState.add(PlaybackState(
      playing: playing,
      processingState: AudioProcessingState.ready,
      controls: [
        playing ? MediaControl.pause : MediaControl.play,
        MediaControl.stop
      ],
    ));
  }

  void detach(Object owner) {
    if (_owner != owner) return;
    _owner = null;
    _play = null;
    _pause = null;
    playbackState.add(PlaybackState());
    mediaItem.add(null);
  }

  @override
  Future<void> play() async => await _play?.call();

  @override
  Future<void> pause() async => await _pause?.call();

  @override
  Future<void> stop() async {
    final owner = _owner;
    try {
      await pause();
    } finally {
      if (_owner == owner) await super.stop();
    }
  }

  @override
  Future<void> onTaskRemoved() => stop();
}
