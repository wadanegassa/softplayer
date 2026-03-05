import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/media_tile.dart';
import '../widgets/media_grid_tile.dart';

class AudioLibraryScreen extends StatefulWidget {
  const AudioLibraryScreen({super.key});

  @override
  State<AudioLibraryScreen> createState() => _AudioLibraryScreenState();
}

class _AudioLibraryScreenState extends State<AudioLibraryScreen> {
  bool _isGridView = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final subColor = theme.brightness == Brightness.dark
        ? Colors.white54
        : Colors.black54;
    final iconColor = theme.brightness == Brightness.dark
        ? Colors.white
        : Colors.black;

    return Consumer<PlaylistProvider>(
      builder: (context, playlist, child) {
        final audioList = playlist.audioMedia;

        if (audioList.isEmpty) {
          return Center(
            child: Text(
              'No audio files found',
              style: TextStyle(color: subColor),
            ),
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: Icon(
                      _isGridView
                          ? Icons.view_list_rounded
                          : Icons.grid_view_rounded,
                      color: iconColor,
                    ),
                    onPressed: () {
                      setState(() {
                        _isGridView = !_isGridView;
                      });
                    },
                    tooltip: _isGridView ? 'List View' : 'Grid View',
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isGridView
                  ? GridView.builder(
                      padding: const EdgeInsets.only(
                        bottom: 100,
                        left: 16,
                        right: 16,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.85,
                          ),
                      itemCount: audioList.length,
                      itemBuilder: (context, index) =>
                          MediaGridTile(media: audioList[index]),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 100),
                      itemCount: audioList.length,
                      itemBuilder: (context, index) =>
                          MediaTile(media: audioList[index]),
                    ),
            ),
          ],
        );
      },
    );
  }
}
