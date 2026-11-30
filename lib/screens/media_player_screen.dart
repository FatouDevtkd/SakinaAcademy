import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:video_player/video_player.dart';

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

class _MediaPlayerScreenState extends State<MediaPlayerScreen> {
  late final VideoPlayerController _video;
  late final AudioPlayer _audio;
  late final Future<void> _initialized;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    final source = widget.privateSource;
    if (widget.isVideo) {
      _video = source == null
          ? VideoPlayerController.networkUrl(Uri.parse(widget.mediaUrl))
          : privateVideoController(source);
      _initialized = _video.initialize();
      _video.setLooping(!widget.requireCompletion);
      _video.addListener(_onVideoChanged);
    } else {
      _audio = AudioPlayer();
      final uri = Uri.tryParse(widget.mediaUrl);
      _initialized = source != null
          ? _audio.setAudioSource(AudioSource.uri(source))
          : uri?.hasScheme == true
              ? _audio.setUrl(widget.mediaUrl)
              : _audio.setAsset(widget.mediaUrl);
    }
  }

  void _onVideoChanged() {
    if (_video.value.isCompleted && _video.value.duration > Duration.zero) {
      _completed = true;
    }
    setState(() {});
  }

  @override
  void dispose() {
    if (widget.isVideo) {
      _video.removeListener(_onVideoChanged);
      _video.dispose();
    } else {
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
        VideoProgressIndicator(_video,
            allowScrubbing: !widget.requireCompletion),
        IconButton.filled(
          tooltip: _video.value.isPlaying ? 'Mettre en pause' : 'Lire',
          icon: Icon(_video.value.isPlaying ? Icons.pause : Icons.play_arrow),
          onPressed: () async {
            if (_video.value.isPlaying) {
              await _video.pause();
            } else {
              await _video.play();
            }
          },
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
                final duration = _audio.duration?.inMilliseconds ?? 0;
                return LinearProgressIndicator(
                  value: duration > 0
                      ? ((position.data?.inMilliseconds ?? 0) / duration)
                          .clamp(0.0, 1.0)
                      : 0,
                );
              },
            ),
            IconButton.filled(
              tooltip: playing ? 'Mettre en pause' : 'Lire',
              icon: Icon(playing ? Icons.pause : Icons.play_arrow),
              onPressed: () async {
                if (playing) {
                  await _audio.pause();
                } else {
                  if (completed) await _audio.seek(Duration.zero);
                  if (mounted) await _audio.play();
                }
              },
            ),
            _completionButton(completed),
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
