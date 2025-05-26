import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'dart:convert';
import '../../floor/Entities/content_entity.dart';
import '../../floor/Entities/dd_entity.dart';
import '../../floor/Entities/interactive_video_entity.dart';
import '../../floor/Entities/isometric_game_entity.dart';
import '../../floor/Entities/knob_game_entity.dart';
import '../../floor/Entities/spot_image_entity.dart';
import '../../models/content_model.dart';
import '../../floor/Entities/module_entity.dart';
import '../../models/hotspot_model.dart';
import '../../models/module_model.dart';
import '../../floor/Entities/section_entity.dart';
import '../../floor/Entities/test_entity.dart';
import '../../models/section_model.dart';
import '../../models/test_model.dart';
import '../../floor/Entities/user_progress_entity.dart';
import '../../floor/database_service.dart';

class ModuleController extends GetxController {
  var modules = <Module>[].obs;
  final box = GetStorage();
  final DatabaseService dbService = DatabaseService();
  final RxMap<int, double> moduleProgressMap = <int, double>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadModules();
  }

  void loadModules() async {
    await dbService.init();
    List<ModuleEntity> storedModules =
        await dbService.moduleDao.getAllModules();

    if (storedModules.isNotEmpty) {
      modules.value = await getModulesFromDatabase();
    } else {
      await saveModulesFromJson();
    }

    // ✅ Load module progress after modules are loaded
    await calculateModuleProgress();
  }

  Future<void> calculateModuleProgress() async {
    int? userId = box.read('userId');
    if (userId == null) return;

    for (int i = 0; i < modules.length; i++) {
      Module module = modules[i];

      List<ContentEntity> contentEntities =
          await dbService.contentDao.getContentsByModuleId(module.id);
      List<UserProgressEntity> progressList = await dbService.userProgressDao
          .getAllUserProgressForModule(userId, module.id);

      Map<int, double> progressMap = {for (var c in contentEntities) c.id: 0.0};

      for (var progress in progressList) {
        progressMap[progress.contentId] = progress.progress;
      }

      double totalProgress =
          progressMap.values.fold(0, (sum, item) => sum + item);
      double averageProgress = contentEntities.isNotEmpty
          ? totalProgress / contentEntities.length
          : 0.0;

      // ✅ Update the database
      await dbService.moduleDao.updateModule(
        ModuleEntity.fromModule(module).copyWith(progress: averageProgress),
      );

      // ✅ Update the observable map for instant UI updates
      moduleProgressMap[module.id] = averageProgress;

      // ✅ Update the module object in the list
      modules[i] = module.copyWith(progress: averageProgress);
    }

    modules.refresh(); // ✅ Notify UI
  }

  bool hasWatchedIntro(int moduleId) {
    bool watched = box.read("watched_module_$moduleId") ?? false;
    return watched;
  }

  void markIntroAsWatched(int moduleId) {
    box.write("watched_module_$moduleId", true);
  }

  bool hasShownPreAssessment(int moduleId) {
    return box.read("pre_assessment_shown_$moduleId") ?? false;
  }

  void markPreAssessmentAsShown(int moduleId) {
    box.write("pre_assessment_shown_$moduleId", true);
  }

  Future<void> saveModulesFromJson() async {
    String jsonString = await rootBundle.loadString('assets/data/modules.json');
    List<dynamic> jsonData = json.decode(jsonString);
    List<Module> moduleList = jsonData.map((e) => Module.fromJson(e)).toList();

    for (Module module in moduleList) {
      await storeModule(module);
    }

    // Load the stored data
    modules.value = await getModulesFromDatabase();
  }

  Future<void> storeModule(Module module) async {
    // Insert Module
    int moduleId =
        await dbService.moduleDao.insertModule(ModuleEntity.fromModule(module));

    // Insert PreTest if exists
    int? preTestId;
    if (module.preTest != null) {
      preTestId = await insertTest(module.preTest!, moduleId);
    }

    // Insert PostTest if exists
    int? postTestId;
    if (module.postTest != null) {
      postTestId = await insertTest(module.postTest!, moduleId);
    }

    // Update Module with test IDs
    await dbService.moduleDao.updateModule(
      ModuleEntity.fromModule(module)
          .copyWith(preTestId: preTestId, postTestId: postTestId),
    );

    // Insert Sections & Contents
    for (Section section in module.sections) {
      int sectionId = await dbService.sectionDao
          .insertSection(SectionEntity.fromSection(section, moduleId));

      for (Content content in section.contents) {
        int contentId = await dbService.contentDao
            .insertContent(ContentEntity.fromContent(content, sectionId));

        // Store additional content data like images, videos, etc.
        if (content.data != null) {
          await storeContentData(content.data!, contentId);
        }
      }
    }
  }

  Future<int> insertTest(Test test, int moduleId) async {
    int testId =
        await dbService.testDao.insertTest(TestEntity.fromTest(test, moduleId));

    for (Question question in test.questions!) {
      int questionId = await dbService.questionDao
          .insertQuestion(QuestionEntity.fromQuestion(question, testId));

      // **Fix: Insert all options in batch instead of one by one**
      List<OptionEntity> optionEntities = question.options!
          .map((option) => OptionEntity.fromOption(option, questionId))
          .toList();

      if (optionEntities.isNotEmpty) {
        await dbService.optionDao
            .insertOptions(optionEntities); // Bulk insert options
      }
    }

    return testId;
  }

  Future<void> storeContentData(ContentData data, int contentId) async {
    // Insert ContentDataEntity (Ensures relationship with ContentEntity)
    await dbService.contentDataDao.insertContentData(
      ContentDataEntity(contentId: contentId),
    );

    // Insert Multiple Images
    if (data.images != null && data.images!.isNotEmpty) {
      List<ContentImageEntity> imageEntities = data.images!
          .map((imageUrl) =>
              ContentImageEntity(contentId: contentId, imageUrl: imageUrl))
          .toList();
      await dbService.contentImageDao.insertImages(imageEntities);
    }

    // Insert Video
    if (data.videoUrl != null) {
      await dbService.contentVideoDao.insertVideo(
        ContentVideoEntity(contentId: contentId, videoUrl: data.videoUrl!),
      );
    }

    // Insert Multiple Interactive Questions
    if (data.interactiveQuestions != null &&
        data.interactiveQuestions!.isNotEmpty) {
      for (var question in data.interactiveQuestions!) {
        int questionId = await dbService.interactiveQuestionDao.insertQuestion(
          InteractiveQuestionEntity(
            contentId: contentId,
            timestamp: question.timestamp,
            question: question.question,
            correctAnswerIndex: question.correctAnswerIndex,
          ),
        );

        // Insert options for the question
        if (question.options.isNotEmpty) {
          List<InteractiveQuestionOptionEntity> optionEntities =
              question.options
                  .map((option) => InteractiveQuestionOptionEntity(
                        questionId: questionId,
                        optionText: option.text,
                      ))
                  .toList();
          await dbService.interactiveQuestionOptionDao
              .insertOptions(optionEntities);
        }
      }
    }

    // Insert Multiple Isometric Game Images
    if (data.isometricGameImages != null &&
        data.isometricGameImages!.isNotEmpty) {
      List<IsometricGameImageEntity> isometricEntities = data
          .isometricGameImages!
          .map((image) => IsometricGameImageEntity(
              contentId: contentId,
              imageUrl: image.imageUrl,
              correctX: image.correctPosition.x,
              correctY: image.correctPosition.y,
              isPrePlaced: image.isPrePlaced,
              title: image.title))
          .toList();
      await dbService.isometricGameImageDao
          .insertIsometricGameImages(isometricEntities);
    }

    // Insert Multiple Knob Game Images
    if (data.knobGameImages != null && data.knobGameImages!.isNotEmpty) {
      List<KnobGameImageEntity> knobEntities = data.knobGameImages!
          .map((image) => KnobGameImageEntity(
          contentId: contentId,
          imageUrl: image.imageUrl,
          hotImageUrl: image.hotImageUrl,
          coldImageUrl: image.coldImageUrl,
          isHeatSensitive: image.isHeatSensitive,
          vaccineName: image.vaccineName))
          .toList();
      await dbService.knobGameImageDao.insertKnobGameImages(knobEntities);
    }

    // Insert Multiple Spot Images and Their Positions
    if (data.spotImages != null && data.spotImages!.isNotEmpty) {
      for (SpotImage spotImage in data.spotImages!) {
        int spotImageId = await dbService.spotImageDao.insertSpotImage(
          SpotImageEntity(contentId: contentId, imageUrl: spotImage.imageUrl),
        );

        if (spotImage.positions.isNotEmpty) {
          List<SpotPositionEntity> positionEntities = spotImage.positions
              .map((position) => SpotPositionEntity(
                    spotImageId: spotImageId,
                    x: position.x,
                    y: position.y,
                    title: position.title,
                    description: position.description,
                  ))
              .toList();
          await dbService.spotPositionDao.insertSpotPositions(positionEntities);
        }
      }
    }

    // ✅ FIXED: Store Drag and Drop Game Items Correctly
    if (data.dragAndDropGameItems != null &&
        data.dragAndDropGameItems!.isNotEmpty) {
      await storeDragAndDropGameItems(data.dragAndDropGameItems!, contentId);
    }
  }

  Future<void> storeDragAndDropGameItems(
      List<DragAndDropGameItem> items, int contentId) async {
    // Convert to entity format
    List<DragAndDropGameItemEntity> itemEntities = items
        .map(
          (item) => DragAndDropGameItemEntity(
            id: item.id,
            contentId: contentId, // ✅ Now linked to ContentEntity
            imageUrl: item.imageUrl,
            title: item.title,
            correctTileIndex: item.correctTileIndex,
          ),
        )
        .toList();

    // ✅ Insert into database
    await dbService.dragAndDropGameItemDao.insertGameItems(itemEntities);
  }

  Future<List<Module>> getModulesFromDatabase() async {
    List<ModuleEntity> moduleEntities =
        await dbService.moduleDao.getAllModules();
    List<Module> moduleList = [];

    for (ModuleEntity moduleEntity in moduleEntities) {
      // Fetch preTest and postTest
      Test? preTest = await fetchTest(moduleEntity.preTestId);
      Test? postTest = await fetchTest(moduleEntity.postTestId);

      moduleList.add(moduleEntity.toModule([], preTest, postTest));
    }

    return moduleList;
  }

  Future<Test?> fetchTest(int? testId) async {
    if (testId == null) return null;

    TestEntity? testEntity = await dbService.testDao.getTestById(testId);
    if (testEntity == null) return null;

    List<QuestionEntity> questionEntities =
        await dbService.questionDao.getQuestionsByTestId(testId);
    List<Question> questions = [];

    for (QuestionEntity questionEntity in questionEntities) {
      List<OptionEntity> optionEntities =
          await dbService.optionDao.getOptionsByQuestionId(questionEntity.id!);
      questions.add(questionEntity
          .toQuestion(optionEntities.map((e) => e.toOption()).toList()));
      await dbService.optionDao.getOptionsByQuestionId(questionEntity.id!);
    }

    return testEntity.toTest(questions);
  }
}
