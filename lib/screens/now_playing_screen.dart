import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/audio_controller.dart';
import '../services/lyrics_service.dart';
import '../theme/app_theme.dart';
import '../widgets/lyrics_view.dart';
import '../widgets/neon_artwork.dart';
import '../widgets/playback_controls.dart';
import '../widgets/seek_bar.dart';

/// Pantalla completa de reproducción, con glassmorphism y brillo neón
/// adaptado a la carátula. Permite alternar entre la portada y las letras.
class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  bool _showLyrics = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioController>(
      builder: (context, ctrl, _) {
        final song = ctrl.current;
        if (song == null) {
          return const Scaffold(
            body: Center(child: Text('Nada en reproducción')),
          );
        }
        final accent = ctrl.accent;

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              _Background(controller: ctrl, accent: accent),
              SafeArea(
                child: Column(
                  children: [
                    _topBar(context),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        child: _showLyrics
                            ? LyricsView(
                                key: const ValueKey('lyrics'),
                                controller: ctrl,
                                service: context.read<LyricsService>(),
                                song: song,
                                accent: accent,
                              )
                            : _artworkPane(ctrl, accent),
                      ),
                    ),
                    _bottomPane(ctrl, song.title, song.artist, accent),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _topBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
            color: AppColors.textPrimary,
          ),
          const Spacer(),
          const Text('Reproduciendo ahora',
              style: TextStyle(
                  fontSize: 13,
                  letterSpacing: 1.0,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary)),
          const Spacer(),
          IconButton(
            onPressed: () => setState(() => _showLyrics = !_showLyrics),
            icon: Icon(_showLyrics ? Icons.album_rounded : Icons.lyrics_rounded,
                size: 24),
            color: _showLyrics ? AppColors.neon : AppColors.textSecondary,
          ),
        ],
      ),
    );
  }

  Widget _artworkPane(AudioController ctrl, Color accent) {
    return Center(
      key: const ValueKey('artwork'),
      child: NeonArtwork(
        bytes: ctrl.artwork,
        glow: accent,
        size: 300,
      ),
    );
  }

  Widget _bottomPane(
      AudioController ctrl, String title, String? artist, Color accent) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            artist ?? 'Artista desconocido',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 18),
          SeekBar(controller: ctrl, accent: accent),
          const SizedBox(height: 6),
          PlaybackControls(controller: ctrl, accent: accent),
        ],
      ),
    );
  }
}

/// Fondo: carátula difuminada + degradado oscuro para legibilidad.
class _Background extends StatelessWidget {
  final AudioController controller;
  final Color accent;
  const _Background({required this.controller, required this.accent});

  @override
  Widget build(BuildContext context) {
    final art = controller.artwork;
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
        ),
        if (art != null && art.isNotEmpty)
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
            child: Image.memory(
              art,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              color: Colors.black.withOpacity(0.35),
              colorBlendMode: BlendMode.darken,
            ),
          ),
        // Velo para contraste.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.bgBottom.withOpacity(0.55),
                AppColors.bgBottom.withOpacity(0.80),
                AppColors.bgBottom.withOpacity(0.96),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
