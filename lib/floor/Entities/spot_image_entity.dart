import 'package:floor/floor.dart';
import 'content_entity.dart';

@Entity(tableName: 'spot_images', foreignKeys: [
  ForeignKey(
    childColumns: ['contentId'],
    parentColumns: ['id'],
    entity: ContentEntity,
    onDelete: ForeignKeyAction.cascade,
  )
])
class SpotImageEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id; // Allow Floor to auto-generate

  final int contentId;
  final String imageUrl;

  SpotImageEntity({this.id, required this.contentId, required this.imageUrl});
}

@Entity(tableName: 'spot_positions', foreignKeys: [
  ForeignKey(
    childColumns: ['spotImageId'],
    parentColumns: ['id'],
    entity: SpotImageEntity,
    onDelete: ForeignKeyAction.cascade,
  )
])
class SpotPositionEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id; // Allow Floor to auto-generate

  final int spotImageId;
  final double x;
  final double y;
  final String title;
  final String description;

  SpotPositionEntity(
      {this.id,
      required this.spotImageId,
      required this.x,
      required this.y,
        required this.title,
      required this.description});
}
