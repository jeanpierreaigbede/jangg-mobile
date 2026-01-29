class UserVideoProgress {
  final String userId;
  final String courseId;
  final String videoId;
  final bool isCompleted;
  final int watchProgress; // in seconds
  final DateTime? completedAt;
  final bool isUnlocked; // unlocked via payment

  UserVideoProgress({
    required this.userId,
    required this.courseId,
    required this.videoId,
    required this.isCompleted,
    required this.watchProgress,
    this.completedAt,
    this.isUnlocked = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'courseId': courseId,
      'videoId': videoId,
      'isCompleted': isCompleted,
      'watchProgress': watchProgress,
      'completedAt': completedAt?.toIso8601String(),
      'isUnlocked': isUnlocked,
    };
  }

  factory UserVideoProgress.fromJson(Map<String, dynamic> json) {
    return UserVideoProgress(
      userId: json['userId'] as String,
      courseId: json['courseId'] as String,
      videoId: json['videoId'] as String,
      isCompleted: json['isCompleted'] as bool,
      watchProgress: json['watchProgress'] as int,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      isUnlocked: json['isUnlocked'] as bool? ?? false,
    );
  }
}







