// ignore_for_file: file_names

import 'package:chewie/chewie.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class WelcomeVideoController extends GetxController {
  RxBool isLoading = true.obs;
  RxBool isVideoCompleted = false.obs;
  VideoPlayerController? videoPlayerController;
  ChewieController? chewieController;

  @override
  void onInit() {
    super.onInit();
    initializeVideo();
  }

  void initializeVideo() async {
    videoPlayerController = VideoPlayerController.asset("assets/videos/welcome.mp4");

    await videoPlayerController!.initialize();

    chewieController = ChewieController(
      videoPlayerController: videoPlayerController!,
      autoPlay: true,
      looping: false,
      showControls: false,
      allowMuting: false,
      allowPlaybackSpeedChanging: false, 
    );

    isLoading.value = false;

    videoPlayerController!.addListener(() {
      if (videoPlayerController!.value.position >= videoPlayerController!.value.duration) {
        isVideoCompleted.value = true;
      }
    });
  }

  @override
  void onClose() {
    videoPlayerController?.dispose();
    chewieController?.dispose();
    super.onClose();
  }
}
