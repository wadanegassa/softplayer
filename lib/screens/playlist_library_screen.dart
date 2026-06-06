import 'package:flutter/material.dart';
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
import 'dart:io';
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
                child: filteredPlaylists.isEmpty
                    ? _buildEmptyPlaylists(colorScheme, subColor)
                    : isGridView
                        ? _buildPlaylistGrid(context, filteredPlaylists,
                            theme, colorScheme, textColor, subColor)
                        : _buildPlaylistList(context, filteredPlaylists,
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
    Map<String, List<String>> filteredPlaylists,
    ThemeData theme,
    ColorScheme colorScheme,
    Color textColor,
    Color subColor,
  ) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 120), // Increased padding to clear mini-player and FAB
      physics: const AlwaysScrollableScrollPhysics(),
      gridDelegate: libraryPlaylistGridDelegate(context),
      itemCount: filteredPlaylists.keys.length,
      itemBuilder: (context, index) {
        final name = filteredPlaylists.keys.elementAt(index);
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
    Map<String, List<String>> filteredPlaylists,
    ThemeData theme,
    ColorScheme colorScheme,
    Color textColor,
    Color subColor,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 120), // Increased padding to clear mini-player and FAB
      physics: const AlwaysScrollableScrollPhysics(),
      cacheExtent: 400,
      itemCount: filteredPlaylists.keys.length,
      itemBuilder: (context, index) {
        final name = filteredPlaylists.keys.elementAt(index);
        final items = filteredPlaylists[name] ?? [];
        final duration = context.read<PlaylistProvider>().getTotalDuration(name);
        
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
                border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.05)),
              ),
              child: Row(
                children: [
                  // Smaller Collage for list
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: theme.primaryColor.withValues(alpha: 0.1),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _buildSmallCollage(context, name),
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
                          '${items.length} items • ${_formatDurationShort(duration)}',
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

  Widget _buildSmallCollage(BuildContext context, String playlistName) {
    final provider = context.read<PlaylistProvider>();
    final media = provider.getPlaylistMedia(playlistName).take(4).toList();
    if (media.isEmpty) {
      return Icon(
        _isAudio ? Icons.music_note_rounded : Icons.movie_rounded,
        color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
      );
    }
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
      ),
      itemCount: 4,
      itemBuilder: (context, index) {
        if (index >= media.length) return Container(color: Colors.transparent);
        final item = media[index];
        return item.artPath != null
            ? (item.artPath!.startsWith('http://') || item.artPath!.startsWith('https://')
                ? Image.network(
                    item.artPath!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                      child: Icon(
                        _isAudio ? Icons.music_note_rounded : Icons.movie_rounded,
                        color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
                      ),
                    ),
                  )
                : Image.file(
                    File(item.artPath!),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                      child: Icon(
                        _isAudio ? Icons.music_note_rounded : Icons.movie_rounded,
                        color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
                      ),
                    ),
                  ))
            : Container(color: Theme.of(context).primaryColor.withValues(alpha: 0.05));
      },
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
      (p) => p.getPlaylistMedia(playlistName).where((m) => m.isVideo == !isAudio).toList(),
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
          // Play all button
          if (playlist.isNotEmpty)
            IconButton(
              icon: Icon(Icons.play_arrow_rounded, color: colorScheme.primary, size: 28),
              tooltip: 'Play All',
              onPressed: () => _playAll(context, playlist),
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

  void _playAll(BuildContext context, List<MediaModel> playlist) {
    if (isAudio) {
      context.read<PlayerProvider>().playMedia(playlist.first, playlist);
    } else {
      context.read<VideoPlayerProvider>().playMedia(
        playlist.first,
        context.read<PlayerProvider>(),
      );
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const VideoPlayerScreen()),
      );
    }
  }
}
