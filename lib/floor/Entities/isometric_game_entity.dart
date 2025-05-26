import 'package:floor/floor.dart';
import 'content_entity.dart';

@Entity(tableName: 'isometric_game_images', foreignKeys: [
  ForeignKey(
    childColumns: ['contentId'],
    parentColumns: ['id'],
    entity: ContentEntity,
    onDelete: ForeignKeyAction.cascade,
  )
])
class IsometricGameImageEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;

  final int contentId;
  final String imageUrl;
  final int correctX;
  final int correctY;
  final String title;
  final bool isPrePlaced; 

  IsometricGameImageEntity({
    this.id,
    required this.contentId,
    required this.imageUrl,
    required this.correctX,
    required this.correctY,
    required this.title,
    required this.isPrePlaced,
  });
}