import 'package:audio_service/audio_service.dart';

/// Pistas demo libres de derechos de SoundHelix.
///
/// SoundHelix genera música de forma algorítmica y publica los MP3 de ejemplo
/// para probar reproductores de audio: https://www.soundhelix.com/audio-examples
/// Estas URLs son MP3 remotos con derechos de demo/prueba documentados.
/// No son un catálogo comercial ni streams de YouTube.
const List<MediaItem> demoPlaylist = [
  MediaItem(
    id: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
    album: 'SoundHelix Demo',
    title: 'SoundHelix Song 1',
    artist: 'SoundHelix',
    extras: {'license': 'SoundHelix royalty-free demo'},
  ),
  MediaItem(
    id: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
    album: 'SoundHelix Demo',
    title: 'SoundHelix Song 2',
    artist: 'SoundHelix',
    extras: {'license': 'SoundHelix royalty-free demo'},
  ),
  MediaItem(
    id: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
    album: 'SoundHelix Demo',
    title: 'SoundHelix Song 3',
    artist: 'SoundHelix',
    extras: {'license': 'SoundHelix royalty-free demo'},
  ),
  MediaItem(
    id: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
    album: 'SoundHelix Demo',
    title: 'SoundHelix Song 4',
    artist: 'SoundHelix',
    extras: {'license': 'SoundHelix royalty-free demo'},
  ),
  MediaItem(
    id: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3',
    album: 'SoundHelix Demo',
    title: 'SoundHelix Song 8',
    artist: 'SoundHelix',
    extras: {'license': 'SoundHelix royalty-free demo'},
  ),
  MediaItem(
    id: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-16.mp3',
    album: 'SoundHelix Demo',
    title: 'SoundHelix Song 16',
    artist: 'SoundHelix',
    extras: {'license': 'SoundHelix royalty-free demo'},
  ),
];
