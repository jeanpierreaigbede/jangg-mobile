import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_card.dart';

class CourseGridByCategory extends StatelessWidget {
  const CourseGridByCategory({super.key});

  // Mock courses data grouped by category
  static final Map<String, List<CourseItem>> _coursesByCategory = {
    'AI Basics': [
      CourseItem(
        id: '1',
        title: 'What is AI?',
        description: 'Introduction to Artificial Intelligence',
        level: 'Beginner',
        duration: '5 min',
        points: 100,
      ),
      CourseItem(
        id: '2',
        title: 'AI in Daily Life',
        description: 'How AI affects our everyday activities',
        level: 'Beginner',
        duration: '6 min',
        points: 120,
      ),
      CourseItem(
        id: '3',
        title: 'AI Tools Overview',
        description: 'Popular AI tools you can use today',
        level: 'Beginner',
        duration: '7 min',
        points: 150,
      ),
    ],
    'Business': [
      CourseItem(
        id: '4',
        title: 'AI for Small Business',
        description: 'How small businesses can use AI',
        level: 'Beginner',
        duration: '8 min',
        points: 150,
      ),
      CourseItem(
        id: '5',
        title: 'Finding Customers with AI',
        description: 'Use AI to find and attract customers',
        level: 'Intermediate',
        duration: '10 min',
        points: 200,
      ),
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _coursesByCategory.entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  entry.key,
                  style: GoogleFonts.montserrat(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Course Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: entry.value.length,
                itemBuilder: (context, index) {
                  return _buildCourseCard(context, entry.value[index]);
                },
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCourseCard(BuildContext context, CourseItem course) {
    return AppCard(
      onTap: () {
        context.push('/course-intro/${course.id}');
      },
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail
          Container(
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Center(
              child: Icon(
                Icons.play_circle_outline,
                size: 40,
                color: AppColors.primary,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Level Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      course.level,
                      style: GoogleFonts.roboto(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Title
                  Text(
                    course.title,
                    style: GoogleFonts.roboto(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Description
                  Expanded(
                    child: Text(
                      course.description,
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Footer
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 12,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            course.duration,
                            style: GoogleFonts.roboto(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 12,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${course.points}',
                            style: GoogleFonts.roboto(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CourseItem {
  final String id;
  final String title;
  final String description;
  final String level;
  final String duration;
  final int points;

  CourseItem({
    required this.id,
    required this.title,
    required this.description,
    required this.level,
    required this.duration,
    required this.points,
  });
}

