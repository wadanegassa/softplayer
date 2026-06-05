import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/media_model.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/video_player_provider.dart';
import '../screens/video_player_screen.dart';
import '../screens/playlist_library_screen.dart';
import '../providers/selection_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'lazy_video_thumbnail.dart';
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
    final nowPlaying = context.select<PlayerProvider, ({bool current, bool active})>(
      (p) => (
        current: p.currentMedia?.id == media.id,
        active: p.currentMedia?.id == media.id && p.isPlaying,
      ),
    );
    final isPlaying = nowPlaying.current;
    final selectionProvider = context.read<SelectionProvider>();
    final isSelected = context.select<SelectionProvider, bool>(
      (s) => s.isSelected(media.id),
    );
    final isSelectionMode = context.select<SelectionProvider, bool>(
      (s) => s.isSelectionMode,
    );
    final playerProvider = context.read<PlayerProvider>();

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
      nowPlaying.active,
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
    return RepaintBoundary(
      child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: isDark 
            ? null 
            : Border.all(color: colorScheme.onSurface.withValues(alpha: 0.05), width: 1),
        boxShadow: [
          BoxShadow(
            color: isDark 
                ? Colors.black.withValues(alpha: 0.01) 
                : theme.primaryColor.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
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
                child: LazyVideoThumbnail(
                  videoPath: media.path,
                  artPath: media.artPath,
                ),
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
            ],
          ),
        ),
      ),
      selectedTileColor: Colors.transparent, 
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
    )),
    );
  }

  // ── Audio list tile (unchanged look) ────────────────────────────────────────
  Widget _buildAudioTile(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    Color textColor,
    Color subColor,
    bool isPlaying,
    bool showPlayingBars,
    bool isSelected,
    bool isSelectionMode,
    SelectionProvider selectionProvider,
    PlayerProvider playerProvider,
    bool isDark,
  ) {
    return RepaintBoundary(
      child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: isDark 
            ? null 
            : Border.all(color: colorScheme.onSurface.withValues(alpha: 0.05), width: 1),
        boxShadow: [
          BoxShadow(
            color: isDark 
                ? Colors.black.withValues(alpha: 0.01) 
                : theme.primaryColor.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        leading: Hero(
          tag: 'tile-art-${media.id}',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: Stack(
            alignment: Alignment.center,
            children: [
              int.tryParse(media.id) != null
                  ? QueryArtworkWidget(
                      id: int.parse(media.id),
                      type: ArtworkType.AUDIO,
                      artworkWidth: 60,
                      artworkHeight: 80,
                      artworkFit: BoxFit.cover,
                      nullArtworkWidget: _buildPlaceholder(context),
                      keepOldArtwork: true,
                    )
                  : (media.artPath != null
                      ? (media.artPath!.startsWith('http://') || media.artPath!.startsWith('https://')
                          ? Image.network(
                              media.artPath!,
                              width: 60,
                              height: 80,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                              filterQuality: FilterQuality.low,
                              errorBuilder: (context, error, stackTrace) =>
                                  _buildPlaceholder(context),
                            )
                          : Image.file(
                              File(media.artPath!),
                              width: 60,
                              height: 80,
                              fit: BoxFit.cover,
                              cacheWidth: 200,
                              cacheHeight: 250,
                              gaplessPlayback: true,
                              filterQuality: FilterQuality.low,
                              errorBuilder: (context, error, stackTrace) =>
                                  _buildPlaceholder(context),
                            ))
                      : _buildPlaceholder(context)),
            ],
          ),
        ),
      ),
      selectedTileColor: Colors.transparent, 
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
          else if (showPlayingBars)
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
    ),
    ),
    );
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
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final subColor = theme.colorScheme.onSurface.withValues(alpha: 0.54);

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        sheetContext.select<PlaylistProvider, String>((p) {
          final keys = p.playlists.entries
              .where((e) =>
                  (!media.isVideo && p.audioPlaylists.containsKey(e.key)) ||
                  (media.isVideo && p.videoPlaylists.containsKey(e.key)))
              .map((e) => e.key)
              .toList()
            ..sort();
          return keys.join('\u0001');
        });
        final playlistProv = sheetContext.read<PlaylistProvider>();
        final filteredEntries = playlistProv.playlists.entries
            .where((entry) =>
                (playlistProv.audioPlaylists.containsKey(entry.key) &&
                    !media.isVideo) ||
                (playlistProv.videoPlaylists.containsKey(entry.key) &&
                    media.isVideo))
            .toList();
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.7,
            ),
            child: SingleChildScrollView(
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
                  sheetContext.read<PlaylistProvider>().toggleFavorite(media);
                  Navigator.pop(sheetContext);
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
              if (filteredEntries.isEmpty)
                ListTile(
                  leading: Icon(Icons.add_rounded, color: theme.primaryColor),
                  title: Text(
                    'Create New Playlist',
                    style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    showCreatePlaylistDialog(sheetContext, initialIsAudio: !media.isVideo);
                  },
                )
              else ...[
                ...filteredEntries.map(
                  (entry) => ListTile(
                    leading: Icon(Icons.playlist_add, color: subColor),
                    title: Text(entry.key, style: TextStyle(color: textColor)),
                    onTap: () {
                      sheetContext.read<PlaylistProvider>().addToPlaylist(
                        entry.key,
                        media,
                      );
                      Navigator.pop(sheetContext);
                    },
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.add_rounded, color: theme.primaryColor),
                  title: Text(
                    'Create New Playlist',
                    style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    showCreatePlaylistDialog(sheetContext, initialIsAudio: !media.isVideo);
                  },
                ),
              ],
              if (playlistName != null) ...[
                Divider(color: textColor.withValues(alpha: 0.1)),
                ListTile(
                  leading: const Icon(Icons.playlist_remove, color: Colors.orange),
                  title: const Text(
                    'Remove from Playlist',
                    style: TextStyle(color: Colors.orange),
                  ),
                  onTap: () {
                    sheetContext.read<PlaylistProvider>().removeFromPlaylist(
                      playlistName!,
                      media,
                    );
                    Navigator.pop(sheetContext);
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
                  Navigator.pop(sheetContext);
                  _showDeleteConfirmation(context);
                },
              ),
            ],
          ),
        ),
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

  Widget _buildPlaceholder(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 80,
      height: 80,
      child: Icon(
        media.isVideo ? Icons.movie_outlined : Icons.music_note,
        color: theme.colorScheme.primary.withValues(alpha: 0.8),
      ),
    );
  }
}
