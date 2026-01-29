import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/course_model.dart';
import '../../data/models/user_progress_model.dart';
import '../../core/services/storage_service.dart';

// Mock data - sera remplacé par des données réelles depuis l'API
final mockCoursesProvider = Provider<List<CourseModel>>((ref) {
  return [
    CourseModel(
      id: 'course-1',
      title: 'Javascript Basics',
      description: 'Learn the fundamentals of JavaScript programming',
      thumbnailUrl: 'https://images.unsplash.com/photo-1579468118864-1b9ea3c0db4a?w=800',
      level: 'beginner',
      totalDuration: 45,
      pointsReward: 100,
      category: 'Programming',
      introVideoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
      videos: [
        VideoModel(
          id: 'video-1-1',
          courseId: 'course-1',
          title: 'Introduction to JavaScript',
          description: 'Learn what JavaScript is and why it matters',
          videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
          duration: 300,
          order: 1,
        ),
        VideoModel(
          id: 'video-1-2',
          courseId: 'course-1',
          title: 'Variables and Data Types',
          description: 'Understanding variables in JavaScript',
          videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
          duration: 420,
          order: 2,
        ),
        VideoModel(
          id: 'video-1-3',
          courseId: 'course-1',
          title: 'Functions and Control Flow',
          description: 'Learn how to write functions',
          videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
          duration: 360,
          order: 3,
        ),
      ],
    ),
    CourseModel(
      id: 'course-2',
      title: 'Graphics Design',
      description: 'Master the art of graphic design',
      thumbnailUrl: 'https://images.unsplash.com/photo-1561070791-2526d30994b5?w=800',
      level: 'intermediate',
      totalDuration: 60,
      pointsReward: 150,
      category: 'Design',
      introVideoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
      videos: [
        VideoModel(
          id: 'video-2-1',
          courseId: 'course-2',
          title: 'Design Principles',
          description: 'Understanding basic design principles',
          videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
          duration: 480,
          order: 1,
        ),
        VideoModel(
          id: 'video-2-2',
          courseId: 'course-2',
          title: 'Color Theory',
          description: 'Master color combinations',
          videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
          duration: 540,
          order: 2,
        ),
      ],
    ),
    CourseModel(
      id: 'course-3',
      title: 'Machine Learning',
      description: 'Introduction to Machine Learning',
      thumbnailUrl: 'https://images.unsplash.com/photo-1555949963-aa79dcee981c?w=800',
      level: 'beginner',
      totalDuration: 90,
      pointsReward: 200,
      category: 'AI/ML',
      introVideoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
      videos: [
        VideoModel(
          id: 'video-3-1',
          courseId: 'course-3',
          title: 'What is Machine Learning?',
          description: 'Understanding ML basics',
          videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
          duration: 600,
          order: 1,
        ),
        VideoModel(
          id: 'video-3-2',
          courseId: 'course-3',
          title: 'Neural Networks',
          description: 'Introduction to neural networks',
          videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
          duration: 720,
          order: 2,
        ),
      ],
    ),
  ];
});

// Provider pour obtenir un cours par ID
final courseByIdProvider = Provider.family<CourseModel?, String>((ref, courseId) {
  final courses = ref.watch(mockCoursesProvider);
  return courses.firstWhere(
    (course) => course.id == courseId,
    orElse: () => throw Exception('Course not found'),
  );
});

// Provider pour la progression de l'utilisateur
class UserProgressState {
  final Map<String, UserVideoProgress> videoProgress; // key: 'courseId_videoId'

  UserProgressState({Map<String, UserVideoProgress>? videoProgress})
      : videoProgress = videoProgress ?? {};

  UserProgressState copyWith({
    Map<String, UserVideoProgress>? videoProgress,
  }) {
    return UserProgressState(
      videoProgress: videoProgress ?? this.videoProgress,
    );
  }

  bool isVideoCompleted(String courseId, String videoId) {
    final key = '${courseId}_$videoId';
    return videoProgress[key]?.isCompleted ?? false;
  }

  bool isVideoUnlocked(String courseId, String videoId, List<VideoModel> videos) {
    final video = videos.firstWhere((v) => v.id == videoId);
    
    // La première vidéo est toujours débloquée
    if (video.order == 1) return true;
    
    // Vérifier si la vidéo est débloquée via paiement
    final key = '${courseId}_$videoId';
    final videoProgressData = videoProgress[key];
    if (videoProgressData?.isUnlocked == true) {
      return true;
    }
    
    // À partir de la vidéo 2, un paiement est requis
    // La vidéo précédente doit être complétée ET la vidéo actuelle doit être débloquée via paiement
    if (video.order >= 2) {
      // Vérifier si la vidéo précédente est complétée
      final previousVideo = videos.firstWhere(
        (v) => v.order == video.order - 1,
        orElse: () => videos.first,
      );
      
      // La vidéo précédente doit être complétée
      if (!isVideoCompleted(courseId, previousVideo.id)) {
        return false;
      }
      
      // La vidéo actuelle nécessite un paiement pour être débloquée
      return videoProgressData?.isUnlocked == true;
    }
    
    return false;
  }

  VideoModel? getCurrentVideo(String courseId, List<VideoModel> videos) {
    // Trouver la première vidéo non complétée
    for (final video in videos) {
      if (!isVideoCompleted(courseId, video.id)) {
        return video;
      }
    }
    // Toutes les vidéos sont complétées, retourner la dernière
    return videos.isNotEmpty ? videos.last : null;
  }
}

class UserProgressNotifier extends StateNotifier<UserProgressState> {
  UserProgressNotifier() : super(UserProgressState()) {
    _loadProgress();
  }

  void _loadProgress() {
    // Charger depuis le stockage local
    final progressData = StorageService.read<Map<String, dynamic>>('user_video_progress');
    if (progressData != null) {
      final progress = <String, UserVideoProgress>{};
      progressData.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          progress[key] = UserVideoProgress.fromJson(value);
        }
      });
      state = UserProgressState(videoProgress: progress);
    }
  }

  void _saveProgress() {
    final progressData = <String, dynamic>{};
    state.videoProgress.forEach((key, value) {
      progressData[key] = value.toJson();
    });
    StorageService.write('user_video_progress', progressData);
  }

  void markVideoCompleted(String courseId, String videoId) {
    final key = '${courseId}_$videoId';
    final userId = StorageService.userId ?? 'guest';
    
    final updatedProgress = Map<String, UserVideoProgress>.from(state.videoProgress);
    final existing = updatedProgress[key];
    updatedProgress[key] = UserVideoProgress(
      userId: userId,
      courseId: courseId,
      videoId: videoId,
      isCompleted: true,
      watchProgress: existing?.watchProgress ?? 0,
      completedAt: DateTime.now(),
      isUnlocked: existing?.isUnlocked ?? false,
    );
    
    state = state.copyWith(videoProgress: updatedProgress);
    _saveProgress();
  }

  void updateVideoProgress(String courseId, String videoId, int progressSeconds) {
    final key = '${courseId}_$videoId';
    final userId = StorageService.userId ?? 'guest';
    
    final updatedProgress = Map<String, UserVideoProgress>.from(state.videoProgress);
    final existing = updatedProgress[key];
    
    updatedProgress[key] = UserVideoProgress(
      userId: userId,
      courseId: courseId,
      videoId: videoId,
      isCompleted: existing?.isCompleted ?? false,
      watchProgress: progressSeconds,
      completedAt: existing?.completedAt,
      isUnlocked: existing?.isUnlocked ?? false,
    );
    
    state = state.copyWith(videoProgress: updatedProgress);
    _saveProgress();
  }

  void unlockVideo(String courseId, String videoId) {
    final key = '${courseId}_$videoId';
    final userId = StorageService.userId ?? 'guest';
    
    final updatedProgress = Map<String, UserVideoProgress>.from(state.videoProgress);
    final existing = updatedProgress[key];
    
    // Mark video as unlocked (not completed, but accessible)
    updatedProgress[key] = UserVideoProgress(
      userId: userId,
      courseId: courseId,
      videoId: videoId,
      isCompleted: existing?.isCompleted ?? false,
      watchProgress: existing?.watchProgress ?? 0,
      completedAt: existing?.completedAt,
      isUnlocked: true, // Mark as unlocked via payment
    );
    
    state = state.copyWith(videoProgress: updatedProgress);
    _saveProgress();
  }

  void unlockAllVideos(String courseId, List<VideoModel> videos) {
    final userId = StorageService.userId ?? 'guest';
    final updatedProgress = Map<String, UserVideoProgress>.from(state.videoProgress);
    
    // Unlock all videos in the course
    for (final video in videos) {
      final key = '${courseId}_${video.id}';
      final existing = updatedProgress[key];
      
      updatedProgress[key] = UserVideoProgress(
        userId: userId,
        courseId: courseId,
        videoId: video.id,
        isCompleted: existing?.isCompleted ?? false,
        watchProgress: existing?.watchProgress ?? 0,
        completedAt: existing?.completedAt,
        isUnlocked: true, // Mark as unlocked via payment
      );
    }
    
    state = state.copyWith(videoProgress: updatedProgress);
    _saveProgress();
  }
}

final userProgressProvider =
    StateNotifierProvider<UserProgressNotifier, UserProgressState>((ref) {
  return UserProgressNotifier();
});







