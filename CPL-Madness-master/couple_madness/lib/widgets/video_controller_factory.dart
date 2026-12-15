import 'package:video_player/video_player.dart';
import 'video_controller_stub.dart'
    if (dart.library.io) 'video_controller_io.dart' as platform;

VideoPlayerController createMomentVideoController(String source) {
  return platform.createPlatformVideoController(source);
}
