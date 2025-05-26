import 'package:floor/floor.dart';
import 'content_entity.dart';

@Entity(tableName: 'drag_and_drop_game_items', foreignKeys: [
  ForeignKey(
    childColumns: ['contentId'],
    parentColumns: ['id'],
    entity: ContentEntity,
    onDelete: ForeignKeyAction.cascade,
  )
])
class DragAndDropGameItemEntity {
  @PrimaryKey(autoGenerate: true)
  final int id;
  final int contentId; // ✅ Now linked directly to ContentEntity
  final String imageUrl;
  final String title;
  final int correctTileIndex;

  DragAndDropGameItemEntity({
    required this.id,
    required this.contentId,
    required this.imageUrl,
    required this.title,
    required this.correctTileIndex,
  });

  factory DragAndDropGameItemEntity.fromModel(DragAndDropGameItem item, int contentId) {
    return DragAndDropGameItemEntity(
      id: item.id,
      contentId: contentId,
      imageUrl: item.imageUrl,
      title: item.title,
      correctTileIndex: item.correctTileIndex,
    );
  }

  DragAndDropGameItem toModel() {
    return DragAndDropGameItem(
      id: id,
      imageUrl: imageUrl,
      title: title,
      correctTileIndex: correctTileIndex,
    );
  }
}

class DragAndDropGameItem {
  final int id;
  final String imageUrl;
  final String title;
  final int correctTileIndex; // ✅ Represents correct position on grid

  DragAndDropGameItem({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.correctTileIndex,
  });

  factory DragAndDropGameItem.fromJson(Map<String, dynamic> json) {
    return DragAndDropGameItem(
      id: json['id'],
      imageUrl: json['imageUrl'],
      title: json['title'],
      correctTileIndex: json['correctTileIndex'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imageUrl': imageUrl,
      'title': title,
      'correctTileIndex': correctTileIndex,
    };
  }
}
