  import 'package:epi/controllers/bookmark_controller.dart';
  import 'package:epi/screens/contents/content_controller.dart';
  import 'package:flutter/material.dart';
  import 'package:flutter_svg/flutter_svg.dart';
  import 'package:get/get.dart';
  import 'package:get_storage/get_storage.dart';
  import 'package:showcaseview/showcaseview.dart';
  import '../content_types/drag_drop_grid_screen.dart';
  import '../content_types/map_game.dart';
  import '../../models/content_model.dart';
  import '../../utils/ColorsSys.dart';
  import '../../widgets/customAppBar.dart';
  import '../../widgets/custom_showcase.dart';
  import '../content_types/comic.dart';
  import '../content_types/flashcards/flashcard_screen.dart';
  import '../content_types/hotspotScreen.dart';
  import '../content_types/interactive_video.dart';
  import '../contents/content_screen.dart';
  import '../content_types/knog_game.dart';
  import 'module_controller.dart';
  import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

  final GlobalKey navbarKey = GlobalKey();
  final ContentController contentController = Get.put(ContentController());

  class ModuleScreen extends StatelessWidget {
    ModuleScreen({super.key});
    final ModuleController controller = Get.put(ModuleController());
    final GlobalKey moduleCardKey = GlobalKey();
    final box = GetStorage();
    @override
    Widget build(BuildContext context) {
      double screenWidth = MediaQuery.of(context).size.width;
      double screenHeight = MediaQuery.of(context).size.height;
      String userName = box.read('userName') ?? "User";
      Get.put(BookmarkController());
      bool isFirstVisit = box.read('isFirstVisitModuleScreen') ?? true;
      // if (isFirstVisit) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Future.delayed(const Duration(seconds: 2), () {
            ShowCaseWidget.of(context).startShowCase([moduleCardKey, navbarKey]);
          });
        });
        box.write('isFirstVisitModuleScreen', false);
      // }
      final appTheme = Theme.of(context).textTheme;

      return Scaffold(
        appBar: CustomAppBar(
          showSearchIcon: true,
          showNotificationIcon: true,
          showProfileImage: true,
        ),
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(screenWidth * 0.05,
                        screenWidth * 0.05, 0, screenWidth * 0.02),
                    child: AnimationLimiter(
                      child: AnimationConfiguration.staggeredList(
                        position: 0,
                        duration: const Duration(milliseconds: 375),
                        child: SlideAnimation(
                          verticalOffset: 50.0,
                          child: FadeInAnimation(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Hi, $userName",
                                  style: appTheme.titleLarge?.copyWith(
                                    color: ColorSys.primary,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                contentController.getLastVisitedContent() != null
                                    ? GestureDetector(
                                        onTap: () => resumeLastContent(context),
                                        child: Container(
                                          margin: EdgeInsets.only(
                                              right: screenWidth * 0.05),
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                              color: ColorSys.primary,
                                              borderRadius:
                                                  BorderRadius.circular(20)),
                                          child: Row(
                                            children: [
                                              Text(
                                                "Resume",
                                                style: appTheme.bodySmall
                                                    ?.copyWith(
                                                        color: Colors.white),
                                              ),
                                              SizedBox(width: 10),
                                              SvgPicture.asset(
                                                  "assets/images/play.svg"),
                                            ],
                                          ),
                                        ),
                                      )
                                    : SizedBox.shrink(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Obx(() {
                      if (controller.modules.isEmpty) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return AnimationLimiter(
                        child: ListView.builder(
                          itemCount: controller.modules.length,
                          itemBuilder: (context, index) {
                            return AnimationConfiguration.staggeredList(
                              position: index,
                              duration: const Duration(milliseconds: 375),
                              child: SlideAnimation(
                                verticalOffset: 50.0,
                                child: FadeInAnimation(
                                  child: _buildModuleCard(context, index,
                                      screenWidth, screenHeight, appTheme),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }),
                  ),
                  SizedBox(height: 40),
                ],
              ),
            ],
          ),
        ),
      );
    }

    Widget _buildModuleCard(BuildContext context, int index, double screenWidth,
        double screenHeight, TextTheme appTheme) {
      final module = controller.modules[index];

      // Define consistent spacing
      const double verticalSpacing = 8.0; // Adjust this value to match the design

      Widget moduleCardContent = GestureDetector(
        onTap: () {
          Get.to(
            () => ContentScreen(
              moduleId: module.id,
              moduleNumber: "Module ${index + 1}",
              moduleImage: module.image, // Pass the image for Hero animation
            ),
            transition: Transition.rightToLeftWithFade,
            curve: Curves.easeIn,
            duration: const Duration(milliseconds: 400),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: ColorSys.primaryLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Module ${index + 1}",
                        style: appTheme.bodySmall?.copyWith(
                          color: ColorSys.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: verticalSpacing), // Consistent spacing
                      Text(
                        module.title,
                        style: appTheme.bodyLarge?.copyWith(
                          color: ColorSys.blackText,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: verticalSpacing), // Consistent spacing
                      Text(
                        module.description,
                        style: appTheme.labelSmall?.copyWith(
                          color: ColorSys.textGrey,
                        ),
                      ),
                      SizedBox(height: verticalSpacing), // Consistent spacing
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              "${module.progress.toInt()}%",
                              style: appTheme.labelSmall?.copyWith(
                                color: ColorSys.textGrey,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Obx(() {
                            double progress =
                                controller.moduleProgressMap[module.id] ?? 0.0;
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                backgroundColor: Colors.white,
                                value: progress / 100,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    ColorSys.primary),
                                minHeight: 12,
                              ),
                            );
                          }),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: screenWidth * 0.045),
                Expanded(
                  flex: 2,
                  child: Hero(
                    tag: 'moduleImage_${module.id}',
                    child: Image.asset(
                      module.image,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: index == 0
            ? CustomShowcase(
                imageIndex: 1,
                showcaseKey: moduleCardKey,
                description: "Ooo learning! Tap a module to start",
                isFinished: true,
                child: moduleCardContent,
              )
            : moduleCardContent,
      );
    }

    void resumeLastContent(BuildContext context) {
      final lastVisited = contentController.getLastVisitedContent();

      if (lastVisited == null) {
        Get.snackbar('Info', 'No previous content to resume');
        return;
      }

      final moduleId = lastVisited['moduleId'] as int;
      final contentId = lastVisited['contentId'] as int;
      final type = lastVisited['type'] as String;
      final title = lastVisited['title'] as String;
      final dataJson = lastVisited['data'] as Map<String, dynamic>?;

      final data = dataJson != null ? ContentData.fromJson(dataJson) : null;

      // ✅ Find the module index based on moduleId
      int moduleIndex =
          controller.modules.indexWhere((module) => module.id == moduleId);

      if (moduleIndex == -1) {
        Get.snackbar('Error', 'Module not found');
        return;
      }

      var moduleNumber = "Module ${moduleIndex + 1}";

      Get.to(() => ContentScreen(
            moduleId: moduleId,
            moduleNumber: moduleNumber,
          ));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        navigateToContentScreen(
          type: type,
          moduleNumber: moduleNumber,
          contentId: contentId,
          title: title,
          data: data,
        );
      });
    }

    void navigateToContentScreen({
      required String type,
      required int contentId,
      required String moduleNumber,
      required String title,
      required ContentData? data,
    }) {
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
          }
          break;
        case 'spotImage':
          if (data.spotImages != null && data.spotImages!.isNotEmpty) {
            Get.to(() => HotspotScreen(
                  contentData: data,
                  contentId: contentId,
                  moduleNumber: moduleNumber,
                  title: title,
                ));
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
          }
          break;
        case 'isometricGame':
          if (data.isometricGameImages != null &&
              data.isometricGameImages!.isNotEmpty) {
            Get.to(
                () => IsometricGameScreen(
                  gameImages: data.isometricGameImages!,
                  contentId: contentId,
                ));
          }
          break;
        case 'dragAndDrop':
          if (data.dragAndDropGameItems != null &&
              data.dragAndDropGameItems!.isNotEmpty) {
            Get.to(() => ColdChainGame(
                title: title,
                gameItems: data.dragAndDropGameItems!,
                moduleNumber: moduleNumber,
                contentId: contentId));
          }
          break;
        default:
          Get.snackbar('Error', 'Unsupported content type');
      }
    }
  }
