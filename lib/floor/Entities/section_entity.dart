import 'package:floor/floor.dart';
import '../../models/content_model.dart';
import '../../models/section_model.dart';
import 'module_entity.dart';

@Entity(tableName: 'sections', foreignKeys: [
  ForeignKey(
    childColumns: ['moduleId'],
    parentColumns: ['id'],
    entity: ModuleEntity,
    onDelete: ForeignKeyAction.cascade,
  )
])
class SectionEntity {
  @PrimaryKey(autoGenerate: true)
  final int id;
  final int moduleId; // Foreign key reference to Module
  final String title;

  @ignore
  final List<Content>? contents; // Ignored in Floor, stored separately

  SectionEntity({
    required this.id,
    required this.moduleId,
    required this.title,
    this.contents,
  });

  // Convert from Section model to SectionEntity
  factory SectionEntity.fromSection(Section section, int moduleId) {
    return SectionEntity(
      id: section.id,
      moduleId: moduleId,
      title: section.title,
    );
  }

  // Convert back from SectionEntity to Section (requires fetching contents separately)
  Section toSection(List<Content> contents) {
    return Section(
      id: id,
      title: title,
      contents: contents,
    );
  }
}
