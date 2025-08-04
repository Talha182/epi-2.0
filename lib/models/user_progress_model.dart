// ✅ Updated UserProgress model to handle both content and tests
class UserProgress {
  final int userId;
  final int moduleId;
  final int? contentId; // ✅ Nullable for tests
  final int? testId; // ✅ Nullable for content
  final double progress;
  final bool isCompleted;
  final String type; // ✅ 'content' or 'test'

  UserProgress({
    required this.userId,
    required this.moduleId,
    this.contentId,
    this.testId,
    required this.progress,
    required this.isCompleted,
    required this.type,
  });

  UserProgress copyWith({
    int? userId,
    int? moduleId,
    int? contentId,
    int? testId,
    double? progress,
    bool? isCompleted,
    String? type,
  }) {
    return UserProgress(
      userId: userId ?? this.userId,
      moduleId: moduleId ?? this.moduleId,
      contentId: contentId ?? this.contentId,
      testId: testId ?? this.testId,
      progress: progress ?? this.progress,
      isCompleted: isCompleted ?? this.isCompleted,
      type: type ?? this.type,
    );
  }
}
