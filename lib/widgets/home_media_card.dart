import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';

import '../models/media_model.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/video_player_provider.dart';
import '../screens/video_player_screen.dart';
import '../providers/selection_provider.dart';
import '../screens/playlist_library_screen.dart';

class HomeMediaCard extends StatelessWidget {
  final MediaModel media;
  final String? heroTag;

  const HomeMediaCard({super.key, required this.media, this.heroTag});

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final textColor = colorScheme.onSurface;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.6);

    final isSelected = context.select<SelectionProvider, bool>(
      (p) => p.isSelected(media.id),
    );
    final isSelectionMode = context.select<SelectionProvider, bool>(
      (p) => p.isSelectionMode,
    );

    return GestureDetector(
      onTap: () {
        final selectionProvider = context.read<SelectionProvider>();
        if (isSelectionMode) {
          selectionProvider.toggleSelection(media.id);
          return;
        }
        if (media.isVideo) {
          context.read<VideoPlayerProvider>().playMedia(
            media,
            context.read<PlayerProvider>(),
          );
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const VideoPlayerScreen()),
          );
        } else {
          context.read<VideoPlayerProvider>().stop();
          context.read<PlayerProvider>().playMedia(
            media,
            context.read<PlaylistProvider>().audioMedia,
          );
        }
      },
      onLongPress: () {
        if (!isSelectionMode) {
          context.read<SelectionProvider>().enterSelectionMode(media.id);
        }
      },
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 16),
        decoration: isSelected
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: theme.primaryColor.withValues(alpha: 0.1),
              )
            : null,
        padding: isSelected ? const EdgeInsets.all(4) : EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Artwork
            Hero(
              tag: heroTag ?? 'home-art-${media.id}',
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: theme.colorScheme.surface.withValues(
                    alpha: isDark ? 0.3 : 0.4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.1 : 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      media.artPath != null
                          ? Image.file(
                              File(media.artPath!),
                              fit: BoxFit.cover,
                              cacheWidth: 300,
                              cacheHeight: 300,
                              errorBuilder: (context, error, stackTrace) =>
                                  _buildPlaceholder(context),
                            )
                          : _buildPlaceholder(context),
                      if (media.isVideo) ...[
                        // Dark scrim
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.5),
                              ],
                            ),
                          ),
                        ),
                        // Play button overlay
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.8),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.black,
                              size: 24,
                            ),
                          ),
                        ),
                        // Duration badge
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _formatDuration(media.duration),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (isSelectionMode)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? theme.primaryColor
                                  : Colors.black.withValues(alpha: 0.3),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check,
                                    size: 18,
                                    color: Colors.white,
                                  )
                                : const SizedBox(width: 18, height: 18),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Title
            Text(
              media.title,
              style: TextStyle(
                color: textColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            // Artist
            Text(
              media.artist,
              style: TextStyle(color: subColor, fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.primary.withValues(alpha: 0.1),
      child: Center(
        child: Icon(
          media.isVideo ? Icons.movie_outlined : Icons.music_note_rounded,
          color: theme.colorScheme.primary.withValues(alpha: 0.5),
          size: 48,
        ),
      ),
    );
  }
}

class HomePlaylistCard extends StatelessWidget {
  final String playlistName;
  final int trackCount;
  final bool isAudio;

  const HomePlaylistCard({
    super.key,
    required this.playlistName,
    required this.trackCount,
    required this.isAudio,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => PlaylistDetailScreen(
              playlistName: playlistName,
              isAudio: isAudio,
            ),
          ),
        );
      },
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.primaryColor.withValues(alpha: isDark ? 0.25 : 0.6),
              theme.primaryColor.withValues(alpha: isDark ? 0.15 : 0.45),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: theme.primaryColor.withValues(alpha: isDark ? 0.05 : 0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: Colors.white.withValues(alpha: isDark ? 0.1 : 0.2),
            width: 1,
          ),
        ),
        child: Stack(
          children: [
            // Decorative background icon
            Positioned(
              right: -20,
              bottom: -20,
              child: Icon(
                Icons.graphic_eq_rounded,
                size: 100,
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isAudio ? Icons.music_note_rounded : Icons.movie_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        playlistName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$trackCount tracks',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
