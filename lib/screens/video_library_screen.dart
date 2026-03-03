import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/media_tile.dart';

class VideoLibraryScreen extends StatelessWidget {
  const VideoLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final subColor = theme.brightness == Brightness.dark ? Colors.white54 : Colors.black54;

    return Consumer<PlaylistProvider>(
      builder: (context, playlist, child) {
        final videoList = playlist.videoMedia;
        
        if (videoList.isEmpty) {
          return Center(
            child: Text('No video files found', style: TextStyle(color: subColor)),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 100),
          itemCount: videoList.length,
          itemBuilder: (context, index) => MediaTile(media: videoList[index]),
        );
      },
    );
  }
}
