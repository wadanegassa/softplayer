import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/media_model.dart';
import '../providers/playlist_provider.dart';
import '../widgets/media_tile.dart';

class RecentLibraryScreen extends StatelessWidget {
  const RecentLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Recently Played'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Selector<PlaylistProvider, List<MediaModel>>(
        selector: (_, p) => p.recentMedia,
        builder: (context, recent, child) {
          if (recent.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 80,
                    color: colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No history yet',
                    style: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 20),
            physics: const AlwaysScrollableScrollPhysics(),
            cacheExtent: 400,
            itemExtent: 84.0,
            itemCount: recent.length,
            itemBuilder: (context, index) {
              final m = recent[index];
              return MediaTile(key: ValueKey(m.id), media: m);
            },
          );
        },
      ),
    );
  }
}
