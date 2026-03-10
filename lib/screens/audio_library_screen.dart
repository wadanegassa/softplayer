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

class _AudioLibraryScreenState extends State<AudioLibraryScreen>
    with SingleTickerProviderStateMixin {
  bool _isGridView = false;
  late TabController _tabController;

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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final subColor = colorScheme.onSurface.withValues(alpha: 0.54);
    final iconColor = colorScheme.onSurface.withValues(alpha: 0.26);

    return Column(
      children: [
        TabBar(
          controller: _tabController,
          labelColor: theme.primaryColor,
          unselectedLabelColor: subColor,
          indicatorColor: theme.primaryColor,
          dividerColor: Colors.transparent,
          tabs: const [
            Tab(text: 'All Songs'),
            Tab(text: 'Folders'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildAllSongsTab(context, iconColor, subColor),
              _buildFoldersTab(context, iconColor, subColor),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAllSongsTab(
    BuildContext context,
    Color iconColor,
    Color subColor,
  ) {
    return Selector<PlaylistProvider, List<MediaModel>>(
      selector: (_, provider) => provider.audioMedia,
      builder: (context, audioList, child) {
        if (audioList.isEmpty) {
          return _buildEmptyState(context, 'No audio files found', subColor);
        }

        return Column(
          children: [
            _buildViewToggle(iconColor),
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
                        itemExtent: 84.0,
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

  Widget _buildFoldersTab(
    BuildContext context,
    Color iconColor,
    Color subColor,
  ) {
    return Selector<PlaylistProvider, Map<String, List<MediaModel>>>(
      selector: (_, provider) {
        final Map<String, List<MediaModel>> folders = {};
        for (var media in provider.audioMedia) {
          final folder = media.folder ?? 'Unknown';
          folders.putIfAbsent(folder, () => []).add(media);
        }
        return folders;
      },
      builder: (context, folderMap, child) {
        if (folderMap.isEmpty) {
          return _buildEmptyState(context, 'No folders found', subColor);
        }

        final folderNames = folderMap.keys.toList()..sort();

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

  Widget _buildViewToggle(Color iconColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          IconButton(
            icon: Icon(
              _isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded,
              color: iconColor,
            ),
            onPressed: () => setState(() => _isGridView = !_isGridView),
            tooltip: _isGridView ? 'List View' : 'Grid View',
          ),
        ],
      ),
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
