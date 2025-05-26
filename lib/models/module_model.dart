import 'section_model.dart';
import 'test_model.dart';
class Module {
  final int id;
  final String title;
  final String description;
  final String image;
  final double progress;
  final String videoUrl;
  final int? assessments;
  final Test? preTest;
  final Test? postTest;
  final List<Section> sections;

  Module({
    required this.id,
    required this.title,
    required this.description,
    required this.progress,
    required this.image,
    required this.videoUrl,
    this.assessments,
    this.preTest,
    this.postTest,
    required this.sections,
  });
  Module copyWith({
    int? id,
    String? title,
    String? description,
    String? image,
    double? progress,
    String? videoUrl,
    int? assessments,
    Test? preTest,
    Test? postTest,
    List<Section>? sections,
  }) {
    return Module(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      image: image ?? this.image,
      progress: progress ?? this.progress,
      videoUrl: videoUrl ?? this.videoUrl,
      assessments: assessments ?? this.assessments,
      preTest: preTest ?? this.preTest,
      postTest: postTest ?? this.postTest,
      sections: sections ?? this.sections,
    );
  }
  factory Module.fromJson(Map<String, dynamic> json) {
    return Module(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      progress: (json['progress'] is int) ? (json['progress'] as int).toDouble() : (json['progress'] ?? 0.0),
      videoUrl: json['videoUrl'] ?? '',
      assessments: json['assessments'] ?? 0,
      preTest: json.containsKey('preTest') && json['preTest'] != null
          ? Test.fromJson(json['preTest'])
          : null, // Only include if present
      postTest: json.containsKey('postTest') && json['postTest'] != null
          ? Test.fromJson(json['postTest'])
          : null, // Only include if present
      sections: (json['sections'] as List?)
          ?.map((e) => Section.fromJson(e))
          .toList() ??
          [],
    );
  }

}
