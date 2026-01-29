import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../providers/course_provider.dart';

class ContinueWatchingSection extends ConsumerWidget {
  const ContinueWatchingSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(mockCoursesProvider);
    final progress = ref.watch(userProgressProvider);

    // Filtrer les cours avec progression
    final coursesInProgress = courses.where((course) {
      return course.videos.any((video) {
        final key = '${course.id}_${video.id}';
        final videoProgress = progress.videoProgress[key];
        return videoProgress != null &&
            videoProgress.watchProgress > 0 &&
            !videoProgress.isCompleted;
      });
    }).toList();

    if (coursesInProgress.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Continue Watching',
            style: GoogleFonts.montserrat(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: coursesInProgress.length,
            itemBuilder: (context, index) {
              final course = coursesInProgress[index];
              final currentVideo = progress.getCurrentVideo(
                course.id,
                course.videos,
              );

              return GestureDetector(
                onTap: () {
                  context.push('/course-intro/${course.id}');
                },
                child: Container(
                  width: 160,
                  margin: const EdgeInsets.only(right: 12),
                  child: AppCard(
                    elevation: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Thumbnail
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                          child: Stack(
                            children: [
                              course.thumbnailUrl != null
                                  ? Image.network(
                                      course.thumbnailUrl!,
                                      width: double.infinity,
                                      height: 100,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          width: double.infinity,
                                          height: 100,
                                          color: AppColors.lightGrey,
                                          child: const Icon(
                                            Icons.video_library,
                                            color: AppColors.textSecondary,
                                          ),
                                        );
                                      },
                                    )
                                  : Container(
                                      width: double.infinity,
                                      height: 100,
                                      color: AppColors.lightGrey,
                                      child: const Icon(
                                        Icons.video_library,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                              // Play icon overlay
                              Positioned.fill(
                                child: Container(
                                  color: AppColors.black.withValues(alpha: 0.3),
                                  child: const Center(
                                    child: Icon(
                                      Icons.play_circle_filled,
                                      color: AppColors.white,
                                      size: 40,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Course Info
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                course.title,
                                style: GoogleFonts.roboto(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              if (currentVideo != null)
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      size: 12,
                                      color: AppColors.warning,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${course.pointsReward} pts',
                                      style: GoogleFonts.roboto(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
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
    );
  }
}








