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
import 'providers/player_provider.dart';
import 'providers/playlist_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/video_player_provider.dart';
import 'providers/selection_provider.dart';
import 'screens/splash_screen.dart';
import 'core/ui/app_scroll_behavior.dart';

late AudioHandler audioHandler;
final storageService = StorageService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();

  await storageService.init();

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
  });

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: playlistProvider),
        ChangeNotifierProvider.value(value: playerProvider),
        ChangeNotifierProvider(create: (_) => VideoPlayerProvider()),
        ChangeNotifierProvider(create: (_) => SelectionProvider()),
      ],
      child: const SoftPlayerApp(),
    ),
  );
}

class SoftPlayerApp extends StatelessWidget {
  const SoftPlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<ThemeProvider, (int, int)>(
      selector: (_, t) => (t.primaryColor.toARGB32(), t.brightness.index),
      builder: (context, _, child) {
        final themeProvider = context.read<ThemeProvider>();
        return MaterialApp(
          title: 'SoftPlayer',
          debugShowCheckedModeBanner: false,
          theme: themeProvider.currentTheme,
          themeAnimationDuration: const Duration(milliseconds: 380),
          themeAnimationCurve: Curves.easeInOutCubic,
          scrollBehavior: const AppScrollBehavior(),
          home: const SplashScreen(),
          builder: (context, child) {
            return PipWidget(
              pipChild: const PipVideoLayout(),
              child: child!,
              pipLayout: PipActionsLayout.media,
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
