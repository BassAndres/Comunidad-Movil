import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/lyric_line.dart';

/// Obtiene y parsea letras desde LRCLib (https://lrclib.net),
/// la misma fuente que usa el Valentine original en macOS.
class LyricsService {
  static const String _base = 'https://lrclib.net';

  final http.Client _client;
  // Cache simple por canción para no repetir peticiones.
  final Map<String, Lyrics> _cache = {};

  LyricsService({http.Client? client}) : _client = client ?? http.Client();

  Future<Lyrics> fetch({
    required String track,
    required String artist,
    String? album,
    Duration? duration,
  }) async {
    final key = '$artist::$track::${duration?.inSeconds ?? 0}';
    final cached = _cache[key];
    if (cached != null) return cached;

    try {
      final uri = Uri.parse('$_base/api/get').replace(queryParameters: {
        'track_name': track,
        'artist_name': artist,
        if (album != null && album.isNotEmpty) 'album_name': album,
        if (duration != null) 'duration': '${duration.inSeconds}',
      });

      final res = await _client.get(
        uri,
        headers: {'User-Agent': 'Valentine-Android (Flutter music player)'},
      ).timeout(const Duration(seconds: 8));

      if (res.statusCode != 200) {
        // 404 = no encontrada: intentamos una búsqueda más laxa.
        final fallback = await _search(track: track, artist: artist);
        _cache[key] = fallback;
        return fallback;
      }

      final json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      final lyrics = _fromJson(json);
      _cache[key] = lyrics;
      return lyrics;
    } catch (_) {
      _cache[key] = Lyrics.empty;
      return Lyrics.empty;
    }
  }

  Future<Lyrics> _search({required String track, required String artist}) async {
    try {
      final uri = Uri.parse('$_base/api/search').replace(queryParameters: {
        'track_name': track,
        'artist_name': artist,
      });
      final res = await _client.get(
        uri,
        headers: {'User-Agent': 'Valentine-Android (Flutter music player)'},
      ).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return Lyrics.empty;

      final list = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
      if (list.isEmpty) return Lyrics.empty;
      return _fromJson(list.first as Map<String, dynamic>);
    } catch (_) {
      return Lyrics.empty;
    }
  }

  Lyrics _fromJson(Map<String, dynamic> json) {
    final synced = json['syncedLyrics'] as String?;
    final plain = json['plainLyrics'] as String?;
    return Lyrics(
      synced: synced != null ? parseLrc(synced) : const [],
      plain: plain,
    );
  }

  /// Parsea texto en formato LRC: `[mm:ss.xx] texto`.
  /// Una línea puede tener varias marcas de tiempo.
  static List<LyricLine> parseLrc(String lrc) {
    final lines = <LyricLine>[];
    final timeTag = RegExp(r'\[(\d{1,2}):(\d{2})(?:[.:](\d{1,3}))?\]');

    for (final raw in lrc.split('\n')) {
      final matches = timeTag.allMatches(raw).toList();
      if (matches.isEmpty) continue;

      final text = raw.replaceAll(timeTag, '').trim();
      for (final m in matches) {
        final min = int.parse(m.group(1)!);
        final sec = int.parse(m.group(2)!);
        final fracStr = m.group(3);
        var ms = 0;
        if (fracStr != null) {
          // Normaliza centésimas/milésimas a milisegundos.
          if (fracStr.length == 2) {
            ms = int.parse(fracStr) * 10;
          } else if (fracStr.length == 1) {
            ms = int.parse(fracStr) * 100;
          } else {
            ms = int.parse(fracStr.padRight(3, '0').substring(0, 3));
          }
        }
        lines.add(LyricLine(
          Duration(minutes: min, seconds: sec, milliseconds: ms),
          text,
        ));
      }
    }

    lines.sort((a, b) => a.time.compareTo(b.time));
    return lines;
  }

  void dispose() => _client.close();
}
