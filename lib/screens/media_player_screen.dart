import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:video_player/video_player.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../services/course_playback.dart';

import 'private_media_web.dart' if (dart.library.io) 'private_media_io.dart';

class MediaPlayerScreen extends StatefulWidget {
  final String title;
  final String mediaUrl;
  final bool isVideo;
  final bool requireCompletion;
  final Uri? privateSource;

  const MediaPlayerScreen({
    super.key,
    required this.title,
    required this.mediaUrl,
    required this.isVideo,
    this.requireCompletion = false,
    this.privateSource,
  });

  @override
  State<MediaPlayerScreen> createState() => _MediaPlayerScreenState();
}

class _MediaPlayerScreenState extends State<MediaPlayerScreen>
    with WidgetsBindingObserver {
  late final VideoPlayerController _video;
  late final AudioPlayer _audio;
  late final Future<void> _initialized;
  bool _completed = false;
  bool _keepAwake = false;
  Duration _furthestPosition = Duration.zero;
  StreamSubscription<PlayerState>? _audioState;
  StreamSubscription<Duration>? _audioPosition;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final source = widget.privateSource;
    final videoOptions = VideoPlayerOptions(allowBackgroundPlayback: true);
    if (widget.isVideo) {
      _video = source == null
          ? VideoPlayerController.networkUrl(Uri.parse(widget.mediaUrl),
              videoPlayerOptions: videoOptions)
          : privateVideoController(source, videoOptions);
      _initialized = _video.initialize();
      _video.setLooping(!widget.requireCompletion);
      _video.addListener(_onVideoChanged);
    } else {
      _audio = AudioPlayer();
      _audioState = _audio.playerStateStream.listen((state) {
        final ended = state.processingState == ProcessingState.completed;
        if (ended) _completed = true;
        final playing = state.playing && !ended;
        CoursePlayback.instance
            ?.update(this, playing: playing, finished: ended);
      });
      _audioPosition = _audio.positionStream.listen(_recordPosition);
      final uri = Uri.tryParse(widget.mediaUrl);
      _initialized = source != null
          ? _audio.setAudioSource(AudioSource.uri(source))
          : uri?.hasScheme == true
              ? _audio.setUrl(widget.mediaUrl)
              : _audio.setAsset(widget.mediaUrl);
    }
    CoursePlayback.instance?.attach(
      this,
      title: source == null ? widget.title : 'Sakina Academy',
      play: widget.isVideo ? _video.play : _playAudio,
      pause: widget.isVideo ? _video.pause : _audio.pause,
    );
  }

  Future<void> _playAudio() async {
    if (_audio.processingState == ProcessingState.completed) {
      await _audio.seek(Duration.zero);
    }
    if (mounted) await _audio.play();
  }

  void _onVideoChanged() {
    if (_video.value.isCompleted && _video.value.duration > Duration.zero) {
      _completed = true;
    }
    _recordPosition(_video.value.position);
    final playing = _video.value.isPlaying && !_video.value.hasError;
    _updateWakeLock(playing);
    CoursePlayback.instance?.update(
      this,
      playing: playing,
      finished: _video.value.isCompleted || _video.value.hasError,
    );
    setState(() {});
  }

  void _recordPosition(Duration position) {
    if (position > _furthestPosition) _furthestPosition = position;
  }

  void _updateWakeLock(bool playing) {
    final active =
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    final keepAwake = active && playing;
    if (_keepAwake == keepAwake) return;
    _keepAwake = keepAwake;
    unawaited(_toggleWakeLock(keepAwake));
  }

  Future<void> _toggleWakeLock(bool enabled) async {
    try {
      await WakelockPlus.toggle(enable: enabled);
    } catch (error) {
      // Some browsers and devices can deny requests to keep the screen awake.
      debugPrint('Screen wake lock unavailable: $error');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (widget.isVideo) {
      _updateWakeLock(_video.value.isPlaying && !_video.value.hasError);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _updateWakeLock(false);
    CoursePlayback.instance?.detach(this);
    if (widget.isVideo) {
      _video.removeListener(_onVideoChanged);
      _video.dispose();
    } else {
      _audioState?.cancel();
      _audioPosition?.cancel();
      _audio.dispose();
    }
    super.dispose();
  }

  Widget _completionButton(bool completed) {
    if (!widget.requireCompletion) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.all(16),
      child: FilledButton.icon(
        onPressed: completed ? () => Navigator.pop(context, true) : null,
        icon: const Icon(Icons.check),
        label: const Text('Valider la lecture complète'),
      ),
    );
  }

  Widget _positionSlider(
    Duration position,
    Duration duration,
    Future<void> Function(Duration) seek,
  ) {
    final limit =
        widget.requireCompletion && !_completed && _furthestPosition < duration
            ? _furthestPosition
            : duration;
    return _PlaybackPosition(
      position: position,
      duration: duration,
      seekLimit: limit,
      seek: seek,
    );
  }

  Widget _speedControl(double speed, Future<void> Function(double) setSpeed) {
    return PopupMenuButton<double>(
      tooltip: 'Vitesse de lecture',
      initialValue: speed,
      onSelected: setSpeed,
      itemBuilder: (context) => [
        for (final rate in [0.5, 0.75, 1.0, 1.25, 1.5, 2.0])
          PopupMenuItem(value: rate, child: Text('$rate?')),
      ],
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text('$speed?'),
      ),
    );
  }

  Widget _buildVideo() {
    if (_video.value.hasError) {
      return const Text('La vidéo ne peut pas être lue.');
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: _video.value.aspectRatio,
          child: VideoPlayer(_video),
        ),
        _positionSlider(
            _video.value.position, _video.value.duration, _video.seekTo),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filled(
              tooltip: _video.value.isPlaying ? 'Mettre en pause' : 'Lire',
              icon:
                  Icon(_video.value.isPlaying ? Icons.pause : Icons.play_arrow),
              onPressed: () async {
                if (_video.value.isPlaying) {
                  await _video.pause();
                } else {
                  await _video.play();
                }
              },
            ),
            _speedControl(_video.value.playbackSpeed, _video.setPlaybackSpeed),
          ],
        ),
        _completionButton(_completed),
      ],
    );
  }

  Widget _buildAudio() {
    return StreamBuilder<PlayerState>(
      stream: _audio.playerStateStream,
      builder: (context, snapshot) {
        final completed =
            snapshot.data?.processingState == ProcessingState.completed;
        final playing = snapshot.data?.playing == true && !completed;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.audiotrack, size: 100, color: Colors.teal),
            const SizedBox(height: 20),
            Text(widget.title, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            StreamBuilder<Duration>(
              stream: _audio.positionStream,
              builder: (context, position) {
                return _positionSlider(
                  position.data ?? Duration.zero,
                  _audio.duration ?? Duration.zero,
                  _audio.seek,
                );
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filled(
                  tooltip: playing ? 'Mettre en pause' : 'Lire',
                  icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                  onPressed: () async {
                    if (playing) {
                      await _audio.pause();
                    } else {
                      await _playAudio();
                    }
                  },
                ),
                StreamBuilder<double>(
                  stream: _audio.speedStream,
                  builder: (context, speed) => _speedControl(
                      speed.data ?? _audio.speed, _audio.setSpeed),
                ),
              ],
            ),
            _completionButton(_completed || completed),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), backgroundColor: Colors.teal),
      body: Center(
        child: FutureBuilder<void>(
          future: _initialized,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Impossible de charger le média.'),
              );
            }
            if (snapshot.connectionState != ConnectionState.done) {
              return const CircularProgressIndicator();
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: widget.isVideo ? _buildVideo() : _buildAudio(),
            );
          },
        ),
      ),
    );
  }
}

class _PlaybackPosition extends StatefulWidget {
  const _PlaybackPosition({
    required this.position,
    required this.duration,
    required this.seekLimit,
    required this.seek,
  });

  final Duration position;
  final Duration duration;
  final Duration seekLimit;
  final Future<void> Function(Duration) seek;

  @override
  State<_PlaybackPosition> createState() => _PlaybackPositionState();
}

class _PlaybackPositionState extends State<_PlaybackPosition> {
  double? _dragPosition;

  @override
  Widget build(BuildContext context) {
    final duration = widget.duration.inMilliseconds.toDouble();
    if (duration <= 0) return const SizedBox.shrink();

    final limit = widget.seekLimit.inMilliseconds.toDouble();
    final position =
        (_dragPosition ?? widget.position.inMilliseconds.toDouble())
            .clamp(0.0, duration);

    return Column(
      children: [
        Slider(
          value: position,
          max: duration,
          semanticFormatterCallback: (value) => _time(value.round()),
          onChanged: limit > 0
              ? (value) =>
                  setState(() => _dragPosition = value.clamp(0.0, limit))
              : null,
          onChangeEnd: (value) async {
            try {
              await widget.seek(
                  Duration(milliseconds: value.clamp(0.0, limit).round()));
            } finally {
              if (mounted) setState(() => _dragPosition = null);
            }
          },
        ),
        if (widget.seekLimit < widget.duration)
          const Text('Tu peux revenir aux passages d?j? lus.'),
        Text('${_time(position.round())} / ${_time(duration.round())}'),
      ],
    );
  }

  String _time(int milliseconds) {
    final seconds = milliseconds ~/ 1000;
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }
}
