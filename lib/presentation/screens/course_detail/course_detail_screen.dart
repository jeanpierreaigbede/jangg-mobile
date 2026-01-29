import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../data/models/course_model.dart';
import '../../providers/course_provider.dart';

class CourseDetailScreen extends ConsumerStatefulWidget {
  final String courseId;

  const CourseDetailScreen({
    super.key,
    required this.courseId,
  });

  @override
  ConsumerState<CourseDetailScreen> createState() =>
      _CourseDetailScreenState();
}

class _CourseDetailScreenState extends ConsumerState<CourseDetailScreen> {
  String? _currentVideoId;
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeCurrentVideo();
    });
  }

  void _initializeCurrentVideo() {
    final course = ref.read(courseByIdProvider(widget.courseId));
    final progress = ref.read(userProgressProvider);
    
    if (course != null) {
      final currentVideo = progress.getCurrentVideo(widget.courseId, course.videos);
      if (currentVideo != null) {
        setState(() {
          _currentVideoId = currentVideo.id;
        });
        _initializePlayer(currentVideo.videoUrl);
      } else {
        _initializePlayer(course.videos.first.videoUrl);
      }
    }
  }

  Future<void> _initializePlayer(String videoUrl) async {
    try {
      _videoPlayerController?.dispose();
      _chewieController?.dispose();

      _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
      await _videoPlayerController!.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: true,
        looping: false,
        allowFullScreen: false,
        allowMuting: true,
        showControls: true,
        aspectRatio: 9 / 16, // Vertical TikTok format
        materialProgressColors: ChewieProgressColors(
          playedColor: AppColors.primary,
          handleColor: AppColors.primary,
          backgroundColor: AppColors.white.withValues(alpha: 0.3),
          bufferedColor: AppColors.white.withValues(alpha: 0.2),
        ),
      );

      // Listen for video completion
      _videoPlayerController!.addListener(_onVideoPositionChanged);

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading video: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _switchVideo(String videoId, String videoUrl) {
    _videoPlayerController?.removeListener(_onVideoPositionChanged);
    setState(() {
      _currentVideoId = videoId;
      _isInitialized = false;
    });
    _initializePlayer(videoUrl);
  }

  void _handleLockedVideoTap(String videoId, CourseModel course) async {
    // Navigate to payment screen
    final result = await context.push<bool>(
      '/payment/${widget.courseId}/$videoId',
      extra: {
        'courseTitle': course.title,
        'coursePrice': 95.0,
      },
    );

    // If payment was successful, unlock all videos and switch to the selected one
    if (result == true && mounted) {
      // Unlock all videos in the course
      ref.read(userProgressProvider.notifier).unlockAllVideos(
        widget.courseId,
        course.videos,
      );

      // Find the video and switch to it
      final video = course.videos.firstWhere((v) => v.id == videoId);
      _switchVideo(videoId, video.videoUrl);
    }
  }

  void _onVideoPositionChanged() {
    if (_videoPlayerController != null &&
        _videoPlayerController!.value.isInitialized &&
        _currentVideoId != null) {
      final position = _videoPlayerController!.value.position;
      final duration = _videoPlayerController!.value.duration;

      // Mark video as completed when 95% watched
      if (duration.inMilliseconds > 0 &&
          position.inMilliseconds >= duration.inMilliseconds * 0.95) {
        ref.read(userProgressProvider.notifier).markVideoCompleted(
              widget.courseId,
              _currentVideoId!,
            );
      }
    }
  }

  @override
  void dispose() {
    _videoPlayerController?.removeListener(_onVideoPositionChanged);
    _chewieController?.dispose();
    _videoPlayerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final course = ref.watch(courseByIdProvider(widget.courseId));
    final progress = ref.watch(userProgressProvider);

    if (course == null) {
      return Scaffold(
        backgroundColor: AppColors.black,
        body: Center(
          child: Text(
            'Course not found',
            style: GoogleFonts.roboto(
              color: AppColors.white,
            ),
          ),
        ),
      );
    }

    final currentVideoId = _currentVideoId ?? course.videos.first.id;
    final currentVideoData = course.videos.firstWhere(
      (v) => v.id == currentVideoId,
      orElse: () => course.videos.first,
    );

    return Scaffold(
      backgroundColor: AppColors.black,
      body: Stack(
        children: [
          // Full screen vertical video player
          if (_isInitialized && _chewieController != null)
            SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: Chewie(controller: _chewieController!),
            )
          else
            Container(
              color: AppColors.black,
              child: const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              ),
            ),

          // Back button and Home button overlay
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Back button
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.black.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: AppColors.white,
                    ),
                    onPressed: () {
                      // Check if we can pop, otherwise navigate to home
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/home');
                      }
                    },
                  ),
                ),
                // Home button
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.black.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.home,
                      color: AppColors.white,
                    ),
                    onPressed: () => context.go('/home'),
                  ),
                ),
              ],
            ),
          ),

          // Video info overlay at bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppColors.black.withValues(alpha: 0.9),
                    AppColors.black.withValues(alpha: 0.7),
                    Colors.transparent,
                  ],
                ),
              ),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Video title
                    Text(
                      currentVideoData.title,
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    
                    // Course title
                    Text(
                      course.title,
                      style: GoogleFonts.roboto(
                        fontSize: 14,
                        color: AppColors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Video list horizontal scroll
                    SizedBox(
                      height: 80,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: course.videos.length,
                        itemBuilder: (context, index) {
                          final video = course.videos[index];
                          final isUnlocked = progress.isVideoUnlocked(
                            widget.courseId,
                            video.id,
                            course.videos,
                          );
                          final isCompleted = progress.isVideoCompleted(
                            widget.courseId,
                            video.id,
                          );
                          final isCurrent = video.id == currentVideoId;

                          return GestureDetector(
                            onTap: isUnlocked
                                ? () => _switchVideo(video.id, video.videoUrl)
                                : () => _handleLockedVideoTap(video.id, course),
                            child: Container(
                              width: 120,
                              margin: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isCurrent
                                      ? AppColors.primary
                                      : AppColors.white.withValues(alpha: 0.3),
                                  width: isCurrent ? 2 : 1,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    // Thumbnail
                                    video.thumbnailUrl != null
                                        ? Image.network(
                                            video.thumbnailUrl!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              return Container(
                                                color: AppColors.lightGrey,
                                                child: const Icon(
                                                  Icons.video_library,
                                                  color: AppColors.textSecondary,
                                                ),
                                              );
                                            },
                                          )
                                        : Container(
                                            color: AppColors.lightGrey,
                                            child: const Icon(
                                              Icons.video_library,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),

                                    // Overlay
                                    Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.black.withValues(
                                          alpha: isUnlocked ? 0.3 : 0.7,
                                        ),
                                      ),
                                      child: Center(
                                        child: Icon(
                                          isUnlocked
                                              ? (isCompleted
                                                  ? Icons.check_circle
                                                  : Icons.play_circle_outline)
                                              : Icons.lock,
                                          color: AppColors.white,
                                          size: 24,
                                        ),
                                      ),
                                    ),

                                    // Video number
                                    Positioned(
                                      top: 4,
                                      left: 4,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.black.withValues(alpha: 0.7),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          '${video.order}',
                                          style: GoogleFonts.roboto(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
