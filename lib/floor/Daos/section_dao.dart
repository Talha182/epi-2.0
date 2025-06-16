import 'package:floor/floor.dart';
import '../Entities/section_entity.dart';

@dao
abstract class SectionDao {
  // Insert a section


  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int> insertSection(SectionEntity section);

  // Insert multiple sections
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<List<int>> insertSections(List<SectionEntity> sections);

  @Query('SELECT * FROM sections WHERE id = :sectionId')
  Future<SectionEntity?> getSectionById(int sectionId);

  // Get section by contentId to fetch moduleId
  @Query(
      'SELECT * FROM sections WHERE id = (SELECT sectionId FROM contents WHERE id = :contentId)')
  Future<SectionEntity?> getSectionByContentId(int contentId);

  // Update a section
  @Update(onConflict: OnConflictStrategy.replace)
  Future<void> updateSection(SectionEntity section);

  // Delete a section
  @delete
  Future<void> deleteSection(SectionEntity section);

  // Get sections by module ID
  @Query('SELECT * FROM sections WHERE moduleId = :moduleId')
  Future<List<SectionEntity>> getSectionsByModuleId(int moduleId);
}
