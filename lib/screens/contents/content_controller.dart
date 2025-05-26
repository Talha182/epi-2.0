import 'dart:math';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../floor/Entities/content_entity.dart';
import '../../floor/Entities/dd_entity.dart';
import '../../floor/Entities/interactive_video_entity.dart';
import '../../floor/Entities/isometric_game_entity.dart';
import '../../floor/Entities/knob_game_entity.dart';
import '../../floor/Entities/module_entity.dart';
import '../../floor/Entities/spot_image_entity.dart';
import '../../models/hotspot_model.dart';
import '../../models/interactive_video_model.dart';
import '../../models/isometric_game_model.dart';
import '../../models/knob_game_model.dart';
import '../../models/module_model.dart';
import '../../floor/Entities/section_entity.dart';
import '../../models/content_model.dart';
import '../../floor/Entities/test_entity.dart';
import '../../models/section_model.dart';
import '../../models/test_model.dart';
import '../../floor/Entities/user_progress_entity.dart';
import '../../floor/database_service.dart';
import '../modules/module_controller.dart';

class ContentController extends GetxController {
  var currentModule = Rxn<Module>();
  final DatabaseService dbService = DatabaseService();
  final box = GetStorage();

  // ✅ Observable map for tracking content progress
  final RxMap<int, double> _contentProgressMap = <int, double>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserProgress();
  }

  void saveLastVisitedContent({
    required int moduleId,
    required int contentId,
    required String type,
    required String title,
    required ContentData? data,
  }) {
    final box = GetStorage();
    box.write('lastVisited', {
      'moduleId': moduleId,
      'contentId': contentId,
      'type': type,
      'title': title,
      'data': data?.toJson(),
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  Map<String, dynamic>? getLastVisitedContent() {
    final box = GetStorage();
    return box.read('lastVisited');
  }

  Future<void> loadUserProgress() async {
    int? userId = box.read('userId');
    if (userId == null) return;

    List<UserProgressEntity> progressList =
        await dbService.userProgressDao.getAllUserProgress(userId);

    for (var progress in progressList) {
      _contentProgressMap[progress.contentId] = progress.progress;
    }
  }

  double getContentProgress(int contentId) {
    return _contentProgressMap[contentId] ?? 0.0;
  }

  Future<void> updateContentProgress(int contentId, double newProgress) async {
    int? userId = box.read('userId');
    if (userId == null) return;

    ContentEntity? contentEntity =
        await dbService.contentDao.getContentById(contentId);
    if (contentEntity == null) return;

    SectionEntity? sectionEntity =
        await dbService.sectionDao.getSectionById(contentEntity.sectionId);
    if (sectionEntity == null) return;

    int moduleId = sectionEntity.moduleId;

    UserProgressEntity? existingProgress = await dbService.userProgressDao
        .getUserContentProgress(userId, contentId);

    if (existingProgress == null) {
      final newProgressEntity = UserProgressEntity(
        userId: userId,
        moduleId: moduleId,
        contentId: contentId,
        progress: newProgress,
      );
      await dbService.userProgressDao.insertUserProgress(newProgressEntity);
    } else {
      double updatedProgress = newProgress > existingProgress.progress
          ? newProgress
          : existingProgress.progress;
      final updatedEntity =
          existingProgress.copyWith(progress: updatedProgress);
      await dbService.userProgressDao.updateUserProgress(updatedEntity);
    }

    // ✅ Ensure content progress is updated instantly
    _contentProgressMap[contentId] = newProgress;

    // ✅ Immediately update module progress in real time
    await Get.find<ModuleController>().calculateModuleProgress();
  }

  Future<void> loadModuleData(int moduleId) async {
    int? userId = box.read('userId');
    if (userId == null) {
      currentModule.value = null;
      return;
    }

    // ✅ Prevent unnecessary reload if the requested module is already loaded
    if (currentModule.value != null && currentModule.value!.id == moduleId) {
      return; // Do nothing, module is already loaded
    }

    // ✅ Reset currentModule only if a new module is being loaded
    currentModule.value = null;

    // Fetch module data
    ModuleEntity? moduleEntity =
        await dbService.moduleDao.getModuleById(moduleId);
    if (moduleEntity == null) {
      currentModule.value = null;
      return;
    }

    // Fetch pre-test and post-test data
    TestEntity? preTestEntity =
        await dbService.testDao.getTestById(moduleEntity.preTestId ?? -1);
    TestEntity? postTestEntity =
        await dbService.testDao.getTestById(moduleEntity.postTestId ?? -1);

    Test? preTest =
        preTestEntity != null ? await _loadFullTest(preTestEntity) : null;
    Test? postTest =
        postTestEntity != null ? await _loadFullTest(postTestEntity) : null;

    // Fetch sections and their contents
    List<SectionEntity> sectionEntities =
        await dbService.sectionDao.getSectionsByModuleId(moduleId);
    List<Section> sections = [];

    for (SectionEntity sectionEntity in sectionEntities) {
      List<ContentEntity> contentEntities =
          await dbService.contentDao.getContentsBySectionId(sectionEntity.id);
      List<Content> contents = [];

      for (ContentEntity contentEntity in contentEntities) {
        ContentData? contentData = await _loadContentData(contentEntity.id);

        // Fetch user progress for this specific content
        UserProgressEntity? progressEntity = await dbService.userProgressDao
            .getUserContentProgress(userId, contentEntity.id);

        double userProgress = progressEntity?.progress ?? 0.0;

        // Convert ContentEntity to Content and apply progress
        Content content = contentEntity
            .toContent(contentData)
            .copyWith(progress: userProgress);
        contents.add(content);
      }

      sections.add(sectionEntity.toSection(contents));
    }

    // ✅ Update currentModule only if the module has changed
    currentModule.value = moduleEntity.toModule(sections, preTest, postTest);
  }

  // Fetch Full Test (Questions + Options)
  Future<Test> _loadFullTest(TestEntity testEntity) async {
    List<QuestionEntity> questionEntities =
        await dbService.questionDao.getQuestionsByTestId(testEntity.id!);
    List<Question> questions = [];

    for (QuestionEntity questionEntity in questionEntities) {
      List<OptionEntity> optionEntities =
          await dbService.optionDao.getOptionsByQuestionId(questionEntity.id!);
      List<Option> options = optionEntities.map((o) => o.toOption()).toList();
      questions.add(questionEntity.toQuestion(options));
    }

    return testEntity.toTest(questions);
  }

// Fetch ContentData
  Future<ContentData?> _loadContentData(int contentId) async {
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

    // ✅ Fetch Drag and Drop Game Items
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
      dragAndDropGameItems: dragAndDropGameItems, // ✅ Added Drag and Drop items
    );
  }

  // Get Section by ID
  Section? getSectionById(int sectionId) {
    return currentModule.value?.sections
        .firstWhereOrNull((section) => section.id == sectionId);
  }
}
