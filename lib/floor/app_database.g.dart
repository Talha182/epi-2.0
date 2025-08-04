// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// **************************************************************************
// FloorGenerator
// **************************************************************************

abstract class $AppDatabaseBuilderContract {
  /// Adds migrations to the builder.
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations);

  /// Adds a database [Callback] to the builder.
  $AppDatabaseBuilderContract addCallback(Callback callback);

  /// Creates the database and initializes it.
  Future<AppDatabase> build();
}

// ignore: avoid_classes_with_only_static_members
class $FloorAppDatabase {
  /// Creates a database builder for a persistent database.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract databaseBuilder(String name) =>
      _$AppDatabaseBuilder(name);

  /// Creates a database builder for an in memory database.
  /// Information stored in an in memory database disappears when the process is killed.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract inMemoryDatabaseBuilder() =>
      _$AppDatabaseBuilder(null);
}

class _$AppDatabaseBuilder implements $AppDatabaseBuilderContract {
  _$AppDatabaseBuilder(this.name);

  final String? name;

  final List<Migration> _migrations = [];

  Callback? _callback;

  @override
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations) {
    _migrations.addAll(migrations);
    return this;
  }

  @override
  $AppDatabaseBuilderContract addCallback(Callback callback) {
    _callback = callback;
    return this;
  }

  @override
  Future<AppDatabase> build() async {
    final path = name != null
        ? await sqfliteDatabaseFactory.getDatabasePath(name!)
        : ':memory:';
    final database = _$AppDatabase();
    database.database = await database.open(
      path,
      _migrations,
      _callback,
    );
    return database;
  }
}

class _$AppDatabase extends AppDatabase {
  _$AppDatabase([StreamController<String>? listener]) {
    changeListener = listener ?? StreamController<String>.broadcast();
  }

  UserDao? _userDaoInstance;

  ModuleDao? _moduleDaoInstance;

  TestDao? _testDaoInstance;

  QuestionDao? _questionDaoInstance;

  OptionDao? _optionDaoInstance;

  SectionDao? _sectionDaoInstance;

  ContentDao? _contentDaoInstance;

  ContentDataDao? _contentDataDaoInstance;

  ContentImageDao? _contentImageDaoInstance;

  ContentVideoDao? _contentVideoDaoInstance;

  InteractiveQuestionDao? _interactiveQuestionDaoInstance;

  InteractiveQuestionOptionDao? _interactiveQuestionOptionDaoInstance;

  IsometricGameImageDao? _isometricGameImageDaoInstance;

  KnobGameImageDao? _knobGameImageDaoInstance;

  SpotImageDao? _spotImageDaoInstance;

  SpotPositionDao? _spotPositionDaoInstance;

  UserProgressDao? _userProgressDaoInstance;

  UserXPDao? _userXpDaoInstance;

  DragAndDropGameItemDao? _dragAndDropGameItemDaoInstance;

  BookmarkDao? _bookmarkDaoInstance;

  BadgeDao? _badgeDaoInstance;

  UserBadgeDao? _userBadgeDaoInstance;

  NotificationDao? _notificationDaoInstance;

  Future<sqflite.Database> open(
    String path,
    List<Migration> migrations, [
    Callback? callback,
  ]) async {
    final databaseOptions = sqflite.OpenDatabaseOptions(
      version: 1,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
        await callback?.onConfigure?.call(database);
      },
      onOpen: (database) async {
        await callback?.onOpen?.call(database);
      },
      onUpgrade: (database, startVersion, endVersion) async {
        await MigrationAdapter.runMigrations(
            database, startVersion, endVersion, migrations);

        await callback?.onUpgrade?.call(database, startVersion, endVersion);
      },
      onCreate: (database, version) async {
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `users` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `name` TEXT NOT NULL, `age` INTEGER NOT NULL, `gender` TEXT NOT NULL, `imagePath` TEXT NOT NULL, `phone` TEXT NOT NULL, `cnic` TEXT NOT NULL, `password` TEXT NOT NULL, `province` TEXT NOT NULL, `district` TEXT NOT NULL, `tehsil` TEXT NOT NULL, `unionCouncil` TEXT NOT NULL, `epiCenter` TEXT NOT NULL, `education` TEXT NOT NULL, `serviceYears` INTEGER NOT NULL)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `modules` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `title` TEXT, `description` TEXT, `image` TEXT, `progress` REAL, `videoUrl` TEXT, `assessments` INTEGER, `preTestId` INTEGER, `postTestId` INTEGER)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `sections` (`id` INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, `moduleId` INTEGER NOT NULL, `title` TEXT NOT NULL, FOREIGN KEY (`moduleId`) REFERENCES `modules` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `contents` (`id` INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, `sectionId` INTEGER NOT NULL, `title` TEXT NOT NULL, `description` TEXT NOT NULL, `progress` REAL NOT NULL, `type` TEXT NOT NULL, `isCompleted` INTEGER NOT NULL, FOREIGN KEY (`sectionId`) REFERENCES `sections` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `content_data` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `contentId` INTEGER NOT NULL, FOREIGN KEY (`contentId`) REFERENCES `contents` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `content_images` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `contentId` INTEGER NOT NULL, `imageUrl` TEXT NOT NULL, FOREIGN KEY (`contentId`) REFERENCES `contents` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `content_videos` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `contentId` INTEGER NOT NULL, `videoUrl` TEXT NOT NULL, FOREIGN KEY (`contentId`) REFERENCES `contents` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `interactive_questions` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `contentId` INTEGER NOT NULL, `timestamp` INTEGER NOT NULL, `question` TEXT NOT NULL, `correctAnswerIndex` INTEGER NOT NULL, FOREIGN KEY (`contentId`) REFERENCES `contents` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `interactive_question_options` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `questionId` INTEGER NOT NULL, `optionText` TEXT NOT NULL, FOREIGN KEY (`questionId`) REFERENCES `interactive_questions` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `isometric_game_images` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `contentId` INTEGER NOT NULL, `imageUrl` TEXT NOT NULL, `correctX` INTEGER NOT NULL, `correctY` INTEGER NOT NULL, `title` TEXT NOT NULL, `isPrePlaced` INTEGER NOT NULL, FOREIGN KEY (`contentId`) REFERENCES `contents` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `knob_game_images` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `contentId` INTEGER NOT NULL, `imageUrl` TEXT NOT NULL, `hotImageUrl` TEXT NOT NULL, `coldImageUrl` TEXT NOT NULL, `isHeatSensitive` INTEGER NOT NULL, `vaccineName` TEXT NOT NULL, FOREIGN KEY (`contentId`) REFERENCES `contents` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `spot_images` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `contentId` INTEGER NOT NULL, `imageUrl` TEXT NOT NULL, FOREIGN KEY (`contentId`) REFERENCES `contents` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `spot_positions` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `spotImageId` INTEGER NOT NULL, `x` REAL NOT NULL, `y` REAL NOT NULL, `title` TEXT NOT NULL, `description` TEXT NOT NULL, FOREIGN KEY (`spotImageId`) REFERENCES `spot_images` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `tests` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `title` TEXT, `description` TEXT, `moduleId` INTEGER, FOREIGN KEY (`moduleId`) REFERENCES `modules` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `questions` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `testId` INTEGER, `question` TEXT, `correctAnswer` INTEGER, FOREIGN KEY (`testId`) REFERENCES `tests` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `options` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `questionId` INTEGER, `text` TEXT, `feedback` TEXT, FOREIGN KEY (`questionId`) REFERENCES `questions` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `user_progress` (`userId` INTEGER NOT NULL, `moduleId` INTEGER NOT NULL, `itemId` INTEGER NOT NULL, `type` TEXT NOT NULL, `progress` REAL NOT NULL, `isCompleted` INTEGER NOT NULL, FOREIGN KEY (`userId`) REFERENCES `users` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE, FOREIGN KEY (`moduleId`) REFERENCES `modules` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE, PRIMARY KEY (`userId`, `moduleId`, `itemId`, `type`))');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `user_xp` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `userId` INTEGER NOT NULL, `xpEarned` INTEGER NOT NULL, `totalQuestions` INTEGER NOT NULL, `correctQuestions` INTEGER NOT NULL, `moduleId` INTEGER NOT NULL, `moduleTitle` TEXT NOT NULL, `testType` TEXT NOT NULL, `testId` INTEGER NOT NULL)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `drag_and_drop_game_items` (`id` INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, `contentId` INTEGER NOT NULL, `imageUrl` TEXT NOT NULL, `title` TEXT NOT NULL, `correctTileIndex` INTEGER NOT NULL, FOREIGN KEY (`contentId`) REFERENCES `contents` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `bookmarks` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `moduleId` INTEGER NOT NULL, `contentId` INTEGER NOT NULL, `moduleNumber` TEXT NOT NULL, `type` TEXT NOT NULL, `title` TEXT NOT NULL, `dataJson` TEXT NOT NULL)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `badges` (`id` INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, `title` TEXT NOT NULL, `imagePath` TEXT NOT NULL, `heading` TEXT NOT NULL, `description` TEXT NOT NULL)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `user_badges` (`userId` INTEGER NOT NULL, `badgeId` INTEGER NOT NULL, FOREIGN KEY (`userId`) REFERENCES `users` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE, FOREIGN KEY (`badgeId`) REFERENCES `badges` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE, PRIMARY KEY (`userId`, `badgeId`))');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `notifications` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `userId` INTEGER NOT NULL, `title` TEXT NOT NULL, `message` TEXT NOT NULL, `type` TEXT NOT NULL, `action` TEXT, `actionId` INTEGER, `createdAt` INTEGER NOT NULL, FOREIGN KEY (`userId`) REFERENCES `users` (`id`) ON UPDATE NO ACTION ON DELETE CASCADE)');
        await database.execute(
            'CREATE UNIQUE INDEX `index_bookmarks_moduleId_contentId` ON `bookmarks` (`moduleId`, `contentId`)');

        await callback?.onCreate?.call(database, version);
      },
    );
    return sqfliteDatabaseFactory.openDatabase(path, options: databaseOptions);
  }

  @override
  UserDao get userDao {
    return _userDaoInstance ??= _$UserDao(database, changeListener);
  }

  @override
  ModuleDao get moduleDao {
    return _moduleDaoInstance ??= _$ModuleDao(database, changeListener);
  }

  @override
  TestDao get testDao {
    return _testDaoInstance ??= _$TestDao(database, changeListener);
  }

  @override
  QuestionDao get questionDao {
    return _questionDaoInstance ??= _$QuestionDao(database, changeListener);
  }

  @override
  OptionDao get optionDao {
    return _optionDaoInstance ??= _$OptionDao(database, changeListener);
  }

  @override
  SectionDao get sectionDao {
    return _sectionDaoInstance ??= _$SectionDao(database, changeListener);
  }

  @override
  ContentDao get contentDao {
    return _contentDaoInstance ??= _$ContentDao(database, changeListener);
  }

  @override
  ContentDataDao get contentDataDao {
    return _contentDataDaoInstance ??=
        _$ContentDataDao(database, changeListener);
  }

  @override
  ContentImageDao get contentImageDao {
    return _contentImageDaoInstance ??=
        _$ContentImageDao(database, changeListener);
  }

  @override
  ContentVideoDao get contentVideoDao {
    return _contentVideoDaoInstance ??=
        _$ContentVideoDao(database, changeListener);
  }

  @override
  InteractiveQuestionDao get interactiveQuestionDao {
    return _interactiveQuestionDaoInstance ??=
        _$InteractiveQuestionDao(database, changeListener);
  }

  @override
  InteractiveQuestionOptionDao get interactiveQuestionOptionDao {
    return _interactiveQuestionOptionDaoInstance ??=
        _$InteractiveQuestionOptionDao(database, changeListener);
  }

  @override
  IsometricGameImageDao get isometricGameImageDao {
    return _isometricGameImageDaoInstance ??=
        _$IsometricGameImageDao(database, changeListener);
  }

  @override
  KnobGameImageDao get knobGameImageDao {
    return _knobGameImageDaoInstance ??=
        _$KnobGameImageDao(database, changeListener);
  }

  @override
  SpotImageDao get spotImageDao {
    return _spotImageDaoInstance ??= _$SpotImageDao(database, changeListener);
  }

  @override
  SpotPositionDao get spotPositionDao {
    return _spotPositionDaoInstance ??=
        _$SpotPositionDao(database, changeListener);
  }

  @override
  UserProgressDao get userProgressDao {
    return _userProgressDaoInstance ??=
        _$UserProgressDao(database, changeListener);
  }

  @override
  UserXPDao get userXpDao {
    return _userXpDaoInstance ??= _$UserXPDao(database, changeListener);
  }

  @override
  DragAndDropGameItemDao get dragAndDropGameItemDao {
    return _dragAndDropGameItemDaoInstance ??=
        _$DragAndDropGameItemDao(database, changeListener);
  }

  @override
  BookmarkDao get bookmarkDao {
    return _bookmarkDaoInstance ??= _$BookmarkDao(database, changeListener);
  }

  @override
  BadgeDao get badgeDao {
    return _badgeDaoInstance ??= _$BadgeDao(database, changeListener);
  }

  @override
  UserBadgeDao get userBadgeDao {
    return _userBadgeDaoInstance ??= _$UserBadgeDao(database, changeListener);
  }

  @override
  NotificationDao get notificationDao {
    return _notificationDaoInstance ??=
        _$NotificationDao(database, changeListener);
  }
}

class _$UserDao extends UserDao {
  _$UserDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _userInsertionAdapter = InsertionAdapter(
            database,
            'users',
            (User item) => <String, Object?>{
                  'id': item.id,
                  'name': item.name,
                  'age': item.age,
                  'gender': item.gender,
                  'imagePath': item.imagePath,
                  'phone': item.phone,
                  'cnic': item.cnic,
                  'password': item.password,
                  'province': item.province,
                  'district': item.district,
                  'tehsil': item.tehsil,
                  'unionCouncil': item.unionCouncil,
                  'epiCenter': item.epiCenter,
                  'education': item.education,
                  'serviceYears': item.serviceYears
                }),
        _userUpdateAdapter = UpdateAdapter(
            database,
            'users',
            ['id'],
            (User item) => <String, Object?>{
                  'id': item.id,
                  'name': item.name,
                  'age': item.age,
                  'gender': item.gender,
                  'imagePath': item.imagePath,
                  'phone': item.phone,
                  'cnic': item.cnic,
                  'password': item.password,
                  'province': item.province,
                  'district': item.district,
                  'tehsil': item.tehsil,
                  'unionCouncil': item.unionCouncil,
                  'epiCenter': item.epiCenter,
                  'education': item.education,
                  'serviceYears': item.serviceYears
                }),
        _userDeletionAdapter = DeletionAdapter(
            database,
            'users',
            ['id'],
            (User item) => <String, Object?>{
                  'id': item.id,
                  'name': item.name,
                  'age': item.age,
                  'gender': item.gender,
                  'imagePath': item.imagePath,
                  'phone': item.phone,
                  'cnic': item.cnic,
                  'password': item.password,
                  'province': item.province,
                  'district': item.district,
                  'tehsil': item.tehsil,
                  'unionCouncil': item.unionCouncil,
                  'epiCenter': item.epiCenter,
                  'education': item.education,
                  'serviceYears': item.serviceYears
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<User> _userInsertionAdapter;

  final UpdateAdapter<User> _userUpdateAdapter;

  final DeletionAdapter<User> _userDeletionAdapter;

  @override
  Future<List<User>> findAllUsers() async {
    return _queryAdapter.queryList('SELECT * FROM users',
        mapper: (Map<String, Object?> row) => User(
            id: row['id'] as int?,
            name: row['name'] as String,
            age: row['age'] as int,
            gender: row['gender'] as String,
            imagePath: row['imagePath'] as String,
            phone: row['phone'] as String,
            cnic: row['cnic'] as String,
            password: row['password'] as String,
            province: row['province'] as String,
            district: row['district'] as String,
            tehsil: row['tehsil'] as String,
            unionCouncil: row['unionCouncil'] as String,
            epiCenter: row['epiCenter'] as String,
            serviceYears: row['serviceYears'] as int,
            education: row['education'] as String));
  }

  @override
  Future<User?> findUserById(int id) async {
    return _queryAdapter.query('SELECT * FROM users WHERE id = ?1',
        mapper: (Map<String, Object?> row) => User(
            id: row['id'] as int?,
            name: row['name'] as String,
            age: row['age'] as int,
            gender: row['gender'] as String,
            imagePath: row['imagePath'] as String,
            phone: row['phone'] as String,
            cnic: row['cnic'] as String,
            password: row['password'] as String,
            province: row['province'] as String,
            district: row['district'] as String,
            tehsil: row['tehsil'] as String,
            unionCouncil: row['unionCouncil'] as String,
            epiCenter: row['epiCenter'] as String,
            serviceYears: row['serviceYears'] as int,
            education: row['education'] as String),
        arguments: [id]);
  }

  @override
  Future<User?> findUserByEmail(String email) async {
    return _queryAdapter.query('SELECT * FROM users WHERE email = ?1 LIMIT 1',
        mapper: (Map<String, Object?> row) => User(
            id: row['id'] as int?,
            name: row['name'] as String,
            age: row['age'] as int,
            gender: row['gender'] as String,
            imagePath: row['imagePath'] as String,
            phone: row['phone'] as String,
            cnic: row['cnic'] as String,
            password: row['password'] as String,
            province: row['province'] as String,
            district: row['district'] as String,
            tehsil: row['tehsil'] as String,
            unionCouncil: row['unionCouncil'] as String,
            epiCenter: row['epiCenter'] as String,
            serviceYears: row['serviceYears'] as int,
            education: row['education'] as String),
        arguments: [email]);
  }

  @override
  Future<User?> findUserByPhone(String phone) async {
    return _queryAdapter.query('SELECT * FROM users WHERE phone = ?1 LIMIT 1',
        mapper: (Map<String, Object?> row) => User(
            id: row['id'] as int?,
            name: row['name'] as String,
            age: row['age'] as int,
            gender: row['gender'] as String,
            imagePath: row['imagePath'] as String,
            phone: row['phone'] as String,
            cnic: row['cnic'] as String,
            password: row['password'] as String,
            province: row['province'] as String,
            district: row['district'] as String,
            tehsil: row['tehsil'] as String,
            unionCouncil: row['unionCouncil'] as String,
            epiCenter: row['epiCenter'] as String,
            serviceYears: row['serviceYears'] as int,
            education: row['education'] as String),
        arguments: [phone]);
  }

  @override
  Future<void> deleteAllUsers() async {
    await _queryAdapter.queryNoReturn('DELETE FROM users');
  }

  @override
  Future<void> insertUser(User user) async {
    await _userInsertionAdapter.insert(user, OnConflictStrategy.abort);
  }

  @override
  Future<void> insertUsers(List<User> users) async {
    await _userInsertionAdapter.insertList(users, OnConflictStrategy.abort);
  }

  @override
  Future<void> updateUser(User user) async {
    await _userUpdateAdapter.update(user, OnConflictStrategy.abort);
  }

  @override
  Future<void> deleteUser(User user) async {
    await _userDeletionAdapter.delete(user);
  }
}

class _$ModuleDao extends ModuleDao {
  _$ModuleDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _moduleEntityInsertionAdapter = InsertionAdapter(
            database,
            'modules',
            (ModuleEntity item) => <String, Object?>{
                  'id': item.id,
                  'title': item.title,
                  'description': item.description,
                  'image': item.image,
                  'progress': item.progress,
                  'videoUrl': item.videoUrl,
                  'assessments': item.assessments,
                  'preTestId': item.preTestId,
                  'postTestId': item.postTestId
                }),
        _moduleEntityUpdateAdapter = UpdateAdapter(
            database,
            'modules',
            ['id'],
            (ModuleEntity item) => <String, Object?>{
                  'id': item.id,
                  'title': item.title,
                  'description': item.description,
                  'image': item.image,
                  'progress': item.progress,
                  'videoUrl': item.videoUrl,
                  'assessments': item.assessments,
                  'preTestId': item.preTestId,
                  'postTestId': item.postTestId
                }),
        _moduleEntityDeletionAdapter = DeletionAdapter(
            database,
            'modules',
            ['id'],
            (ModuleEntity item) => <String, Object?>{
                  'id': item.id,
                  'title': item.title,
                  'description': item.description,
                  'image': item.image,
                  'progress': item.progress,
                  'videoUrl': item.videoUrl,
                  'assessments': item.assessments,
                  'preTestId': item.preTestId,
                  'postTestId': item.postTestId
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<ModuleEntity> _moduleEntityInsertionAdapter;

  final UpdateAdapter<ModuleEntity> _moduleEntityUpdateAdapter;

  final DeletionAdapter<ModuleEntity> _moduleEntityDeletionAdapter;

  @override
  Future<List<ModuleEntity>> getAllModules() async {
    return _queryAdapter.queryList('SELECT * FROM modules',
        mapper: (Map<String, Object?> row) => ModuleEntity(
            id: row['id'] as int?,
            title: row['title'] as String?,
            description: row['description'] as String?,
            progress: row['progress'] as double?,
            image: row['image'] as String?,
            videoUrl: row['videoUrl'] as String?,
            assessments: row['assessments'] as int?,
            preTestId: row['preTestId'] as int?,
            postTestId: row['postTestId'] as int?));
  }

  @override
  Future<ModuleEntity?> getModuleById(int id) async {
    return _queryAdapter.query('SELECT * FROM modules WHERE id = ?1',
        mapper: (Map<String, Object?> row) => ModuleEntity(
            id: row['id'] as int?,
            title: row['title'] as String?,
            description: row['description'] as String?,
            progress: row['progress'] as double?,
            image: row['image'] as String?,
            videoUrl: row['videoUrl'] as String?,
            assessments: row['assessments'] as int?,
            preTestId: row['preTestId'] as int?,
            postTestId: row['postTestId'] as int?),
        arguments: [id]);
  }

  @override
  Future<List<ModuleEntity>> getModulesByPreTestId(int preTestId) async {
    return _queryAdapter.queryList('SELECT * FROM modules WHERE preTestId = ?1',
        mapper: (Map<String, Object?> row) => ModuleEntity(
            id: row['id'] as int?,
            title: row['title'] as String?,
            description: row['description'] as String?,
            progress: row['progress'] as double?,
            image: row['image'] as String?,
            videoUrl: row['videoUrl'] as String?,
            assessments: row['assessments'] as int?,
            preTestId: row['preTestId'] as int?,
            postTestId: row['postTestId'] as int?),
        arguments: [preTestId]);
  }

  @override
  Future<List<ModuleEntity>> getModulesByPostTestId(int postTestId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM modules WHERE postTestId = ?1',
        mapper: (Map<String, Object?> row) => ModuleEntity(
            id: row['id'] as int?,
            title: row['title'] as String?,
            description: row['description'] as String?,
            progress: row['progress'] as double?,
            image: row['image'] as String?,
            videoUrl: row['videoUrl'] as String?,
            assessments: row['assessments'] as int?,
            preTestId: row['preTestId'] as int?,
            postTestId: row['postTestId'] as int?),
        arguments: [postTestId]);
  }

  @override
  Future<int> insertModule(ModuleEntity module) {
    return _moduleEntityInsertionAdapter.insertAndReturnId(
        module, OnConflictStrategy.replace);
  }

  @override
  Future<List<int>> insertModules(List<ModuleEntity> modules) {
    return _moduleEntityInsertionAdapter.insertListAndReturnIds(
        modules, OnConflictStrategy.replace);
  }

  @override
  Future<void> updateModule(ModuleEntity module) async {
    await _moduleEntityUpdateAdapter.update(module, OnConflictStrategy.replace);
  }

  @override
  Future<void> deleteModule(ModuleEntity module) async {
    await _moduleEntityDeletionAdapter.delete(module);
  }
}

class _$TestDao extends TestDao {
  _$TestDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _testEntityInsertionAdapter = InsertionAdapter(
            database,
            'tests',
            (TestEntity item) => <String, Object?>{
                  'id': item.id,
                  'title': item.title,
                  'description': item.description,
                  'moduleId': item.moduleId
                }),
        _testEntityUpdateAdapter = UpdateAdapter(
            database,
            'tests',
            ['id'],
            (TestEntity item) => <String, Object?>{
                  'id': item.id,
                  'title': item.title,
                  'description': item.description,
                  'moduleId': item.moduleId
                }),
        _testEntityDeletionAdapter = DeletionAdapter(
            database,
            'tests',
            ['id'],
            (TestEntity item) => <String, Object?>{
                  'id': item.id,
                  'title': item.title,
                  'description': item.description,
                  'moduleId': item.moduleId
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<TestEntity> _testEntityInsertionAdapter;

  final UpdateAdapter<TestEntity> _testEntityUpdateAdapter;

  final DeletionAdapter<TestEntity> _testEntityDeletionAdapter;

  @override
  Future<TestEntity?> getTestById(int id) async {
    return _queryAdapter.query('SELECT * FROM tests WHERE id = ?1',
        mapper: (Map<String, Object?> row) => TestEntity(
            id: row['id'] as int?,
            title: row['title'] as String?,
            description: row['description'] as String?,
            moduleId: row['moduleId'] as int?),
        arguments: [id]);
  }

  @override
  Future<List<TestEntity>> getTestsByModuleId(int moduleId) async {
    return _queryAdapter.queryList('SELECT * FROM tests WHERE moduleId = ?1',
        mapper: (Map<String, Object?> row) => TestEntity(
            id: row['id'] as int?,
            title: row['title'] as String?,
            description: row['description'] as String?,
            moduleId: row['moduleId'] as int?),
        arguments: [moduleId]);
  }

  @override
  Future<int> insertTest(TestEntity test) {
    return _testEntityInsertionAdapter.insertAndReturnId(
        test, OnConflictStrategy.replace);
  }

  @override
  Future<List<int>> insertTests(List<TestEntity> tests) {
    return _testEntityInsertionAdapter.insertListAndReturnIds(
        tests, OnConflictStrategy.replace);
  }

  @override
  Future<void> updateTest(TestEntity test) async {
    await _testEntityUpdateAdapter.update(test, OnConflictStrategy.replace);
  }

  @override
  Future<void> deleteTest(TestEntity test) async {
    await _testEntityDeletionAdapter.delete(test);
  }
}

class _$QuestionDao extends QuestionDao {
  _$QuestionDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _questionEntityInsertionAdapter = InsertionAdapter(
            database,
            'questions',
            (QuestionEntity item) => <String, Object?>{
                  'id': item.id,
                  'testId': item.testId,
                  'question': item.question,
                  'correctAnswer': item.correctAnswer
                }),
        _questionEntityUpdateAdapter = UpdateAdapter(
            database,
            'questions',
            ['id'],
            (QuestionEntity item) => <String, Object?>{
                  'id': item.id,
                  'testId': item.testId,
                  'question': item.question,
                  'correctAnswer': item.correctAnswer
                }),
        _questionEntityDeletionAdapter = DeletionAdapter(
            database,
            'questions',
            ['id'],
            (QuestionEntity item) => <String, Object?>{
                  'id': item.id,
                  'testId': item.testId,
                  'question': item.question,
                  'correctAnswer': item.correctAnswer
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<QuestionEntity> _questionEntityInsertionAdapter;

  final UpdateAdapter<QuestionEntity> _questionEntityUpdateAdapter;

  final DeletionAdapter<QuestionEntity> _questionEntityDeletionAdapter;

  @override
  Future<List<QuestionEntity>> getQuestionsByTestId(int testId) async {
    return _queryAdapter.queryList('SELECT * FROM questions WHERE testId = ?1',
        mapper: (Map<String, Object?> row) => QuestionEntity(
            id: row['id'] as int?,
            testId: row['testId'] as int?,
            question: row['question'] as String?,
            correctAnswer: row['correctAnswer'] as int?),
        arguments: [testId]);
  }

  @override
  Future<int> insertQuestion(QuestionEntity question) {
    return _questionEntityInsertionAdapter.insertAndReturnId(
        question, OnConflictStrategy.replace);
  }

  @override
  Future<List<int>> insertQuestions(List<QuestionEntity> questions) {
    return _questionEntityInsertionAdapter.insertListAndReturnIds(
        questions, OnConflictStrategy.replace);
  }

  @override
  Future<void> updateQuestion(QuestionEntity question) async {
    await _questionEntityUpdateAdapter.update(
        question, OnConflictStrategy.replace);
  }

  @override
  Future<void> deleteQuestion(QuestionEntity question) async {
    await _questionEntityDeletionAdapter.delete(question);
  }
}

class _$OptionDao extends OptionDao {
  _$OptionDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _optionEntityInsertionAdapter = InsertionAdapter(
            database,
            'options',
            (OptionEntity item) => <String, Object?>{
                  'id': item.id,
                  'questionId': item.questionId,
                  'text': item.text,
                  'feedback': item.feedback
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<OptionEntity> _optionEntityInsertionAdapter;

  @override
  Future<List<OptionEntity>> getOptionsByQuestionId(int questionId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM options WHERE questionId = ?1',
        mapper: (Map<String, Object?> row) => OptionEntity(
            id: row['id'] as int?,
            questionId: row['questionId'] as int?,
            text: row['text'] as String?,
            feedback: row['feedback'] as String?),
        arguments: [questionId]);
  }

  @override
  Future<void> insertOption(OptionEntity option) async {
    await _optionEntityInsertionAdapter.insert(
        option, OnConflictStrategy.replace);
  }

  @override
  Future<List<int>> insertOptions(List<OptionEntity> options) {
    return _optionEntityInsertionAdapter.insertListAndReturnIds(
        options, OnConflictStrategy.replace);
  }
}

class _$SectionDao extends SectionDao {
  _$SectionDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _sectionEntityInsertionAdapter = InsertionAdapter(
            database,
            'sections',
            (SectionEntity item) => <String, Object?>{
                  'id': item.id,
                  'moduleId': item.moduleId,
                  'title': item.title
                }),
        _sectionEntityUpdateAdapter = UpdateAdapter(
            database,
            'sections',
            ['id'],
            (SectionEntity item) => <String, Object?>{
                  'id': item.id,
                  'moduleId': item.moduleId,
                  'title': item.title
                }),
        _sectionEntityDeletionAdapter = DeletionAdapter(
            database,
            'sections',
            ['id'],
            (SectionEntity item) => <String, Object?>{
                  'id': item.id,
                  'moduleId': item.moduleId,
                  'title': item.title
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<SectionEntity> _sectionEntityInsertionAdapter;

  final UpdateAdapter<SectionEntity> _sectionEntityUpdateAdapter;

  final DeletionAdapter<SectionEntity> _sectionEntityDeletionAdapter;

  @override
  Future<SectionEntity?> getSectionById(int sectionId) async {
    return _queryAdapter.query('SELECT * FROM sections WHERE id = ?1',
        mapper: (Map<String, Object?> row) => SectionEntity(
            id: row['id'] as int,
            moduleId: row['moduleId'] as int,
            title: row['title'] as String),
        arguments: [sectionId]);
  }

  @override
  Future<SectionEntity?> getSectionByContentId(int contentId) async {
    return _queryAdapter.query(
        'SELECT * FROM sections WHERE id = (SELECT sectionId FROM contents WHERE id = ?1)',
        mapper: (Map<String, Object?> row) => SectionEntity(id: row['id'] as int, moduleId: row['moduleId'] as int, title: row['title'] as String),
        arguments: [contentId]);
  }

  @override
  Future<List<SectionEntity>> getSectionsByModuleId(int moduleId) async {
    return _queryAdapter.queryList('SELECT * FROM sections WHERE moduleId = ?1',
        mapper: (Map<String, Object?> row) => SectionEntity(
            id: row['id'] as int,
            moduleId: row['moduleId'] as int,
            title: row['title'] as String),
        arguments: [moduleId]);
  }

  @override
  Future<int> insertSection(SectionEntity section) {
    return _sectionEntityInsertionAdapter.insertAndReturnId(
        section, OnConflictStrategy.replace);
  }

  @override
  Future<List<int>> insertSections(List<SectionEntity> sections) {
    return _sectionEntityInsertionAdapter.insertListAndReturnIds(
        sections, OnConflictStrategy.replace);
  }

  @override
  Future<void> updateSection(SectionEntity section) async {
    await _sectionEntityUpdateAdapter.update(
        section, OnConflictStrategy.replace);
  }

  @override
  Future<void> deleteSection(SectionEntity section) async {
    await _sectionEntityDeletionAdapter.delete(section);
  }
}

class _$ContentDao extends ContentDao {
  _$ContentDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _contentEntityInsertionAdapter = InsertionAdapter(
            database,
            'contents',
            (ContentEntity item) => <String, Object?>{
                  'id': item.id,
                  'sectionId': item.sectionId,
                  'title': item.title,
                  'description': item.description,
                  'progress': item.progress,
                  'type': item.type,
                  'isCompleted': item.isCompleted ? 1 : 0
                }),
        _contentEntityUpdateAdapter = UpdateAdapter(
            database,
            'contents',
            ['id'],
            (ContentEntity item) => <String, Object?>{
                  'id': item.id,
                  'sectionId': item.sectionId,
                  'title': item.title,
                  'description': item.description,
                  'progress': item.progress,
                  'type': item.type,
                  'isCompleted': item.isCompleted ? 1 : 0
                }),
        _contentEntityDeletionAdapter = DeletionAdapter(
            database,
            'contents',
            ['id'],
            (ContentEntity item) => <String, Object?>{
                  'id': item.id,
                  'sectionId': item.sectionId,
                  'title': item.title,
                  'description': item.description,
                  'progress': item.progress,
                  'type': item.type,
                  'isCompleted': item.isCompleted ? 1 : 0
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<ContentEntity> _contentEntityInsertionAdapter;

  final UpdateAdapter<ContentEntity> _contentEntityUpdateAdapter;

  final DeletionAdapter<ContentEntity> _contentEntityDeletionAdapter;

  @override
  Future<ContentEntity?> getContentById(int contentId) async {
    return _queryAdapter.query('SELECT * FROM contents WHERE id = ?1',
        mapper: (Map<String, Object?> row) => ContentEntity(
            id: row['id'] as int,
            sectionId: row['sectionId'] as int,
            title: row['title'] as String,
            description: row['description'] as String,
            type: row['type'] as String,
            progress: row['progress'] as double,
            isCompleted: (row['isCompleted'] as int) != 0),
        arguments: [contentId]);
  }

  @override
  Future<List<ContentEntity>> getContentsByModuleId(int moduleId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM contents WHERE sectionId IN (SELECT id FROM sections WHERE moduleId = ?1)',
        mapper: (Map<String, Object?> row) => ContentEntity(id: row['id'] as int, sectionId: row['sectionId'] as int, title: row['title'] as String, description: row['description'] as String, type: row['type'] as String, progress: row['progress'] as double, isCompleted: (row['isCompleted'] as int) != 0),
        arguments: [moduleId]);
  }

  @override
  Future<List<ContentEntity>> getContentsBySectionId(int sectionId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM contents WHERE sectionId = ?1',
        mapper: (Map<String, Object?> row) => ContentEntity(
            id: row['id'] as int,
            sectionId: row['sectionId'] as int,
            title: row['title'] as String,
            description: row['description'] as String,
            type: row['type'] as String,
            progress: row['progress'] as double,
            isCompleted: (row['isCompleted'] as int) != 0),
        arguments: [sectionId]);
  }

  @override
  Future<int?> getModuleIdByContentId(int contentId) async {
    return _queryAdapter.query(
        'SELECT modules.id FROM modules   INNER JOIN sections ON sections.moduleId = modules.id   INNER JOIN contents ON contents.sectionId = sections.id   WHERE contents.id = ?1   LIMIT 1',
        mapper: (Map<String, Object?> row) => row.values.first as int,
        arguments: [contentId]);
  }

  @override
  Future<List<ContentEntity>> searchContents(String query) async {
    return _queryAdapter.queryList(
        'SELECT * from contents WHERE title LIKE ?1 OR description LIKE ?1',
        mapper: (Map<String, Object?> row) => ContentEntity(
            id: row['id'] as int,
            sectionId: row['sectionId'] as int,
            title: row['title'] as String,
            description: row['description'] as String,
            type: row['type'] as String,
            progress: row['progress'] as double,
            isCompleted: (row['isCompleted'] as int) != 0),
        arguments: [query]);
  }

  @override
  Future<int> insertContent(ContentEntity content) {
    return _contentEntityInsertionAdapter.insertAndReturnId(
        content, OnConflictStrategy.replace);
  }

  @override
  Future<List<int>> insertContents(List<ContentEntity> contents) {
    return _contentEntityInsertionAdapter.insertListAndReturnIds(
        contents, OnConflictStrategy.replace);
  }

  @override
  Future<void> updateContent(ContentEntity content) async {
    await _contentEntityUpdateAdapter.update(
        content, OnConflictStrategy.replace);
  }

  @override
  Future<void> deleteContent(ContentEntity content) async {
    await _contentEntityDeletionAdapter.delete(content);
  }
}

class _$ContentDataDao extends ContentDataDao {
  _$ContentDataDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _contentDataEntityInsertionAdapter = InsertionAdapter(
            database,
            'content_data',
            (ContentDataEntity item) =>
                <String, Object?>{'id': item.id, 'contentId': item.contentId});

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<ContentDataEntity> _contentDataEntityInsertionAdapter;

  @override
  Future<ContentDataEntity?> getContentDataByContentId(int contentId) async {
    return _queryAdapter.query(
        'SELECT * FROM content_data WHERE contentId = ?1',
        mapper: (Map<String, Object?> row) => ContentDataEntity(
            id: row['id'] as int?, contentId: row['contentId'] as int),
        arguments: [contentId]);
  }

  @override
  Future<int> insertContentData(ContentDataEntity contentData) {
    return _contentDataEntityInsertionAdapter.insertAndReturnId(
        contentData, OnConflictStrategy.replace);
  }
}

class _$ContentImageDao extends ContentImageDao {
  _$ContentImageDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _contentImageEntityInsertionAdapter = InsertionAdapter(
            database,
            'content_images',
            (ContentImageEntity item) => <String, Object?>{
                  'id': item.id,
                  'contentId': item.contentId,
                  'imageUrl': item.imageUrl
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<ContentImageEntity>
      _contentImageEntityInsertionAdapter;

  @override
  Future<List<ContentImageEntity>> getImagesByContentId(int contentId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM content_images WHERE contentId = ?1',
        mapper: (Map<String, Object?> row) => ContentImageEntity(
            id: row['id'] as int?,
            contentId: row['contentId'] as int,
            imageUrl: row['imageUrl'] as String),
        arguments: [contentId]);
  }

  @override
  Future<void> insertImage(ContentImageEntity image) async {
    await _contentImageEntityInsertionAdapter.insert(
        image, OnConflictStrategy.replace);
  }

  @override
  Future<void> insertImages(List<ContentImageEntity> images) async {
    await _contentImageEntityInsertionAdapter.insertList(
        images, OnConflictStrategy.replace);
  }
}

class _$ContentVideoDao extends ContentVideoDao {
  _$ContentVideoDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _contentVideoEntityInsertionAdapter = InsertionAdapter(
            database,
            'content_videos',
            (ContentVideoEntity item) => <String, Object?>{
                  'id': item.id,
                  'contentId': item.contentId,
                  'videoUrl': item.videoUrl
                }),
        _contentVideoEntityUpdateAdapter = UpdateAdapter(
            database,
            'content_videos',
            ['id'],
            (ContentVideoEntity item) => <String, Object?>{
                  'id': item.id,
                  'contentId': item.contentId,
                  'videoUrl': item.videoUrl
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<ContentVideoEntity>
      _contentVideoEntityInsertionAdapter;

  final UpdateAdapter<ContentVideoEntity> _contentVideoEntityUpdateAdapter;

  @override
  Future<List<ContentVideoEntity>> getVideosByContentId(int contentId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM content_videos WHERE contentId = ?1',
        mapper: (Map<String, Object?> row) => ContentVideoEntity(
            id: row['id'] as int?,
            contentId: row['contentId'] as int,
            videoUrl: row['videoUrl'] as String),
        arguments: [contentId]);
  }

  @override
  Future<ContentVideoEntity?> getVideoByContentId(int contentId) async {
    return _queryAdapter.query(
        'SELECT * FROM content_videos WHERE contentId = ?1 LIMIT 1',
        mapper: (Map<String, Object?> row) => ContentVideoEntity(
            id: row['id'] as int?,
            contentId: row['contentId'] as int,
            videoUrl: row['videoUrl'] as String),
        arguments: [contentId]);
  }

  @override
  Future<void> insertVideo(ContentVideoEntity video) async {
    await _contentVideoEntityInsertionAdapter.insert(
        video, OnConflictStrategy.replace);
  }

  @override
  Future<void> updateVideo(ContentVideoEntity video) async {
    await _contentVideoEntityUpdateAdapter.update(
        video, OnConflictStrategy.replace);
  }
}

class _$InteractiveQuestionDao extends InteractiveQuestionDao {
  _$InteractiveQuestionDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _interactiveQuestionEntityInsertionAdapter = InsertionAdapter(
            database,
            'interactive_questions',
            (InteractiveQuestionEntity item) => <String, Object?>{
                  'id': item.id,
                  'contentId': item.contentId,
                  'timestamp': item.timestamp,
                  'question': item.question,
                  'correctAnswerIndex': item.correctAnswerIndex
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<InteractiveQuestionEntity>
      _interactiveQuestionEntityInsertionAdapter;

  @override
  Future<List<InteractiveQuestionEntity>> getQuestionsByContentId(
      int contentId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM interactive_questions WHERE contentId = ?1',
        mapper: (Map<String, Object?> row) => InteractiveQuestionEntity(
            id: row['id'] as int?,
            contentId: row['contentId'] as int,
            timestamp: row['timestamp'] as int,
            question: row['question'] as String,
            correctAnswerIndex: row['correctAnswerIndex'] as int),
        arguments: [contentId]);
  }

  @override
  Future<int> insertQuestion(InteractiveQuestionEntity question) {
    return _interactiveQuestionEntityInsertionAdapter.insertAndReturnId(
        question, OnConflictStrategy.replace);
  }

  @override
  Future<void> insertQuestions(
      List<InteractiveQuestionEntity> questions) async {
    await _interactiveQuestionEntityInsertionAdapter.insertList(
        questions, OnConflictStrategy.replace);
  }
}

class _$InteractiveQuestionOptionDao extends InteractiveQuestionOptionDao {
  _$InteractiveQuestionOptionDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _interactiveQuestionOptionEntityInsertionAdapter = InsertionAdapter(
            database,
            'interactive_question_options',
            (InteractiveQuestionOptionEntity item) => <String, Object?>{
                  'id': item.id,
                  'questionId': item.questionId,
                  'optionText': item.optionText
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<InteractiveQuestionOptionEntity>
      _interactiveQuestionOptionEntityInsertionAdapter;

  @override
  Future<List<InteractiveQuestionOptionEntity>> getOptionsByQuestionId(
      int questionId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM interactive_question_options WHERE questionId = ?1',
        mapper: (Map<String, Object?> row) => InteractiveQuestionOptionEntity(
            id: row['id'] as int?,
            questionId: row['questionId'] as int,
            optionText: row['optionText'] as String),
        arguments: [questionId]);
  }

  @override
  Future<void> insertOptions(
      List<InteractiveQuestionOptionEntity> options) async {
    await _interactiveQuestionOptionEntityInsertionAdapter.insertList(
        options, OnConflictStrategy.replace);
  }
}

class _$IsometricGameImageDao extends IsometricGameImageDao {
  _$IsometricGameImageDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _isometricGameImageEntityInsertionAdapter = InsertionAdapter(
            database,
            'isometric_game_images',
            (IsometricGameImageEntity item) => <String, Object?>{
                  'id': item.id,
                  'contentId': item.contentId,
                  'imageUrl': item.imageUrl,
                  'correctX': item.correctX,
                  'correctY': item.correctY,
                  'title': item.title,
                  'isPrePlaced': item.isPrePlaced ? 1 : 0
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<IsometricGameImageEntity>
      _isometricGameImageEntityInsertionAdapter;

  @override
  Future<List<IsometricGameImageEntity>> getIsometricGameImagesByContentId(
      int contentId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM isometric_game_images WHERE contentId = ?1',
        mapper: (Map<String, Object?> row) => IsometricGameImageEntity(
            id: row['id'] as int?,
            contentId: row['contentId'] as int,
            imageUrl: row['imageUrl'] as String,
            correctX: row['correctX'] as int,
            correctY: row['correctY'] as int,
            title: row['title'] as String,
            isPrePlaced: (row['isPrePlaced'] as int) != 0),
        arguments: [contentId]);
  }

  @override
  Future<void> insertIsometricGameImage(IsometricGameImageEntity image) async {
    await _isometricGameImageEntityInsertionAdapter.insert(
        image, OnConflictStrategy.replace);
  }

  @override
  Future<void> insertIsometricGameImages(
      List<IsometricGameImageEntity> images) async {
    await _isometricGameImageEntityInsertionAdapter.insertList(
        images, OnConflictStrategy.replace);
  }
}

class _$KnobGameImageDao extends KnobGameImageDao {
  _$KnobGameImageDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _knobGameImageEntityInsertionAdapter = InsertionAdapter(
            database,
            'knob_game_images',
            (KnobGameImageEntity item) => <String, Object?>{
                  'id': item.id,
                  'contentId': item.contentId,
                  'imageUrl': item.imageUrl,
                  'hotImageUrl': item.hotImageUrl,
                  'coldImageUrl': item.coldImageUrl,
                  'isHeatSensitive': item.isHeatSensitive ? 1 : 0,
                  'vaccineName': item.vaccineName
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<KnobGameImageEntity>
      _knobGameImageEntityInsertionAdapter;

  @override
  Future<List<KnobGameImageEntity>> getKnobGameImagesByContentId(
      int contentId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM knob_game_images WHERE contentId = ?1',
        mapper: (Map<String, Object?> row) => KnobGameImageEntity(
            id: row['id'] as int?,
            contentId: row['contentId'] as int,
            imageUrl: row['imageUrl'] as String,
            hotImageUrl: row['hotImageUrl'] as String,
            coldImageUrl: row['coldImageUrl'] as String,
            isHeatSensitive: (row['isHeatSensitive'] as int) != 0,
            vaccineName: row['vaccineName'] as String),
        arguments: [contentId]);
  }

  @override
  Future<void> insertKnobGameImage(KnobGameImageEntity image) async {
    await _knobGameImageEntityInsertionAdapter.insert(
        image, OnConflictStrategy.replace);
  }

  @override
  Future<void> insertKnobGameImages(List<KnobGameImageEntity> images) async {
    await _knobGameImageEntityInsertionAdapter.insertList(
        images, OnConflictStrategy.replace);
  }
}

class _$SpotImageDao extends SpotImageDao {
  _$SpotImageDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _spotImageEntityInsertionAdapter = InsertionAdapter(
            database,
            'spot_images',
            (SpotImageEntity item) => <String, Object?>{
                  'id': item.id,
                  'contentId': item.contentId,
                  'imageUrl': item.imageUrl
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<SpotImageEntity> _spotImageEntityInsertionAdapter;

  @override
  Future<List<SpotImageEntity>> getSpotImagesByContentId(int contentId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM spot_images WHERE contentId = ?1',
        mapper: (Map<String, Object?> row) => SpotImageEntity(
            id: row['id'] as int?,
            contentId: row['contentId'] as int,
            imageUrl: row['imageUrl'] as String),
        arguments: [contentId]);
  }

  @override
  Future<int> insertSpotImage(SpotImageEntity spotImage) {
    return _spotImageEntityInsertionAdapter.insertAndReturnId(
        spotImage, OnConflictStrategy.replace);
  }
}

class _$SpotPositionDao extends SpotPositionDao {
  _$SpotPositionDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _spotPositionEntityInsertionAdapter = InsertionAdapter(
            database,
            'spot_positions',
            (SpotPositionEntity item) => <String, Object?>{
                  'id': item.id,
                  'spotImageId': item.spotImageId,
                  'x': item.x,
                  'y': item.y,
                  'title': item.title,
                  'description': item.description
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<SpotPositionEntity>
      _spotPositionEntityInsertionAdapter;

  @override
  Future<List<SpotPositionEntity>> getSpotPositionsBySpotImageId(
      int spotImageId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM spot_positions WHERE spotImageId = ?1',
        mapper: (Map<String, Object?> row) => SpotPositionEntity(
            id: row['id'] as int?,
            spotImageId: row['spotImageId'] as int,
            x: row['x'] as double,
            y: row['y'] as double,
            title: row['title'] as String,
            description: row['description'] as String),
        arguments: [spotImageId]);
  }

  @override
  Future<void> insertSpotPosition(SpotPositionEntity spotPosition) async {
    await _spotPositionEntityInsertionAdapter.insert(
        spotPosition, OnConflictStrategy.replace);
  }

  @override
  Future<void> insertSpotPositions(List<SpotPositionEntity> positions) async {
    await _spotPositionEntityInsertionAdapter.insertList(
        positions, OnConflictStrategy.replace);
  }
}

class _$UserProgressDao extends UserProgressDao {
  _$UserProgressDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _userProgressEntityInsertionAdapter = InsertionAdapter(
            database,
            'user_progress',
            (UserProgressEntity item) => <String, Object?>{
                  'userId': item.userId,
                  'moduleId': item.moduleId,
                  'itemId': item.itemId,
                  'type': item.type,
                  'progress': item.progress,
                  'isCompleted': item.isCompleted ? 1 : 0
                }),
        _userProgressEntityUpdateAdapter = UpdateAdapter(
            database,
            'user_progress',
            ['userId', 'moduleId', 'itemId', 'type'],
            (UserProgressEntity item) => <String, Object?>{
                  'userId': item.userId,
                  'moduleId': item.moduleId,
                  'itemId': item.itemId,
                  'type': item.type,
                  'progress': item.progress,
                  'isCompleted': item.isCompleted ? 1 : 0
                }),
        _userProgressEntityDeletionAdapter = DeletionAdapter(
            database,
            'user_progress',
            ['userId', 'moduleId', 'itemId', 'type'],
            (UserProgressEntity item) => <String, Object?>{
                  'userId': item.userId,
                  'moduleId': item.moduleId,
                  'itemId': item.itemId,
                  'type': item.type,
                  'progress': item.progress,
                  'isCompleted': item.isCompleted ? 1 : 0
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<UserProgressEntity>
      _userProgressEntityInsertionAdapter;

  final UpdateAdapter<UserProgressEntity> _userProgressEntityUpdateAdapter;

  final DeletionAdapter<UserProgressEntity> _userProgressEntityDeletionAdapter;

  @override
  Future<List<UserProgressEntity>> getAllUserProgress(int userId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM user_progress WHERE userId = ?1',
        mapper: (Map<String, Object?> row) => UserProgressEntity(
            userId: row['userId'] as int,
            moduleId: row['moduleId'] as int,
            itemId: row['itemId'] as int,
            type: row['type'] as String,
            progress: row['progress'] as double,
            isCompleted: (row['isCompleted'] as int) != 0),
        arguments: [userId]);
  }

  @override
  Future<List<UserProgressEntity>> getAllUserProgressForModule(
    int userId,
    int moduleId,
  ) async {
    return _queryAdapter.queryList(
        'SELECT * FROM user_progress WHERE userId = ?1 AND moduleId = ?2',
        mapper: (Map<String, Object?> row) => UserProgressEntity(
            userId: row['userId'] as int,
            moduleId: row['moduleId'] as int,
            itemId: row['itemId'] as int,
            type: row['type'] as String,
            progress: row['progress'] as double,
            isCompleted: (row['isCompleted'] as int) != 0),
        arguments: [userId, moduleId]);
  }

  @override
  Future<List<UserProgressEntity>> getAllUserContentProgress(int userId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM user_progress WHERE userId = ?1 AND type = \"content\"',
        mapper: (Map<String, Object?> row) => UserProgressEntity(
            userId: row['userId'] as int,
            moduleId: row['moduleId'] as int,
            itemId: row['itemId'] as int,
            type: row['type'] as String,
            progress: row['progress'] as double,
            isCompleted: (row['isCompleted'] as int) != 0),
        arguments: [userId]);
  }

  @override
  Future<List<UserProgressEntity>> getAllUserTestProgress(int userId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM user_progress WHERE userId = ?1 AND type = \"test\"',
        mapper: (Map<String, Object?> row) => UserProgressEntity(
            userId: row['userId'] as int,
            moduleId: row['moduleId'] as int,
            itemId: row['itemId'] as int,
            type: row['type'] as String,
            progress: row['progress'] as double,
            isCompleted: (row['isCompleted'] as int) != 0),
        arguments: [userId]);
  }

  @override
  Future<UserProgressEntity?> getUserContentProgress(
    int userId,
    int contentId,
  ) async {
    return _queryAdapter.query(
        'SELECT * FROM user_progress WHERE userId = ?1 AND itemId = ?2 AND type = \"content\"',
        mapper: (Map<String, Object?> row) => UserProgressEntity(userId: row['userId'] as int, moduleId: row['moduleId'] as int, itemId: row['itemId'] as int, type: row['type'] as String, progress: row['progress'] as double, isCompleted: (row['isCompleted'] as int) != 0),
        arguments: [userId, contentId]);
  }

  @override
  Future<UserProgressEntity?> getUserTestProgress(
    int userId,
    int testId,
  ) async {
    return _queryAdapter.query(
        'SELECT * FROM user_progress WHERE userId = ?1 AND itemId = ?2 AND type = \"test\"',
        mapper: (Map<String, Object?> row) => UserProgressEntity(userId: row['userId'] as int, moduleId: row['moduleId'] as int, itemId: row['itemId'] as int, type: row['type'] as String, progress: row['progress'] as double, isCompleted: (row['isCompleted'] as int) != 0),
        arguments: [userId, testId]);
  }

  @override
  Future<List<UserProgressEntity>> getCompletedContent(int userId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM user_progress WHERE userId = ?1 AND type = \"content\" AND isCompleted = 1',
        mapper: (Map<String, Object?> row) => UserProgressEntity(userId: row['userId'] as int, moduleId: row['moduleId'] as int, itemId: row['itemId'] as int, type: row['type'] as String, progress: row['progress'] as double, isCompleted: (row['isCompleted'] as int) != 0),
        arguments: [userId]);
  }

  @override
  Future<List<UserProgressEntity>> getCompletedTests(int userId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM user_progress WHERE userId = ?1 AND type = \"test\" AND isCompleted = 1',
        mapper: (Map<String, Object?> row) => UserProgressEntity(userId: row['userId'] as int, moduleId: row['moduleId'] as int, itemId: row['itemId'] as int, type: row['type'] as String, progress: row['progress'] as double, isCompleted: (row['isCompleted'] as int) != 0),
        arguments: [userId]);
  }

  @override
  Future<List<UserProgressEntity>> getCompletedItemsForModule(
    int userId,
    int moduleId,
  ) async {
    return _queryAdapter.queryList(
        'SELECT * FROM user_progress WHERE userId = ?1 AND moduleId = ?2 AND isCompleted = 1',
        mapper: (Map<String, Object?> row) => UserProgressEntity(userId: row['userId'] as int, moduleId: row['moduleId'] as int, itemId: row['itemId'] as int, type: row['type'] as String, progress: row['progress'] as double, isCompleted: (row['isCompleted'] as int) != 0),
        arguments: [userId, moduleId]);
  }

  @override
  Future<List<UserProgressEntity>> getCompletedContentForModule(
    int userId,
    int moduleId,
  ) async {
    return _queryAdapter.queryList(
        'SELECT * FROM user_progress WHERE userId = ?1 AND moduleId = ?2 AND type = \"content\" AND isCompleted = 1',
        mapper: (Map<String, Object?> row) => UserProgressEntity(userId: row['userId'] as int, moduleId: row['moduleId'] as int, itemId: row['itemId'] as int, type: row['type'] as String, progress: row['progress'] as double, isCompleted: (row['isCompleted'] as int) != 0),
        arguments: [userId, moduleId]);
  }

  @override
  Future<List<UserProgressEntity>> getCompletedTestsForModule(
    int userId,
    int moduleId,
  ) async {
    return _queryAdapter.queryList(
        'SELECT * FROM user_progress WHERE userId = ?1 AND moduleId = ?2 AND type = \"test\" AND isCompleted = 1',
        mapper: (Map<String, Object?> row) => UserProgressEntity(userId: row['userId'] as int, moduleId: row['moduleId'] as int, itemId: row['itemId'] as int, type: row['type'] as String, progress: row['progress'] as double, isCompleted: (row['isCompleted'] as int) != 0),
        arguments: [userId, moduleId]);
  }

  @override
  Future<void> insertUserProgress(UserProgressEntity progress) async {
    await _userProgressEntityInsertionAdapter.insert(
        progress, OnConflictStrategy.replace);
  }

  @override
  Future<void> updateUserProgress(UserProgressEntity progress) async {
    await _userProgressEntityUpdateAdapter.update(
        progress, OnConflictStrategy.abort);
  }

  @override
  Future<void> deleteUserProgress(UserProgressEntity progress) async {
    await _userProgressEntityDeletionAdapter.delete(progress);
  }
}

class _$UserXPDao extends UserXPDao {
  _$UserXPDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _userXPInsertionAdapter = InsertionAdapter(
            database,
            'user_xp',
            (UserXP item) => <String, Object?>{
                  'id': item.id,
                  'userId': item.userId,
                  'xpEarned': item.xpEarned,
                  'totalQuestions': item.totalQuestions,
                  'correctQuestions': item.correctQuestions,
                  'moduleId': item.moduleId,
                  'moduleTitle': item.moduleTitle,
                  'testType': item.testType,
                  'testId': item.testId
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<UserXP> _userXPInsertionAdapter;

  @override
  Future<List<UserXP>> getUserXPRecords(int userId) async {
    return _queryAdapter.queryList('SELECT * FROM user_xp WHERE userId = ?1',
        mapper: (Map<String, Object?> row) => UserXP(
            id: row['id'] as int?,
            userId: row['userId'] as int,
            xpEarned: row['xpEarned'] as int,
            moduleId: row['moduleId'] as int,
            moduleTitle: row['moduleTitle'] as String,
            totalQuestions: row['totalQuestions'] as int,
            correctQuestions: row['correctQuestions'] as int,
            testType: row['testType'] as String,
            testId: row['testId'] as int),
        arguments: [userId]);
  }

  @override
  Future<int?> getTotalXPForUser(int userId) async {
    return _queryAdapter.query(
        'SELECT COALESCE(SUM(xpEarned), 0) FROM user_xp WHERE userId = ?1',
        mapper: (Map<String, Object?> row) => row.values.first as int,
        arguments: [userId]);
  }

  @override
  Future<int> insertUserXP(UserXP userXP) {
    return _userXPInsertionAdapter.insertAndReturnId(
        userXP, OnConflictStrategy.abort);
  }
}

class _$DragAndDropGameItemDao extends DragAndDropGameItemDao {
  _$DragAndDropGameItemDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _dragAndDropGameItemEntityInsertionAdapter = InsertionAdapter(
            database,
            'drag_and_drop_game_items',
            (DragAndDropGameItemEntity item) => <String, Object?>{
                  'id': item.id,
                  'contentId': item.contentId,
                  'imageUrl': item.imageUrl,
                  'title': item.title,
                  'correctTileIndex': item.correctTileIndex
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<DragAndDropGameItemEntity>
      _dragAndDropGameItemEntityInsertionAdapter;

  @override
  Future<List<DragAndDropGameItemEntity>> getGameItemsByContentId(
      int contentId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM drag_and_drop_game_items WHERE contentId = ?1',
        mapper: (Map<String, Object?> row) => DragAndDropGameItemEntity(
            id: row['id'] as int,
            contentId: row['contentId'] as int,
            imageUrl: row['imageUrl'] as String,
            title: row['title'] as String,
            correctTileIndex: row['correctTileIndex'] as int),
        arguments: [contentId]);
  }

  @override
  Future<void> deleteGameItemsByContentId(int contentId) async {
    await _queryAdapter.queryNoReturn(
        'DELETE FROM drag_and_drop_game_items WHERE contentId = ?1',
        arguments: [contentId]);
  }

  @override
  Future<void> insertGameItems(List<DragAndDropGameItemEntity> items) async {
    await _dragAndDropGameItemEntityInsertionAdapter.insertList(
        items, OnConflictStrategy.replace);
  }
}

class _$BookmarkDao extends BookmarkDao {
  _$BookmarkDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _bookmarkEntityInsertionAdapter = InsertionAdapter(
            database,
            'bookmarks',
            (BookmarkEntity item) => <String, Object?>{
                  'id': item.id,
                  'moduleId': item.moduleId,
                  'contentId': item.contentId,
                  'moduleNumber': item.moduleNumber,
                  'type': item.type,
                  'title': item.title,
                  'dataJson': item.dataJson
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<BookmarkEntity> _bookmarkEntityInsertionAdapter;

  @override
  Future<List<BookmarkEntity>> getAllBookmarks() async {
    return _queryAdapter.queryList('SELECT * FROM bookmarks',
        mapper: (Map<String, Object?> row) => BookmarkEntity(
            id: row['id'] as int?,
            moduleId: row['moduleId'] as int,
            contentId: row['contentId'] as int,
            moduleNumber: row['moduleNumber'] as String,
            type: row['type'] as String,
            title: row['title'] as String,
            dataJson: row['dataJson'] as String));
  }

  @override
  Future<void> deleteBookmark(
    int contentId,
    int moduleId,
  ) async {
    await _queryAdapter.queryNoReturn(
        'DELETE FROM bookmarks WHERE contentId = ?1 AND moduleId = ?2',
        arguments: [contentId, moduleId]);
  }

  @override
  Future<void> clearAllBookmarks() async {
    await _queryAdapter.queryNoReturn('DELETE FROM bookmarks');
  }

  @override
  Future<void> insertBookmark(BookmarkEntity bookmark) async {
    await _bookmarkEntityInsertionAdapter.insert(
        bookmark, OnConflictStrategy.replace);
  }
}

class _$BadgeDao extends BadgeDao {
  _$BadgeDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _badgeEntityInsertionAdapter = InsertionAdapter(
            database,
            'badges',
            (BadgeEntity item) => <String, Object?>{
                  'id': item.id,
                  'title': item.title,
                  'imagePath': item.imagePath,
                  'heading': item.heading,
                  'description': item.description
                }),
        _badgeEntityUpdateAdapter = UpdateAdapter(
            database,
            'badges',
            ['id'],
            (BadgeEntity item) => <String, Object?>{
                  'id': item.id,
                  'title': item.title,
                  'imagePath': item.imagePath,
                  'heading': item.heading,
                  'description': item.description
                }),
        _badgeEntityDeletionAdapter = DeletionAdapter(
            database,
            'badges',
            ['id'],
            (BadgeEntity item) => <String, Object?>{
                  'id': item.id,
                  'title': item.title,
                  'imagePath': item.imagePath,
                  'heading': item.heading,
                  'description': item.description
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<BadgeEntity> _badgeEntityInsertionAdapter;

  final UpdateAdapter<BadgeEntity> _badgeEntityUpdateAdapter;

  final DeletionAdapter<BadgeEntity> _badgeEntityDeletionAdapter;

  @override
  Future<List<BadgeEntity>> findAllBadges() async {
    return _queryAdapter.queryList('SELECT * FROM badges',
        mapper: (Map<String, Object?> row) => BadgeEntity(
            id: row['id'] as int,
            title: row['title'] as String,
            imagePath: row['imagePath'] as String,
            heading: row['heading'] as String,
            description: row['description'] as String));
  }

  @override
  Future<BadgeEntity?> findBadgeById(int id) async {
    return _queryAdapter.query('SELECT * FROM badges WHERE id = ?1',
        mapper: (Map<String, Object?> row) => BadgeEntity(
            id: row['id'] as int,
            title: row['title'] as String,
            imagePath: row['imagePath'] as String,
            heading: row['heading'] as String,
            description: row['description'] as String),
        arguments: [id]);
  }

  @override
  Future<void> insertBadge(BadgeEntity badge) async {
    await _badgeEntityInsertionAdapter.insert(badge, OnConflictStrategy.abort);
  }

  @override
  Future<void> updateBadge(BadgeEntity badge) async {
    await _badgeEntityUpdateAdapter.update(badge, OnConflictStrategy.abort);
  }

  @override
  Future<void> deleteBadge(BadgeEntity badge) async {
    await _badgeEntityDeletionAdapter.delete(badge);
  }
}

class _$UserBadgeDao extends UserBadgeDao {
  _$UserBadgeDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _userBadgeEntityInsertionAdapter = InsertionAdapter(
            database,
            'user_badges',
            (UserBadgeEntity item) => <String, Object?>{
                  'userId': item.userId,
                  'badgeId': item.badgeId
                }),
        _userBadgeEntityDeletionAdapter = DeletionAdapter(
            database,
            'user_badges',
            ['userId', 'badgeId'],
            (UserBadgeEntity item) => <String, Object?>{
                  'userId': item.userId,
                  'badgeId': item.badgeId
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<UserBadgeEntity> _userBadgeEntityInsertionAdapter;

  final DeletionAdapter<UserBadgeEntity> _userBadgeEntityDeletionAdapter;

  @override
  Future<List<BadgeEntity>> findBadgesForUser(int userId) async {
    return _queryAdapter.queryList(
        'SELECT b.* FROM badges b     INNER JOIN user_badges ub ON b.id = ub.badgeId     WHERE ub.userId = ?1',
        mapper: (Map<String, Object?> row) => BadgeEntity(id: row['id'] as int, title: row['title'] as String, imagePath: row['imagePath'] as String, heading: row['heading'] as String, description: row['description'] as String),
        arguments: [userId]);
  }

  @override
  Future<UserBadgeEntity?> findUserBadge(
    int userId,
    int badgeId,
  ) async {
    return _queryAdapter.query(
        'SELECT * FROM user_badges WHERE userId = ?1 AND badgeId = ?2',
        mapper: (Map<String, Object?> row) => UserBadgeEntity(
            userId: row['userId'] as int, badgeId: row['badgeId'] as int),
        arguments: [userId, badgeId]);
  }

  @override
  Future<void> insertUserBadge(UserBadgeEntity userBadge) async {
    await _userBadgeEntityInsertionAdapter.insert(
        userBadge, OnConflictStrategy.abort);
  }

  @override
  Future<void> deleteUserBadge(UserBadgeEntity userBadge) async {
    await _userBadgeEntityDeletionAdapter.delete(userBadge);
  }
}

class _$NotificationDao extends NotificationDao {
  _$NotificationDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _notificationEntityInsertionAdapter = InsertionAdapter(
            database,
            'notifications',
            (NotificationEntity item) => <String, Object?>{
                  'id': item.id,
                  'userId': item.userId,
                  'title': item.title,
                  'message': item.message,
                  'type': item.type,
                  'action': item.action,
                  'actionId': item.actionId,
                  'createdAt': _dateTimeConverter.encode(item.createdAt)
                }),
        _notificationEntityDeletionAdapter = DeletionAdapter(
            database,
            'notifications',
            ['id'],
            (NotificationEntity item) => <String, Object?>{
                  'id': item.id,
                  'userId': item.userId,
                  'title': item.title,
                  'message': item.message,
                  'type': item.type,
                  'action': item.action,
                  'actionId': item.actionId,
                  'createdAt': _dateTimeConverter.encode(item.createdAt)
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<NotificationEntity>
      _notificationEntityInsertionAdapter;

  final DeletionAdapter<NotificationEntity> _notificationEntityDeletionAdapter;

  @override
  Future<List<NotificationEntity>> getNotificationsForUser(int userId) async {
    return _queryAdapter.queryList(
        'SELECT * FROM notifications WHERE userId = ?1 ORDER BY createdAt DESC',
        mapper: (Map<String, Object?> row) => NotificationEntity(
            id: row['id'] as int?,
            userId: row['userId'] as int,
            title: row['title'] as String,
            message: row['message'] as String,
            type: row['type'] as String,
            action: row['action'] as String?,
            actionId: row['actionId'] as int?,
            createdAt: _dateTimeConverter.decode(row['createdAt'] as int)),
        arguments: [userId]);
  }

  @override
  Future<void> insertNotification(NotificationEntity notification) async {
    await _notificationEntityInsertionAdapter.insert(
        notification, OnConflictStrategy.replace);
  }

  @override
  Future<void> deleteNotification(NotificationEntity notification) async {
    await _notificationEntityDeletionAdapter.delete(notification);
  }
}

// ignore_for_file: unused_element
final _dateTimeConverter = DateTimeConverter();
