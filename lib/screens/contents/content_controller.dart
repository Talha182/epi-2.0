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

  // ✅ Observable maps for tracking both content and test progress
  final RxMap<int, double> _contentProgressMap = <int, double>{}.obs;
  final RxMap<int, bool> _contentCompletionMap = <int, bool>{}.obs;
  final RxMap<int, double> _testProgressMap = <int, double>{}.obs;
  final RxMap<int, bool> _testCompletionMap = <int, bool>{}.obs;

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

  // ✅ Updated to load both content and test progress
  Future<void> loadUserProgress() async {
    int? userId = box.read('userId');
    if (userId == null) return;

    List<UserProgressEntity> progressList =
    await dbService.userProgressDao.getAllUserProgress(userId);

    for (var progress in progressList) {
      if (progress.type == 'content') {
        _contentProgressMap[progress.itemId] = progress.progress;
        _contentCompletionMap[progress.itemId] = progress.isCompleted;
      } else if (progress.type == 'test') {
        _testProgressMap[progress.itemId] = progress.progress;
        _testCompletionMap[progress.itemId] = progress.isCompleted;
      }
    }
  }

  // ✅ Content progress methods
  double getContentProgress(int contentId) {
    return _contentProgressMap[contentId] ?? 0.0;
  }

  bool isContentCompleted(int contentId) {
    return _contentCompletionMap[contentId] ?? false;
  }
  Future<void> updateContentProgress(int contentId, double newProgress) async {
    int? userId = box.read('userId');
    if (userId == null) return;

    // Clamp progress between 0 and 100
    newProgress = newProgress.clamp(0.0, 100.0);

    // Fetch existing progress
    UserProgressEntity? existingProgress = await dbService.userProgressDao
        .getUserContentProgress(userId, contentId);

    // ✅ Do not update if content is already completed or new progress is not higher
    if (existingProgress != null) {
      if (existingProgress.isCompleted || newProgress <= existingProgress.progress) {
        return; // No update needed
      }
    }

    ContentEntity? contentEntity = await dbService.contentDao.getContentById(contentId);
    if (contentEntity == null) return;

    SectionEntity? sectionEntity = await dbService.sectionDao.getSectionById(contentEntity.sectionId);
    if (sectionEntity == null) return;

    int moduleId = sectionEntity.moduleId;

    // ✅ Automatically mark as completed when progress reaches 100%
    bool isCompleted = newProgress >= 100.0;

    if (existingProgress == null) {
      final newProgressEntity = UserProgressEntity.forContent(
        userId: userId,
        moduleId: moduleId,
        contentId: contentId,
        progress: newProgress,
        isCompleted: isCompleted,
      );
      await dbService.userProgressDao.insertUserProgress(newProgressEntity);
    } else {
      // Update only if new progress is higher (already checked above)
      final updatedEntity = existingProgress.copyWith(
        progress: newProgress,
        isCompleted: isCompleted,
      );
      await dbService.userProgressDao.updateUserProgress(updatedEntity);
    }

    // ✅ Update local maps for immediate UI updates
    _contentProgressMap[contentId] = newProgress;
    _contentCompletionMap[contentId] = isCompleted;

    // ✅ Immediately update module progress in real time
    await Get.find<ModuleController>().calculateModuleProgress();
  }
  // ✅ Test progress methods
  double getTestProgress(int testId) {
    return _testProgressMap[testId] ?? 0.0;
  }

  bool isTestCompleted(int testId) {
    return _testCompletionMap[testId] ?? false;
  }
  Future<void> updateTestProgress(int testId, int moduleId, double newProgress) async {
    int? userId = box.read('userId');
    if (userId == null) return;

    // Clamp progress between 0 and 100
    newProgress = newProgress.clamp(0.0, 100.0);

    // Fetch existing progress
    UserProgressEntity? existingProgress = await dbService.userProgressDao
        .getUserTestProgress(userId, testId);

    // ✅ Do not update if test is already completed or new progress is not higher
    if (existingProgress != null) {
      if (existingProgress.isCompleted || newProgress <= existingProgress.progress) {
        return; // No update needed
      }
    }

    // ✅ Automatically mark as completed when progress reaches 100%
    bool isCompleted = newProgress >= 100.0;

    if (existingProgress == null) {
      final newProgressEntity = UserProgressEntity.forTest(
        userId: userId,
        moduleId: moduleId,
        testId: testId,
        progress: newProgress,
        isCompleted: isCompleted,
      );
      await dbService.userProgressDao.insertUserProgress(newProgressEntity);
    } else {
      // Update only if new progress is higher (already checked above)
      final updatedEntity = existingProgress.copyWith(
        progress: newProgress,
        isCompleted: isCompleted,
      );
      await dbService.userProgressDao.updateUserProgress(updatedEntity);
    }

    // ✅ Update local maps for immediate UI updates
    _testProgressMap[testId] = newProgress;
    _testCompletionMap[testId] = isCompleted;

    // ✅ Update module progress
    await Get.find<ModuleController>().calculateModuleProgress();
  }
  // ✅ Helper method to update test progress by questions attempted
  Future<void> updateTestProgressByQuestions(int testId, int moduleId, int attemptedQuestions, int totalQuestions) async {
    if (totalQuestions == 0) return;
    double progress = (attemptedQuestions / totalQuestions) * 100.0;
    await updateTestProgress(testId, moduleId, progress);
  }

  // ✅ Mark content as completed (sets progress to 100%)
  Future<void> markContentAsCompleted(int contentId) async {
    await updateContentProgress(contentId, 100.0);
  }

  // ✅ Mark test as completed (sets progress to 100%)
  Future<void> markTestAsCompleted(int testId, int moduleId) async {
    await updateTestProgress(testId, moduleId, 100.0);
  }

  // ✅ Get overall module completion percentage (content + tests)
  Future<double> getModuleCompletionPercentage(int moduleId) async {
    int? userId = box.read('userId');
    if (userId == null) return 0.0;

    List<UserProgressEntity> allProgress = await dbService.userProgressDao
        .getAllUserProgressForModule(userId, moduleId);

    if (allProgress.isEmpty) return 0.0;

    int completedCount = allProgress.where((p) => p.isCompleted).length;
    return (completedCount / allProgress.length) * 100.0;
  }

  // ✅ Get content-only completion percentage for a module
  Future<double> getModuleContentCompletionPercentage(int moduleId) async {
    int? userId = box.read('userId');
    if (userId == null) return 0.0;

    List<UserProgressEntity> contentProgress = await dbService.userProgressDao
        .getAllUserProgressForModule(userId, moduleId);
    contentProgress = contentProgress.where((p) => p.type == 'content').toList();

    List<UserProgressEntity> completedContent = await dbService.userProgressDao
        .getCompletedContentForModule(userId, moduleId);

    if (contentProgress.isEmpty) return 0.0;

    return (completedContent.length / contentProgress.length) * 100.0;
  }

  // ✅ Get test-only completion percentage for a module
  Future<double> getModuleTestCompletionPercentage(int moduleId) async {
    int? userId = box.read('userId');
    if (userId == null) return 0.0;

    List<UserProgressEntity> testProgress = await dbService.userProgressDao
        .getAllUserProgressForModule(userId, moduleId);
    testProgress = testProgress.where((p) => p.type == 'test').toList();

    List<UserProgressEntity> completedTests = await dbService.userProgressDao
        .getCompletedTestsForModule(userId, moduleId);

    if (testProgress.isEmpty) return 0.0;

    return (completedTests.length / testProgress.length) * 100.0;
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

    // ✅ Fetch pre-test and post-test data with progress
    TestEntity? preTestEntity =
    await dbService.testDao.getTestById(moduleEntity.preTestId ?? -1);
    TestEntity? postTestEntity =
    await dbService.testDao.getTestById(moduleEntity.postTestId ?? -1);

    Test? preTest = preTestEntity != null
        ? await _loadFullTestWithProgress(preTestEntity, userId)
        : null;
    Test? postTest = postTestEntity != null
        ? await _loadFullTestWithProgress(postTestEntity, userId)
        : null;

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
        bool isCompleted = progressEntity?.isCompleted ?? false;

        // Convert ContentEntity to Content and apply progress + completion
        Content content = contentEntity
            .toContent(contentData)
            .copyWith(
          progress: userProgress,
          isCompleted: isCompleted,
        );
        contents.add(content);
      }

      sections.add(sectionEntity.toSection(contents));
    }

    // ✅ Update currentModule only if the module has changed
    currentModule.value = moduleEntity.toModule(sections, preTest, postTest);
  }

  // ✅ Fetch Full Test with Progress Information
  Future<Test> _loadFullTestWithProgress(TestEntity testEntity, int userId) async {
    List<QuestionEntity> questionEntities =
    await dbService.questionDao.getQuestionsByTestId(testEntity.id!);
    List<Question> questions = [];

    for (QuestionEntity questionEntity in questionEntities) {
      List<OptionEntity> optionEntities =
      await dbService.optionDao.getOptionsByQuestionId(questionEntity.id!);
      List<Option> options = optionEntities.map((o) => o.toOption()).toList();
      questions.add(questionEntity.toQuestion(options));
    }

    // ✅ Get test progress
    UserProgressEntity? testProgress = await dbService.userProgressDao
        .getUserTestProgress(userId, testEntity.id!);

    Test test = testEntity.toTest(questions);

    // ✅ Apply progress information to test if needed
    // You might want to add progress and isCompleted fields to Test model
    // For now, the progress is tracked separately in the maps

    return test;
  }

  // ✅ Legacy method for backward compatibility
  Future<Test> _loadFullTest(TestEntity testEntity) async {
    int? userId = box.read('userId');
    if (userId != null) {
      return await _loadFullTestWithProgress(testEntity, userId);
    }

    // Fallback to basic loading without progress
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
      dragAndDropGameItems: dragAndDropGameItems,
    );
  }

  // Get Section by ID
  Section? getSectionById(int sectionId) {
    return currentModule.value?.sections
        .firstWhereOrNull((section) => section.id == sectionId);
  }
}