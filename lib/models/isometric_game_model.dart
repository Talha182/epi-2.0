import 'dart:math';

class IsometricGameImage {
  final String imageUrl;
  final String title;
  final Point<int> correctPosition;
  final bool isPrePlaced; // New field to indicate if the image is pre-placed

  IsometricGameImage({
    required this.imageUrl,
    required this.correctPosition,
    required this.title,
    this.isPrePlaced = false, // Default to false (draggable)
  });

  factory IsometricGameImage.fromJson(Map<String, dynamic> json) {
    return IsometricGameImage(
      imageUrl: json['imageUrl'],
      correctPosition: Point(
        json['correctPosition']['x'],
        json['correctPosition']['y'],

      ),
      title: json['title'],
      isPrePlaced: json['isPrePlaced'] ?? false,
    );
  }

  // Add toJson method
  Map<String, dynamic> toJson() {
    return {
      'imageUrl': imageUrl,
      'correctPosition': {
        'x': correctPosition.x,
        'y': correctPosition.y,
      },
      'title': title,
      'isPrePlaced': isPrePlaced,
    };
  }
}