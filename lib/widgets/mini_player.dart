import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../providers/player_provider.dart';
import '../providers/video_player_provider.dart';
import '../screens/now_playing_screen.dart';
import 'glass_container.dart';
import 'video_mini_player.dart';
import 'audio_beat_animation.dart';
import '../models/media_model.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final hasVideo = context.select<VideoPlayerProvider, bool>(
      (p) => p.currentMedia != null,
    );
    if (hasVideo) {
      return const VideoMiniPlayer();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Selector<PlayerProvider, MediaModel?>(
      selector: (_, p) => p.currentMedia,
      builder: (context, media, child) {
        if (media == null) return const SizedBox.shrink();

        return GestureDetector(
          onTap: () => _navigateToNowPlaying(context),
          child: GlassContainer(
            padding: const EdgeInsets.all(12),
            borderRadius: 20,
            opacity: isDark ? 0.15 : 0.6,
            child: Row(
              children: [
                _buildArtwork(context, media),
                const SizedBox(width: 16),
                _buildInfo(media, colorScheme),
                _buildPlayPauseButton(context, colorScheme),
                _buildCloseButton(context, colorScheme),
              ],
            ),
          ),
        );
      },
    );
  }

  void _navigateToNowPlaying(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const NowPlayingScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 1.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;
          var tween = Tween(begin: begin, end: end)
              .chain(CurveTween(curve: curve));
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
      ),
    );
  }

  Widget _buildArtwork(BuildContext context, MediaModel media) {
    return Hero(
      tag: 'art-${media.id}',
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: media.artPath != null
              ? (media.artPath!.startsWith('http://') || media.artPath!.startsWith('https://')
                  ? Image.network(
                      media.artPath!,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildPlaceholder(context),
                    )
                  : Image.file(
                      File(media.artPath!),
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      cacheWidth: 150,
                      cacheHeight: 150,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildPlaceholder(context),
                    ))
              : _buildPlaceholder(context),
        ),
      ),
    );
  }

  Widget _buildInfo(MediaModel media, ColorScheme colorScheme) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            media.title,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            media.artist,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.6),
              fontSize: 12,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildPlayPauseButton(BuildContext context, ColorScheme colorScheme) {
    return Selector<PlayerProvider, bool>(
      selector: (_, p) => p.isPlaying,
      builder: (context, isPlaying, _) {
        return IconButton(
          icon: Icon(
            isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            color: colorScheme.onSurface,
            size: 24,
          ),
          onPressed: () {
            final player = context.read<PlayerProvider>();
            isPlaying ? player.pause() : player.play();
          },
        );
      },
    );
  }

  Widget _buildCloseButton(BuildContext context, ColorScheme colorScheme) {
    return IconButton(
      icon: Icon(
        Icons.close_rounded,
        color: colorScheme.onSurface,
        size: 28,
      ),
      onPressed: () => context.read<PlayerProvider>().stop(),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    return Selector<PlayerProvider, bool>(
      selector: (_, p) => p.isPlaying,
      builder: (context, isPlaying, _) =>
          AudioBeatAnimation(size: 48, isPlaying: isPlaying),
    );
  }
}
