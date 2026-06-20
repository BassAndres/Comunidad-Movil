import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Carátula del álbum con un halo neón alrededor, del color extraído de la
/// propia imagen. Es el elemento central de la pantalla de reproducción.
class NeonArtwork extends StatelessWidget {
  final Uint8List? bytes;
  final Color glow;
  final double size;
  final double radius;
  final bool spinning;

  const NeonArtwork({
    super.key,
    required this.bytes,
    required this.glow,
    this.size = 300,
    this.radius = 28,
    this.spinning = false,
  });

  @override
  Widget build(BuildContext context) {
    final art = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(color: glow.withOpacity(0.55), blurRadius: 60, spreadRadius: 4),
          BoxShadow(color: glow.withOpacity(0.30), blurRadius: 120, spreadRadius: 18),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: bytes != null && bytes!.isNotEmpty
            ? Image.memory(bytes!, fit: BoxFit.cover, gaplessPlayback: true)
            : _Placeholder(glow: glow),
      ),
    );
    return art;
  }
}

class _Placeholder extends StatelessWidget {
  final Color glow;
  const _Placeholder({required this.glow});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [glow.withOpacity(0.35), AppColors.neonAlt.withOpacity(0.25)],
        ),
      ),
      child: const Center(
        child: Icon(Icons.music_note_rounded, size: 84, color: Colors.white24),
      ),
    );
  }
}
