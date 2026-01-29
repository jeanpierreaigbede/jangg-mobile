import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/auth_provider.dart';
import '../../providers/course_provider.dart';

class CourseIntroScreen extends ConsumerStatefulWidget {
  final String courseId;

  const CourseIntroScreen({
    super.key,
    required this.courseId,
  });

  @override
  ConsumerState<CourseIntroScreen> createState() => _CourseIntroScreenState();
}

class _CourseIntroScreenState extends ConsumerState<CourseIntroScreen> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  bool _isInitialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializePlayer();
    });
  }

  Future<void> _initializePlayer() async {
    try {
      final course = ref.read(courseByIdProvider(widget.courseId));
      if (course == null || course.introVideoUrl == null) {
        // Pas de vidéo intro, aller directement au cours
        _navigateToCourse();
        return;
      }

      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(course.introVideoUrl!),
      );

      await _videoPlayerController!.initialize().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Video initialization timeout');
        },
      );

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: true,
        looping: false,
        allowFullScreen: false,
        allowMuting: true,
        showControls: true,
        aspectRatio: 9 / 16, // Format vertical style TikTok
        materialProgressColors: ChewieProgressColors(
          playedColor: AppColors.primary,
          handleColor: AppColors.primary,
          backgroundColor: AppColors.lightGrey,
          bufferedColor: AppColors.lightGrey.withValues(alpha: 0.5),
        ),
      );

      // Écouter la fin de la vidéo
      _videoPlayerController!.addListener(_onVideoEnd);

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
      });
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

  void _onVideoEnd() {
    if (_videoPlayerController != null &&
        _videoPlayerController!.value.isInitialized &&
        _videoPlayerController!.value.position >= _videoPlayerController!.value.duration) {
      _navigateToCourse();
    }
  }

  void _navigateToCourse() {
    if (mounted) {
      context.replace('/course/${widget.courseId}');
    }
  }

  @override
  void dispose() {
    _videoPlayerController?.removeListener(_onVideoEnd);
    _chewieController?.dispose();
    _videoPlayerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final course = ref.watch(courseByIdProvider(widget.courseId));

    if (course == null) {
      return Scaffold(
        body: Center(
          child: Text(
            'Course not found',
            style: GoogleFonts.roboto(),
          ),
        ),
      );
    }

    if (_hasError || course.introVideoUrl == null) {
      return Scaffold(
        backgroundColor: AppColors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: AppColors.error,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                'Error loading intro video',
                style: GoogleFonts.roboto(
                  color: AppColors.white,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _navigateToCourse,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                child: Text(
                  'Continue to Course',
                  style: GoogleFonts.roboto(
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Video Player - Full Screen
            if (_isInitialized && _chewieController != null)
              SizedBox(
                width: double.infinity,
                height: double.infinity,
                child: Chewie(controller: _chewieController!),
              )
            else
              const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              ),

            // Back button (top left)
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              left: 16,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back,
                    color: AppColors.white,
                  ),
                  onPressed: () => context.pop(),
                ),
              ),
            ),

            // Start / Unlock button (top right)
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TextButton(
                  onPressed: _navigateToCourse,
                  child: Text(
                    'Start',
                    style: GoogleFonts.roboto(
                      color: AppColors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

            // Course Info Overlay (bottom)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: MediaQuery.of(context).size.height * 0.3,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppColors.black.withValues(alpha: 0.8),
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      course.title,
                      style: GoogleFonts.montserrat(
                        color: AppColors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      course.description,
                      style: GoogleFonts.roboto(
                        color: AppColors.white.withValues(alpha: 0.9),
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

