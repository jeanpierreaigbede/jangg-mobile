import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../providers/course_provider.dart';
import '../../providers/generated_course_provider.dart';
import '../../../data/models/generated_course_model.dart';

class CourseOverviewScreen extends ConsumerStatefulWidget {
  final String courseId;

  const CourseOverviewScreen({
    super.key,
    required this.courseId,
  });

  @override
  ConsumerState<CourseOverviewScreen> createState() => _CourseOverviewScreenState();
}

class _CourseOverviewScreenState extends ConsumerState<CourseOverviewScreen> {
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
      if (course == null) {
        setState(() {
          _hasError = true;
        });
        return;
      }

      // Use intro video if available, otherwise use first video
      final videoUrl = course.introVideoUrl ?? course.videos.first.videoUrl;

      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(videoUrl),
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
        aspectRatio: 9 / 16, // Vertical TikTok format
        materialProgressColors: ChewieProgressColors(
          playedColor: AppColors.primary,
          handleColor: AppColors.primary,
          backgroundColor: AppColors.white.withValues(alpha: 0.3),
          bufferedColor: AppColors.white.withValues(alpha: 0.2),
        ),
      );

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

  void _navigateToCourse() {
    if (mounted) {
      context.go('/course/${widget.courseId}');
    }
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _videoPlayerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final course = ref.watch(courseByIdProvider(widget.courseId));
    final generatedCourseAsync = ref.watch(generatedCourseProvider);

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

    return Scaffold(
      backgroundColor: AppColors.black,
      body: Stack(
        children: [
          // Full screen video player (TikTok style)
          SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: _buildVideoPlayer(),
          ),

          // Back button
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
                onPressed: () {
                  // Check if we can pop, otherwise navigate to onboarding
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/onboarding-personalize');
                  }
                },
              ),
            ),
          ),

          // Draggable Bottom Sheet
          DraggableScrollableSheet(
            initialChildSize: 0.3,
            minChildSize: 0.2,
            maxChildSize: 0.8,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Column(
                  children: [
                    // Drag handle
                    Container(
                      margin: const EdgeInsets.only(top: 12, bottom: 8),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.lightGrey,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),

                    // Scrollable content
                    Expanded(
                      child: generatedCourseAsync.when(
                        data: (generatedCourse) {
                          if (generatedCourse == null) {
                            return _buildLoadingContent();
                          }
                          return _buildCourseContent(scrollController, generatedCourse);
                        },
                        loading: () => _buildLoadingContent(),
                        error: (error, stack) => _buildErrorContent(error),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCourseContent(ScrollController scrollController, GeneratedCourseModel generatedCourse) {
    // Parse course content from markdown-like text
    final courseContent = _parseCourseContent(generatedCourse.course);
    
    // Get course from provider as fallback for title
    final course = ref.read(courseByIdProvider(widget.courseId));
    final displayTitle = (courseContent['title'] != null && 
                         courseContent['title'].toString().isNotEmpty)
        ? courseContent['title'].toString()
        : (course?.title ?? 'Course');
    
    return SingleChildScrollView(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Course Title
          Text(
            displayTitle,
            style: GoogleFonts.montserrat(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),

          // Course Description (Overview)
          if (courseContent['overview'] != null && courseContent['overview']!.isNotEmpty) ...[
            Text(
              courseContent['overview']!,
              style: GoogleFonts.roboto(
                fontSize: 16,
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Course Content
          if (courseContent['content'] != null && courseContent['content']!.isNotEmpty) ...[
            Text(
              'Course Content',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            ...courseContent['content']!.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.play_circle_outline, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            )),
            const SizedBox(height: 16),
          ],

          // Course Modules
          if (courseContent['modules'] != null && courseContent['modules']!.isNotEmpty) ...[
            Text(
              'Course Modules',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            ...courseContent['modules']!.map((module) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(Icons.play_circle_outline, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      module,
                      style: GoogleFonts.roboto(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            )),
            const SizedBox(height: 16),
          ],

          // Course Format
          if (courseContent['format'] != null && courseContent['format']!.isNotEmpty) ...[
            Text(
              'Course Format',
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            ...courseContent['format']!.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: GoogleFonts.roboto(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            )),
            const SizedBox(height: 16),
          ],

          // Course Duration
          if (courseContent['duration'] != null) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.access_time, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Text(
                    'Duration: ${courseContent['duration']}',
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Start Course Button
          AppButton(
            text: 'Start Course',
            onPressed: _navigateToCourse,
            type: AppButtonType.primary,
            isFullWidth: true,
            size: AppButtonSize.large,
            icon: Icons.play_arrow,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Map<String, dynamic> _parseCourseContent(String courseText) {
    final Map<String, dynamic> parsed = {
      'title': '',
      'overview': '',
      'content': <String>[],
      'modules': <String>[],
      'format': <String>[],
      'duration': '',
    };

    final lines = courseText.split('\n');
    String currentSection = '';
    bool inOverview = false;
    bool titleFound = false;
    
    for (var i = 0; i < lines.length; i++) {
      var line = lines[i].trim();
      if (line.isEmpty) continue;

      // Parse title - look for various title formats
      if (!titleFound) {
        // Format 1: "**Course Title: ...**"
        if (line.contains('**Course Title:') || line.contains('Course Title:')) {
          titleFound = true;
          parsed['title'] = line
              .replaceAll(RegExp(r'\*\*Course Title:\s*'), '')
              .replaceAll(RegExp(r'Course Title:\s*'), '')
              .replaceAll('**', '')
              .trim();
          continue;
        }
        // Format 2: "**Title: ...**" or "Title: ..."
        else if (line.contains(RegExp(r'\*\*Title:\s*', caseSensitive: false)) || 
                 line.contains(RegExp(r'^Title:\s*', caseSensitive: false))) {
          titleFound = true;
          parsed['title'] = line
              .replaceAll(RegExp(r'\*\*Title:\s*', caseSensitive: false), '')
              .replaceAll(RegExp(r'^Title:\s*', caseSensitive: false), '')
              .replaceAll('**', '')
              .trim();
          continue;
        }
        // Format 3: First line that looks like a title (starts with # or is a standalone bold line)
        else if (i == 0 && (line.startsWith('#') || line.startsWith('**') && line.endsWith('**'))) {
          titleFound = true;
          parsed['title'] = line
              .replaceAll('#', '')
              .replaceAll('**', '')
              .trim();
          continue;
        }
        // Format 4: First non-empty line that doesn't start with common section headers
        else if (i == 0 && !line.toLowerCase().contains('overview') && 
                 !line.toLowerCase().contains('content') && 
                 !line.toLowerCase().contains('module') &&
                 !line.toLowerCase().contains('format') &&
                 !line.toLowerCase().contains('duration')) {
          titleFound = true;
          parsed['title'] = line.replaceAll('**', '').trim();
          continue;
        }
      }
      
      // Parse overview - look for "**Course Overview:**"
      if (line.contains('**Course Overview:**') || line.contains('Course Overview:')) {
        inOverview = true;
        currentSection = 'overview';
        // Get text after "**Course Overview:**"
        final overviewText = line
            .replaceAll('**Course Overview:**', '')
            .replaceAll('Course Overview:', '')
            .replaceAll('**', '')
            .trim();
        if (overviewText.isNotEmpty) {
          parsed['overview'] = overviewText;
        }
        continue;
      }
      
      // Stop overview when we hit the next major section
      if (inOverview && (line.startsWith('**Course Content:**') || 
          line.startsWith('**Course Modules:**') || 
          line.startsWith('**Course Format:**') ||
          line.startsWith('**Course Duration:**'))) {
        inOverview = false;
        currentSection = '';
      }
      
      // Continue building overview if we're in overview section
      if (inOverview && !line.startsWith('**') && !line.startsWith('Course Content') && !line.startsWith('Course Modules')) {
        if (parsed['overview'].toString().isNotEmpty) {
          parsed['overview'] = '${parsed['overview']} $line';
        } else {
          parsed['overview'] = line;
        }
        continue;
      }
      
      // Parse content
      if (line.startsWith('**Course Content:**') || line.startsWith('Course Content:')) {
        currentSection = 'content';
        continue;
      }
      // Parse modules
      else if (line.startsWith('**Course Modules:**') || line.startsWith('Course Modules:')) {
        currentSection = 'modules';
        continue;
      }
      // Parse format
      else if (line.startsWith('**Course Format:**') || line.startsWith('Course Format:')) {
        currentSection = 'format';
        continue;
      }
      // Parse duration
      else if (line.contains('**Course Duration:**') || line.contains('Course Duration:')) {
        parsed['duration'] = line
            .replaceAll('**Course Duration:**', '')
            .replaceAll('Course Duration:', '')
            .replaceAll('**', '')
            .trim();
        continue;
      }
      // Parse course items (Course 1:, Course 2:, etc.)
      else if (line.startsWith('**Course ') && line.contains(':') && !line.contains('Title') && !line.contains('Overview')) {
        final courseMatch = RegExp(r'\*\*Course (\d+):\s*(.+?)\*\*').firstMatch(line);
        if (courseMatch != null) {
          (parsed['content'] as List<String>).add('${courseMatch.group(1)}. ${courseMatch.group(2)}');
        }
        continue;
      }
      // Parse bullet points
      else if (line.startsWith('* ')) {
        final content = line.replaceAll('* ', '').trim();
        if (currentSection == 'modules' || currentSection == 'format') {
          (parsed[currentSection] as List<String>).add(content);
        } else if (currentSection == 'content') {
          (parsed['content'] as List<String>).add(content);
        }
        continue;
      }
      // Parse course content items (lines that describe course content)
      else if (currentSection == 'content' && !line.startsWith('**') && !line.startsWith('*')) {
        if (line.isNotEmpty && !line.contains('Course')) {
          (parsed['content'] as List<String>).add(line);
        }
      }
    }

    // Clean up overview - remove extra spaces and trim
    if (parsed['overview'] != null && parsed['overview'].toString().isNotEmpty) {
      parsed['overview'] = (parsed['overview'] as String)
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
    }
    
    // Clean up title
    if (parsed['title'] != null && parsed['title'].toString().isNotEmpty) {
      parsed['title'] = (parsed['title'] as String).trim();
    }

    return parsed;
  }

  Widget _buildLoadingContent() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildErrorContent(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 48),
            const SizedBox(height: 16),
            Text(
              'Error loading course',
              style: GoogleFonts.roboto(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: GoogleFonts.roboto(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoPlayer() {
    if (_hasError) {
      return Container(
        color: AppColors.black,
        child: Center(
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
                'Error loading video',
                style: GoogleFonts.roboto(
                  color: AppColors.white,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized || _chewieController == null) {
      return Container(
        color: AppColors.black,
        child: const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
          ),
        ),
      );
    }

    return Container(
      color: AppColors.black,
      child: Center(
        child: AspectRatio(
          aspectRatio: 9 / 16,
          child: Chewie(controller: _chewieController!),
        ),
      ),
    );
  }
}
