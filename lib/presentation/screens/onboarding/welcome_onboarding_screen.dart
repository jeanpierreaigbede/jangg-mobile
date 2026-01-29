import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_button.dart';

class WelcomeOnboardingScreen extends StatelessWidget {
  const WelcomeOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image
          Image.asset(
            'assets/images/welcome_scren.jpeg',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              // Fallback if image doesn't exist
              return Container(
                color: AppColors.primary,
                child: const Center(
                  child: Icon(
                    Icons.school,
                    size: 120,
                    color: AppColors.white,
                  ),
                ),
              );
            },
          ),
          
          // Gradient overlay (from bottom to top, darker at bottom)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppColors.black.withValues(alpha: 0.85), // More opaque at bottom
                    AppColors.black.withValues(alpha: 0.6),
                    AppColors.black.withValues(alpha: 0.3),
                    Colors.transparent, // Transparent at top
                  ],
                  stops: const [0.0, 0.3, 0.6, 1.0],
                ),
              ),
            ),
          ),



          // Content at bottom
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Welcome text
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome\nTo\nJANGG',
                        style: GoogleFonts.montserrat(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Discover skills that transform your business. AI, content creation, research, marketing and much more.',
                        style: GoogleFonts.roboto(
                          fontSize: 16,
                          color: AppColors.white.withValues(alpha: 0.9),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                
                // START Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  child: AppButton(
                    text: 'START',
                    onPressed: () {
                      context.push('/onboarding-personalize');
                    },
                    type: AppButtonType.primary,
                    isFullWidth: true,
                    size: AppButtonSize.large,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
