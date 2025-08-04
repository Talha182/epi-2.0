import 'package:floor/floor.dart';

@Entity(tableName: 'badges')
class BadgeEntity {
  @PrimaryKey(autoGenerate: true)
  final int id;
  final String title;
  final String imagePath;
  final String heading;
  final String description;

  BadgeEntity({
    required this.id,
    required this.title,
    required this.imagePath,
    required this.heading,
    required this.description,
  });
}