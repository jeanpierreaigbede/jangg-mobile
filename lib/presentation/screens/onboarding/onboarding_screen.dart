import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/widgets/app_button.dart';
import 'widgets/onboarding_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingPageData> _pages = [
    OnboardingPageData(
      title: 'Learn AI Simply',
      description:
          'Discover artificial intelligence in a simple and fun way. No technical jargon, just practical knowledge.',
      imagePath: 'assets/images/onboarding_1.png', // Placeholder
      icon: Icons.school,
    ),
    OnboardingPageData(
      title: 'Earn Rewards',
      description:
          'Complete courses, take quizzes, and earn points, badges, and unlock new opportunities.',
      imagePath: 'assets/images/onboarding_2.png', // Placeholder
      icon: Icons.emoji_events,
    ),
    OnboardingPageData(
      title: 'Grow Your Business',
      description:
          'Apply what you learn to your business. Find funding, job opportunities, and connect with a community.',
      imagePath: 'assets/images/onboarding_3.png', // Placeholder
      icon: Icons.trending_up,
    ),
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _skipOnboarding() {
    _completeOnboarding();
  }

  Future<void> _completeOnboarding() async {
    await StorageService.setOnboardingCompleted(true);
    if (mounted) {
      context.go('/auth-choice');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Skip Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _skipOnboarding,
                    child: const Text(
                      AppStrings.skip,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                        fontFamily: 'Roboto',
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // PageView
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return OnboardingPage(data: _pages[index]);
                },
              ),
            ),

            // Dot Indicators
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: SmoothPageIndicator(
                controller: _pageController,
                count: _pages.length,
                effect: const WormEffect(
                  activeDotColor: AppColors.primary,
                  dotColor: AppColors.lightGrey,
                  dotHeight: 8,
                  dotWidth: 8,
                  spacing: 8,
                ),
              ),
            ),

            // Navigation Buttons
            Padding(
              padding: const EdgeInsets.all(24),
              child: _currentPage == 0
                  ? AppButton(
                      text: AppStrings.next,
                      type: AppButtonType.primary,
                      size: AppButtonSize.medium,
                      icon: Icons.arrow_forward,
                      isFullWidth: true,
                      onPressed: _nextPage,
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Previous Button
                        Expanded(
                          child: AppButton(
                            text: AppStrings.previous,
                            type: AppButtonType.outline,
                            size: AppButtonSize.medium,
                            icon: Icons.arrow_back,
                            onPressed: _previousPage,
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Next/Get Started Button
                        Expanded(
                          child: AppButton(
                            text: _currentPage == _pages.length - 1
                                ? AppStrings.getStarted
                                : AppStrings.next,
                            type: AppButtonType.primary,
                            size: AppButtonSize.medium,
                            icon: _currentPage == _pages.length - 1
                                ? null
                                : Icons.arrow_forward,
                            onPressed: _nextPage,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingPageData {
  final String title;
  final String description;
  final String imagePath;
  final IconData icon;

  OnboardingPageData({
    required this.title,
    required this.description,
    required this.imagePath,
    required this.icon,
  });
}

