import 'package:epi/floor/Daos/bookmark_dao.dart';
import 'package:epi/floor/Daos/dd_dao.dart';
import 'package:epi/floor/Daos/user_progress_dao.dart';
import 'package:epi/floor/Daos/user_xp_dao.dart';
import 'Daos/content_dao.dart';
import 'Daos/interactive_video_dao.dart';
import 'Daos/isometric_game_dao.dart';
import 'Daos/section_dao.dart';
import 'Daos/spot_image_dao.dart';
import 'Daos/user_dao.dart';
import 'Daos/module_dao.dart';
import 'Daos/test_dao.dart';
import 'Entities/user_entity.dart';
import 'app_database.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();

  factory DatabaseService() => _instance;

  late AppDatabase _database;

  DatabaseService._internal();


  Future<void> init() async {
    _database = await AppDatabase.getInstance();
    await _ensureDefaultUser(); // Add this line
  }

  Future<void> _ensureDefaultUser() async {
    final users = await userDao.findAllUsers();
    if (users.isEmpty) {
      final defaultUser = User(
        name: 'Default User',
        age: 30,
        gender: 'Male',
        imagePath: '',
        phone: '12',
        cnic: '12',
        password: '12',
        province: 'Default Province',
        district: 'Default District',
        tehsil: 'Default Tehsil',
        unionCouncil: 'Default UC',
        epiCenter: 'Default EPI Center',
        education: 'Bachelor',
        serviceYears: 5,
      );
      await userDao.insertUser(defaultUser);
    }
  }
  // Accessors for DAOs
  UserDao get userDao => _database.userDao;
  ModuleDao get moduleDao => _database.moduleDao;
  TestDao get testDao => _database.testDao;
  QuestionDao get questionDao => _database.questionDao;
  OptionDao get optionDao => _database.optionDao;
  SectionDao get sectionDao => _database.sectionDao;
  ContentDao get contentDao => _database.contentDao;
  ContentDataDao get contentDataDao => _database.contentDataDao;
  ContentImageDao get contentImageDao => _database.contentImageDao;
  ContentVideoDao get contentVideoDao => _database.contentVideoDao;
  InteractiveQuestionDao get interactiveQuestionDao => _database.interactiveQuestionDao;
  InteractiveQuestionOptionDao get interactiveQuestionOptionDao => _database.interactiveQuestionOptionDao;
  IsometricGameImageDao get isometricGameImageDao => _database.isometricGameImageDao;
  KnobGameImageDao get knobGameImageDao => _database.knobGameImageDao;
  SpotImageDao get spotImageDao => _database.spotImageDao;
  SpotPositionDao get spotPositionDao => _database.spotPositionDao;
  UserProgressDao get userProgressDao => _database.userProgressDao;
  UserXPDao get userXpDao => _database.userXpDao;
  DragAndDropGameItemDao get dragAndDropGameItemDao => _database.dragAndDropGameItemDao;
  BookmarkDao get bookmarkDao => _database.bookmarkDao;

  // Method to delete all tables (example)
  Future<void> deleteAllTables() async {
    // Example: Delete all users
    // await userDao.deleteAll();

    // You can add similar deleteAll() methods for other DAOs
  }
}
