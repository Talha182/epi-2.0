import 'package:floor/floor.dart';
import '../Entities/spot_image_entity.dart';

@dao
abstract class SpotImageDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int> insertSpotImage(SpotImageEntity spotImage);

  @Query('SELECT * FROM spot_images WHERE contentId = :contentId')
  Future<List<SpotImageEntity>> getSpotImagesByContentId(int contentId);
}

@dao
abstract class SpotPositionDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertSpotPosition(SpotPositionEntity spotPosition);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertSpotPositions(List<SpotPositionEntity> positions); // Bulk insert

  @Query('SELECT * FROM spot_positions WHERE spotImageId = :spotImageId')
  Future<List<SpotPositionEntity>> getSpotPositionsBySpotImageId(int spotImageId);
}




