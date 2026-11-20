import 'dart:io';

import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:provider/provider.dart';
import '../core/layout/library_layout.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/player_provider.dart';
import '../providers/video_player_provider.dart';
import '../models/media_model.dart';
import '../widgets/media_tile.dart';
import '../widgets/media_grid_tile.dart';
import '../widgets/pill_toggle.dart';
import '../widgets/mini_player.dart';
import '../widgets/lazy_video_thumbnail.dart';
import '../widgets/home_media_card.dart';
import 'video_player_screen.dart';

class PlaylistLibraryScreen extends StatefulWidget {
  const PlaylistLibraryScreen({super.key});

  @override
  State<PlaylistLibraryScreen> createState() => _PlaylistLibraryScreenState();
}

class _PlaylistLibraryScreenState extends State<PlaylistLibraryScreen>
    with AutomaticKeepAliveClientMixin {
  bool _isAudio = true;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textColor = colorScheme.onSurface;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.54);

    final filteredPlaylists = context.select<PlaylistProvider, Map<String, List<String>>>(
      (p) => _isAudio ? p.audioPlaylists : p.videoPlaylists,
    );
    final playlistProvider = context.read<PlaylistProvider>();
    final playlistNames = filteredPlaylists.keys.toList()..sort();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
          child: Column(
            children: [
              PillToggle(
                leftText: 'Audio',
                rightText: 'Video',
                isLeftSelected: _isAudio,
                onChanged: (val) => setState(() => _isAudio = val),
              ),
            ],
          ),
        ),

        Expanded(
          child: Selector<ThemeProvider, bool>(
            selector: (_, t) => t.isGridView,
            builder: (context, isGridView, _) {
              return RefreshIndicator(
                onRefresh: () => playlistProvider.scanMedia(),
                child: playlistNames.isEmpty
                    ? _buildEmptyPlaylists(colorScheme, subColor)
                    : isGridView
                        ? _buildPlaylistGrid(context, playlistNames,
                            theme, colorScheme, textColor, subColor)
                        : _buildPlaylistList(context, playlistNames,
                            theme, colorScheme, textColor, subColor),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyPlaylists(ColorScheme colorScheme, Color subColor) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _isAudio
                        ? Icons.music_note_rounded
                        : Icons.videocam_rounded,
                    size: 64,
                    color: colorScheme.primary.withValues(alpha: 0.1),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No ${_isAudio ? 'audio' : 'video'} playlists',
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap + to create your first one',
                    style: TextStyle(color: subColor, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlaylistGrid(
    BuildContext context,
    List<String> playlistNames,
    ThemeData theme,
    ColorScheme colorScheme,
    Color textColor,
    Color subColor,
  ) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 120),
      physics: const AlwaysScrollableScrollPhysics(),
      gridDelegate: libraryPlaylistGridDelegate(context),
      itemCount: playlistNames.length,
      itemBuilder: (context, index) {
        final name = playlistNames[index];
        return HomePlaylistCard(
          playlistName: name,
          isAudio: _isAudio,
          isGrid: true,
        );
      },
    );
  }

  Widget _buildPlaylistList(
    BuildContext context,
    List<String> playlistNames,
    ThemeData theme,
    ColorScheme colorScheme,
    Color textColor,
    Color subColor,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 120),
      physics: const AlwaysScrollableScrollPhysics(),
      cacheExtent: 400,
      itemCount: playlistNames.length,
      itemBuilder: (context, index) {
        final name = playlistNames[index];
        final playlistProv = context.read<PlaylistProvider>();
        final media = playlistProv.getPlaylistMedia(name, audio: _isAudio);
        final duration = playlistProv.getTotalDuration(name);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: InkWell(
            onTap: () => _showPlaylistDetails(context, name),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: colorScheme.onSurface.withValues(alpha: 0.05),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: theme.primaryColor.withValues(alpha: 0.1),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _buildArtworkTemplate(context, media),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${media.length} items • ${_formatDurationShort(duration)}',
                          style: TextStyle(color: subColor, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: subColor.withValues(alpha: 0.3),
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatDurationShort(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }

  /// 2x2 collage of track artwork (QueryArtwork / file / video thumbs).
  Widget _buildArtworkTemplate(BuildContext context, List<MediaModel> media) {
    final primary = Theme.of(context).primaryColor;
    final tiles = media.take(4).toList();
    if (tiles.isEmpty) {
      return Center(
        child: Icon(
          _isAudio ? Icons.queue_music_rounded : Icons.video_library_rounded,
          color: primary.withValues(alpha: 0.35),
          size: 28,
        ),
      );
    }

    if (tiles.length == 1) {
      return _playlistCoverTile(tiles.first, primary);
    }

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 1,
        crossAxisSpacing: 1,
      ),
      itemCount: 4,
      itemBuilder: (context, index) {
        if (index >= tiles.length) {
          return ColoredBox(color: primary.withValues(alpha: 0.06));
        }
        return _playlistCoverTile(tiles[index], primary);
      },
    );
  }

  Widget _playlistCoverTile(MediaModel item, Color primary) {
    if (item.isVideo) {
      return LazyVideoThumbnail(
        videoPath: item.path,
        artPath: item.artPath,
      );
    }

    final id = int.tryParse(item.id);
    if (id != null) {
      return QueryArtworkWidget(
        id: id,
        type: ArtworkType.AUDIO,
        artworkWidth: 80,
        artworkHeight: 80,
        artworkFit: BoxFit.cover,
        artworkBorder: BorderRadius.zero,
        nullArtworkWidget: _coverFallback(primary),
        keepOldArtwork: true,
      );
    }

    if (item.artPath != null && item.artPath!.isNotEmpty) {
      final path = item.artPath!;
      if (path.startsWith('http://') || path.startsWith('https://')) {
        return Image.network(
          path,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _coverFallback(primary),
        );
      }
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _coverFallback(primary),
      );
    }

    return _coverFallback(primary);
  }

  Widget _coverFallback(Color primary) {
    return ColoredBox(
      color: primary.withValues(alpha: 0.12),
      child: Icon(
        _isAudio ? Icons.music_note_rounded : Icons.movie_rounded,
        color: primary.withValues(alpha: 0.4),
        size: 18,
      ),
    );
  }

  void _showPlaylistDetails(BuildContext context, String name) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            PlaylistDetailScreen(playlistName: name, isAudio: _isAudio),
      ),
    );
  }
}

void showCreatePlaylistDialog(BuildContext context, {bool? initialIsAudio}) {
  final controller = TextEditingController();
  final colorScheme = Theme.of(context).colorScheme;
  final textColor = colorScheme.onSurface;
  bool isAudio = initialIsAudio ?? true;

  showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        backgroundColor: colorScheme.surface,
        title: Text('New Playlist', style: TextStyle(color: textColor)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              style: TextStyle(color: textColor),
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Playlist Name',
                hintStyle: TextStyle(color: textColor.withValues(alpha: 0.3)),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Type',
                  style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
                ),
                PillToggle(
                  leftText: 'Audio',
                  rightText: 'Video',
                  isLeftSelected: isAudio,
                  onChanged: (val) => setState(() => isAudio = val),
                  width: 140,
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<PlaylistProvider>().createPlaylist(controller.text, isAudio);
                Navigator.pop(context);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    ),
  );
}

class PlaylistDetailScreen extends StatelessWidget {
  final String playlistName;
  final bool isAudio;
  const PlaylistDetailScreen({
    super.key,
    required this.playlistName,
    required this.isAudio,
  });

  @override
  Widget build(BuildContext context) {
    final playlist = context.select<PlaylistProvider, List<MediaModel>>(
      (p) => p
          .getPlaylistMedia(playlistName, audio: isAudio)
          .where((m) => m.isVideo == !isAudio)
          .toList(),
    );
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textColor = colorScheme.onSurface;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.54);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(playlistName, style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        iconTheme: IconThemeData(color: textColor),
        actions: [
          if (playlist.isNotEmpty)
            IconButton(
              icon: Icon(Icons.play_arrow_rounded, color: colorScheme.primary, size: 28),
              tooltip: 'Play All',
              onPressed: () => _playAll(context, playlist),
            ),
          IconButton(
            icon: Icon(Icons.add_circle_outline_rounded, color: textColor),
            tooltip: 'Add ${isAudio ? "Music" : "Videos"}',
            onPressed: () => _showAddMediaSelector(context),
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: textColor),
            tooltip: 'Delete playlist',
            onPressed: () {
              context.read<PlaylistProvider>().deletePlaylist(playlistName);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Content
          playlist.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isAudio ? Icons.music_note_rounded : Icons.movie_rounded,
                        size: 64,
                        color: colorScheme.primary.withValues(alpha: 0.15),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No ${isAudio ? 'audio' : 'video'} in this playlist',
                        style: TextStyle(color: subColor, fontSize: 16),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => _showAddMediaSelector(context),
                        icon: const Icon(Icons.add_rounded, color: Colors.black),
                        label: Text('Add ${isAudio ? "Music" : "Videos"}'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
                )
              : Selector<ThemeProvider, bool>(
                  selector: (_, t) => t.isGridView,
                  builder: (context, isGridView, _) {
                    if (isGridView) {
                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
                        gridDelegate: libraryMediaGridDelegate(context),
                        cacheExtent: 400,
                        itemCount: playlist.length,
                        itemBuilder: (context, index) => MediaGridTile(
                          key: ValueKey(playlist[index].id),
                          media: playlist[index],
                          playlistName: playlistName,
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.only(top: 4, bottom: 110),
                      cacheExtent: 400,
                      itemExtent: 84,
                      itemCount: playlist.length,
                      itemBuilder: (context, index) => MediaTile(
                        key: ValueKey(playlist[index].id),
                        media: playlist[index],
                        playlistName: playlistName,
                      ),
                    );
                  },
                ),

          // Mini player overlay
          Selector2<PlayerProvider, VideoPlayerProvider, bool>(
            selector: (_, p, v) =>
                (p.currentMedia != null || v.currentMedia != null) &&
                !v.isMiniPlayer,
            builder: (context, isActive, _) {
              if (!isActive) return const SizedBox.shrink();
              return const Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: MiniPlayer(),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showAddMediaSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => _AddMediaToPlaylistSheet(
        playlistName: playlistName,
        isAudio: isAudio,
      ),
    );
  }

  void _playAll(BuildContext context, List<MediaModel> playlist) {
    if (isAudio) {
      context.read<PlayerProvider>().playMedia(playlist.first, playlist);
    } else {
      context.read<VideoPlayerProvider>().playMedia(
        playlist.first,
        context.read<PlayerProvider>(),
        playlist,
      );
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const VideoPlayerScreen()),
      );
    }
  }
}

class _AddMediaToPlaylistSheet extends StatefulWidget {
  final String playlistName;
  final bool isAudio;

  const _AddMediaToPlaylistSheet({
    required this.playlistName,
    required this.isAudio,
  });

  @override
  State<_AddMediaToPlaylistSheet> createState() => _AddMediaToPlaylistSheetState();
}

class _AddMediaToPlaylistSheetState extends State<_AddMediaToPlaylistSheet> {
  final Set<String> _selectedIds = {};
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textColor = colorScheme.onSurface;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.54);
    final isDark = theme.brightness == Brightness.dark;

    final playlistProvider = context.watch<PlaylistProvider>();
    
    // Get all media of matching type
    final allMedia = widget.isAudio ? playlistProvider.audioMedia : playlistProvider.videoMedia;
    
    // Get media currently in playlist
    final playlistMedia = playlistProvider.getPlaylistMedia(widget.playlistName);
    final currentIds = playlistMedia.map((m) => m.id).toSet();

    // Filter out items already in the playlist, and apply search query
    final availableMedia = allMedia.where((media) {
      final notInPlaylist = !currentIds.contains(media.id);
      final matchesSearch = media.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          media.artist.toLowerCase().contains(_searchQuery.toLowerCase());
      return notInPlaylist && matchesSearch;
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              // Pull bar
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: colorScheme.onSurface.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Add to ${widget.playlistName}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  TextButton(
                    onPressed: _selectedIds.isEmpty
                        ? null
                        : () {
                            playlistProvider.addToPlaylistBatch(
                              widget.playlistName,
                              _selectedIds.toList(),
                            );
                            Navigator.pop(context);
                          },
                    child: Text(
                      'Done (${_selectedIds.length})',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _selectedIds.isEmpty ? subColor : colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Search Field
              TextField(
                onChanged: (val) => setState(() => _searchQuery = val),
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: 'Search songs or videos...',
                  prefixIcon: Icon(Icons.search, color: subColor),
                  hintStyle: TextStyle(color: subColor.withValues(alpha: 0.5)),
                  filled: true,
                  fillColor: isDark ? Colors.white.withValues(alpha: 0.03) : colorScheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
              const SizedBox(height: 16),
              // List
              Expanded(
                child: availableMedia.isEmpty
                    ? Center(
                        child: Text(
                          _searchQuery.isEmpty ? 'All files are already in the playlist' : 'No matches found',
                          style: TextStyle(color: subColor),
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: availableMedia.length,
                        itemBuilder: (context, index) {
                          final media = availableMedia[index];
                          final isSelected = _selectedIds.contains(media.id);
                          return CheckboxListTile(
                            value: isSelected,
                            activeColor: colorScheme.primary,
                            checkColor: Colors.black,
                            title: Text(
                              media.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              media.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: subColor, fontSize: 12),
                            ),
                            secondary: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: media.isVideo
                                  ? Container(
                                      width: 44,
                                      height: 44,
                                      color: colorScheme.primary.withValues(alpha: 0.1),
                                      child: Icon(Icons.movie_outlined, color: colorScheme.primary, size: 20),
                                    )
                                  : Container(
                                      width: 44,
                                      height: 44,
                                      color: colorScheme.primary.withValues(alpha: 0.1),
                                      child: Icon(Icons.music_note_rounded, color: colorScheme.primary, size: 20),
                                    ),
                            ),
                            onChanged: (checked) {
                              setState(() {
                                if (checked == true) {
                                  _selectedIds.add(media.id);
                                } else {
                                  _selectedIds.remove(media.id);
                                }
                              });
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
