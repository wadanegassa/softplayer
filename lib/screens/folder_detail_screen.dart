import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import '../models/media_model.dart';
import '../providers/player_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/selection_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/video_player_provider.dart';
import '../widgets/media_tile.dart';
import '../widgets/media_grid_tile.dart';
import '../widgets/mini_player.dart';
import 'playlist_library_screen.dart';
import 'video_player_screen.dart';
import '../core/layout/library_layout.dart';

class FolderDetailScreen extends StatelessWidget {
  final String folderName;
  final bool isAudio;

  const FolderDetailScreen({
    super.key,
    required this.folderName,
    required this.isAudio,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textColor = colorScheme.onSurface;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.54);

    final folderMap = context.select<PlaylistProvider, Map<String, List<MediaModel>>>(
      (p) => isAudio ? p.audioFolders : p.videoFolders,
    );
    final mediaList = folderMap[folderName] ?? [];

    final isSelectionMode = context.select<SelectionProvider, bool>(
      (s) => s.isSelectionMode,
    );
    final selectionProvider = context.read<SelectionProvider>();
    final playlistProvider = context.read<PlaylistProvider>();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => selectionProvider.exitSelectionMode(),
              )
            : null,
        title: Text(
          isSelectionMode ? '${selectionProvider.selectedCount} Selected' : folderName,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: textColor),
        actions: [
          if (isSelectionMode) ...[
            IconButton(
              icon: const Icon(Icons.done_all),
              onPressed: () => selectionProvider.toggleAll(mediaList),
              tooltip: 'Select All',
            ),
          ] else ...[
            if (mediaList.isNotEmpty)
              IconButton(
                icon: Icon(Icons.play_arrow_rounded, color: colorScheme.primary, size: 28),
                tooltip: 'Play All',
                onPressed: () => _playAll(context, mediaList),
              ),
            Selector<ThemeProvider, bool>(
              selector: (_, tp) => tp.isGridView,
              builder: (context, isGridView, child) {
                return IconButton(
                  icon: Icon(
                    isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded,
                    color: colorScheme.onSurface,
                  ),
                  onPressed: () => context.read<ThemeProvider>().toggleViewMode(),
                  tooltip: isGridView ? 'List View' : 'Grid View',
                );
              },
            ),
          ],
        ],
      ),
      body: Stack(
        children: [
          // Content list/grid
          mediaList.isEmpty
              ? Center(
                  child: Text(
                    'No ${isAudio ? "audio" : "video"} files in this folder',
                    style: TextStyle(color: subColor),
                  ),
                )
              : Selector<ThemeProvider, bool>(
                  selector: (_, t) => t.isGridView,
                  builder: (context, isGridView, _) {
                    if (isGridView) {
                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 150),
                        gridDelegate: libraryMediaGridDelegate(context),
                        cacheExtent: 400,
                        itemCount: mediaList.length,
                        itemBuilder: (context, index) => MediaGridTile(
                          key: ValueKey(mediaList[index].id),
                          media: mediaList[index],
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.only(top: 4, bottom: 150),
                      cacheExtent: 400,
                      itemExtent: 84,
                      itemCount: mediaList.length,
                      itemBuilder: (context, index) => MediaTile(
                        key: ValueKey(mediaList[index].id),
                        media: mediaList[index],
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
              return Positioned(
                bottom: isSelectionMode ? 90 : 16,
                left: 16,
                right: 16,
                child: const MiniPlayer(),
              );
            },
          ),

          // Selection Toolbar Overlay
          if (isSelectionMode)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: _buildSelectionToolbar(context, selectionProvider, playlistProvider),
            ),
        ],
      ),
    );
  }

  Widget _buildSelectionToolbar(
    BuildContext context,
    SelectionProvider selection,
    PlaylistProvider playlist,
  ) {
    final theme = Theme.of(context);

    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
        border: Border.all(color: theme.colorScheme.onSurface.withValues(alpha: 0.05)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () {
              playlist.toggleFavoritesBatch(selection.selectedIds.toList());
              selection.exitSelectionMode();
            },
            tooltip: 'Favorite',
          ),
          IconButton(
            icon: const Icon(Icons.playlist_add),
            onPressed: () => _showBatchPlaylistDialog(context, selection, playlist),
            tooltip: 'Add to Playlist',
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () async {
              final selectedMedia = playlist.allMedia
                  .where((m) => selection.selectedIds.contains(m.id))
                  .toList();
              final paths = selectedMedia.map((m) => XFile(m.path)).toList();
              if (paths.isNotEmpty) {
                await Share.shareXFiles(
                  paths,
                  text: 'Check out these media files!',
                );
              }
            },
            tooltip: 'Share',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _confirmDelete(context, selection, playlist),
            tooltip: 'Delete',
          ),
        ],
      ),
    );
  }

  void _showBatchPlaylistDialog(
    BuildContext context,
    SelectionProvider selection,
    PlaylistProvider playlist,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final playlists = isAudio ? playlist.audioPlaylists.keys : playlist.videoPlaylists.keys;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Add Selected to Playlist',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              if (playlists.isEmpty)
                const ListTile(title: Text('No playlists yet'))
              else
                ...playlists.map(
                  (name) => ListTile(
                    leading: const Icon(Icons.playlist_add),
                    title: Text(name),
                    onTap: () {
                      playlist.addToPlaylistBatch(
                        name,
                        selection.selectedIds.toList(),
                      );
                      selection.exitSelectionMode();
                      Navigator.pop(context);
                    },
                  ),
                ),
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('Create New Playlist'),
                onTap: () {
                  Navigator.pop(context);
                  showCreatePlaylistDialog(context, initialIsAudio: isAudio);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(
    BuildContext context,
    SelectionProvider selection,
    PlaylistProvider playlist,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Items?'),
        content: Text(
          'Are you sure you want to delete ${selection.selectedCount} items permanently from your device?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final idsToDelete = selection.selectedIds.toList();
              await playlist.deleteMediaBatch(idsToDelete);
              selection.exitSelectionMode();
              if (context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Deleted ${idsToDelete.length} items'),
                  ),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _playAll(BuildContext context, List<MediaModel> mediaList) {
    if (isAudio) {
      context.read<VideoPlayerProvider>().stop();
      context.read<PlayerProvider>().playMedia(mediaList.first, mediaList);
    } else {
      context.read<VideoPlayerProvider>().playMedia(
            mediaList.first,
            context.read<PlayerProvider>(),
            mediaList,
          );
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const VideoPlayerScreen()),
      );
    }
  }
}
