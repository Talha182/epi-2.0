import 'package:floor/floor.dart';
import '../Entities/isometric_game_entity.dart';
import '../Entities/knob_game_entity.dart';

@dao
abstract class IsometricGameImageDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertIsometricGameImage(IsometricGameImageEntity image);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertIsometricGameImages(
      List<IsometricGameImageEntity> images); 

  @Query('SELECT * FROM isometric_game_images WHERE contentId = :contentId')
  Future<List<IsometricGameImageEntity>> getIsometricGameImagesByContentId(
      int contentId);
}

@dao
abstract class
KnobGameImageDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertKnobGameImage(KnobGameImageEntity image);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertKnobGameImages(
      List<KnobGameImageEntity> images);

  @Query('SELECT * FROM knob_game_images WHERE contentId = :contentId')
  Future<List<KnobGameImageEntity>> getKnobGameImagesByContentId(int contentId);
}
