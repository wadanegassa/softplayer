import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playlist_provider.dart';
import '../widgets/media_tile.dart';
import '../widgets/media_grid_tile.dart';
import '../models/media_model.dart';

class AudioLibraryScreen extends StatefulWidget {
  const AudioLibraryScreen({super.key});

  @override
  State<AudioLibraryScreen> createState() => _AudioLibraryScreenState();
}

class _AudioLibraryScreenState extends State<AudioLibraryScreen> {
  bool _isGridView = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.54);
    final iconColor = colorScheme.onSurface.withValues(alpha: 0.26);

    return Selector<PlaylistProvider, List<MediaModel>>(
      selector: (_, provider) => provider.audioMedia,
      builder: (context, audioList, child) {
        if (audioList.isEmpty) {
          return RefreshIndicator(
            onRefresh: () => context.read<PlaylistProvider>().scanMedia(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: MediaQuery.of(context).size.height - 200,
                child: Center(
                  child: Text(
                    'No audio files found',
                    style: TextStyle(color: subColor),
                  ),
                ),
              ),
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
              child: RefreshIndicator(
                onRefresh: () => context.read<PlaylistProvider>().scanMedia(),
                child: _isGridView
                    ? GridView.builder(
                        padding: const EdgeInsets.only(
                          bottom: 100,
                          left: 16,
                          right: 16,
                        ),
                        physics: const AlwaysScrollableScrollPhysics(),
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
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemExtent: 84.0, // Optimized height for MediaTile (72 + 12 margins)
                        itemCount: audioList.length,
                        itemBuilder: (context, index) =>
                            MediaTile(media: audioList[index]),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}
