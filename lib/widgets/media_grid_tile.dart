import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/media_model.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/video_player_provider.dart';
import '../screens/video_player_screen.dart';
import 'dart:io';

class MediaGridTile extends StatelessWidget {
  final MediaModel media;

  const MediaGridTile({super.key, required this.media});

  @override
  Widget build(BuildContext context) {
    final playerProvider = context.watch<PlayerProvider>();
    final isPlaying = playerProvider.currentMedia?.id == media.id;
    final theme = context.watch<ThemeProvider>();
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final subColor = isDark ? Colors.white54 : Colors.black54;

    return GestureDetector(
      onTap: () {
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
      child: Container(
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Hero(
                tag: 'art-grid-${media.id}',
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      media.artPath != null
                          ? Image.file(
                              File(media.artPath!),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  _buildPlaceholder(isDark),
                            )
                          : _buildPlaceholder(isDark),
                      if (media.isVideo) ...[
                        Container(color: Colors.black.withValues(alpha: 0.2)),
                        Center(
                          child: Icon(
                            Icons.play_circle_fill,
                            color: Colors.white.withValues(alpha: 0.8),
                            size: 48,
                          ),
                        ),
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Softplayer',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          media.title,
                          style: TextStyle(
                            color: isPlaying
                                ? theme.currentTheme.primaryColor
                                : textColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          media.artist,
                          style: TextStyle(color: subColor, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    child: Icon(Icons.more_vert, color: subColor, size: 20),
                    onTap: () => _showMediaOptions(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMediaOptions(BuildContext context) {
    final theme = context.read<ThemeProvider>();
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final subColor = isDark ? Colors.white54 : Colors.black54;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E26) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final playlists = context.watch<PlaylistProvider>().playlists.keys;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  Icons.favorite,
                  color: media.isFavorite ? Colors.red : subColor,
                ),
                title: Text(
                  media.isFavorite
                      ? 'Remove from Favorites'
                      : 'Add to Favorites',
                  style: TextStyle(color: textColor),
                ),
                onTap: () {
                  context.read<PlaylistProvider>().toggleFavorite(media);
                  Navigator.pop(context);
                },
              ),
              Divider(color: textColor.withValues(alpha: 0.1)),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Text(
                  'Add to Playlist',
                  style: TextStyle(
                    color: subColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (playlists.isEmpty)
                ListTile(
                  title: Text(
                    'No playlists yet',
                    style: TextStyle(color: subColor.withValues(alpha: 0.5)),
                  ),
                )
              else
                ...playlists.map(
                  (name) => ListTile(
                    leading: Icon(Icons.playlist_add, color: subColor),
                    title: Text(name, style: TextStyle(color: textColor)),
                    onTap: () {
                      context.read<PlaylistProvider>().addToPlaylist(
                        name,
                        media,
                      );
                      Navigator.pop(context);
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPlaceholder(bool isDark) {
    return Container(
      color: isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.black.withValues(alpha: 0.05),
      child: Center(
        child: Icon(
          media.isVideo ? Icons.movie_outlined : Icons.music_note,
          color: isDark ? Colors.white24 : Colors.black26,
          size: 40,
        ),
      ),
    );
  }
}
