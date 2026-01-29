import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import 'package:google_fonts/google_fonts.dart';

class FeaturedCoursesCarousel extends StatefulWidget {
  const FeaturedCoursesCarousel({super.key});

  @override
  State<FeaturedCoursesCarousel> createState() =>
      _FeaturedCoursesCarouselState();
}

class _FeaturedCoursesCarouselState extends State<FeaturedCoursesCarousel> {
  int _currentIndex = 0;
  final CarouselSliderController _carouselController =
      CarouselSliderController();

  // Mock featured courses data
  final List<FeaturedCourse> _featuredCourses = [
    FeaturedCourse(
      id: '1',
      title: 'Introduction to AI',
      description: 'Learn the basics of Artificial Intelligence',
      thumbnailUrl: '',
      level: 'Beginner',
      duration: '5 min',
      points: 100,
    ),
    FeaturedCourse(
      id: '2',
      title: 'AI Tools for Business',
      description: 'Discover AI tools that can help your business grow',
      thumbnailUrl: '',
      level: 'Beginner',
      duration: '7 min',
      points: 150,
    ),
    FeaturedCourse(
      id: '3',
      title: 'Finding Funding with AI',
      description: 'Use AI to find funding opportunities',
      thumbnailUrl: '',
      level: 'Intermediate',
      duration: '8 min',
      points: 200,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Featured Courses',
            style: GoogleFonts.montserrat(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 16),
        CarouselSlider.builder(
          carouselController: _carouselController,
          itemCount: _featuredCourses.length,
          itemBuilder: (context, index, realIndex) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: _buildCourseCard(_featuredCourses[index]),
            );
          },
          options: CarouselOptions(
            height: 300,
            viewportFraction: 0.9,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 800),
            autoPlayCurve: Curves.fastOutSlowIn,
            enlargeCenterPage: true,
            onPageChanged: (index, reason) {
              setState(() {
                _currentIndex = index;
              });
            },
          ),
        ),
        const SizedBox(height: 16),
        // Dot Indicators
        Center(
          child: AnimatedSmoothIndicator(
            activeIndex: _currentIndex,
            count: _featuredCourses.length,
            effect: const WormEffect(
              activeDotColor: AppColors.primary,
              dotColor: AppColors.lightGrey,
              dotHeight: 8,
              dotWidth: 8,
              spacing: 8,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCourseCard(FeaturedCourse course) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
            spreadRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              context.push('/course-intro/${course.id}');
            },
            child: Stack(
              children: [
                // Thumbnail Image
                Container(
                  height: 300,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    image: course.thumbnailUrl.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(course.thumbnailUrl),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: course.thumbnailUrl.isEmpty
                      ? Center(
                          child: Icon(
                            Icons.image_outlined,
                            size: 64,
                            color: AppColors.primary,
                          ),
                        )
                      : null,
                ),
                // Gradient Overlay
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.3),
                          Colors.black.withValues(alpha: 0.8),
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ),
                // Content Overlay
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Level Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            course.level,
                            style: GoogleFonts.roboto(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Title
                        Text(
                          course.title,
                          style: GoogleFonts.roboto(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        // Description
                        Text(
                          course.description,
                          style: GoogleFonts.roboto(
                            fontSize: 14,
                            color: AppColors.white.withValues(alpha: 0.9),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 12),
                        // Footer
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  size: 16,
                                  color: AppColors.white.withValues(alpha: 0.9),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  course.duration,
                                  style: GoogleFonts.roboto(
                                    fontSize: 12,
                                    color: AppColors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  size: 16,
                                  color: AppColors.warning,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${course.points} pts',
                                  style: GoogleFonts.roboto(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.white,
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
          ),
        ),
      ),
    );
  }
}

class FeaturedCourse {
  final String id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String level;
  final String duration;
  final int points;

  FeaturedCourse({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.level,
    required this.duration,
    required this.points,
  });
}

