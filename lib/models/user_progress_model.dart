
class UserProgress {
  final int userId;
  final int moduleId;
  final int contentId;
  final double progress;

  UserProgress({
    required this.userId,
    required this.moduleId,
    required this.contentId,
    required this.progress,
  });

  UserProgress copyWith({
    int? userId,
    int? moduleId,
    int? contentId,
    double? progress,
  }) {
    return UserProgress(
      userId: userId ?? this.userId,
      moduleId: moduleId ?? this.moduleId,
      contentId: contentId ?? this.contentId,
      progress: progress ?? this.progress,
    );
  }
}
