import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/media_tile.dart';
import '../widgets/media_grid_tile.dart';
import '../models/media_model.dart';

class VideoLibraryScreen extends StatefulWidget {
  const VideoLibraryScreen({super.key});

  @override
  State<VideoLibraryScreen> createState() => _VideoLibraryScreenState();
}

class _VideoLibraryScreenState extends State<VideoLibraryScreen>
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
    final iconColor = colorScheme.onSurface;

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
          tabs: const [
            Tab(text: 'Folders'),
            Tab(text: 'All Videos'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildFoldersTab(context, iconColor, subColor),
              _buildAllVideosTab(context, iconColor, subColor),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAllVideosTab(
    BuildContext context,
    Color iconColor,
    Color subColor,
  ) {
    return Selector<PlaylistProvider, List<MediaModel>>(
      selector: (_, provider) => provider.videoMedia,
      builder: (context, videoList, child) {
        if (videoList.isEmpty) {
          return _buildEmptyState(context, 'No video files found', subColor);
        }

        final isGridView = context.watch<ThemeProvider>().isGridView;

        return Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => context.read<PlaylistProvider>().scanMedia(),
                child: isGridView
                    ? GridView.builder(
                        padding: const EdgeInsets.only(
                          top: 16,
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
                        itemCount: videoList.length,
                        itemBuilder: (context, index) =>
                            MediaGridTile(media: videoList[index]),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 100, top: 8),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemExtent: 84.0,
                        itemCount: videoList.length,
                        itemBuilder: (context, index) =>
                            MediaTile(media: videoList[index]),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFoldersTab(
    BuildContext context,
    Color iconColor,
    Color subColor,
  ) {
    return Selector<PlaylistProvider, List<String>>(
      selector: (_, provider) => provider.videoFolderNames,
      builder: (context, folderNames, child) {
        if (folderNames.isEmpty) {
          return _buildEmptyState(context, 'No folders found', subColor);
        }

        final folderMap = context.read<PlaylistProvider>().videoFolders;

        return RefreshIndicator(
          onRefresh: () => context.read<PlaylistProvider>().scanMedia(),
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 100, top: 8),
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
                subtitle: Text('$count ${count == 1 ? "video" : "videos"}'),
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
    return RefreshIndicator(
      onRefresh: () => context.read<PlaylistProvider>().scanMedia(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height - 250,
          child: Center(
            child: Text(message, style: TextStyle(color: subColor)),
          ),
        ),
      ),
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
