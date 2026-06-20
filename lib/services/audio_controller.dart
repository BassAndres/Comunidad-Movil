import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:palette_generator/palette_generator.dart';

import '../theme/app_theme.dart';
import 'library_service.dart';

enum RepeatMode { off, all, one }

/// Estado y control central de la reproducción.
///
/// Envuelve [AudioPlayer] de just_audio, mantiene la cola de reproducción y
/// extrae el color neón dominante de la carátula actual para teñir la interfaz.
class AudioController extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  final LibraryService _library;

  AudioController(this._library) {
    _player.currentIndexStream.listen((index) {
      if (index != null && index != _currentIndex) {
        _currentIndex = index;
        _onTrackChanged();
      }
    });
    _player.playerStateStream.listen((_) => notifyListeners());
  }

  // ── Estado de la cola ──────────────────────────────────────────────────────
  List<SongModel> _queue = const [];
  int _currentIndex = 0;
  RepeatMode _repeat = RepeatMode.off;
  bool _shuffle = false;

  List<SongModel> get queue => _queue;
  int get currentIndex => _currentIndex;
  SongModel? get current =>
      (_queue.isNotEmpty && _currentIndex < _queue.length) ? _queue[_currentIndex] : null;
  bool get hasTrack => current != null;

  RepeatMode get repeat => _repeat;
  bool get shuffle => _shuffle;

  // ── Carátula y color dinámico ───────────────────────────────────────────────
  Uint8List? _artwork;
  Color _accent = AppColors.neon;
  int? _artworkForId;

  Uint8List? get artwork => _artwork;
  Color get accent => _accent;

  // ── Reproducción ────────────────────────────────────────────────────────────
  AudioPlayer get player => _player;
  bool get isPlaying => _player.playing;
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<Duration> get bufferedStream => _player.bufferedPositionStream;
  Stream<bool> get playingStream => _player.playingStream;

  /// Reproduce [songs] empezando en [index].
  Future<void> playQueue(List<SongModel> songs, int index) async {
    _queue = songs;
    _currentIndex = index;
    notifyListeners();

    final source = ConcatenatingAudioSource(
      children: [
        for (final s in songs) AudioSource.uri(Uri.parse(s.uri ?? 'file://${s.data}')),
      ],
    );

    try {
      await _player.setAudioSource(source, initialIndex: index);
      await _onTrackChanged();
      await _player.play();
    } catch (_) {
      // Si una pista no se puede abrir, evitamos romper la app.
    }
  }

  Future<void> togglePlay() async {
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<void> next() => _player.seekToNext();
  Future<void> previous() async {
    // Si llevamos más de 4 s, reinicia la canción; si no, va a la anterior.
    if (_player.position > const Duration(seconds: 4)) {
      await _player.seek(Duration.zero);
    } else {
      await _player.seekToPrevious();
    }
  }

  Future<void> seek(Duration position) => _player.seek(position);

  Future<void> toggleShuffle() async {
    _shuffle = !_shuffle;
    await _player.setShuffleModeEnabled(_shuffle);
    if (_shuffle) await _player.shuffle();
    notifyListeners();
  }

  Future<void> cycleRepeat() async {
    _repeat = RepeatMode.values[(_repeat.index + 1) % RepeatMode.values.length];
    await _player.setLoopMode(switch (_repeat) {
      RepeatMode.off => LoopMode.off,
      RepeatMode.all => LoopMode.all,
      RepeatMode.one => LoopMode.one,
    });
    notifyListeners();
  }

  // ── Cambio de pista: carátula + color neón ──────────────────────────────────
  Future<void> _onTrackChanged() async {
    notifyListeners();
    final song = current;
    if (song == null || song.id == _artworkForId) return;
    _artworkForId = song.id;

    try {
      final bytes = await _library.artwork(song.id) as Uint8List?;
      _artwork = bytes;
      if (bytes != null && bytes.isNotEmpty) {
        final palette = await PaletteGenerator.fromImageProvider(
          MemoryImage(bytes),
          size: const Size(120, 120),
          maximumColorCount: 16,
        );
        _accent = palette.vibrantColor?.color ??
            palette.lightVibrantColor?.color ??
            palette.dominantColor?.color ??
            AppColors.neon;
      } else {
        _accent = AppColors.neon;
      }
    } catch (_) {
      _artwork = null;
      _accent = AppColors.neon;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
