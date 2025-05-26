import '../floor/Entities/dd_entity.dart';
import 'hotspot_model.dart';
import 'interactive_video_model.dart';
import 'isometric_game_model.dart';
import 'knob_game_model.dart';



class Content {
  final int id;
  final String title;
  final String description;
  final double progress;
  final String type;
  final ContentData? data;

  Content({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.progress,
    this.data,
  });

  // ✅ Add copyWith method
  Content copyWith({
    int? id,
    String? title,
    String? description,
    double? progress,
    String? type,
    ContentData? data,
  }) {
    return Content(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      progress: progress ?? this.progress,
      // ✅ Allow updating progress
      type: type ?? this.type,
      data: data ?? this.data,
    );
  }

  factory Content.fromJson(Map<String, dynamic> json) {
    return Content(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      progress: json['progress'],
      type: json['type'],
      data: json['data'] != null ? ContentData.fromJson(json['data']) : null,
    );
  }


}
class ContentData {
  final List<String>? images;
  final String? videoUrl;
  final List<SpotImage>? spotImages;
  final List<KnobGameImage>? knobGameImages;
  final List<IsometricGameImage>? isometricGameImages;
  final List<InteractiveQuestion>? interactiveQuestions;
  final List<DragAndDropGameItem>? dragAndDropGameItems; // ✅ Changed to a list

  ContentData({
    this.images,
    this.videoUrl,
    this.spotImages,
    this.knobGameImages,
    this.isometricGameImages,
    this.interactiveQuestions,
    this.dragAndDropGameItems, // ✅ Now a list
  });

  factory ContentData.fromJson(Map<String, dynamic> json) {
    return ContentData(
      images: json['images'] != null && json['images'] is List
          ? (json['images'] as List).whereType<String>().toList()
          : null,
      videoUrl: json['videoUrl'],
      spotImages: json['spotImages'] != null
          ? (json['spotImages'] as List).map((e) => SpotImage.fromJson(e)).toList()
          : null,
      knobGameImages: json['knobGameImages'] != null
          ? (json['knobGameImages'] as List).map((e) => KnobGameImage.fromJson(e)).toList()
          : null,
      isometricGameImages: json['isometricGameImages'] != null
          ? (json['isometricGameImages'] as List).map((e) => IsometricGameImage.fromJson(e)).toList()
          : null,
      interactiveQuestions: json['interactiveQuestions'] != null
          ? (json['interactiveQuestions'] as List).map((e) => InteractiveQuestion.fromJson(e)).toList()
          : null,
      dragAndDropGameItems: json['dragAndDropGameItems'] != null
          ? (json['dragAndDropGameItems'] as List)
          .map((e) => DragAndDropGameItem.fromJson(e))
          .toList()
          : null, // ✅ Updated to store list
    );
  }
  // Add toJson method
  Map<String, dynamic> toJson() {
    return {
      'images': images,
      'videoUrl': videoUrl,
      'spotImages': spotImages?.map((e) => e.toJson()).toList(),
      'knobGameImages': knobGameImages?.map((e) => e.toJson()).toList(),
      'isometricGameImages': isometricGameImages?.map((e) => e.toJson()).toList(),
      'interactiveQuestions': interactiveQuestions?.map((e) => e.toJson()).toList(),
      'dragAndDropGameItems': dragAndDropGameItems?.map((e) => e.toJson()).toList(),
    };
  }
}

