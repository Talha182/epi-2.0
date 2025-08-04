import 'package:epi/floor/Daos/bookmark_dao.dart';
import 'package:epi/floor/Daos/dd_dao.dart';
import 'package:epi/floor/Daos/notification_dao.dart';
import 'package:epi/floor/Daos/user_progress_dao.dart';
import 'package:epi/floor/Daos/user_xp_dao.dart';
import 'package:epi/floor/Daos/badge_dao.dart';
import 'package:epi/floor/Daos/user_badge_dao.dart';
import 'package:epi/floor/Entities/badge_entitiy.dart';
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
    await _ensureDefaultUser();
    await _ensureBadges(); // Initialize badges
  }

  Future<void> _ensureDefaultUser() async {
    final users = await userDao.findAllUsers();
    if (users.isEmpty) {
      final defaultUser = User(
        name: 'Talha',
        age: 30,
        gender: 'Male',
        imagePath: 'assets/images/boy.png',
        phone: '123',
        cnic: '12',
        password: '123',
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

  Future<void> _ensureBadges() async {
    final badgeDao = _database.badgeDao;
    final badges = [
      BadgeEntity(
        id: 1,
        title: "Influencer",
        imagePath: "assets/images/influencer.png",
        heading: "You’re mastering quizzes, keep it going!",
        description: "Awarded for receiving a total of 50 upvotes on multiple forum posts.",
      ),
      BadgeEntity(
        id: 2,
        title: "Curious Bird",
        imagePath: "assets/images/curious_bird.png",
        heading: "Your curiosity is leading the way...",
        description: "Awarded for actively engaging with the app by reading 15 FAQs, clicking on Mithu 15 times for walkthroughs, and liking 10 comments.",
      ),
      BadgeEntity(
        id: 3,
        title: "High Achiever",
        imagePath: "assets/images/high_achiever.png",
        heading: "Wohoo! You’re on the finish line!",
        description: "Awarded for scoring 90% or higher on a quiz.",
      ),
      BadgeEntity(
        id: 4,
        title: "Rising Star",
        imagePath: "assets/images/rising_star.png",
        heading: "You’re mastering quizzes, keep it going!",
        description: "Awarded for showing improvement in a previously attempted quiz.",
      ),
      BadgeEntity(
        id: 5,
        title: "The Solver",
        imagePath: "assets/images/the_solver.png",
        heading: "Wohoo! You’re on the finish line!",
        description: "Awarded for completing a specific number of questions in assessments.",
      ),
      BadgeEntity(
        id: 6,
        title: "Grand Scholar",
        imagePath: "assets/images/grand_scholar.png",
        heading: "Wohoo! You’re on the finish line!",
        description: "Awarded for completing all learning modules in a module.",
      ),
    ];

    for (var badge in badges) {
      final existingBadge = await badgeDao.findBadgeById(badge.id);
      if (existingBadge == null) {
        await badgeDao.insertBadge(badge);
      }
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
  BadgeDao get badgeDao => _database.badgeDao;
  UserBadgeDao get userBadgeDao => _database.userBadgeDao;
  NotificationDao get notificationDao => _database.notificationDao;

  // Method to delete all tables (example)
  Future<void> deleteAllTables() async {
    // Example: Delete all users
    // await userDao.deleteAll();
    // Add delete methods for other DAOs if needed
  }
}