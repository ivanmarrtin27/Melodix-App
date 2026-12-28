import 'package:audio_service/audio_service.dart';

/// Royalty-free demo tracks from SoundHelix.
///
/// SoundHelix generates music algorithmically and publishes the MP3 examples
/// for testing audio players: https://www.soundhelix.com/audio-examples
/// These URLs are remote MP3 files with documented demo/test rights.
/// They are not a commercial catalog and are not YouTube streams.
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
