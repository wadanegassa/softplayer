import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/layout/library_layout.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/media_tile.dart';
import '../widgets/media_grid_tile.dart';
import '../models/media_model.dart';

class AudioLibraryScreen extends StatefulWidget {
  const AudioLibraryScreen({super.key});

  @override
  State<AudioLibraryScreen> createState() => _AudioLibraryScreenState();
}

class _AudioLibraryScreenState extends State<AudioLibraryScreen>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late TabController _tabController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.54);

    return Column(
      children: [
        TabBar(
          controller: _tabController,
          labelColor: theme.primaryColor,
          unselectedLabelColor: subColor,
          indicatorColor: theme.primaryColor,
          dividerColor: Colors.transparent,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          enableFeedback: true,
          splashBorderRadius: BorderRadius.circular(12),
          physics: const BouncingScrollPhysics(),
          tabs: const [
            Tab(text: 'All Songs'),
            Tab(text: 'Folders'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            physics: const BouncingScrollPhysics(),
            children: [
              _buildAllSongsTab(context, subColor),
              _buildFoldersTab(context, subColor),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAllSongsTab(BuildContext context, Color subColor) {
    return Selector2<PlaylistProvider, ThemeProvider, (List<MediaModel>, bool)>(
      selector: (_, provider, theme) =>
          (provider.audioMedia, theme.isGridView),
      builder: (context, data, child) {
        final audioList = data.$1;
        final isGridView = data.$2;
        if (audioList.isEmpty) {
          return _buildEmptyState(context, 'No audio files found', subColor);
        }

        return RefreshIndicator(
          onRefresh: () => context.read<PlaylistProvider>().scanMedia(),
          child: isGridView
              ? GridView.builder(
                  padding: const EdgeInsets.only(
                      top: 16, bottom: 100, left: 16, right: 16),
                  physics: const AlwaysScrollableScrollPhysics(),
                  gridDelegate: libraryMediaGridDelegate(context),
                  itemCount: audioList.length,
                  itemBuilder: (context, index) => MediaGridTile(
                    key: ValueKey(audioList[index].id),
                    media: audioList[index],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 100, top: 8),
                  physics: const AlwaysScrollableScrollPhysics(),
                  cacheExtent: 400,
                  itemExtent: 84.0,
                  itemCount: audioList.length,
                  itemBuilder: (context, index) => MediaTile(
                    key: ValueKey(audioList[index].id),
                    media: audioList[index],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildFoldersTab(BuildContext context, Color subColor) {
    return Selector<PlaylistProvider, List<String>>(
      selector: (_, provider) => provider.audioFolderNames,
      builder: (context, folderNames, child) {
        if (folderNames.isEmpty) {
          return _buildEmptyState(context, 'No folders found', subColor);
        }

        final folderMap = context.read<PlaylistProvider>().audioFolders;

        return RefreshIndicator(
          onRefresh: () => context.read<PlaylistProvider>().scanMedia(),
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 100, top: 8),
            cacheExtent: 400,
            itemCount: folderNames.length,
            itemBuilder: (context, index) {
              final folderName = folderNames[index];
              final count = folderMap[folderName]!.length;
              return ListTile(
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.folder_rounded,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                title: Text(
                  folderName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('$count ${count == 1 ? "song" : "songs"}'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _showFolderContent(
                  context,
                  folderName,
                  folderMap[folderName]!,
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, String message, Color subColor) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return RefreshIndicator(
          onRefresh: () => context.read<PlaylistProvider>().scanMedia(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: subColor),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showFolderContent(
    BuildContext context,
    String folderName,
    List<MediaModel> mediaList,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(folderName),
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: ListView.builder(
            padding: const EdgeInsets.only(bottom: 20),
            itemExtent: 84.0,
            itemCount: mediaList.length,
            itemBuilder: (context, index) => MediaTile(media: mediaList[index]),
          ),
        ),
      ),
    );
  }
}
