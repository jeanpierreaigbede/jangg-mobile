import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_card.dart';

class TestimonialsSection extends StatelessWidget {
  const TestimonialsSection({super.key});

  // Mock testimonials data
  final List<Testimonial> _testimonials = const [
    Testimonial(
      id: '1',
      name: 'Sarah M.',
      role: 'Market Trader',
      text: 'This app helped me learn how to use AI to promote my products. My sales increased by 30%!',
      rating: 5,
    ),
    Testimonial(
      id: '2',
      name: 'John K.',
      role: 'Small Business Owner',
      text: 'I found funding opportunities I never knew existed. The courses are simple and practical.',
      rating: 5,
    ),
    Testimonial(
      id: '3',
      name: 'Amina B.',
      role: 'Entrepreneur',
      text: 'The best part is I can learn on my phone during my free time. No computer needed!',
      rating: 5,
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
            'What Our Users Say',
            style: GoogleFonts.montserrat(
              fontSize: 22,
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
            itemCount: _testimonials.length,
            itemBuilder: (context, index) {
              return _buildTestimonialCard(_testimonials[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTestimonialCard(Testimonial testimonial) {
    return Container(
      width: 300,
      margin: const EdgeInsets.only(right: 16),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Rating Stars
            Row(
              children: List.generate(
                5,
                (index) => Icon(
                  index < testimonial.rating
                      ? Icons.star
                      : Icons.star_border,
                  size: 16,
                  color: AppColors.warning,
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Testimonial Text
            Expanded(
              child: Text(
                '"${testimonial.text}"',
                style: GoogleFonts.roboto(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                  height: 1.5,
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 12),
            // User Info
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: Text(
                    testimonial.name[0],
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        testimonial.name,
                        style: GoogleFonts.roboto(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        testimonial.role,
                        style: GoogleFonts.roboto(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class Testimonial {
  final String id;
  final String name;
  final String role;
  final String text;
  final int rating;

  const Testimonial({
    required this.id,
    required this.name,
    required this.role,
    required this.text,
    required this.rating,
  });
}











