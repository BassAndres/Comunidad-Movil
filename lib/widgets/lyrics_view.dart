import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../models/lyric_line.dart';
import '../services/audio_controller.dart';
import '../services/lyrics_service.dart';
import '../theme/app_theme.dart';

/// Muestra las letras de la canción actual. Si hay letra sincronizada (LRC),
/// resalta la línea correspondiente y desplaza la vista automáticamente.
class LyricsView extends StatefulWidget {
  final AudioController controller;
  final LyricsService service;
  final SongModel song;
  final Color accent;

  const LyricsView({
    super.key,
    required this.controller,
    required this.service,
    required this.song,
    required this.accent,
  });

  @override
  State<LyricsView> createState() => _LyricsViewState();
}

class _LyricsViewState extends State<LyricsView> {
  final ScrollController _scroll = ScrollController();
  Lyrics _lyrics = Lyrics.empty;
  bool _loading = true;
  int _activeLine = -1;

  static const double _avgExtent = 58;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void didUpdateWidget(covariant LyricsView old) {
    super.didUpdateWidget(old);
    if (old.song.id != widget.song.id) {
      _activeLine = -1;
      _fetch();
    }
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    final lyrics = await widget.service.fetch(
      track: widget.song.title,
      artist: widget.song.artist ?? '',
      album: widget.song.album,
      duration: widget.song.duration != null
          ? Duration(milliseconds: widget.song.duration!)
          : null,
    );
    if (!mounted) return;
    setState(() {
      _lyrics = lyrics;
      _loading = false;
    });
  }

  void _syncTo(Duration pos) {
    if (!_lyrics.hasSynced) return;
    var idx = 0;
    for (var i = 0; i < _lyrics.synced.length; i++) {
      if (_lyrics.synced[i].time <= pos) {
        idx = i;
      } else {
        break;
      }
    }
    if (idx != _activeLine) {
      setState(() => _activeLine = idx);
      if (_scroll.hasClients) {
        final target = (idx * _avgExtent) - 120;
        _scroll.animateTo(
          target.clamp(0.0, _scroll.position.maxScrollExtent),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(
        child: CircularProgressIndicator(color: widget.accent),
      );
    }

    if (_lyrics.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lyrics_outlined, size: 48, color: AppColors.textTertiary),
            SizedBox(height: 14),
            Text('No hay letras para esta canción',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
          ],
        ),
      );
    }

    // Letra sin sincronizar: texto centrado simple.
    if (!_lyrics.hasSynced) {
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Text(
          _lyrics.plain ?? '',
          textAlign: TextAlign.center,
          style: const TextStyle(
              fontSize: 17, height: 1.8, color: AppColors.textSecondary),
        ),
      );
    }

    // Letra sincronizada con resaltado.
    return StreamBuilder<Duration>(
      stream: widget.controller.positionStream,
      builder: (context, snap) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _syncTo(snap.data ?? Duration.zero);
        });
        return ListView.builder(
          controller: _scroll,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          itemCount: _lyrics.synced.length,
          itemBuilder: (context, i) {
            final active = i == _activeLine;
            final line = _lyrics.synced[i];
            if (line.text.isEmpty) return const SizedBox(height: 18);
            return GestureDetector(
              onTap: () => widget.controller.seek(line.time),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 250),
                style: TextStyle(
                  fontSize: active ? 22 : 17,
                  height: 1.5,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                  color: active
                      ? Colors.white
                      : AppColors.textSecondary.withOpacity(0.6),
                  shadows: active
                      ? [Shadow(color: widget.accent.withOpacity(0.8), blurRadius: 24)]
                      : null,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(line.text, textAlign: TextAlign.center),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
