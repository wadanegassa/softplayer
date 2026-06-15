import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playlist_provider.dart';

class GroupedListTemplate extends StatelessWidget {
  final List<String> items;
  final Widget Function(BuildContext context, String item) leadingBuilder;
  final String Function(String item) title;
  final String Function(String item) subtitle;
  final void Function(BuildContext context, String item) onTap;
  final String emptyMessage;

  const GroupedListTemplate({
    super.key,
    required this.items,
    required this.leadingBuilder,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.emptyMessage = 'No items found',
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return _buildEmptyState(context);
    }

    return RefreshIndicator(
      onRefresh: () => context.read<PlaylistProvider>().scanMedia(),
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 100, top: 8),
        cacheExtent: 400,
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return ListTile(
            leading: leadingBuilder(context, item),
            title: Text(
              title(item),
              style: const TextStyle(fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(subtitle(item)),
            trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
            onTap: () => onTap(context, item),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final subColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54);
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
                    emptyMessage,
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
}
