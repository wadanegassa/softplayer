import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get_thumbnail_video/index.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';

class LazyVideoThumbnail extends StatefulWidget {
  final String videoPath;
  final String? artPath;

  const LazyVideoThumbnail({
    super.key,
    required this.videoPath,
    required this.artPath,
  });

  @override
  State<LazyVideoThumbnail> createState() => _LazyVideoThumbnailState();
}

class _LazyVideoThumbnailState extends State<LazyVideoThumbnail> {
  bool _loading = false;
  File? _thumbnailFile;

  @override
  void initState() {
    super.initState();
    _checkAndGenerateThumbnail();
  }

  @override
  void didUpdateWidget(covariant LazyVideoThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoPath != widget.videoPath || oldWidget.artPath != widget.artPath) {
      _checkAndGenerateThumbnail();
    }
  }

  Future<void> _checkAndGenerateThumbnail() async {
    if (widget.artPath == null) return;
    
    if (widget.artPath!.startsWith('http://') || widget.artPath!.startsWith('https://')) {
      return;
    }
    
    final file = File(widget.artPath!);
    if (await file.exists()) {
      if (mounted) {
        setState(() {
          _thumbnailFile = file;
          _loading = false;
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _loading = true;
        _thumbnailFile = null;
      });
    }

    try {
      final thumbData = await VideoThumbnail.thumbnailData(
        video: widget.videoPath,
        imageFormat: ImageFormat.JPEG,
        maxHeight: 300,
        quality: 75,
      );
      
      if (thumbData.isNotEmpty) {
        await file.parent.create(recursive: true);
        await file.writeAsBytes(thumbData);
        if (mounted) {
          setState(() {
            _thumbnailFile = file;
            _loading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() => _loading = false);
        }
      }
    } catch (e) {
      debugPrint("Error generating lazy video thumbnail: $e");
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    if (widget.artPath != null && (widget.artPath!.startsWith('http://') || widget.artPath!.startsWith('https://'))) {
      return Image.network(
        widget.artPath!,
        fit: BoxFit.cover,
        errorBuilder: (ctx, err, st) => _buildPlaceholder(context, theme),
      );
    }
    
    if (_thumbnailFile != null) {
      return Image.file(
        _thumbnailFile!,
        fit: BoxFit.cover,
        cacheWidth: 300,
        gaplessPlayback: true,
        filterQuality: FilterQuality.low,
        errorBuilder: (ctx, err, st) => _buildPlaceholder(context, theme),
      );
    }

    if (_loading) {
      return Container(
        color: Colors.black87,
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white54),
            ),
          ),
        ),
      );
    }

    return _buildPlaceholder(context, theme);
  }

  Widget _buildPlaceholder(BuildContext context, ThemeData theme) {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Icon(
          Icons.movie_outlined,
          color: theme.primaryColor.withValues(alpha: 0.5),
          size: 30,
        ),
      ),
    );
  }
}
