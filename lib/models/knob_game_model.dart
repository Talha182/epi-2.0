class KnobGameImage {
  final int? contentId; // Changed to nullable
  final String imageUrl;
  final String hotImageUrl;
  final String coldImageUrl;
  final bool isHeatSensitive;
  final String vaccineName;

  KnobGameImage({
    this.contentId, // Now optional
    required this.imageUrl,
    required this.hotImageUrl,
    required this.coldImageUrl,
    required this.isHeatSensitive,
    required this.vaccineName,
  });

  factory KnobGameImage.fromJson(Map<String, dynamic> json) {
    return KnobGameImage(
      contentId: json['contentId'] as int?, // Allow null
      imageUrl: json['imageUrl'] as String,
      hotImageUrl: json['hotImageUrl'] as String,
      coldImageUrl: json['coldImageUrl'] as String,
      isHeatSensitive: json['isHeatSensitive'] as bool,
      vaccineName: json['vaccineName'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'contentId': contentId,
      'imageUrl': imageUrl,
      'hotImageUrl': hotImageUrl,
      'coldImageUrl': coldImageUrl,
      'isHeatSensitive': isHeatSensitive,
      'vaccineName': vaccineName,
    };
  }

  // Add a method to create a copy with a contentId
  KnobGameImage withContentId(int contentId) {
    return KnobGameImage(
      contentId: contentId,
      imageUrl: imageUrl,
      hotImageUrl: hotImageUrl,
      coldImageUrl: coldImageUrl,
      isHeatSensitive: isHeatSensitive,
      vaccineName: vaccineName,
    );
  }
}