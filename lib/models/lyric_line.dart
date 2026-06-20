/// Una línea de letra con su marca de tiempo (formato LRC).
class LyricLine {
  final Duration time;
  final String text;

  const LyricLine(this.time, this.text);
}

/// Resultado de una búsqueda de letras.
class Lyrics {
  /// Líneas sincronizadas (vacío si solo hay letra plana).
  final List<LyricLine> synced;

  /// Letra sin sincronizar, como respaldo.
  final String? plain;

  const Lyrics({this.synced = const [], this.plain});

  bool get hasSynced => synced.isNotEmpty;
  bool get isEmpty => synced.isEmpty && (plain == null || plain!.trim().isEmpty);

  static const Lyrics empty = Lyrics();
}
