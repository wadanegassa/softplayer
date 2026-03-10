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
  ) {
    final duration = media.duration;

    return GestureDetector(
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.primaryColor.withValues(alpha: 0.08)
              : colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(color: theme.primaryColor, width: 1.5)
              : Border.all(
                  color: colorScheme.onSurface.withValues(alpha: 0.06),
                ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Thumbnail with overlays
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(16),
              ),
              child: SizedBox(
                width: 120,
                height: 76,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Thumbnail
                    Hero(
                      tag: 'tile-art-${media.id}',
                      child: media.artPath != null
                          ? Image.file(
                              File(media.artPath!),
                              fit: BoxFit.cover,
                              errorBuilder: (ctx, err, st) =>
                                  _buildVideoPlaceholder(context),
                            )
                          : _buildVideoPlaceholder(context),
                    ),
                    // Dark scrim
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Colors.black.withValues(alpha: 0.1),
                            Colors.black.withValues(alpha: 0.35),
                          ],
                        ),
                      ),
                    ),
                    // Play button overlay
                    Center(
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.85),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.black.withValues(alpha: 0.8),
                          size: 20,
                        ),
                      ),
                    ),
                    // Duration badge
                    if (duration.inSeconds > 0)
                      Positioned(
                        bottom: 5,
                        right: 5,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            _formatDuration(duration),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                    // Selection checkbox
                    if (isSelectionMode)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? theme.primaryColor
                                : Colors.black.withValues(alpha: 0.4),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 1.5,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(
                                  Icons.check,
                                  size: 14,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Info section
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      media.title,
                      style: TextStyle(
                        color: isPlaying ? theme.primaryColor : textColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    // Meta row
                    Row(
                      children: [
                        Icon(
                          Icons.movie_outlined,
                          size: 12,
                          color: subColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          media.album,
                          style: TextStyle(color: subColor, fontSize: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Actions
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: IconButton(
                icon: Icon(Icons.more_vert, color: subColor, size: 20),
                onPressed: () => _showMediaOptions(context),
              ),
            ),
          ],
        ),
      ),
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
    bool isSelected,
    bool isSelectionMode,
    SelectionProvider selectionProvider,
    PlayerProvider playerProvider,
  ) {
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
