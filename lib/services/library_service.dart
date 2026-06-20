import 'package:on_audio_query/on_audio_query.dart';

/// Acceso a la biblioteca de música del dispositivo.
class LibraryService {
  final OnAudioQuery _audioQuery = OnAudioQuery();

  /// Solicita el permiso de lectura de audio (READ_MEDIA_AUDIO en Android 13+).
  Future<bool> ensurePermission() async {
    final granted = await _audioQuery.permissionsStatus();
    if (granted) return true;
    return _audioQuery.permissionsRequest();
  }

  /// Devuelve todas las canciones del dispositivo, ordenadas por título.
  /// Filtra archivos demasiado cortos (notificaciones, tonos, etc.).
  Future<List<SongModel>> fetchSongs() async {
    final songs = await _audioQuery.querySongs(
      sortType: SongSortType.TITLE,
      orderType: OrderType.ASC_OR_SMALLER,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );
    return songs
        .where((s) => s.isMusic == true && (s.duration ?? 0) > 15000)
        .toList();
  }

  /// Carátula en bytes (para fondo difuminado + extracción de color neón).
  Future<dynamic> artwork(int id, {int size = 600}) {
    return _audioQuery.queryArtwork(
      id,
      ArtworkType.AUDIO,
      format: ArtworkFormat.JPEG,
      size: size,
    );
  }

  OnAudioQuery get query => _audioQuery;
}
