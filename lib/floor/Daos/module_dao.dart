import 'package:floor/floor.dart';
import '../Entities/module_entity.dart';

@dao
abstract class ModuleDao {
  // Insert a single module
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int> insertModule(ModuleEntity module);

  // Insert multiple modules
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<List<int>> insertModules(List<ModuleEntity> modules);

  // Update a module
  @Update(onConflict: OnConflictStrategy.replace)
  Future<void> updateModule(ModuleEntity module);

  // Delete a module
  @delete
  Future<void> deleteModule(ModuleEntity module);

  // Get all modules
  @Query('SELECT * FROM modules')
  Future<List<ModuleEntity>> getAllModules();

  // Get module by ID
  @Query('SELECT * FROM modules WHERE id = :id')
  Future<ModuleEntity?> getModuleById(int id);

  // Get modules by pre-test ID
  @Query('SELECT * FROM modules WHERE preTestId = :preTestId')
  Future<List<ModuleEntity>> getModulesByPreTestId(int preTestId);

  // Get modules by post-test ID
  @Query('SELECT * FROM modules WHERE postTestId = :postTestId')
  Future<List<ModuleEntity>> getModulesByPostTestId(int postTestId);
}
