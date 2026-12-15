import 'package:video_player/video_player.dart';

VideoPlayerController createPlatformVideoController(String source) {
  return VideoPlayerController.networkUrl(Uri.parse(source));
}
