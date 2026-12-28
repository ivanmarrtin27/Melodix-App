import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:material_ui/material_ui.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.audioHandler});

  final AudioHandler audioHandler;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  Timer? _positionTicker;

  AudioHandler get audioHandler => widget.audioHandler;

  @override
  void initState() {
    super.initState();
    _positionTicker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _positionTicker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFF12080C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A0B10),
        title: const Text('Melodix'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Image.asset(
              'assets/logo.png',
              height: 120,
              semanticLabel: 'Logo de Melodix',
            ),
            const SizedBox(height: 16),
            StreamBuilder<MediaItem?>(
              stream: audioHandler.mediaItem,
              initialData: audioHandler.mediaItem.value,
              builder: (context, snapshot) {
                final item = snapshot.data;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      Text(
                        item?.title ?? 'Sin pista',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item?.artist ?? 'Lista de demostración',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            StreamBuilder<PlaybackState>(
              stream: audioHandler.playbackState,
              initialData: audioHandler.playbackState.value,
              builder: (context, snapshot) {
                final state = snapshot.data;
                final position = state?.position ?? Duration.zero;
                return StreamBuilder<MediaItem?>(
                  stream: audioHandler.mediaItem,
                  initialData: audioHandler.mediaItem.value,
                  builder: (context, itemSnapshot) {
                    final duration =
                        itemSnapshot.data?.duration ?? Duration.zero;
                    final maxMs = duration.inMilliseconds <= 0
                        ? 1.0
                        : duration.inMilliseconds.toDouble();
                    final value = position.inMilliseconds
                        .clamp(0, maxMs.toInt())
                        .toDouble();
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          Slider(
                            value: value,
                            max: maxMs,
                            onChanged: duration == Duration.zero
                                ? null
                                : (next) {
                                    audioHandler.seek(
                                      Duration(milliseconds: next.round()),
                                    );
                                  },
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _formatDuration(position),
                                  style: const TextStyle(color: Colors.white70),
                                ),
                                Text(
                                  _formatDuration(duration),
                                  style: const TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 8),
            StreamBuilder<PlaybackState>(
              stream: audioHandler.playbackState,
              initialData: audioHandler.playbackState.value,
              builder: (context, snapshot) {
                final state = snapshot.data;
                final playing = state?.playing ?? false;
                final processing = state?.processingState;
                final busy = processing == AudioProcessingState.loading ||
                    processing == AudioProcessingState.buffering;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Anterior',
                      iconSize: 40,
                      color: Colors.white,
                      onPressed: audioHandler.skipToPrevious,
                      icon: const Icon(Icons.skip_previous),
                    ),
                    const SizedBox(width: 12),
                    if (busy)
                      const SizedBox(
                        width: 72,
                        height: 72,
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else
                      IconButton(
                        tooltip: playing ? 'Pausa' : 'Reproducir',
                        iconSize: 72,
                        color: const Color(0xFFE5394A),
                        onPressed:
                            playing ? audioHandler.pause : audioHandler.play,
                        icon: Icon(
                          playing
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_filled,
                        ),
                      ),
                    const SizedBox(width: 12),
                    IconButton(
                      tooltip: 'Siguiente',
                      iconSize: 40,
                      color: Colors.white,
                      onPressed: audioHandler.skipToNext,
                      icon: const Icon(Icons.skip_next),
                    ),
                  ],
                );
              },
            ),
            StreamBuilder<PlaybackState>(
              stream: audioHandler.playbackState,
              initialData: audioHandler.playbackState.value,
              builder: (context, snapshot) {
                if (snapshot.data?.processingState !=
                    AudioProcessingState.error) {
                  return const SizedBox.shrink();
                }
                return const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'No se pudo reproducir el audio. Comprueba la conexión.',
                    style: TextStyle(color: Color(0xFFFF8A80)),
                    textAlign: TextAlign.center,
                  ),
                );
              },
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Lista de demostración',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<List<MediaItem>>(
                stream: audioHandler.queue,
                initialData: audioHandler.queue.value,
                builder: (context, queueSnapshot) {
                  final items = queueSnapshot.data ?? const <MediaItem>[];
                  return StreamBuilder<MediaItem?>(
                    stream: audioHandler.mediaItem,
                    initialData: audioHandler.mediaItem.value,
                    builder: (context, itemSnapshot) {
                      final currentId = itemSnapshot.data?.id;
                      return ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final selected = item.id == currentId;
                          return ListTile(
                            selected: selected,
                            selectedTileColor: const Color(0x33E5394A),
                            leading: Icon(
                              selected
                                  ? Icons.equalizer
                                  : Icons.music_note_outlined,
                              color: selected
                                  ? const Color(0xFFE5394A)
                                  : Colors.white70,
                            ),
                            title: Text(
                              item.title,
                              style: const TextStyle(color: Colors.white),
                            ),
                            subtitle: Text(
                              item.artist ?? '',
                              style: const TextStyle(color: Colors.white70),
                            ),
                            onTap: () async {
                              await audioHandler.skipToQueueItem(index);
                              await audioHandler.play();
                            },
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hours = duration.inHours;
    if (hours > 0) {
      return '$hours:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }
}
