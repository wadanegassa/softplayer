import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:audio_service/audio_service.dart';
import 'package:simple_pip_mode/pip_widget.dart';
import 'package:simple_pip_mode/actions/pip_action.dart';
import 'package:simple_pip_mode/actions/pip_actions_layout.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'services/storage_service.dart';
import 'services/audio_handler.dart';
import 'services/open_media_service.dart';
import 'services/media_widget_service.dart';
import 'providers/player_provider.dart';
import 'providers/playlist_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/video_player_provider.dart';
import 'providers/selection_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/now_playing_screen.dart';
import 'screens/video_player_screen.dart';
import 'models/media_model.dart';
import 'core/ui/app_scroll_behavior.dart';

late AudioHandler audioHandler;
final storageService = StorageService();
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();

  await storageService.init();
  await OpenMediaService.instance.start();
  await MediaWidgetService.init();

  audioHandler = await AudioService.init(
    builder: () => SoftAudioHandler(storageService: storageService),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.softplayer.audio',
      androidNotificationChannelName: 'Audio Playback',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
      androidShowNotificationBadge: true,
      androidNotificationIcon: 'mipmap/launcher_icon',
    ),
  );

  final themeProvider = ThemeProvider(storageService);
  final playlistProvider = PlaylistProvider(storageService: storageService);
  final playerProvider = PlayerProvider(
    audioHandler: audioHandler,
    storageService: storageService,
  );

  String? lastArtPath;
  playerProvider.addListener(() {
    final media = playerProvider.currentMedia;
    if (media?.artPath != lastArtPath) {
      lastArtPath = media?.artPath;
      themeProvider.updateThemeFromImage(media?.artPath);
    }
    MediaWidgetService.updateNowPlaying(
      media,
      playing: playerProvider.isPlaying,
    );
  });

  final videoPlayerProvider =
      VideoPlayerProvider(storageService: storageService);
  videoPlayerProvider.addListener(() {
    final media = videoPlayerProvider.currentMedia;
    if (media == null) return;
    MediaWidgetService.updateNowPlaying(
      media,
      playing: videoPlayerProvider.isPlaying,
    );
  });

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: playlistProvider),
        ChangeNotifierProvider.value(value: playerProvider),
        ChangeNotifierProvider.value(value: videoPlayerProvider),
        ChangeNotifierProvider(create: (_) => SelectionProvider()),
      ],
      child: const SoftPlayerApp(),
    ),
  );
}

class SoftPlayerApp extends StatefulWidget {
  const SoftPlayerApp({super.key});

  @override
  State<SoftPlayerApp> createState() => _SoftPlayerAppState();
}

class _SoftPlayerAppState extends State<SoftPlayerApp> {
  StreamSubscription<OpenedMedia>? _openMediaSub;

  @override
  void initState() {
    super.initState();
    _initOpenMedia();
  }

  void _initOpenMedia() {
    _openMediaSub = OpenMediaService.instance.stream.listen(_onOpenedMedia);
    final initial = OpenMediaService.instance.takeInitialMedia();
    if (initial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _onOpenedMedia(initial);
      });
    }
  }

  Future<void> _onOpenedMedia(OpenedMedia opened) async {
    if (!mounted) return;
    final playlistProvider = context.read<PlaylistProvider>();
    final playerProvider = context.read<PlayerProvider>();
    final videoProvider = context.read<VideoPlayerProvider>();

    // Let splash hand off to Home before pushing the player.
    if (OpenMediaService.instance.openedFromExternal) {
      await OpenMediaService.instance.whenUiReady.timeout(
        const Duration(seconds: 5),
        onTimeout: () {},
      );
    }

    NavigatorState? navigator;
    for (var i = 0; i < 40; i++) {
      if (!mounted) return;
      navigator = appNavigatorKey.currentState;
      if (navigator != null && navigator.mounted) break;
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    if (!mounted) return;
    navigator = appNavigatorKey.currentState;
    if (navigator == null || !navigator.mounted) return;

    final existing = _resolveLibraryMedia(playlistProvider, opened);

    // Prefer the real library file path when we matched by name.
    final playPath = existing?.path ?? opened.path;
    final media = existing ??
        MediaModel(
          id: 'opened_${opened.path.hashCode}',
          title: opened.title,
          artist: opened.isVideo ? 'Local Video' : 'Unknown Artist',
          album: opened.isVideo ? 'Videos' : 'Unknown Album',
          path: playPath,
          durationMs: 0,
          isVideo: opened.isVideo,
        );

    // Drop any existing player routes so we don't stack duplicates.
    navigator.popUntil((route) => route.isFirst);

    if (media.isVideo) {
      videoProvider.playMedia(
        media,
        playerProvider,
        [media, ...playlistProvider.videoMedia.where((m) => m.path != media.path)],
      );
      if (!navigator.mounted) return;
      navigator.push(
        MaterialPageRoute(builder: (_) => const VideoPlayerScreen()),
      );
    } else {
      // Stop any active video so audio owns playback + mini player.
      videoProvider.stop();
      await playerProvider.playMedia(
        media,
        [media, ...playlistProvider.audioMedia.where((m) => m.path != media.path)],
      );
      if (!mounted || !navigator.mounted) return;
      navigator.push(
        MaterialPageRoute(builder: (_) => const NowPlayingScreen()),
      );
    }
  }

  MediaModel? _resolveLibraryMedia(
    PlaylistProvider playlistProvider,
    OpenedMedia opened,
  ) {
    final byPath = storageService.getMediaByPath(opened.path) ??
        playlistProvider.allMedia.where((m) => m.path == opened.path).firstOrNull;
    if (byPath != null) return byPath;

    // content:// opens land in cache — match by file name against the library.
    final openedName = opened.path.split(RegExp(r'[\\/]')).last.toLowerCase();
    final stripped = openedName.contains('_')
        ? openedName.substring(openedName.indexOf('_') + 1)
        : openedName;
    final titleKey = opened.title.toLowerCase();

    for (final m in playlistProvider.allMedia) {
      if (m.isVideo != opened.isVideo) continue;
      final name = m.path.split(RegExp(r'[\\/]')).last.toLowerCase();
      if (name == openedName || name == stripped) return m;
      if (m.title.toLowerCase() == titleKey) return m;
    }
    return null;
  }

  @override
  void dispose() {
    _openMediaSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Selector<ThemeProvider, (int, int)>(
      selector: (_, t) => (t.primaryColor.toARGB32(), t.brightness.index),
      builder: (context, _, child) {
        final themeProvider = context.read<ThemeProvider>();
        return MaterialApp(
          title: 'SoftPlayer',
          navigatorKey: appNavigatorKey,
          debugShowCheckedModeBanner: false,
          theme: themeProvider.currentTheme,
          themeAnimationDuration: const Duration(milliseconds: 380),
          themeAnimationCurve: Curves.easeInOutCubic,
          scrollBehavior: const AppScrollBehavior(),
          home: const SplashScreen(),
          builder: (context, child) {
            return PipWidget(
              pipChild: const PipVideoLayout(),
              pipLayout: PipActionsLayout.media,
              onPipEntered: () {
                context.read<VideoPlayerProvider>().onSystemPipEntered();
              },
              onPipExited: () {
                context.read<VideoPlayerProvider>().onSystemPipExited();
              },
              onPipAction: (action) {
                final videoProvider = context.read<VideoPlayerProvider>();
                final playerProvider = context.read<PlayerProvider>();
                switch (action) {
                  case PipAction.play:
                    videoProvider.play();
                  case PipAction.pause:
                    videoProvider.pause();
                  case PipAction.previous:
                    videoProvider.skipToPrevious(playerProvider);
                  case PipAction.next:
                    videoProvider.skipToNext(playerProvider);
                  default:
                    break;
                }
              },
              child: child!,
            );
          },
        );
      },
    );
  }
}

class PipVideoLayout extends StatelessWidget {
  const PipVideoLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<VideoPlayerProvider>(
      builder: (context, provider, child) {
        final videoController = provider.videoController;
        if (videoController == null || !provider.isInitialized) {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          );
        }
        return Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: AspectRatio(
              aspectRatio: provider.videoAspectRatio > 0
                  ? provider.videoAspectRatio
                  : 16 / 9,
              child: FittedBox(
                fit: provider.aspectRatio,
                child: SizedBox(
                  width: provider.videoSize.width > 0 ? provider.videoSize.width : 1920,
                  height: provider.videoSize.height > 0 ? provider.videoSize.height : 1080,
                  child: Video(controller: videoController, controls: null),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
