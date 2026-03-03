import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/media_tile.dart';

class AudioLibraryScreen extends StatelessWidget {
  const AudioLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final subColor = theme.brightness == Brightness.dark ? Colors.white54 : Colors.black54;

    return Consumer<PlaylistProvider>(
      builder: (context, playlist, child) {
        final audioList = playlist.audioMedia;
        
        if (audioList.isEmpty) {
          return Center(
            child: Text('No audio files found', style: TextStyle(color: subColor)),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 100),
          itemCount: audioList.length,
          itemBuilder: (context, index) => MediaTile(media: audioList[index]),
        );
      },
    );
  }
}
