class CourseModel {
  final String id;
  final String title;
  final String description;
  final String? thumbnailUrl;
  final String level; // 'beginner', 'intermediate', 'advanced'
  final int totalDuration; // in minutes
  final int pointsReward;
  final String category;
  final List<VideoModel> videos;
  final String? introVideoUrl; // Video introductive pour l'écran TikTok

  CourseModel({
    required this.id,
    required this.title,
    required this.description,
    this.thumbnailUrl,
    required this.level,
    required this.totalDuration,
    required this.pointsReward,
    required this.category,
    required this.videos,
    this.introVideoUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'thumbnailUrl': thumbnailUrl,
      'level': level,
      'totalDuration': totalDuration,
      'pointsReward': pointsReward,
      'category': category,
      'videos': videos.map((v) => v.toJson()).toList(),
      'introVideoUrl': introVideoUrl,
    };
  }

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      level: json['level'] as String,
      totalDuration: json['totalDuration'] as int,
      pointsReward: json['pointsReward'] as int,
      category: json['category'] as String,
      videos: (json['videos'] as List)
          .map((v) => VideoModel.fromJson(v as Map<String, dynamic>))
          .toList(),
      introVideoUrl: json['introVideoUrl'] as String?,
    );
  }
}

class VideoModel {
  final String id;
  final String courseId;
  final String title;
  final String? description;
  final String videoUrl;
  final String? thumbnailUrl;
  final int duration; // in seconds
  final int order; // Ordre dans le cours

  VideoModel({
    required this.id,
    required this.courseId,
    required this.title,
    this.description,
    required this.videoUrl,
    this.thumbnailUrl,
    required this.duration,
    required this.order,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseId': courseId,
      'title': title,
      'description': description,
      'videoUrl': videoUrl,
      'thumbnailUrl': thumbnailUrl,
      'duration': duration,
      'order': order,
    };
  }

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    return VideoModel(
      id: json['id'] as String,
      courseId: json['courseId'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      videoUrl: json['videoUrl'] as String,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      duration: json['duration'] as int,
      order: json['order'] as int,
    );
  }
}








