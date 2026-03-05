import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/glass_container.dart';
import '../widgets/media_tile.dart';
import '../models/media_model.dart';

class PlaylistLibraryScreen extends StatelessWidget {
  const PlaylistLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final playlistProvider = context.watch<PlaylistProvider>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textColor = colorScheme.onSurface;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.54);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(24.0),
          child: GestureDetector(
            onTap: () => _showCreatePlaylistDialog(context),
            child: GlassContainer(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              borderRadius: 15,
              child: Row(
                children: [
                  Icon(Icons.add_circle_outline, color: theme.primaryColor),
                  const SizedBox(width: 16),
                  Text(
                    'Create New Playlist',
                    style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ),
        
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 100),
            itemCount: playlistProvider.playlists.keys.length,
            itemBuilder: (context, index) {
              final playlistName = playlistProvider.playlists.keys.elementAt(index);
              final itemsCount = playlistProvider.playlists[playlistName]?.length ?? 0;

              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                leading: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.playlist_play, color: theme.primaryColor),
                ),
                title: Text(
                  playlistName,
                  style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '$itemsCount tracks',
                  style: TextStyle(color: subColor, fontSize: 12),
                ),
                trailing: Icon(Icons.arrow_forward_ios, color: subColor.withValues(alpha: 0.5), size: 16),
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

  void _showPlaylistDetails(BuildContext context, String name) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PlaylistDetailScreen(playlistName: name),
      ),
    );
  }
}

class PlaylistDetailScreen extends StatelessWidget {
  final String playlistName;
  const PlaylistDetailScreen({super.key, required this.playlistName});

  @override
  Widget build(BuildContext context) {
    final playlist = context.watch<PlaylistProvider>().getPlaylistMedia(playlistName);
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
        ? Center(child: Text('Empty Playlist', style: TextStyle(color: subColor)))
        : ListView.builder(
            itemCount: playlist.length,
            itemBuilder: (context, index) => MediaTile(media: playlist[index]),
          ),
    );
  }
}
