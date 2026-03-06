import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playlist_provider.dart';
import '../widgets/glass_container.dart';
import '../widgets/media_tile.dart';
import '../widgets/pill_toggle.dart';

class PlaylistLibraryScreen extends StatefulWidget {
  const PlaylistLibraryScreen({super.key});

  @override
  State<PlaylistLibraryScreen> createState() => _PlaylistLibraryScreenState();
}

class _PlaylistLibraryScreenState extends State<PlaylistLibraryScreen> {
  bool _isAudio = true;

  @override
  Widget build(BuildContext context) {
    final playlistProvider = context.watch<PlaylistProvider>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textColor = colorScheme.onSurface;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.54);

    final filteredPlaylists = _isAudio
        ? playlistProvider.audioPlaylists
        : playlistProvider.videoPlaylists;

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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
          child: GestureDetector(
            onTap: () => _showCreatePlaylistDialog(context),
            child: GlassContainer(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              borderRadius: 12,
              child: Row(
                children: [
                  Icon(
                    Icons.add_circle_outline,
                    color: theme.primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Create New Playlist',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        Expanded(
          child: filteredPlaylists.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isAudio
                            ? Icons.music_note_outlined
                            : Icons.videocam_outlined,
                        size: 48,
                        color: colorScheme.onSurface.withValues(alpha: 0.1),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No ${_isAudio ? 'audio' : 'video'} playlists found',
                        style: TextStyle(color: subColor),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 100),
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
                      onTap: () => _showPlaylistDetails(context, playlistName),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showCreatePlaylistDialog(BuildContext context) {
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
                context.read<PlaylistProvider>().createPlaylist(
                  controller.text,
                );
                Navigator.pop(context);
              }
            },
            child: const Text('Create'),
          ),
        ],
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
    final allItems = context.watch<PlaylistProvider>().getPlaylistMedia(
      playlistName,
    );
    final playlist = allItems.where((m) => m.isVideo == !isAudio).toList();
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
          : ListView.builder(
              itemCount: playlist.length,
              itemBuilder: (context, index) =>
                  MediaTile(media: playlist[index]),
            ),
    );
  }
}
