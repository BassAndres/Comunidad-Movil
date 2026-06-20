import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:provider/provider.dart';

import '../services/audio_controller.dart';
import '../services/library_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';
import '../widgets/mini_player.dart';
import 'now_playing_screen.dart';

/// Biblioteca: lista todas las canciones del dispositivo.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

enum _Status { loading, denied, empty, ready }

class _LibraryScreenState extends State<LibraryScreen> {
  final LibraryService _library = LibraryService();
  _Status _status = _Status.loading;
  List<SongModel> _songs = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _status = _Status.loading);
    final granted = await _library.ensurePermission();
    if (!granted) {
      setState(() => _status = _Status.denied);
      return;
    }
    final songs = await _library.fetchSongs();
    setState(() {
      _songs = songs;
      _status = songs.isEmpty ? _Status.empty : _Status.ready;
    });
  }

  void _openPlayer() {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, __, ___) => const NowPlayingScreen(),
        transitionsBuilder: (_, anim, __, child) {
          return SlideTransition(
            position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
            child: child,
          );
        },
      ),
    );
  }

  Future<void> _play(int index) async {
    await context.read<AudioController>().playQueue(_songs, index);
    if (mounted) _openPlayer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _header(),
              Expanded(child: _body()),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Consumer<AudioController>(
        builder: (context, ctrl, _) => SafeArea(
          top: false,
          child: MiniPlayer(controller: ctrl, onTap: _openPlayer),
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppColors.neon, AppColors.neonAlt],
              ),
              boxShadow: [
                BoxShadow(color: AppColors.neon.withOpacity(0.5), blurRadius: 18),
              ],
            ),
            child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Valentine',
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5)),
              Text(
                _status == _Status.ready ? '${_songs.length} canciones' : 'Tu biblioteca',
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _body() {
    switch (_status) {
      case _Status.loading:
        return const Center(
          child: CircularProgressIndicator(color: AppColors.neon),
        );
      case _Status.denied:
        return _Message(
          icon: Icons.lock_outline_rounded,
          title: 'Sin acceso a tu música',
          subtitle:
              'Valentine necesita permiso para leer los archivos de audio de tu dispositivo.',
          actionLabel: 'Conceder acceso',
          onAction: _load,
        );
      case _Status.empty:
        return const _Message(
          icon: Icons.library_music_outlined,
          title: 'No encontramos canciones',
          subtitle:
              'Agrega archivos de música a tu dispositivo y vuelve a intentarlo.',
        );
      case _Status.ready:
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 120),
          itemCount: _songs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 4),
          itemBuilder: (context, i) => _SongTile(
            song: _songs[i],
            onTap: () => _play(i),
          ),
        );
    }
  }
}

class _SongTile extends StatelessWidget {
  final SongModel song;
  final VoidCallback onTap;
  const _SongTile({required this.song, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final current = context.watch<AudioController>().current;
    final isCurrent = current?.id == song.id;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: isCurrent ? Colors.white.withOpacity(0.06) : Colors.transparent,
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: QueryArtworkWidget(
                  id: song.id,
                  type: ArtworkType.AUDIO,
                  artworkWidth: 52,
                  artworkHeight: 52,
                  artworkBorder: BorderRadius.circular(12),
                  keepOldArtwork: true,
                  nullArtworkWidget: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        colors: [
                          AppColors.neon.withOpacity(0.30),
                          AppColors.neonAlt.withOpacity(0.30),
                        ],
                      ),
                    ),
                    child: const Icon(Icons.music_note_rounded,
                        color: Colors.white54, size: 24),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isCurrent ? AppColors.neon : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      song.artist ?? 'Artista desconocido',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (isCurrent)
                const Icon(Icons.graphic_eq_rounded, color: AppColors.neon, size: 20)
              else
                Text(
                  _fmtDuration(song.duration),
                  style: const TextStyle(fontSize: 12, color: AppColors.textTertiary),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _fmtDuration(int? ms) {
    if (ms == null) return '';
    final d = Duration(milliseconds: ms);
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _Message({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: GlassContainer(
          radius: 28,
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 56, color: AppColors.neon),
              const SizedBox(height: 18),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 10),
              Text(subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 14, color: AppColors.textSecondary, height: 1.4)),
              if (actionLabel != null) ...[
                const SizedBox(height: 22),
                ElevatedButton(
                  onPressed: onAction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.neon,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(actionLabel!,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
