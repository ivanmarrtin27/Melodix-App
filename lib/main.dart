import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/app.dart';
import 'package:melodix/features/player/audio_player_handler.dart';
import 'package:permission_handler/permission_handler.dart';

export 'package:melodix/app.dart';

late AudioHandler audioHandler;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
    JustAudioMediaKit.ensureInitialized();
  }

  await _requestNotificationPermission();

  // Native demo player stays initialized. Startup UI is login/tabs, not the
  // player. YouTube audio is never sent to this handler.
  audioHandler = await _initAudioHandler();
  runApp(const ProviderScope(child: MelodixApp()));
}

Future<void> _requestNotificationPermission() async {
  if (kIsWeb || !Platform.isAndroid) return;
  await Permission.notification.request();
}

Future<AudioHandler> _initAudioHandler() async {
  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS)) {
    return AudioService.init(
      builder: AudioPlayerHandler.new,
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.melodix.melodix.channel.audio',
        androidNotificationChannelName: 'Reproducción de Melodix',
        androidNotificationChannelDescription:
            'Controles de la lista de reproducción',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
        androidNotificationIcon: 'mipmap/ic_launcher',
        notificationColor: Color(0xFF3DFF8A),
      ),
    );
  }

  // Desktop builds keep a local handler so the same UI can be exercised
  // without lock-screen integration, which audio_service does not provide
  // on Windows.
  return AudioPlayerHandler();
}
