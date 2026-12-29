import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/theme/melodix_theme.dart';
import 'package:melodix/features/search/search_result.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

/// Reproductor oficial de YouTube: el IFrame permanece visible.
/// El audio de YouTube no se envía al reproductor nativo.
class YoutubeWatchScreen extends StatefulWidget {
  const YoutubeWatchScreen({super.key, required this.result});

  final SearchResult result;

  @override
  State<YoutubeWatchScreen> createState() => _YoutubeWatchScreenState();
}

class _YoutubeWatchScreenState extends State<YoutubeWatchScreen> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    // IFrame oficial visible, con controles de YouTube. Sin cubiertas ni audio extraído.
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.result.videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        mute: false,
        captionLanguage: 'es',
        interfaceLanguage: 'es',
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_controller.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    return Scaffold(
      backgroundColor: MelodixColors.background,
      appBar: AppBar(
        title: const Text('Reproduciendo'),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            YoutubePlayer(
              controller: _controller,
              aspectRatio: 16 / 9,
              backgroundColor: MelodixColors.background,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      result.channelTitle,
                      style: const TextStyle(
                        color: MelodixColors.muted,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Reproducción oficial de YouTube. Pueden aparecer anuncios.',
                      style: TextStyle(
                        color: MelodixColors.tabMuted,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
