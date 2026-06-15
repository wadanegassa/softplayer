import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../models/media_model.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/video_player_provider.dart';
import '../screens/video_player_screen.dart';
import '../providers/selection_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'glass_container.dart';

class HomeFavoriteCard extends StatelessWidget {
  final MediaModel media;
  final String? heroTag;

  const HomeFavoriteCard({super.key, required this.media, this.heroTag});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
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
          final videoPlaylist = context.read<PlaylistProvider>().videoMedia;
          context.read<VideoPlayerProvider>().playMedia(
            media,
            context.read<PlayerProvider>(),
            videoPlaylist,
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
        width: 160,
        height: 220,
        margin: const EdgeInsets.only(right: 20),
        child: Stack(
          children: [
            // Background Artwork (Misty Bloom Effect)
            Hero(
              tag: heroTag ?? 'fav-art-${media.id}',
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: theme.primaryColor.withValues(alpha: 0.15),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(32),
                  child: media.artPath != null
                      ? (media.artPath!.startsWith('http://') || media.artPath!.startsWith('https://')
                          ? Image.network(
                              media.artPath!,
                              fit: BoxFit.cover,
                              width: 160,
                              height: 220,
                              errorBuilder: (context, error, stackTrace) => Container(
                                color: theme.primaryColor.withValues(alpha: 0.1),
                                child: Center(
                                  child: Icon(
                                    media.isVideo ? Icons.movie_outlined : Icons.music_note_rounded,
                                    color: theme.primaryColor.withValues(alpha: 0.5),
                                    size: 48,
                                  ),
                                ),
                              ),
                            )
                          : Image.file(
                              File(media.artPath!),
                              fit: BoxFit.cover,
                              width: 160,
                              height: 220,
                              cacheWidth: 400,
                              errorBuilder: (context, error, stackTrace) => Container(
                                color: theme.primaryColor.withValues(alpha: 0.1),
                                child: Center(
                                  child: Icon(
                                    media.isVideo ? Icons.movie_outlined : Icons.music_note_rounded,
                                    color: theme.primaryColor.withValues(alpha: 0.5),
                                    size: 48,
                                  ),
                                ),
                              ),
                            ))
                      : Container(
                          color: theme.primaryColor.withValues(alpha: 0.1),
                          child: Center(
                            child: Icon(
                              media.isVideo ? Icons.movie_outlined : Icons.music_note_rounded,
                              color: theme.primaryColor.withValues(alpha: 0.5),
                              size: 48,
                            ),
                          ),
                        ),
                ),
              ),
            ),
            
            // Glassy Overlay for Info
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: GlassContainer(
                borderRadius: 32,
                opacity: isDark ? 0.3 : 0.6,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      media.title,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        shadows: isDark ? [const Shadow(blurRadius: 4, color: Colors.black26)] : null,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      media.artist,
                      style: TextStyle(
                        color: isDark ? Colors.white.withValues(alpha: 0.8) : Colors.black87.withValues(alpha: 0.8),
                        fontSize: 11,
                        shadows: isDark ? const [Shadow(blurRadius: 4, color: Colors.black26)] : null,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),

            // Heart Watermark/Badge
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withValues(alpha: 0.2) : theme.primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.favorite_rounded,
                  color: isDark ? Colors.white : theme.primaryColor,
                  size: 16,
                ),
              ),
            ),

            // Selection Indicator
            if (isSelectionMode)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? theme.primaryColor
                        : Colors.black.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, size: 18, color: Colors.white)
                      : const SizedBox(width: 18, height: 18),
                ),
              ),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1)),
    );
  }
}
