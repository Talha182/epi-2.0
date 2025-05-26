
import 'content_model.dart';

class Section {
  final int id;
  final String title;
  final List<Content> contents;

  Section({
    required this.id,
    required this.title,
    required this.contents,
  });

  factory Section.fromJson(Map<String, dynamic> json) {
    return Section(
      id: json['id'],
      title: json['title'],
      contents: (json['contents'] as List)
          .map((e) => Content.fromJson(e))
          .toList(),
    );
  }
}