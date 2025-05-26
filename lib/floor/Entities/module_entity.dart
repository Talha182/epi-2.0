import 'package:epi/models/test_model.dart';
import 'package:floor/floor.dart';
import '../../models/module_model.dart';
import '../../models/section_model.dart';

@Entity(tableName: 'modules')
class ModuleEntity {
  @PrimaryKey(autoGenerate: true)
  final int? id;
  final String? title;
  final String? description;
  final String? image;
  final double? progress;
  final String? videoUrl;
  final int? assessments;
  final int? preTestId;
  final int? postTestId;

  @ignore
  final Test? preTest;
  @ignore
  final Test? postTest;
  @ignore
  final List<Section>? sections;

  ModuleEntity({
    this.id,
    this.title,
    this.description,
    this.progress,
    this.image,
    this.videoUrl,
    this.assessments,
    this.preTestId,
    this.postTestId,
    this.preTest,
    this.postTest,
    this.sections,
  });

  // Convert Module to ModuleEntity (for storing in DB)
  factory ModuleEntity.fromModule(Module module) {
    return ModuleEntity(
      id: module.id,
      title: module.title,
      description: module.description,
      image: module.image,
      progress: module.progress,
      videoUrl: module.videoUrl,
      assessments: module.assessments,
      preTestId: module.preTest?.id, // Store ID only
      postTestId: module.postTest?.id, // Store ID only
      preTest: module.preTest,
      postTest: module.postTest,
      sections: module.sections,
    );
  }

  // Convert ModuleEntity to Module (when fetching from DB)
  Module toModule(List<Section>? sections, Test? preTest, Test? postTest) {
    return Module(
      id: id ?? 0, // Default to 0 if null
      title: title ?? '',
      description: description ?? '',
      image: image ?? '',
      videoUrl: videoUrl ?? '',
      progress: progress ?? 0.0, // Default to 0.0 if null
      assessments: assessments,
      preTest: preTest,
      postTest: postTest,
      sections: sections ?? [],
    );
  }

  // **Updated `copyWith` method to support null values correctly**
  ModuleEntity copyWith({
    int? id,
    String? title,
    String? description,
    String? image,
    String? videoUrl,
    double? progress,
    int? assessments,
    int? preTestId,
    int? postTestId,
    Test? preTest,
    Test? postTest,
    List<Section>? sections,
  }) {
    return ModuleEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      image: image ?? this.image,
      videoUrl: videoUrl ?? this.videoUrl,
      assessments: assessments ?? this.assessments,
      progress: progress ?? this.progress,
      preTestId: preTestId ?? this.preTestId,
      postTestId: postTestId ?? this.postTestId,
      preTest: preTest ?? this.preTest,
      postTest: postTest ?? this.postTest,
      sections: sections ?? this.sections,
    );
  }
}
