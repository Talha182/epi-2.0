class SpotImage {
  final String imageUrl;
  final List<SpotPosition> positions;

  SpotImage({
    required this.imageUrl,
    required this.positions,
  });

  factory SpotImage.fromJson(Map<String, dynamic> json) {
    return SpotImage(
      imageUrl: json['imageUrl'],
      positions: (json['positions'] as List)
          .map((e) => SpotPosition.fromJson(e))
          .toList(),
    );
  }

  // Add toJson method
  Map<String, dynamic> toJson() {
    return {
      'imageUrl': imageUrl,
      'positions': positions.map((e) => e.toJson()).toList(),
    };
  }
}
class SpotPosition {
  final double x;
  final double y;
  final String title;
  final String description;

  SpotPosition({
    required this.x,
    required this.y,
    required this.title,
    required this.description,
  });

  factory SpotPosition.fromJson(Map<String, dynamic> json) {
    return SpotPosition(
      x: json['x'].toDouble(),
      y: json['y'].toDouble(),
      title: json['title'],
      description: json['description'],
    );
  }

  // Add toJson method
  Map<String, dynamic> toJson() {
    return {
      'x': x,
      'y': y,
      'title': title,
      'description': description,
    };
  }
}