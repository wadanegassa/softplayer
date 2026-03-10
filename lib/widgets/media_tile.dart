import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/media_model.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/video_player_provider.dart';
import '../screens/video_player_screen.dart';
import '../providers/selection_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:io';

class MediaTile extends StatelessWidget {
  final MediaModel media;
  final String? playlistName;

  const MediaTile({super.key, required this.media, this.playlistName});

  @override
  Widget build(BuildContext context) {
    final playerProvider = context.watch<PlayerProvider>();
    final isPlaying = playerProvider.currentMedia?.id == media.id;
    final selectionProvider = context.watch<SelectionProvider>();
    final isSelected = selectionProvider.isSelected(media.id);
    final isSelectionMode = selectionProvider.isSelectionMode;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textColor = colorScheme.onSurface;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.54);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      leading: Hero(
        tag: 'tile-art-${media.id}',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            alignment: Alignment.center,
            children: [
              media.artPath != null
                  ? Image.file(
                      File(media.artPath!),
                      width: 80,
                      height: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildPlaceholder(context),
                    )
                  : _buildPlaceholder(context),
              if (media.isVideo) ...[
                // Container(
                //   width: 50,
                //   height: 50,
                //   color: Colors.black.withValues(alpha: 0.2),
                // ),
                // Icon(
                //   Icons.play_circle_fill,
                //   color: Colors.white.withValues(alpha: 0.8),
                //   size: 24,
                // ),
              ],
            ],
          ),
        ),
      ),
      selected: isSelected,
      selectedTileColor: theme.primaryColor.withValues(alpha: 0.1),
      title: Text(
        media.title,
        style: TextStyle(
          color: isPlaying ? theme.primaryColor : textColor,
          fontWeight: FontWeight.w600,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        media.artist,
        style: TextStyle(color: subColor, fontSize: 12),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isSelectionMode)
            Checkbox(
              value: isSelected,
              onChanged: (_) => selectionProvider.toggleSelection(media.id),
              activeColor: theme.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            )
          else if (isPlaying && playerProvider.isPlaying)
            Container(
              height: 20,
              margin: const EdgeInsets.only(right: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (int i = 0; i < 3; i++)
                    Container(
                          width: 4,
                          height: 8.0 + (i * 4),
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          decoration: BoxDecoration(
                            color: theme.primaryColor,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        )
                        .animate(
                          onPlay: (controller) =>
                              controller.repeat(reverse: true),
                        )
                        .scaleY(
                          begin: 0.5,
                          end: 1.5,
                          duration: Duration(milliseconds: 300 + (i * 100)),
                          curve: Curves.easeInOut,
                        ),
                ],
              ),
            )
          else
            IconButton(
              icon: Icon(Icons.play_arrow_rounded),
              color: subColor.withValues(alpha: 0.7),
              onPressed: () {
                if (media.isVideo) {
                  context.read<VideoPlayerProvider>().playMedia(
                    media,
                    context.read<PlayerProvider>(),
                  );
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const VideoPlayerScreen(),
                    ),
                  );
                } else {
                  context.read<VideoPlayerProvider>().stop();
                  context.read<PlayerProvider>().playMedia(
                    media,
                    context.read<PlaylistProvider>().audioMedia,
                  );
                }
              },
            ),
          IconButton(
            icon: Icon(Icons.more_vert, color: subColor),
            onPressed: () => _showMediaOptions(context),
          ),
        ],
      ),
      onTap: () {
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
          selectionProvider.enterSelectionMode(media.id);
        }
      },
    );
  }

  void _showMediaOptions(BuildContext context) {
    final theme = context.read<ThemeProvider>();
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final subColor = isDark ? Colors.white54 : Colors.black54;

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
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
              if (playlistName != null) ...[
                Divider(color: textColor.withValues(alpha: 0.1)),
                ListTile(
                  leading: const Icon(Icons.playlist_remove, color: Colors.red),
                  title: const Text(
                    'Remove from Playlist',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () {
                    context.read<PlaylistProvider>().removeFromPlaylist(
                      playlistName!,
                      media,
                    );
                    Navigator.pop(context);
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 50,
      height: 50,
      color: theme.colorScheme.primary.withValues(alpha: 0.1),
      child: Icon(
        media.isVideo ? Icons.movie_outlined : Icons.music_note,
        color: theme.colorScheme.primary.withValues(alpha: 0.4),
      ),
    );
  }
}
