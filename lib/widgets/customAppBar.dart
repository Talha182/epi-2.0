import 'dart:math';

import 'package:epi/screens/notification/notification_screen.dart';
import 'package:epi/screens/chatbot_screen.dart';
import 'package:epi/utils/ColorsSys.dart';
import 'package:epi/floor/database_service.dart';
import 'package:epi/floor/Entities/content_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:showcaseview/showcaseview.dart';

import '../floor/Entities/dd_entity.dart';
import '../floor/Entities/interactive_video_entity.dart';
import '../floor/Entities/isometric_game_entity.dart';
import '../floor/Entities/knob_game_entity.dart';
import '../floor/Entities/spot_image_entity.dart';
import '../models/content_model.dart';
import '../models/hotspot_model.dart';
import '../models/interactive_video_model.dart';
import '../models/isometric_game_model.dart';
import '../models/knob_game_model.dart';
import '../screens/content_types/comic.dart';
import '../screens/content_types/drag_drop_grid_screen.dart';
import '../screens/content_types/flashcards/flashcard_screen.dart';
import '../screens/content_types/hotspotScreen.dart';
import '../screens/content_types/interactive_video.dart';
import '../screens/content_types/knog_game.dart';
import '../screens/content_types/map_game.dart';
import '../screens/content_types/presentation_screen.dart';
import '../screens/contents/content_controller.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String? title;
  final bool showBackButton;
  final bool showSearchIcon;
  final bool showNotificationIcon;
  final bool showProfileImage;
  final bool showFavoriteIcon;
  final bool showThreeDots;
  final bool showBookmark;
  final VoidCallback? onBackPressed;
  final VoidCallback? onSearchPressed;
  final VoidCallback? onNotificationPressed;
  final VoidCallback? onProfilePressed;
  final VoidCallback? onFavoritePressed;
  final VoidCallback? onThreeDotsPressed;
  final VoidCallback? onBookmarkPressed;
  final List<GlobalKey>? showcaseKeys;

  const CustomAppBar({
    super.key,
    this.title,
    this.showBackButton = false,
    this.showSearchIcon = false,
    this.showNotificationIcon = false,
    this.showProfileImage = false,
    this.showFavoriteIcon = false,
    this.showThreeDots = false,
    this.showBookmark = false,
    this.onBackPressed,
    this.onSearchPressed,
    this.onNotificationPressed,
    this.onProfilePressed,
    this.onFavoritePressed,
    this.onThreeDotsPressed,
    this.onBookmarkPressed,
    this.showcaseKeys,
  });

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _CustomAppBarState extends State<CustomAppBar> {
  final RxBool isBookmarked = false.obs;
  final RxBool isSearchActive = false.obs;
  final RxList<ContentEntity> searchResults = <ContentEntity>[].obs;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  OverlayEntry? _overlayEntry;
  final ContentController contentController = Get.put(ContentController());

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _removeOverlay();
    super.dispose();
  }

  void startShowcase(BuildContext context) {
    if (widget.showcaseKeys != null && widget.showcaseKeys!.isNotEmpty) {
      ShowCaseWidget.of(context).startShowCase(widget.showcaseKeys!);
    }
  }



  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _createOverlayEntry(BuildContext context) {
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    final size = renderBox?.size ?? Size.zero;
    final offset = renderBox?.localToGlobal(Offset.zero) ?? Offset.zero;
    final screenWidth = MediaQuery.of(context).size.width;
    final appTheme = Theme.of(context).textTheme;

    return OverlayEntry(
      builder: (context) => Positioned(
        left: offset.dx + 16,
        top: offset.dy + size.height,
        width: screenWidth - 32,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: ColorSys.primary.withOpacity(0.2)),
            ),
            child: Obx(
              () => searchResults.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No results found'),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: searchResults.length,
                      itemBuilder: (context, index) {
                        final content = searchResults[index];
                        return ListTile(
                          title: Text(
                            content.title,
                            style: appTheme.bodyMedium?.copyWith(
                              color: ColorSys.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            content.type,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: appTheme.bodySmall?.copyWith(
                              color: ColorSys.primary.withOpacity(0.7),
                            ),
                          ),
                          onTap: () async {
                            // Fetch ContentData
                            final dbService = DatabaseService();
                            final contentData =
                                await _loadContentData(content.id);

                            // Fetch section to get moduleId
                            final section = await dbService.sectionDao
                                .getSectionById(content.sectionId);
                            if (section == null) {
                              Get.snackbar(
                                  'Error', 'Section not found for content');
                              return;
                            }

                            // Fetch module to get moduleNumber
                            final module = await dbService.moduleDao
                                .getModuleById(section.moduleId);

                            // Navigate to the content screen
                            navigateToContentScreen(
                              type: content.type,
                              contentId: content.id,
                              title: content.title,
                              moduleNumber: "1",
                              data: contentData,
                            );

                            // Clear search and overlay
                            isSearchActive.value = false;
                            _searchController.clear();
                            searchResults.clear();
                            _removeOverlay();
                          },
                        );
                      },
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _searchContents(String query) async {
    if (query.isEmpty) {
      searchResults.clear();
      _removeOverlay();
      return;
    }
    try {
      final dbService = DatabaseService();
      final results = await dbService.contentDao.searchContents('%$query%');
      searchResults.assignAll(results);
      if (results.isNotEmpty) {
        _removeOverlay();
        _overlayEntry = _createOverlayEntry(context);
        Overlay.of(context).insert(_overlayEntry!);
      } else {
        _removeOverlay();
        _overlayEntry = _createOverlayEntry(context);
        Overlay.of(context).insert(_overlayEntry!);
      }
    } catch (e) {
      searchResults.clear();
      _removeOverlay();
      print('Search error: $e');
    }
  }

  // Reused _loadContentData from ContentScreen
  Future<ContentData?> _loadContentData(int contentId) async {
    final dbService = DatabaseService();
    // Fetch Images
    List<ContentImageEntity> imageEntities =
        await dbService.contentImageDao.getImagesByContentId(contentId);
    List<String>? images = imageEntities.isNotEmpty
        ? imageEntities.map((e) => e.imageUrl).toList()
        : null;

    // Fetch Video
    ContentVideoEntity? videoEntity =
        await dbService.contentVideoDao.getVideoByContentId(contentId);
    String? videoUrl = videoEntity?.videoUrl;

    // Fetch Interactive Questions and their Options
    List<InteractiveQuestionEntity> interactiveEntities = await dbService
        .interactiveQuestionDao
        .getQuestionsByContentId(contentId);
    List<InteractiveQuestion>? interactiveQuestions =
        interactiveEntities.isNotEmpty
            ? await Future.wait(interactiveEntities.map((e) async {
                List<InteractiveQuestionOptionEntity> optionEntities =
                    await dbService.interactiveQuestionOptionDao
                        .getOptionsByQuestionId(e.id!);
                List<QuestionOption> options = optionEntities
                    .map((opt) => QuestionOption(text: opt.optionText))
                    .toList();
                return InteractiveQuestion(
                  timestamp: e.timestamp,
                  question: e.question,
                  options: options,
                  correctAnswerIndex: e.correctAnswerIndex,
                );
              }).toList())
            : null;

    // Fetch Isometric Game Images
    List<IsometricGameImageEntity> isometricEntities = await dbService
        .isometricGameImageDao
        .getIsometricGameImagesByContentId(contentId);
    List<IsometricGameImage>? isometricGameImages = isometricEntities.isNotEmpty
        ? isometricEntities
            .map((e) => IsometricGameImage(
                title: e.title,
                imageUrl: e.imageUrl,
                correctPosition: Point(e.correctX, e.correctY),
                isPrePlaced: e.isPrePlaced))
            .toList()
        : null;

    // Fetch Knob Game Images
    List<KnobGameImageEntity> knobEntities = await dbService.knobGameImageDao
        .getKnobGameImagesByContentId(contentId);
    List<KnobGameImage>? knobGameImages = knobEntities.isNotEmpty
        ? knobEntities
            .map((e) => KnobGameImage(
                  contentId: e.contentId,
                  imageUrl: e.imageUrl,
                  hotImageUrl: e.hotImageUrl,
                  coldImageUrl: e.coldImageUrl,
                  isHeatSensitive: e.isHeatSensitive,
                  vaccineName: e.vaccineName,
                ))
            .toList()
        : null;

    // Fetch Spot Images & Positions
    List<SpotImageEntity> spotImageEntities =
        await dbService.spotImageDao.getSpotImagesByContentId(contentId);
    List<SpotImage> spotImages = [];

    for (SpotImageEntity spotImageEntity in spotImageEntities) {
      List<SpotPositionEntity> positionEntities = await dbService
          .spotPositionDao
          .getSpotPositionsBySpotImageId(spotImageEntity.id!);
      List<SpotPosition> positions = positionEntities
          .map((p) => SpotPosition(
                x: p.x,
                y: p.y,
                title: p.title,
                description: p.description,
              ))
          .toList();

      spotImages.add(SpotImage(
        imageUrl: spotImageEntity.imageUrl,
        positions: positions,
      ));
    }

    // Fetch Drag and Drop Game Items
    List<DragAndDropGameItemEntity> dragAndDropEntities = await dbService
        .dragAndDropGameItemDao
        .getGameItemsByContentId(contentId);
    List<DragAndDropGameItem>? dragAndDropGameItems =
        dragAndDropEntities.isNotEmpty
            ? dragAndDropEntities
                .map((e) => DragAndDropGameItem(
                      id: e.id,
                      imageUrl: e.imageUrl,
                      title: e.title,
                      correctTileIndex: e.correctTileIndex,
                    ))
                .toList()
            : null;

    // Return ContentData
    return ContentData(
      images: images,
      videoUrl: videoUrl,
      interactiveQuestions: interactiveQuestions,
      isometricGameImages: isometricGameImages,
      knobGameImages: knobGameImages,
      spotImages: spotImages.isNotEmpty ? spotImages : null,
      dragAndDropGameItems: dragAndDropGameItems,
    );
  }

  // Reused navigateToContentScreen from ContentScreen
  void navigateToContentScreen({
    required String type,
    required int contentId,
    required String title,
    required String moduleNumber,
    required ContentData? data,
  }) {
    contentController.saveLastVisitedContent(
      moduleId: contentController.currentModule.value?.id ?? 0,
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

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double iconSize = screenWidth * 0.07;
    iconSize = iconSize.clamp(20.0, 30.0);
    const double actionIconSpacing = 16.0;

    return Obx(
      () => AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        elevation: 0,
        title: isSearchActive.value
            ? TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search contents...',
                  border: InputBorder.none,
                  hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: ColorSys.primary.withOpacity(0.6),
                      ),
                ),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: ColorSys.primary,
                    ),
                onChanged: (value) async {
                  await _searchContents(value);
                },
                onSubmitted: (value) {
                  if (widget.onSearchPressed != null) {
                    widget.onSearchPressed!();
                  }
                },
              )
            : widget.title != null
                ? Text(
                    widget.title!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: ColorSys.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  )
                : const SizedBox.shrink(),
        centerTitle: false,
        leading: widget.showBackButton
            ? GestureDetector(
                onTap: widget.onBackPressed ??
                    () {
                      if (isSearchActive.value) {
                        isSearchActive.value = false;
                        _searchController.clear();
                        searchResults.clear();
                        _removeOverlay();
                      } else {
                        Get.back();
                      }
                    },
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: ColorSys.colorBlue1000,
                  size: iconSize * 0.8,
                ),
              )
            : Padding(
                padding: const EdgeInsets.only(left: 24),
                child: Image.asset(
                  "assets/images/app-logo.png",
                ),
              ),
        actions: isSearchActive.value
            ? [
                Padding(
                  padding: const EdgeInsets.only(right: actionIconSpacing),
                  child: GestureDetector(
                    onTap: () {
                      isSearchActive.value = false;
                      _searchController.clear();
                      searchResults.clear();
                      _removeOverlay();
                    },
                    child: Icon(
                      Icons.close,
                      color: ColorSys.colorBlue1000,
                      size: iconSize,
                    ),
                  ),
                ),
              ]
            : [
                if (widget.showSearchIcon)
                  Padding(
                    padding: const EdgeInsets.only(right: actionIconSpacing),
                    child: GestureDetector(
                      onTap: () {
                        isSearchActive.value = true;
                        _searchFocusNode.requestFocus();
                        if (widget.onSearchPressed != null) {
                          widget.onSearchPressed!();
                        }
                      },
                      child: Image.asset(
                        "assets/images/Search.png",
                        width: iconSize * 0.8,
                      ),
                    ),
                  ),
                if (widget.showNotificationIcon)
                  Padding(
                    padding: const EdgeInsets.only(right: actionIconSpacing),
                    child: GestureDetector(
                      onTap: () {
                        Get.to(() => NotificationScreen());
                      },
                      child: Image.asset(
                        "assets/images/Notification.png",
                        width: iconSize,
                      ),
                    ),
                  ),
                if (widget.showFavoriteIcon)
                  Padding(
                    padding: const EdgeInsets.only(right: actionIconSpacing),
                    child: IconButton(
                      icon: Image.asset(
                        "assets/images/ic-fav.png",
                        width: iconSize,
                      ),
                      onPressed: widget.onFavoritePressed,
                    ),
                  ),
                if (widget.showBookmark)
                  Padding(
                    padding: const EdgeInsets.only(right: actionIconSpacing),
                    child: GestureDetector(
                      onTap: () {
                        isBookmarked.value = !isBookmarked.value;
                        if (widget.onBookmarkPressed != null) {
                          widget.onBookmarkPressed!();
                        }
                      },
                      child: Obx(
                        () => SvgPicture.asset(
                          isBookmarked.value
                              ? "assets/images/bookmark-filled.svg"
                              : "assets/images/bookmark.svg",
                          width: iconSize * 0.7,
                        ),
                      ),
                    ),
                  ),
                if (widget.showThreeDots)
                  Padding(
                    padding: const EdgeInsets.only(right: actionIconSpacing),
                    child: IconButton(
                      icon: Icon(
                        Icons.more_vert,
                        color: ColorSys.colorBlue1000,
                        size: iconSize,
                      ),
                      onPressed: widget.onThreeDotsPressed,
                    ),
                  ),
                if (widget.showProfileImage)
                  GestureDetector(
                    onTap: () {
                      if (widget.showcaseKeys != null &&
                          widget.showcaseKeys!.isNotEmpty) {
                        startShowcase(context);
                      } else {
                        Get.to(() => ChatbotScreen());
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(right: 15.0),
                      child: Image.asset(
                        "assets/images/app-bird.png",
                        width: iconSize,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
              ],
      ),
    );
  }
}
