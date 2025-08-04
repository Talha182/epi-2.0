// ignore_for_file: use_build_context_synchronously

import 'dart:async';

import 'package:epi/controllers/bookmark_controller.dart';
import 'package:epi/widgets/myCustomButton.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:video_player/video_player.dart';
import '../../models/content_model.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import '../../models/interactive_video_model.dart';
import '../../utils/ColorsSys.dart';
import 'package:get_storage/get_storage.dart';
import '../../widgets/custom_showcase.dart';
import '../contents/content_controller.dart';

class InteractiveVideoController extends GetxController {
  late VideoPlayerController videoController;
  RxBool isVideoPlaying = false.obs;
  RxBool isVideoInitialized = false.obs;
  Rx<InteractiveQuestion?> currentQuestion = Rx<InteractiveQuestion?>(null);
  RxBool isAnswerSelected = false.obs;
  RxInt? selectedIndex;
  RxMap<int, bool?> questionResults = <int, bool?>{}.obs;
  RxInt currentVideoPosition = 0.obs;
  RxInt maxVideoProgressWatched = 0.obs;
  RxList<InteractiveQuestion> interactiveQuestions = <InteractiveQuestion>[].obs;

  final ContentData data;
  final int contentId;
  final box = GetStorage();
  final _contentController = Get.find<ContentController>();
  late bool isFirstVisit;
  bool _hasShownCompletionMessage = false; // ✅ Prevent multiple completion messages

  InteractiveVideoController(this.data, this.contentId) {
    interactiveQuestions.addAll(data.interactiveQuestions ?? []);
    contentId == contentId;
    isFirstVisit = box.read('isFirstVisit_Video') ?? true;
  }

  @override
  void onInit() {
    super.onInit();
    videoController = VideoPlayerController.asset(data.videoUrl!)
      ..initialize().then((_) {
        isVideoInitialized.value = true;
        videoController.addListener(() {
          int position = videoController.value.position.inSeconds;
          currentVideoPosition.value = position;

          if (position > maxVideoProgressWatched.value) {
            maxVideoProgressWatched.value = position;

            // ✅ Update progress in real-time as video plays
            _updateProgress();
          }

          checkForQuestions();
        });
      });

    for (var q in interactiveQuestions) {
      questionResults[q.timestamp] = null;
    }

    if (!isFirstVisit && isVideoInitialized.value) {
      videoController.play();
      isVideoPlaying.value = true;
    }
  }

  void markFirstVisitComplete() {
    if (isFirstVisit) {
      box.write('isFirstVisit_Video', false);
      isFirstVisit = false;
    }
  }

  // ✅ Method to update progress with auto-completion
  void _updateProgress() {
    int totalDuration = videoController.value.duration.inSeconds;
    if (totalDuration == 0) return;

    double watchedProgress = maxVideoProgressWatched.value / totalDuration * 100;
    double existingProgress = _contentController.getContentProgress(contentId);

    if (watchedProgress > existingProgress) {
      _contentController.updateContentProgress(contentId, watchedProgress);

      // ✅ Show completion message when reaching 100% (only once)
      if (watchedProgress >= 100.0 && !_hasShownCompletionMessage) {
        _hasShownCompletionMessage = true;
        _showCompletionMessage();
      }
    }
  }

  // ✅ Show completion message
  void _showCompletionMessage() {
    Get.snackbar(
      'Congratulations!',
      'You have completed this video!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
    );
  }

  @override
  void onClose() {
    _updateProgress(); // ✅ Final progress update on exit
    videoController.dispose();
    _controlsTimer?.cancel();
    super.onClose();
  }

  void checkForQuestions() {
    final currentTime = videoController.value.position.inSeconds;
    final questionToShow = interactiveQuestions.firstWhereOrNull(
          (q) => q.timestamp == currentTime && questionResults[q.timestamp] == null,
    );

    if (questionToShow != null) {
      videoController.pause();
      currentQuestion.value = questionToShow;
      isAnswerSelected.value = false;
      selectedIndex = null;
      isVideoPlaying.value = false;
    }
  }

  void answerQuestion(int selectedIndex, int timestamp) {
    bool isCorrect = selectedIndex == currentQuestion.value!.correctAnswerIndex;
    questionResults[timestamp] = isCorrect;
    isAnswerSelected.value = true;

    // ✅ Update progress when answering questions (engagement bonus)
    _updateProgress();
  }

  void startVideo() {
    if (isVideoInitialized.value && !videoController.value.isPlaying) {
      videoController.play();
      isVideoPlaying.value = true;
    }
  }

  // ✅ Removed separate _saveProgressAndExit method - now handled by _updateProgress

  void togglePlayPause() {
    if (videoController.value.isPlaying) {
      videoController.pause();
      isVideoPlaying.value = false;
    } else {
      videoController.play();
      isVideoPlaying.value = true;
    }
  }

  void seekForward() {
    final currentPosition = videoController.value.position;
    final newPosition = currentPosition + const Duration(seconds: 10);
    final duration = videoController.value.duration;
    if (newPosition < duration) {
      videoController.seekTo(newPosition);
    } else {
      videoController.seekTo(duration);
    }
    showControlsTemporarily();
  }

  void seekBackward() {
    final currentPosition = videoController.value.position;
    final newPosition = currentPosition - const Duration(seconds: 10);
    if (newPosition > Duration.zero) {
      videoController.seekTo(newPosition);
    } else {
      videoController.seekTo(Duration.zero);
    }
    showControlsTemporarily();
  }

  final RxBool showControls = true.obs;
  Timer? _controlsTimer;

  void showControlsTemporarily() {
    showControls.value = true;
    _controlsTimer?.cancel();
    _controlsTimer = Timer(const Duration(seconds: 4), () {
      showControls.value = false;
    });
  }
}

class InteractiveVideoScreen extends StatelessWidget {
  final String title;
  final String moduleNumber;
  final int contentId;
  final ContentData data;

  const InteractiveVideoScreen({
    super.key,
    required this.title,
    required this.moduleNumber,
    required this.data,
    required this.contentId,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InteractiveVideoController(data, contentId));
    final GlobalKey firstTileShowcaseKey = GlobalKey();
    final GlobalKey fullScreenShowcaseKey = GlobalKey();
    final BookmarkController _bookmarkController = Get.find();

    if (controller.isFirstVisit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ShowCaseWidget.of(context).startShowCase([
          fullScreenShowcaseKey,
          firstTileShowcaseKey,
        ]);

        controller.markFirstVisitComplete();
      });
    }
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        title: moduleNumber,
        showBookmark: true,
        showBackButton: true,
        onBackPressed: () async {
          controller._updateProgress(); // ✅ Update progress on exit
          Navigator.pop(context);
        },
        onBookmarkPressed: () {
          _bookmarkController.saveBookmark(
            contentId: contentId,
            type: 'video',
            moduleNumber: moduleNumber,
            title: title,
            data: ContentData(
              videoUrl: data.videoUrl,
              interactiveQuestions: data.interactiveQuestions,
            ),
          );
        },
        showProfileImage: true,
        showcaseKeys: [fullScreenShowcaseKey, firstTileShowcaseKey],
      ),
      body: SafeArea(

        child: Column(
          children: [
            Obx(
                  () => GestureDetector(
                onTap: controller.showControlsTemporarily,
                child: SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      controller.isVideoInitialized.value
                          ? AspectRatio(
                        aspectRatio:
                        controller.videoController.value.aspectRatio,
                        child: VideoPlayer(controller.videoController),
                      )
                          : SizedBox(
                        height: MediaQuery.of(context).size.height * 0.25,
                        child: const Center(
                            child: CircularProgressIndicator()),
                      ),
                      Obx(() {
                        if (!controller.showControls.value) {
                          return const SizedBox.shrink();
                        }
                        return Positioned(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  controller.showControlsTemporarily();
                                  controller.seekBackward();
                                },
                                child: const Icon(
                                  Icons.replay_10,
                                  color: Colors.white,
                                  size: 40,
                                ),
                              ),
                              const SizedBox(width: 20),
                              GestureDetector(
                                onTap: () {
                                  controller.showControlsTemporarily();
                                  controller.togglePlayPause();
                                },
                                child: Icon(
                                  controller.isVideoPlaying.value
                                      ? Icons.pause_circle_filled
                                      : Icons.play_circle_fill,
                                  color: Colors.white,
                                  size: 60,
                                ),
                              ),
                              const SizedBox(width: 20),
                              GestureDetector(
                                onTap: () {
                                  controller.showControlsTemporarily();
                                  controller.seekForward();
                                },
                                child: const Icon(
                                  Icons.forward_10,
                                  color: Colors.white,
                                  size: 40,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      if (controller.isVideoInitialized.value)
                        Obx(() {
                          if (!controller.showControls.value) {
                            return const SizedBox.shrink();
                          }
                          return Positioned(
                            bottom: 8,
                            right: 8,
                            child: CustomShowcase(
                              description: "Tap to view in full screen mode",
                              showcaseKey: fullScreenShowcaseKey,
                              isRound: true,
                              imageIndex: 8,
                              overlayPadding: const EdgeInsets.all(8),
                              child: GestureDetector(
                                onTap: () async {
                                  controller.showControlsTemporarily();
                                  if (controller
                                      .videoController.value.isPlaying) {
                                    controller.videoController.pause();
                                    controller.isVideoPlaying.value = false;
                                  }
                                  await SystemChrome.setPreferredOrientations([
                                    DeviceOrientation.landscapeLeft,
                                    DeviceOrientation.landscapeRight,
                                  ]);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => FullscreenVideoPage(
                                        controller: controller,
                                      ),
                                    ),
                                  ).then((_) {
                                    SystemChrome.setPreferredOrientations([
                                      DeviceOrientation.portraitUp,
                                      DeviceOrientation.portraitDown,
                                    ]);
                                  });
                                },
                                child: const Icon(
                                  Icons.fullscreen,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                            ),
                          );
                        }),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: ValueListenableBuilder(
                          valueListenable: controller.videoController,
                          builder: (context, VideoPlayerValue value, child) {
                            final duration = value.duration.inMilliseconds;
                            final position = value.position.inMilliseconds;
                            final progress =
                            (duration > 0) ? position / duration : 0.0;

                            return LinearProgressIndicator(
                              value: progress.clamp(0.0, 1.0),
                              backgroundColor: Colors.grey.shade300,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  ColorSys.primary),
                              minHeight: 4,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Obx(() {
                if (controller.interactiveQuestions.isEmpty) {
                  return Center(
                      child: Text("No interactive questions available."));
                }

                return Container(
                  padding: const EdgeInsets.only(top: 50),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: ListView.builder(
                    itemCount: controller.interactiveQuestions.length,
                    itemBuilder: (context, index) {
                      final question = controller.interactiveQuestions[index];

                      Widget questionTile = GestureDetector(
                        onTap: () => controller.videoController
                            .seekTo(Duration(seconds: question.timestamp)),
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 6),
                          padding: const EdgeInsets.symmetric(
                              vertical: 16, horizontal: 16),
                          decoration: BoxDecoration(
                            color: ColorSys.primaryLight,
                            border: Border(
                              left: BorderSide(color: Colors.indigo, width: 5),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  question.question,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: ColorSys.primary),
                                ),
                              ),
                              const SizedBox(width: 10),
                              // ✅ Show checkmark if question was answered
                              Obx(() {
                                bool isAnswered = controller.questionResults[question.timestamp] != null;
                                return isAnswered
                                    ? Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 20,
                                )
                                    : const SizedBox.shrink();
                              }),
                              const SizedBox(width: 10),
                              Text(
                                "${(question.timestamp ~/ 60)}:${(question.timestamp % 60).toString().padLeft(2, '0')}",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: ColorSys.primary),
                              ),
                            ],
                          ),
                        ),
                      );

                      if (index == 0) {
                        questionTile = CustomShowcase(
                          description:
                          "Tap this tile to jump to the question's timestamp",
                          showcaseKey: firstTileShowcaseKey,
                          isRound: false,
                          imageIndex: 1,
                          overlayPadding: const EdgeInsets.all(8),
                          child: questionTile,
                        );
                      }
                      return questionTile;
                    },
                  ),
                );
              }),
            ),
            Obx(() {
              if (controller.currentQuestion.value != null) {
                return FutureBuilder(
                  future: Future.delayed(const Duration(milliseconds: 300)),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.done) {
                      Future.microtask(
                              () => showQuestionBottomSheet(context, controller));
                    }
                    return const SizedBox.shrink();
                  },
                );
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
      ),
    );
  }

  void showQuestionBottomSheet(
      BuildContext context, InteractiveVideoController controller) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final screenHeight = MediaQuery.of(context).size.height;
    if (controller.currentQuestion.value == null) {
      return;
    }

    if (isLandscape) {
      Get.dialog(
        SafeArea(
          child: Dialog(
            insetPadding: EdgeInsets.symmetric(
                horizontal: MediaQuery.of(context).size.width * 0.2,
                vertical: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: StatefulBuilder(
              builder: (context, setStateDialog) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("Question",
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text(controller.currentQuestion.value!.question,
                          style: const TextStyle(fontSize: 16)),
                      const SizedBox(height: 20),
                      ...List.generate(
                        controller.currentQuestion.value!.options.length,
                            (index) => GestureDetector(
                          onTap: controller.isAnswerSelected.value
                              ? null
                              : () {
                            controller.answerQuestion(
                                index,
                                controller
                                    .currentQuestion.value!.timestamp);
                            setStateDialog(() {
                              controller.selectedIndex = index.obs;
                              controller.isAnswerSelected.value = true;
                            });
                            // ✅ Auto-close after 1 second
                            Future.delayed(const Duration(seconds: 1), () {
                              if (controller.currentQuestion.value != null) {
                                controller.currentQuestion.value = null;
                                Get.back();
                                controller.videoController.play();
                                controller.isVideoPlaying.value = true;
                              }
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            margin: const EdgeInsets.symmetric(vertical: 5),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: controller.selectedIndex?.value == index
                                  ? (controller.selectedIndex?.value ==
                                  controller.currentQuestion.value!
                                      .correctAnswerIndex
                                  ? Colors.green
                                  : Colors.red)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: controller.selectedIndex?.value == index
                                    ? (controller.selectedIndex?.value ==
                                    controller.currentQuestion.value!
                                        .correctAnswerIndex
                                    ? Colors.green
                                    : Colors.red)
                                    : ColorSys.primary,
                              ),
                            ),
                            child: Text(
                              controller
                                  .currentQuestion.value!.options[index].text,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 16, color: Colors.black),
                            ),
                          ),
                        ),
                      ),
                      // ✅ Removed Close button
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        barrierDismissible: false,
      );
    } else {
      Get.bottomSheet(
        SafeArea(
          child: StatefulBuilder(
            builder: (context, setStateDialog) {
              return Container(
                constraints: BoxConstraints(
                  maxHeight: screenHeight * 0.6,
                ),
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("Question",
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text(controller.currentQuestion.value!.question,
                          style: const TextStyle(fontSize: 16)),
                      const SizedBox(height: 20),
                      ...List.generate(
                        controller.currentQuestion.value!.options.length,
                            (index) => GestureDetector(
                          onTap: controller.isAnswerSelected.value
                              ? null
                              : () {
                            controller.answerQuestion(
                                index,
                                controller
                                    .currentQuestion.value!.timestamp);
                            setStateDialog(() {
                              controller.selectedIndex = index.obs;
                              controller.isAnswerSelected.value = true;
                            });
                            // ✅ Auto-close after 1 second
                            Future.delayed(const Duration(seconds: 1), () {
                              if (controller.currentQuestion.value != null) {
                                controller.currentQuestion.value = null;
                                Get.back();
                                controller.videoController.play();
                                controller.isVideoPlaying.value = true;
                              }
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            margin: const EdgeInsets.symmetric(vertical: 5),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: controller.selectedIndex?.value == index
                                  ? (controller.selectedIndex?.value ==
                                  controller.currentQuestion.value!
                                      .correctAnswerIndex
                                  ? Colors.green
                                  : Colors.red)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: controller.selectedIndex?.value == index
                                    ? (controller.selectedIndex?.value ==
                                    controller.currentQuestion.value!
                                        .correctAnswerIndex
                                    ? Colors.green
                                    : Colors.red)
                                    : ColorSys.primary,
                              ),
                            ),
                            child: Text(
                              controller
                                  .currentQuestion.value!.options[index].text
                                  .toString(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 16, color: Colors.black),
                            ),
                          ),
                        ),
                      ),
                      // ✅ Removed Close button
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        isDismissible: false,
        enableDrag: false,
      );
    }
  }
}
class FullscreenVideoPage extends StatelessWidget {
  final InteractiveVideoController controller;

  const FullscreenVideoPage({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Obx(() {
        return GestureDetector(
          onTap: controller.showControlsTemporarily,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // ✅ Use AspectRatio to maintain video aspect ratio
              Center(
                child: AspectRatio(
                  aspectRatio: controller.videoController.value.aspectRatio,
                  child: VideoPlayer(controller.videoController),
                ),
              ),
              if (controller.showControls.value)
                Positioned(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () {
                          controller.showControlsTemporarily();
                          controller.seekBackward();
                        },
                        child: const Icon(
                          Icons.replay_10,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                      const SizedBox(width: 20),
                      GestureDetector(
                        onTap: () {
                          controller.showControlsTemporarily();
                          controller.togglePlayPause();
                        },
                        child: Icon(
                          controller.isVideoPlaying.value
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_fill,
                          color: Colors.white,
                          size: 60,
                        ),
                      ),
                      const SizedBox(width: 20),
                      GestureDetector(
                        onTap: () {
                          controller.showControlsTemporarily();
                          controller.seekForward();
                        },
                        child: const Icon(
                          Icons.forward_10,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ],
                  ),
                ),
              if (controller.showControls.value)
                Positioned(
                  bottom: 16,
                  right: 16,
                  child: IconButton(
                    icon: const Icon(Icons.fullscreen_exit,
                        color: Colors.white, size: 30),
                    onPressed: () {
                      controller.showControlsTemporarily();
                      if (controller.videoController.value.isPlaying) {
                        controller.videoController.pause();
                        controller.isVideoPlaying.value = false;
                      }
                      // ✅ Update progress when exiting fullscreen
                      controller._updateProgress();
                      Navigator.pop(context);
                    },
                  ),
                ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: ValueListenableBuilder(
                  valueListenable: controller.videoController,
                  builder: (context, VideoPlayerValue value, child) {
                    final duration = value.duration.inMilliseconds;
                    final position = value.position.inMilliseconds;
                    final progress = (duration > 0) ? position / duration : 0.0;

                    return LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      backgroundColor: Colors.grey.shade300,
                      valueColor:
                      AlwaysStoppedAnimation<Color>(ColorSys.primary),
                      minHeight: 4,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}