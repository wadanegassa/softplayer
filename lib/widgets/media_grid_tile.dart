import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/media_model.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/selection_provider.dart';
import '../providers/video_player_provider.dart';
import '../screens/video_player_screen.dart';
import '../screens/playlist_library_screen.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'lazy_video_thumbnail.dart';
import 'dart:io';

class MediaGridTile extends StatelessWidget {
  final MediaModel media;
  final String? playlistName;

  const MediaGridTile({super.key, required this.media, this.playlistName});

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    // Select narrow fields only — PlayerProvider notifies ~5×/s while playing; watch() would rebuild every tile.
    final isPlaying = context.select<PlayerProvider, bool>(
      (p) => p.currentMedia?.id == media.id,
    );
    final isSelected = context.select<SelectionProvider, bool>(
      (s) => s.isSelected(media.id),
    );
    final isSelectionMode = context.select<SelectionProvider, bool>(
      (s) => s.isSelectionMode,
    );
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final textColor = colorScheme.onSurface;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.54);
    final selection = context.read<SelectionProvider>();

    if (media.isVideo) {
      return RepaintBoundary(
        child: _buildVideoCard(
          context,
          theme,
          colorScheme,
          isDark,
          textColor,
          subColor,
          isPlaying,
          isSelected,
          isSelectionMode,
          selection,
        ),
      );
    }

    return RepaintBoundary(
      child: _buildAudioCard(
        context,
        theme,
        colorScheme,
        isDark,
        textColor,
        subColor,
        isPlaying,
        isSelected,
        isSelectionMode,
        selection,
      ),
    );
  }

  // ── Video Grid Card ─────────────────────────────────────────────────────────
  Widget _buildVideoCard(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    bool isDark,
    Color textColor,
    Color subColor,
    bool isPlaying,
    bool isSelected,
    bool isSelectionMode,
    SelectionProvider selection,
  ) {
    final duration = media.duration;

    return GestureDetector(
      onLongPress: () {
        if (!isSelectionMode) {
          selection.enterSelectionMode(media.id);
        }
      },
      onTap: () {
        if (isSelectionMode) {
          selection.toggleSelection(media.id);
          return;
        }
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
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isDark ? colorScheme.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isDark 
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ]
              : [
                  BoxShadow(
                    color: theme.primaryColor.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
          border: isSelected
              ? Border.all(color: theme.primaryColor, width: 2)
              : Border.all(color: isDark ? theme.dividerColor.withValues(alpha: 0.1) : theme.primaryColor.withValues(alpha: 0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Thumbnail area ────────────────────────────────────────────────
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Thumbnail
                    Hero(
                      tag: 'grid-art-${media.id}',
                      child: media.artPath != null
                          ? (media.artPath!.startsWith('http://') || media.artPath!.startsWith('https://')
                              ? Image.network(
                                  media.artPath!,
                                  fit: BoxFit.cover,
                                  gaplessPlayback: true,
                                  filterQuality: FilterQuality.low,
                                  errorBuilder: (ctx, err, st) =>
                                      _buildVideoPlaceholder(context, theme),
                                )
                              : Image.file(
                                  File(media.artPath!),
                                  fit: BoxFit.cover,
                                  cacheWidth: 400,
                                  gaplessPlayback: true,
                                  filterQuality: FilterQuality.low,
                                  errorBuilder: (ctx, err, st) =>
                                      _buildVideoPlaceholder(context, theme),
                                ))
                          : _buildVideoPlaceholder(context, theme),
                    ),

                    // Dark gradient scrim
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Color(0x99000000),
                          ],
                          stops: [0.4, 1.0],
                        ),
                      ),
                    ),

                    // Centered play button
                    Center(
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.88),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.black87,
                          size: 26,
                        ),
                      ),
                    ),

                    // Duration badge (bottom-left)
                    if (duration.inSeconds > 0)
                      Positioned(
                        bottom: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _formatDuration(duration),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),

                    // Selection indicator (top-left)
                    if (isSelectionMode)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          width: 24,
                          height: 24,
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

                    // "Now playing" glow ring
                    if (isPlaying)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: theme.primaryColor,
                              width: 3.0,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // ── Info row ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 6, 10),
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
                            fontSize: 12.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(
                              Icons.folder_outlined,
                              size: 10,
                              color: subColor,
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                media.album,
                                style:
                                    TextStyle(color: subColor, fontSize: 10.5),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Feedback.forTap(context);
                      _showMediaOptions(context);
                    },
                    child: Icon(Icons.more_vert, color: subColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Audio Grid Card (unchanged visuals) ─────────────────────────────────────
  Widget _buildAudioCard(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    bool isDark,
    Color textColor,
    Color subColor,
    bool isPlaying,
    bool isSelected,
    bool isSelectionMode,
    SelectionProvider selection,
  ) {
    return GestureDetector(
      onLongPress: () {
        if (!isSelectionMode) {
          selection.enterSelectionMode(media.id);
        }
      },
      onTap: () {
        if (isSelectionMode) {
          selection.toggleSelection(media.id);
          return;
        }
        context.read<VideoPlayerProvider>().stop();
        // If inside a playlist, queue that playlist; otherwise use the full library
        final queue = playlistName != null
            ? context.read<PlaylistProvider>().getPlaylistMedia(playlistName!).where((m) => !m.isVideo).toList()
            : context.read<PlaylistProvider>().audioMedia;
        context.read<PlayerProvider>().playMedia(media, queue);
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? colorScheme.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isDark 
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ]
              : [
                  BoxShadow(
                    color: theme.primaryColor.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
          border: isSelected
              ? Border.all(color: theme.primaryColor, width: 2)
              : Border.all(color: isDark ? theme.dividerColor.withValues(alpha: 0.1) : theme.primaryColor.withValues(alpha: 0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Hero(
                tag: 'grid-art-${media.id}',
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildAudioArtwork(context, theme),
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

  // ── Helpers ─────────────────────────────────────────────────────────────────
  Widget _buildAudioArtwork(BuildContext context, ThemeData theme) {
    final numericId = int.tryParse(media.id);
    if (numericId != null) {
      return QueryArtworkWidget(
        id: numericId,
        type: ArtworkType.AUDIO,
        artworkWidth: 300,
        artworkHeight: 300,
        artworkFit: BoxFit.cover,
        artworkBorder: BorderRadius.zero,
        keepOldArtwork: true,
        nullArtworkWidget: _buildPlaceholder(context, theme),
      );
    }
    if (media.artPath != null) {
      if (media.artPath!.startsWith('http://') || media.artPath!.startsWith('https://')) {
        return Image.network(
          media.artPath!,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          filterQuality: FilterQuality.low,
          errorBuilder: (_, __, ___) => _buildPlaceholder(context, theme),
        );
      }
      return Image.file(
        File(media.artPath!),
        fit: BoxFit.cover,
        cacheWidth: 300,
        gaplessPlayback: true,
        filterQuality: FilterQuality.low,
        errorBuilder: (_, __, ___) => _buildPlaceholder(context, theme),
      );
    }
    return _buildPlaceholder(context, theme);
  }

  Widget _buildVideoPlaceholder(BuildContext context, ThemeData theme) {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Icon(
          Icons.movie_outlined,
          color: theme.primaryColor.withValues(alpha: 0.5),
          size: 40,
        ),
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context, ThemeData theme) {
    return Container(
      color: theme.colorScheme.primary.withValues(alpha: 0.1),
      child: Center(
        child: Icon(
          Icons.music_note,
          color: theme.colorScheme.primary.withValues(alpha: 0.4),
          size: 40,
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
                  leading: const Icon(Icons.playlist_remove, color: Colors.red),
                  title: const Text(
                    'Remove from Playlist',
                    style: TextStyle(color: Colors.red),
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
            ],
          ),
        );
      },
    );
  }
}
