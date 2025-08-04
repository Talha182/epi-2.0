import 'dart:async';
import 'package:epi/floor/Daos/bookmark_dao.dart';
import 'package:epi/floor/Daos/notification_dao.dart';
import 'package:epi/floor/Daos/user_dao.dart';
import 'package:epi/floor/Daos/user_xp_dao.dart';
import 'package:epi/floor/Entities/badge_entitiy.dart';
import 'package:epi/floor/Entities/module_entity.dart';
import 'package:epi/floor/Entities/notification_entity.dart';
import 'package:epi/utils/DateTimeConverter.dart';
import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'Daos/content_dao.dart';
import 'Daos/dd_dao.dart';
import 'Daos/interactive_video_dao.dart';
import 'Daos/isometric_game_dao.dart';
import 'Daos/module_dao.dart';
import 'Daos/section_dao.dart';
import 'Daos/spot_image_dao.dart';
import 'Daos/test_dao.dart';
import 'Daos/user_progress_dao.dart';
import 'Daos/badge_dao.dart';
import 'Daos/user_badge_dao.dart';
import 'Entities/bookmark_entity.dart';
import 'Entities/content_entity.dart';
import 'Entities/dd_entity.dart';
import 'Entities/interactive_video_entity.dart';
import 'Entities/isometric_game_entity.dart';
import 'Entities/knob_game_entity.dart';
import 'Entities/section_entity.dart';
import 'Entities/spot_image_entity.dart';
import 'Entities/test_entity.dart';
import 'Entities/user_entity.dart';
import 'Entities/user_progress_entity.dart';
import 'Entities/user_xp_entity.dart';
import 'Entities/user_badge_entity.dart';
part 'app_database.g.dart';


@TypeConverters([DateTimeConverter])
@Database(version: 1, entities: [
  User,
  ModuleEntity,
  SectionEntity,
  ContentEntity,
  ContentDataEntity,
  ContentImageEntity,
  ContentVideoEntity,
  InteractiveQuestionEntity,
  InteractiveQuestionOptionEntity,
  IsometricGameImageEntity,
  KnobGameImageEntity,
  SpotImageEntity,
  SpotPositionEntity,
  TestEntity,
  QuestionEntity,
  OptionEntity,
  UserProgressEntity,
  UserXP,
  DragAndDropGameItemEntity,
  BookmarkEntity,
  BadgeEntity,
  UserBadgeEntity,
  NotificationEntity,
])
abstract class AppDatabase extends FloorDatabase {
  UserDao get userDao;
  ModuleDao get moduleDao;
  TestDao get testDao;
  QuestionDao get questionDao;
  OptionDao get optionDao;
  SectionDao get sectionDao;
  ContentDao get contentDao;
  ContentDataDao get contentDataDao;
  ContentImageDao get contentImageDao;
  ContentVideoDao get contentVideoDao;
  InteractiveQuestionDao get interactiveQuestionDao;
  InteractiveQuestionOptionDao get interactiveQuestionOptionDao;
  IsometricGameImageDao get isometricGameImageDao;
  KnobGameImageDao get knobGameImageDao;
  SpotImageDao get spotImageDao;
  SpotPositionDao get spotPositionDao;
  UserProgressDao get userProgressDao;
  UserXPDao get userXpDao;
  DragAndDropGameItemDao get dragAndDropGameItemDao;
  BookmarkDao get bookmarkDao;
  BadgeDao get badgeDao;
  UserBadgeDao get userBadgeDao;
  NotificationDao get notificationDao;

  static Future<AppDatabase> getInstance() async {
    return $FloorAppDatabase.databaseBuilder('app_database.db').build();
  }
}