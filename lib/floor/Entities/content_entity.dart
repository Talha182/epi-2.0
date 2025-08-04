import 'package:floor/floor.dart';

import '../../models/content_model.dart';
import 'section_entity.dart';

@Entity(tableName: 'contents', foreignKeys: [
  ForeignKey(
    childColumns: ['sectionId'],
    parentColumns: ['id'],
    entity: SectionEntity,
    onDelete: ForeignKeyAction.cascade,
  )
])
class ContentEntity {
  @PrimaryKey(autoGenerate: true)
  final int id;
  final int sectionId; // Foreign key reference to Section
  final String title;
  final String description;
  final double progress;
  final String type;
  final bool isCompleted; // ✅ Added isCompleted field

  @ignore
  final ContentData? data; // Ignored in Floor, stored separately

  ContentEntity({
    required this.id,
    required this.sectionId,
    required this.title,
    required this.description,
    required this.type,
    required this.progress,
    required this.isCompleted, // ✅ Required parameter
    this.data,
  });

  // Convert from Content model to ContentEntity
  factory ContentEntity.fromContent(Content content, int sectionId) {
    return ContentEntity(
      id: content.id,
      sectionId: sectionId,
      title: content.title,
      description: content.description,
      progress: content.progress,
      type: content.type,
      isCompleted: content.isCompleted, // ✅ Map from Content model
    );
  }

  // Convert back from ContentEntity to Content (requires fetching ContentData separately)
  Content toContent(ContentData? data) {
    return Content(
      id: id,
      title: title,
      description: description,
      progress: progress,
      type: type,
      isCompleted: isCompleted, // ✅ Map to Content model
      data: data,
    );
  }
}

@Entity(tableName: 'content_data', foreignKeys: [
  ForeignKey(
    childColumns: ['contentId'],
    parentColumns: ['id'],
    entity: ContentEntity,
    onDelete: ForeignKeyAction.cascade,
  )
])
class ContentDataEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;
  final int contentId; // Foreign key to Content

  ContentDataEntity({this.id, required this.contentId});
}

@Entity(tableName: 'content_images', foreignKeys: [
  ForeignKey(
    childColumns: ['contentId'],
    parentColumns: ['id'],
    entity: ContentEntity,
    onDelete: ForeignKeyAction.cascade,
  )
])
class ContentImageEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;
  final int contentId;
  final String imageUrl;

  ContentImageEntity(
      {this.id, required this.contentId, required this.imageUrl});
}

@Entity(tableName: 'content_videos', foreignKeys: [
  ForeignKey(
    childColumns: ['contentId'],
    parentColumns: ['id'],
    entity: ContentEntity,
    onDelete: ForeignKeyAction.cascade,
  )
])
class ContentVideoEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id; // Allow Floor to auto-generate

  final int contentId;
  final String videoUrl;

  ContentVideoEntity(
      {this.id, required this.contentId, required this.videoUrl});
}