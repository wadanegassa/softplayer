import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/media_model.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/selection_provider.dart';
import '../providers/video_player_provider.dart';
import '../screens/video_player_screen.dart';
import 'dart:io';

class MediaGridTile extends StatelessWidget {
  final MediaModel media;
  final String? playlistName;

  const MediaGridTile({super.key, required this.media, this.playlistName});

  @override
  Widget build(BuildContext context) {
    final playerProvider = context.watch<PlayerProvider>();
    final isPlaying = playerProvider.currentMedia?.id == media.id;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final textColor = colorScheme.onSurface;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.54);
    final selection = context.watch<SelectionProvider>();
    final isSelected = selection.isSelected(media.id);

    return GestureDetector(
      onLongPress: () {
        if (!selection.isSelectionMode) {
          selection.enterSelectionMode(media.id);
        }
      },
      onTap: () {
        if (selection.isSelectionMode) {
          selection.toggleSelection(media.id);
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
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(color: theme.primaryColor, width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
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
                                  _buildPlaceholder(context),
                            )
                          : _buildPlaceholder(context),
                      if (media.isVideo) ...[
                        // don not uncomment this cuz the overlay icon is not necessary
                        // Container(color: Colors.black.withValues(alpha: 0.2)),
                        // Center(
                        //   child: Icon(
                        //     Icons.play_circle_fill,
                        //     color: Colors.white.withValues(alpha: 0.8),
                        //     size: 48,
                        //   ),
                        // ),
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
                            color: isPlaying ? theme.primaryColor : textColor,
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textColor = colorScheme.onSurface;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.54);

    showModalBottomSheet(
      context: context,
      backgroundColor: colorScheme.surface,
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
      color: theme.colorScheme.primary.withValues(alpha: 0.1),
      child: Center(
        child: Icon(
          media.isVideo ? Icons.movie_outlined : Icons.music_note,
          color: theme.colorScheme.primary.withValues(alpha: 0.4),
          size: 40,
        ),
      ),
    );
  }
}
