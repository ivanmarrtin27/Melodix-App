import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/app.dart';
import 'package:melodix/core/supabase/supabase_config.dart';
import 'package:melodix/features/player/audio_player_handler.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

export 'package:melodix/app.dart';

late AudioHandler audioHandler;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Cliente con URL y clave publicable. La clave de YouTube no está en Dart.
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
    JustAudioMediaKit.ensureInitialized();
  }

  await _requestNotificationPermission();

  // El reproductor nativo de demo sigue inicializado. La UI de arranque es login/pestañas, no el
  // reproductor. El audio de YouTube nunca se envía a este handler.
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

  // Las compilaciones de escritorio mantienen un handler local para poder probar la misma UI
  // sin integración de pantalla de bloqueo, que audio_service no ofrece
  // en Windows.
  return AudioPlayerHandler();
}
