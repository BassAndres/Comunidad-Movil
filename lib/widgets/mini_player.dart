import 'package:flutter/material.dart';

import '../services/audio_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';

/// Barra compacta de reproducción anclada en la parte inferior de la
/// biblioteca. Al tocarla se abre la pantalla de reproducción completa.
class MiniPlayer extends StatelessWidget {
  final AudioController controller;
  final VoidCallback onTap;
  const MiniPlayer({super.key, required this.controller, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final song = controller.current;
    if (song == null) return const SizedBox.shrink();
    final accent = controller.accent;
    final art = controller.artwork;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: GestureDetector(
        onTap: onTap,
        child: GlassContainer(
          radius: 20,
          blur: 24,
          padding: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: art != null && art.isNotEmpty
                            ? Image.memory(art, fit: BoxFit.cover, gaplessPlayback: true)
                            : Container(
                                color: accent.withOpacity(0.25),
                                child: const Icon(Icons.music_note_rounded,
                                    color: Colors.white54),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            song.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            song.artist ?? 'Artista desconocido',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    StreamBuilder<bool>(
                      stream: controller.playingStream,
                      builder: (context, snap) {
                        final playing = snap.data ?? false;
                        return IconButton(
                          onPressed: controller.togglePlay,
                          color: accent,
                          iconSize: 32,
                          icon: Icon(playing
                              ? Icons.pause_circle_filled_rounded
                              : Icons.play_circle_fill_rounded),
                        );
                      },
                    ),
                  ],
                ),
              ),
              // Línea de progreso fina.
              StreamBuilder<Duration?>(
                stream: controller.durationStream,
                builder: (context, durSnap) {
                  final total = durSnap.data?.inMilliseconds ?? 0;
                  return StreamBuilder<Duration>(
                    stream: controller.positionStream,
                    builder: (context, posSnap) {
                      final pos = posSnap.data?.inMilliseconds ?? 0;
                      final progress = total == 0 ? 0.0 : (pos / total).clamp(0.0, 1.0);
                      return ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(20)),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 3,
                          backgroundColor: Colors.white10,
                          valueColor: AlwaysStoppedAnimation(accent),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
