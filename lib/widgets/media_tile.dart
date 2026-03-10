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

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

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
    final isDark = theme.brightness == Brightness.dark;

    if (media.isVideo) {
      return _buildVideoTile(
        context,
        theme,
        colorScheme,
        textColor,
        subColor,
        isPlaying,
        isSelected,
        isSelectionMode,
        selectionProvider,
        playerProvider,
        isDark,
      );
    }

    return _buildAudioTile(
      context,
      theme,
      colorScheme,
      textColor,
      subColor,
      isPlaying,
      isSelected,
      isSelectionMode,
      selectionProvider,
      playerProvider,
      isDark,
    );
  }

  // ── Video list tile ──────────────────────────────────────────────────────────
  Widget _buildVideoTile(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    Color textColor,
    Color subColor,
    bool isPlaying,
    bool isSelected,
    bool isSelectionMode,
    SelectionProvider selectionProvider,
    PlayerProvider playerProvider,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isSelected
            ? theme.primaryColor.withValues(alpha: isDark ? 0.08 : 0.12)
            : (isDark ? colorScheme.surface : Colors.transparent),
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark 
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : [
                BoxShadow(
                  color: theme.primaryColor.withValues(alpha: 0.03),
                  blurRadius: 15,
                  offset: const Offset(0, 4),
                ),
              ],
        border: Border.all(
           color: isSelected
              ? theme.primaryColor.withValues(alpha: 0.5)
              : (isDark ? theme.dividerColor.withValues(alpha: 0.06) : theme.primaryColor.withValues(alpha: 0.1)),
        ),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: Hero(
          tag: 'tile-art-${media.id}',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 80,
                height: 50,
                child: media.artPath != null
                    ? Image.file(
                        File(media.artPath!),
                        fit: BoxFit.cover,
                        cacheWidth: 300,
                        errorBuilder: (ctx, err, st) =>
                            _buildVideoPlaceholder(context),
                      )
                    : _buildVideoPlaceholder(context),
              ),
              // Play button overlay
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              // Selection overlay
              if (isSelectionMode && isSelected)
                Container(
                  color: theme.primaryColor.withValues(alpha: 0.4),
                  child: const Center(
                    child: Icon(Icons.check, color: Colors.white, size: 24),
                  ),
                ),
            ],
          ),
        ),
      ),
      selectedTileColor: Colors.transparent, // Handled by container
      title: Text(
        media.title,
        style: TextStyle(
          color: isPlaying ? theme.primaryColor : textColor,
          fontWeight: FontWeight.w600,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Row(
        children: [
          Icon(Icons.movie_outlined, size: 12, color: subColor),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              media.album,
              style: TextStyle(color: subColor, fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _formatDuration(media.duration),
            style: TextStyle(color: subColor, fontSize: 11),
          ),
        ],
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
          else
            IconButton(
              icon: Icon(Icons.more_vert, color: subColor),
              onPressed: () {
                Feedback.forTap(context);
                _showMediaOptions(context);
              },
            ),
        ],
      ),
      onTap: () {
        if (isSelectionMode) {
          selectionProvider.toggleSelection(media.id);
          return;
        }
        _playVideo(context, playerProvider);
      },
      onLongPress: () {
        if (!isSelectionMode) selectionProvider.enterSelectionMode(media.id);
      },
    ));
  }

  // ── Audio list tile (unchanged look) ────────────────────────────────────────
  Widget _buildAudioTile(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    Color textColor,
    Color subColor,
    bool isPlaying,
    bool isSelected,
    bool isSelectionMode,
    SelectionProvider selectionProvider,
    PlayerProvider playerProvider,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isSelected
            ? theme.primaryColor.withValues(alpha: isDark ? 0.08 : 0.12)
            : (isDark ? colorScheme.surface : Colors.transparent),
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark 
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : [
                BoxShadow(
                  color: theme.primaryColor.withValues(alpha: 0.03),
                  blurRadius: 15,
                  offset: const Offset(0, 4),
                ),
              ],
        border: Border.all(
           color: isSelected
              ? theme.primaryColor.withValues(alpha: 0.5)
              : (isDark ? theme.dividerColor.withValues(alpha: 0.06) : theme.primaryColor.withValues(alpha: 0.1)),
        ),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: Hero(
          tag: 'tile-art-${media.id}',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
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
            ],
          ),
        ),
      ),
      selectedTileColor: Colors.transparent, // Handled by container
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
              icon: const Icon(Icons.play_arrow_rounded),
              color: subColor.withValues(alpha: 0.7),
              onPressed: () {
                context.read<VideoPlayerProvider>().stop();
                context.read<PlayerProvider>().playMedia(
                  media,
                  context.read<PlaylistProvider>().audioMedia,
                );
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
        context.read<VideoPlayerProvider>().stop();
        context.read<PlayerProvider>().playMedia(
          media,
          context.read<PlaylistProvider>().audioMedia,
        );
      },
      onLongPress: () {
        if (!isSelectionMode) {
          selectionProvider.enterSelectionMode(media.id);
        }
      },
    ));
  }

  void _playVideo(BuildContext context, PlayerProvider playerProvider) {
    final videoPlaylist = context.read<PlaylistProvider>().videoMedia;
    context.read<VideoPlayerProvider>().playMedia(
      media,
      playerProvider,
      videoPlaylist,
    );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const VideoPlayerScreen()),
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
                  leading: const Icon(Icons.playlist_remove, color: Colors.orange),
                  title: const Text(
                    'Remove from Playlist',
                    style: TextStyle(color: Colors.orange),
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
              Divider(color: textColor.withValues(alpha: 0.1)),
              ListTile(
                leading: const Icon(Icons.delete_forever_rounded, color: Colors.red),
                title: const Text(
                  'Delete from Device',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showDeleteConfirmation(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete File?'),
        content: Text(
          'Are you sure you want to permanently delete "${media.title}" from your device? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<PlaylistProvider>().deleteMediaBatch([media.id]);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Deleted ${media.title}')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoPlaceholder(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: Colors.black87,
      child: Center(
        child: Icon(
          Icons.movie_outlined,
          color: theme.primaryColor.withValues(alpha: 0.5),
          size: 30,
        ),
      ),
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
