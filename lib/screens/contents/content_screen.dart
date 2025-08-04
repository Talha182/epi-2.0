// ✅ Updated ContentScreen using unified ContentTile for both content and tests
import 'package:epi/screens/content_types/map_game.dart';
import 'package:epi/screens/content_types/presentation_screen.dart';
import 'package:epi/utils/ColorsSys.dart';
import 'package:epi/widgets/custom_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../content_types/drag_drop_grid_screen.dart';
import '../../models/content_model.dart';
import '../../widgets/customAppBar.dart';
import '../../widgets/content_tile.dart';
import '../content_types/comic.dart';
import '../content_types/flashcards/flashcard_screen.dart';
import '../content_types/hotspotScreen.dart';
import '../content_types/interactive_video.dart';
import '../content_types/knog_game.dart';
import '../modules/module_controller.dart';
import '../quiz/quiz_screen.dart';
import 'content_controller.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class ContentScreen extends StatefulWidget {
  final int moduleId;
  final String moduleNumber;
  final String? moduleImage;

  const ContentScreen(
      {super.key,
        required this.moduleId,
        this.moduleImage,
        required this.moduleNumber});

  @override
  State<ContentScreen> createState() => _ContentScreenState();
}

class _ContentScreenState extends State<ContentScreen> {
  late final ContentController controller;
  late final ModuleController moduleController;
  final box = GetStorage();
  bool hasCheckedPreAssessment = false;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<ContentController>()
        ? Get.find<ContentController>()
        : Get.put(ContentController());

    moduleController = Get.find<ModuleController>();
    controller.loadModuleData(widget.moduleId).then((_) {
      Future.delayed(Duration(milliseconds: 200), () {
        final hasShown =
        moduleController.hasShownPreAssessment(widget.moduleId);
        if (!hasShown) {
          showPreAssessmentPopup(Get.context!);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = Theme.of(context).textTheme;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: CustomAppBar(
        showSearchIcon: true,
        showNotificationIcon: true,
        showProfileImage: true,
        showBackButton: true,
      ),
      body: Obx(() {
        if (controller.currentModule.value == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final module = controller.currentModule.value!;
        return SafeArea(
          child: AnimationLimiter(
            child: ListView(
              padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.05,
                  vertical: screenHeight * 0.02),
              children: AnimationConfiguration.toStaggeredList(
                duration: const Duration(milliseconds: 375),
                childAnimationBuilder: (widget) => SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(
                    child: widget,
                  ),
                ),
                children: [
                  // MODULE HEADER
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Padding(
                          padding: EdgeInsets.only(left: screenWidth * 0.04),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                module.title,
                                style: appTheme.titleMedium?.copyWith(
                                  color: ColorSys.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                module.description,
                                style: appTheme.bodySmall?.copyWith(
                                  color: ColorSys.primary,
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${module.assessments} ${module.assessments == 1 ? 'Assessment' : 'Assessments'}',
                                style: appTheme.bodySmall?.copyWith(
                                  color: ColorSys.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${module.sections.length} ${module.sections.length == 1 ? 'Section' : 'Sections'}',
                                style: appTheme.bodySmall?.copyWith(
                                  color: ColorSys.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Flexible(
                        flex: 2,
                        child: Hero(
                          tag: 'moduleImage_${widget.moduleId}',
                          child: Image.asset(
                            module.image,
                            fit: BoxFit.contain,
                          ),
                        ),
                      )
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  // ✅ MODULE PRE-TEST using unified ContentTile
                  if (module.preTest != null)
                    ContentTile(
                      title: module.preTest!.title!,
                      itemId: module.preTest!.id!,
                      itemType: 'test', // ✅ Specify item type
                      icon: 'assets/images/quiz.svg',
                      showProgress: true,
                      onTap: () {
                        Get.to(() => QuizScreen(
                          title: module.preTest!.title!,
                          questions: module.preTest!.questions!,
                          moduleId: module.id,
                          moduleTitle: module.title,
                          testType: 'pre-test',
                          testId: module.preTest!.id!,
                        ));
                      },
                    ),
                  SizedBox(height: screenHeight * 0.01),
                  // SECTIONS LIST
                  ...module.sections.asMap().entries.map((entry) {
                    final index = entry.key + 1;
                    final section = entry.value;
                    return Padding(
                      padding:
                      EdgeInsets.symmetric(vertical: screenHeight * 0.005),
                      child: AnimationLimiter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: AnimationConfiguration.toStaggeredList(
                            duration: const Duration(milliseconds: 375),
                            childAnimationBuilder: (widget) => SlideAnimation(
                              verticalOffset: 50.0,
                              child: FadeInAnimation(
                                child: widget,
                              ),
                            ),
                            children: [
                              Padding(
                                padding: EdgeInsets.only(
                                    left: screenWidth * 0.04),
                                child: Text(
                                  '${index.toString().padLeft(2, '0')}. ${section.title}',
                                  style: appTheme.bodyMedium?.copyWith(
                                    color: ColorSys.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              // ✅ Content items using unified ContentTile
                              ...section.contents.map((content) {
                                return ContentTile(
                                  title: content.title,
                                  itemId: content.id,
                                  itemType: 'content', // ✅ Specify item type
                                  icon: getContentIcon(content.type),
                                  showProgress: true,
                                  onTap: () {
                                    navigateToContentScreen(
                                      contentId: content.id,
                                      moduleNumber: widget.moduleNumber,
                                      type: content.type,
                                      title: content.title,
                                      data: content.data,
                                    );
                                  },
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  // ✅ MODULE POST-TEST using unified ContentTile
                  if (module.postTest != null)
                    ContentTile(
                      title: module.postTest!.title!,
                      itemId: module.postTest!.id!,
                      itemType: 'test', // ✅ Specify item type
                      icon: 'assets/images/quiz.svg',
                      showProgress: true,
                      onTap: () {
                        Get.to(() => QuizScreen(
                          title: module.postTest!.title!,
                          questions: module.postTest!.questions!,
                          moduleTitle: module.title,
                          moduleId: module.id,
                          testType: 'post-test',
                          testId: module.postTest!.id!,
                        ));
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  String getContentIcon(String type) {
    switch (type) {
      case 'comic':
        return 'assets/images/video.svg';
      case 'presentation':
        return 'assets/images/video.svg';
      case 'flashcards':
        return 'assets/images/flash.svg';
      case 'video':
        return 'assets/images/video.svg';
      case 'spotImage':
        return 'assets/images/spot-icon.svg';
      case 'knobGame':
        return 'assets/images/cold-chain.svg';
      case 'isometricGame':
        return 'assets/images/isometric.svg';
      case 'dragAndDrop':
        return 'assets/images/cold-chain.svg';
      default:
        return 'assets/images/video.svg';
    }
  }

  void navigateToContentScreen({
    required String type,
    required int contentId,
    required String title,
    required String moduleNumber,
    required ContentData? data,
  }) {
    controller.saveLastVisitedContent(
      moduleId: widget.moduleId,
      contentId: contentId,
      type: type,
      title: title,
      data: data,
    );

    if (data == null) {
      Get.snackbar('Error', 'No content data available');
      return;
    }
    switch (type) {
      case 'comic':
        if (data.images != null && data.images!.isNotEmpty) {
          Get.to(() => ComicScreen(
            title: title,
            images: data.images!,
            contentId: contentId,
            moduleNumber: moduleNumber,
          ));
        } else {
          Get.snackbar('Error', 'No comic images available');
        }
        break;
      case 'presentation':
        if (data.images != null && data.images!.isNotEmpty) {
          Get.to(() => PresentationScreen(
            title: title,
            images: data.images!,
            contentId: contentId,
            moduleNumber: moduleNumber,
          ));
        } else {
          Get.snackbar('Error', 'No presentation images available');
        }
        break;
      case 'flashcards':
        if (data.images != null && data.images!.isNotEmpty) {
          Get.to(() => FlashcardsScreen(
            title: title,
            images: data.images!,
            contentId: contentId,
            moduleNumber: moduleNumber,
          ));
        } else {
          Get.snackbar('Error', 'No flashcards available');
        }
        break;
      case 'video':
        if (data.videoUrl != null) {
          Get.to(() => InteractiveVideoScreen(
            title: title,
            data: data,
            contentId: contentId,
            moduleNumber: moduleNumber,
          ));
        } else {
          Get.snackbar('Error', 'No video URL provided');
        }
        break;
      case 'spotImage':
        if (data.spotImages != null && data.spotImages!.isNotEmpty) {
          Get.to(() => HotspotScreen(
              contentData: data,
              contentId: contentId,
              moduleNumber: moduleNumber,
              title: title));
        } else {
          Get.snackbar('Error', 'No hotspot images available');
        }
        break;
      case 'knobGame':
        if (data.knobGameImages != null && data.knobGameImages!.isNotEmpty) {
          Get.to(() => KnobGameScreen(
            imageData: data.knobGameImages!,
            contentId: contentId,
            moduleNumber: moduleNumber,
            title: title,
          ));
        } else {
          Get.snackbar('Error', 'No knob game images available');
        }
        break;
      case 'isometricGame':
        if (data.isometricGameImages != null &&
            data.isometricGameImages!.isNotEmpty) {
          Get.to(() => IsometricGameScreen(
            gameImages: data.isometricGameImages!,
            contentId: contentId,
          ));
        } else {
          Get.snackbar('Error', 'No isometric game images available');
        }
        break;
      case 'dragAndDrop':
        if (data.dragAndDropGameItems != null &&
            data.dragAndDropGameItems!.isNotEmpty) {
          Get.to(() => ColdChainGame(
              title: title,
              moduleNumber: moduleNumber,
              gameItems: data.dragAndDropGameItems!,
              contentId: contentId));
        } else {
          Get.snackbar('Error', 'No drag and drop game items available');
        }
        break;

      default:
        Get.snackbar('Error', 'Unsupported content type');
    }
  }

  void showPreAssessmentPopup(BuildContext context) {
    final module = controller.currentModule.value;
    if (module?.preTest != null) {
      Future.delayed(Duration.zero, () {
        Get.dialog(
          CustomDialog(
            title: "Pre-Assessment",
            subtitle:
            "Tick-tock, brain o'clock! Let's see how much you already know",
            showButton: true,
            buttonText: "Start the assessment",
            onPressed: () {
              moduleController.markPreAssessmentAsShown(widget.moduleId);

              Get.off(() => QuizScreen(
                title: module!.preTest!.title!,
                questions: module.preTest!.questions!,
                moduleId: module.id,
                moduleTitle: module.title,
                testType: 'pre-test',
                testId: module.preTest!.id!,
              ));
            },
            showImage: true,
          ),
          barrierDismissible: false,
        );
      });
    }
  }
}