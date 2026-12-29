/// Un vídeo devuelto por la Edge Function `youtube-search`.
class SearchResult {
  const SearchResult({
    required this.videoId,
    required this.title,
    required this.channelTitle,
    this.thumbnailUrl,
  });

  final String videoId;
  final String title;
  final String channelTitle;
  final String? thumbnailUrl;

  /// Interpreta un elemento JSON del servidor. Devuelve null si faltan id o título.
  static SearchResult? tryParse(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final videoId = raw['videoId'];
    final title = raw['title'];
    if (videoId is! String || videoId.trim().isEmpty) {
      return null;
    }
    if (title is! String || title.trim().isEmpty) {
      return null;
    }
    final channel = raw['channelTitle'];
    final thumbnail = raw['thumbnailUrl'];
    return SearchResult(
      videoId: videoId.trim(),
      title: decodeYoutubeText(title),
      channelTitle: channel is String && channel.trim().isNotEmpty
          ? decodeYoutubeText(channel)
          : 'YouTube',
      thumbnailUrl: thumbnail is String && thumbnail.trim().isNotEmpty
          ? thumbnail.trim()
          : null,
    );
  }
}

/// YouTube a veces entrega títulos con entidades HTML (`&amp;`, `&#39;`).
String decodeYoutubeText(String input) {
  return input
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>');
}
