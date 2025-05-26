import 'package:floor/floor.dart';
import 'content_entity.dart';

@Entity(tableName: 'knob_game_images', foreignKeys: [
  ForeignKey(
    childColumns: ['contentId'],
    parentColumns: ['id'],
    entity: ContentEntity,
    onDelete: ForeignKeyAction.cascade,
  )
])
class KnobGameImageEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;

  final int contentId;
  final String imageUrl;
  final String hotImageUrl;
  final String coldImageUrl;
  final bool isHeatSensitive;
  final String vaccineName;

  KnobGameImageEntity({
    this.id,
    required this.contentId,
    required this.imageUrl,
    required this.hotImageUrl,
    required this.coldImageUrl,
    required this.isHeatSensitive,
    required this.vaccineName,
  });
}