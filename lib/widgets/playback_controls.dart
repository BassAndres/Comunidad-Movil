import 'package:flutter/material.dart';

import '../services/audio_controller.dart';
import '../theme/app_theme.dart';

/// Fila de controles: aleatorio · anterior · play/pausa · siguiente · repetir.
class PlaybackControls extends StatelessWidget {
  final AudioController controller;
  final Color accent;
  const PlaybackControls({super.key, required this.controller, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _SmallButton(
          icon: Icons.shuffle_rounded,
          active: controller.shuffle,
          accent: accent,
          onTap: controller.toggleShuffle,
        ),
        _SmallButton(
          icon: Icons.skip_previous_rounded,
          size: 38,
          accent: accent,
          onTap: controller.previous,
        ),
        _PlayButton(controller: controller, accent: accent),
        _SmallButton(
          icon: Icons.skip_next_rounded,
          size: 38,
          accent: accent,
          onTap: controller.next,
        ),
        _SmallButton(
          icon: controller.repeat == RepeatMode.one
              ? Icons.repeat_one_rounded
              : Icons.repeat_rounded,
          active: controller.repeat != RepeatMode.off,
          accent: accent,
          onTap: controller.cycleRepeat,
        ),
      ],
    );
  }
}

class _PlayButton extends StatelessWidget {
  final AudioController controller;
  final Color accent;
  const _PlayButton({required this.controller, required this.accent});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: controller.playingStream,
      builder: (context, snap) {
        final playing = snap.data ?? false;
        return GestureDetector(
          onTap: controller.togglePlay,
          child: Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [accent, accent.withOpacity(0.65)],
              ),
              boxShadow: [
                BoxShadow(color: accent.withOpacity(0.55), blurRadius: 28, spreadRadius: 2),
              ],
            ),
            child: Icon(
              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
        );
      },
    );
  }
}

class _SmallButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  final double size;
  final Color accent;
  const _SmallButton({
    required this.icon,
    required this.onTap,
    required this.accent,
    this.active = false,
    this.size = 26,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, size: size),
      color: active ? accent : AppColors.textSecondary,
      splashRadius: 26,
    );
  }
}
