import 'package:flutter/material.dart';

import '../services/audio_controller.dart';
import '../theme/app_theme.dart';

/// Barra de progreso con tiempos. Permite arrastrar para buscar.
class SeekBar extends StatefulWidget {
  final AudioController controller;
  final Color accent;
  const SeekBar({super.key, required this.controller, required this.accent});

  @override
  State<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<SeekBar> {
  double? _dragValue;

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString();
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Duration?>(
      stream: widget.controller.durationStream,
      builder: (context, durSnap) {
        final total = durSnap.data ?? Duration.zero;
        return StreamBuilder<Duration>(
          stream: widget.controller.positionStream,
          builder: (context, posSnap) {
            final pos = posSnap.data ?? Duration.zero;
            final maxMs = total.inMilliseconds.toDouble();
            final posMs = pos.inMilliseconds.toDouble().clamp(0.0, maxMs == 0 ? 1.0 : maxMs);
            final value = _dragValue ?? posMs;

            return Column(
              children: [
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: widget.accent,
                    inactiveTrackColor: Colors.white.withOpacity(0.12),
                    thumbColor: Colors.white,
                    overlayColor: widget.accent.withOpacity(0.2),
                  ),
                  child: Slider(
                    min: 0,
                    max: maxMs == 0 ? 1.0 : maxMs,
                    value: value.clamp(0.0, maxMs == 0 ? 1.0 : maxMs),
                    onChanged: (v) => setState(() => _dragValue = v),
                    onChangeEnd: (v) {
                      widget.controller.seek(Duration(milliseconds: v.round()));
                      setState(() => _dragValue = null);
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_fmt(Duration(milliseconds: value.round())),
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary)),
                      Text(_fmt(total),
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
