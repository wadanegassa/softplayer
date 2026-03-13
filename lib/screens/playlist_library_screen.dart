import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../models/media_model.dart';
import '../widgets/media_tile.dart';
import '../widgets/media_grid_tile.dart';
import '../widgets/pill_toggle.dart';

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
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
          child: Center(
            child: PillToggle(
              leftText: 'Audio',
              rightText: 'Video',
              isLeftSelected: _isAudio,
              onChanged: (val) => setState(() => _isAudio = val),
            ),
          ),
        ),

        // Deleting the old 'Create New Playlist' button as requested.
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => playlistProvider.scanMedia(),
            child: filteredPlaylists.isEmpty
                ? SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height - 300,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _isAudio
                                  ? Icons.music_note
                                  : Icons.videocam_outlined,
                              size: 48,
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.1,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No ${_isAudio ? 'audio' : 'video'} playlists found',
                              style: TextStyle(color: subColor),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : context.watch<ThemeProvider>().isGridView
                    ? GridView.builder(
                        padding: const EdgeInsets.only(
                            left: 16, right: 16, top: 0, bottom: 100),
                        physics: const AlwaysScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 1.3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: filteredPlaylists.keys.length,
                        itemBuilder: (context, index) {
                          final playlistName =
                              filteredPlaylists.keys.elementAt(index);
                          final items = filteredPlaylists[playlistName] ?? [];
                          final itemsCount = items.length;

                          return InkWell(
                            onTap: () =>
                                _showPlaylistDetails(context, playlistName),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              decoration: BoxDecoration(
                                color: colorScheme.surface
                                    .withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: colorScheme.onSurface
                                      .withValues(alpha: 0.05),
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: theme.primaryColor
                                          .withValues(alpha: 0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.playlist_play,
                                      color: theme.primaryColor,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8.0),
                                    child: Text(
                                      playlistName,
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: textColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$itemsCount items',
                                    style: TextStyle(
                                        color: subColor, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 100),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: filteredPlaylists.keys.length,
                        itemBuilder: (context, index) {
                          final playlistName = filteredPlaylists.keys.elementAt(
                            index,
                          );
                          final items = filteredPlaylists[playlistName] ?? [];
                          final itemsCount = items.length;

                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 4,
                            ),
                            leading: Container(
                              width: 45,
                              height: 45,
                              decoration: BoxDecoration(
                                color: theme.primaryColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.playlist_play,
                                color: theme.primaryColor,
                                size: 24,
                              ),
                            ),
                            title: Text(
                              playlistName,
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Text(
                              '$itemsCount ${_isAudio ? 'audio tracks' : 'videos'}',
                              style: TextStyle(color: subColor, fontSize: 12),
                            ),
                            trailing: Icon(
                              Icons.arrow_forward_ios,
                              color: subColor.withValues(alpha: 0.3),
                              size: 14,
                            ),
                            onTap: () =>
                                _showPlaylistDetails(context, playlistName),
                          );
                        },
                      ),
          ),
        ),
      ],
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

void showCreatePlaylistDialog(BuildContext context) {
  final controller = TextEditingController();
  final colorScheme = Theme.of(context).colorScheme;
  final textColor = colorScheme.onSurface;

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: colorScheme.surface,
      title: Text('New Playlist', style: TextStyle(color: textColor)),
      content: TextField(
        controller: controller,
        style: TextStyle(color: textColor),
        decoration: InputDecoration(
          hintText: 'Playlist Name',
          hintStyle: TextStyle(color: textColor.withValues(alpha: 0.3)),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            if (controller.text.isNotEmpty) {
              context.read<PlaylistProvider>().createPlaylist(controller.text);
              Navigator.pop(context);
            }
          },
          child: const Text('Create'),
        ),
      ],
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
        title: Text(playlistName, style: TextStyle(color: textColor)),
        iconTheme: IconThemeData(color: textColor),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              context.read<PlaylistProvider>().deletePlaylist(playlistName);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: playlist.isEmpty
          ? Center(
              child: Text(
                'No ${isAudio ? 'audio' : 'video'} items in this playlist',
                style: TextStyle(color: subColor),
              ),
            )
          : context.watch<ThemeProvider>().isGridView
              ? GridView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.85,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: playlist.length,
                  itemBuilder: (context, index) => MediaGridTile(
                    media: playlist[index],
                    playlistName: playlistName,
                  ),
                )
              : ListView.builder(
                  itemCount: playlist.length,
                  itemBuilder: (context, index) => MediaTile(
                      media: playlist[index], playlistName: playlistName),
                ),
    );
  }
}
