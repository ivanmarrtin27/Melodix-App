import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import 'package:melodix/features/player/demo_playlist.dart';
import 'package:rxdart/rxdart.dart';

/// Handler de audio en segundo plano para una lista gapless de MP3/M4A remotos.
///
/// just_audio 0.10 marca [ConcatenatingAudioSource] como obsoleto a favor de
/// [AudioPlayer.setAudioSources], pero la fuente concatenada sigue siendo la
/// cola gapless en vivo del reproductor y se mantiene aquí para poder
/// añadir, quitar y reordenar ítems sin reiniciar la reproducción.
class AudioPlayerHandler extends BaseAudioHandler with SeekHandler {
  AudioPlayerHandler({List<MediaItem>? initialQueue})
      : _initialQueue = initialQueue ?? demoPlaylist {
    unawaited(_init());
  }

  final List<MediaItem> _initialQueue;
  final AudioPlayer _player = AudioPlayer();
  final Completer<void> _ready = Completer<void>();

  /// Lista gapless gestionada como fuente concatenada.
  // ignore: deprecated_member_use
  late final ConcatenatingAudioSource _playlist;

  Stream<List<IndexedAudioSource>> get _effectiveSequence => Rx.combineLatest3<
          List<IndexedAudioSource>?,
          List<int>?,
          bool,
          List<IndexedAudioSource>?>(
        _player.sequenceStream,
        _player.shuffleIndicesStream,
        _player.shuffleModeEnabledStream,
        (sequence, shuffleIndices, shuffleModeEnabled) {
          if (sequence == null) return <IndexedAudioSource>[];
          if (!shuffleModeEnabled) return sequence;
          if (shuffleIndices == null) return null;
          if (shuffleIndices.length != sequence.length) return null;
          return shuffleIndices.map((i) => sequence[i]).toList();
        },
      ).whereType<List<IndexedAudioSource>>();

  Future<void> get ready => _ready.future;

  Future<void> _init() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());

      // ignore: deprecated_member_use
      _playlist = ConcatenatingAudioSource(
        // Precarga los ítems vecinos para que Android/iOS/macOS puedan reproducir sin huecos.
        useLazyPreparation: false,
        children: _sourcesFromItems(_initialQueue),
      );

      _player.playbackEventStream.listen(
        _broadcastState,
        onError: (Object error, StackTrace stackTrace) {
          playbackState.add(
            playbackState.value.copyWith(
              processingState: AudioProcessingState.error,
              playing: false,
            ),
          );
        },
      );

      _player.errorStream.listen((error) {
        playbackState.add(
          playbackState.value.copyWith(
            processingState: AudioProcessingState.error,
            playing: false,
          ),
        );
      });

      _effectiveSequence
          .map(
            (sequence) => sequence
                .map((source) => source.tag)
                .whereType<MediaItem>()
                .toList(),
          )
          .listen(queue.add);

      Rx.combineLatest4<int?, List<MediaItem>, bool, List<int>?, MediaItem?>(
        _player.currentIndexStream,
        queue,
        _player.shuffleModeEnabledStream,
        _player.shuffleIndicesStream,
        (index, items, shuffleModeEnabled, shuffleIndices) {
          final queueIndex = _queueIndex(
            index,
            shuffleModeEnabled,
            shuffleIndices,
          );
          if (queueIndex == null ||
              queueIndex < 0 ||
              queueIndex >= items.length) {
            return null;
          }
          return items[queueIndex];
        },
      ).whereType<MediaItem>().distinct().listen(mediaItem.add);

      _player.durationStream.listen((duration) {
        final current = mediaItem.value;
        if (current == null || duration == null || current.duration == duration) {
          return;
        }
        final updated = current.copyWith(duration: duration);
        mediaItem.add(updated);
        final items = [...queue.value];
        final index = items.indexWhere((item) => item.id == current.id);
        if (index >= 0) {
          items[index] = updated;
          queue.add(items);
        }
      });

      _player.processingStateStream.listen((state) async {
        if (state == ProcessingState.completed) {
          await stop();
          await _player.seek(Duration.zero, index: 0);
        }
      });

      queue.add(_initialQueue);
      if (_initialQueue.isNotEmpty) {
        mediaItem.add(_initialQueue.first);
      }

      await _player.setAudioSource(_playlist);
      await _player.setLoopMode(LoopMode.off);
      _ready.complete();
    } catch (error, stackTrace) {
      if (!_ready.isCompleted) {
        _ready.completeError(error, stackTrace);
      }
      playbackState.add(
        playbackState.value.copyWith(
          processingState: AudioProcessingState.error,
          playing: false,
        ),
      );
    }
  }

  List<AudioSource> _sourcesFromItems(List<MediaItem> items) {
    return items.map(_sourceFromItem).toList();
  }

  AudioSource _sourceFromItem(MediaItem item) {
    return AudioSource.uri(Uri.parse(item.id), tag: item);
  }

  int? _queueIndex(
    int? currentIndex,
    bool shuffleModeEnabled,
    List<int>? shuffleIndices,
  ) {
    final effectiveIndices = _player.effectiveIndices;
    if (effectiveIndices.isEmpty) return currentIndex;
    final shuffleIndicesInv = List<int>.filled(effectiveIndices.length, 0);
    for (var i = 0; i < effectiveIndices.length; i++) {
      shuffleIndicesInv[effectiveIndices[i]] = i;
    }
    if (shuffleModeEnabled &&
        currentIndex != null &&
        currentIndex < shuffleIndicesInv.length) {
      return shuffleIndicesInv[currentIndex];
    }
    return currentIndex;
  }

  @override
  Future<void> play() async {
    await ready;
    final session = await AudioSession.instance;
    if (!await session.setActive(true)) {
      return;
    }
    await _player.play();
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() async {
    await _player.stop();
    await playbackState.firstWhere(
      (state) => state.processingState == AudioProcessingState.idle,
    );
  }

  @override
  Future<void> skipToNext() => _player.seekToNext();

  @override
  Future<void> skipToPrevious() => _player.seekToPrevious();

  @override
  Future<void> skipToQueueItem(int index) async {
    await ready;
    if (index < 0 || index >= _playlist.length) return;
    final shuffleIndices = _player.shuffleIndices;
    final playIndex = _player.shuffleModeEnabled && index < shuffleIndices.length
        ? shuffleIndices[index]
        : index;
    await _player.seek(Duration.zero, index: playIndex);
  }

  @override
  Future<void> addQueueItem(MediaItem mediaItem) async {
    await ready;
    await _playlist.add(_sourceFromItem(mediaItem));
  }

  @override
  Future<void> addQueueItems(List<MediaItem> mediaItems) async {
    await ready;
    await _playlist.addAll(_sourcesFromItems(mediaItems));
  }

  @override
  Future<void> insertQueueItem(int index, MediaItem mediaItem) async {
    await ready;
    await _playlist.insert(index, _sourceFromItem(mediaItem));
  }

  @override
  Future<void> updateQueue(List<MediaItem> queue) async {
    await ready;
    await _playlist.clear();
    await _playlist.addAll(_sourcesFromItems(queue));
  }

  @override
  Future<void> removeQueueItem(MediaItem mediaItem) async {
    await ready;
    final index = queue.value.indexWhere((item) => item.id == mediaItem.id);
    if (index < 0) return;
    await removeQueueItemAt(index);
  }

  @override
  Future<void> removeQueueItemAt(int index) async {
    await ready;
    if (index < 0 || index >= _playlist.length) return;
    await _playlist.removeAt(index);
  }

  Future<void> moveQueueItem(int currentIndex, int newIndex) async {
    await ready;
    await _playlist.move(currentIndex, newIndex);
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    playbackState.add(playbackState.value.copyWith(repeatMode: repeatMode));
    await _player.setLoopMode(LoopMode.values[repeatMode.index]);
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    final enabled = shuffleMode == AudioServiceShuffleMode.all;
    if (enabled) {
      await _player.shuffle();
    }
    playbackState.add(playbackState.value.copyWith(shuffleMode: shuffleMode));
    await _player.setShuffleModeEnabled(enabled);
  }

  void _broadcastState(PlaybackEvent event) {
    final playing = _player.playing;
    final queueIndex = _queueIndex(
      event.currentIndex,
      _player.shuffleModeEnabled,
      _player.shuffleIndices,
    );
    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.stop,
          MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        androidCompactActionIndices: const [0, 1, 3],
        processingState: const {
          ProcessingState.idle: AudioProcessingState.idle,
          ProcessingState.loading: AudioProcessingState.loading,
          ProcessingState.buffering: AudioProcessingState.buffering,
          ProcessingState.ready: AudioProcessingState.ready,
          ProcessingState.completed: AudioProcessingState.completed,
        }[_player.processingState]!,
        playing: playing,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
        queueIndex: queueIndex,
      ),
    );
  }
}
