import 'package:floor/floor.dart';

@Entity(
  tableName: 'bookmarks',
  indices: [
    Index(value: ['moduleId', 'contentId'], unique: true),
  ],
)
class BookmarkEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;

  final int moduleId;
  final int contentId;
  final String moduleNumber;
  final String type;
  final String title;
  final String dataJson;

  BookmarkEntity({
    this.id,
    required this.moduleId,
    required this.contentId,
    required this.moduleNumber,
    required this.type,
    required this.title,
    required this.dataJson,
  });
}