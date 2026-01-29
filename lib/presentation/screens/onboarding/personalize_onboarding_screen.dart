import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/services/storage_service.dart';
import '../../providers/course_provider.dart';
import '../../providers/generated_course_provider.dart';

class PersonalizeOnboardingScreen extends ConsumerStatefulWidget {
  const PersonalizeOnboardingScreen({super.key});

  @override
  ConsumerState<PersonalizeOnboardingScreen> createState() => _PersonalizeOnboardingScreenState();
}

class _PersonalizeOnboardingScreenState extends ConsumerState<PersonalizeOnboardingScreen> {
  String? _selectedSector;
  String? _selectedTopic;
  String? _selectedTone = 'simple'; // Default value
  String? _selectedStyle;
  String? _selectedLength = '3'; // Default value

  // Sector options
  final List<String> _sectorOptions = [
    'Business',
    'Digital Marketing',
    'Programming',
    'Design',
    'Tourism',
    'Transportation',
    'Education',
    'Agriculture',
    'Culture',
    'Socialmedia',
    'Health',
    'Autre'
  ];

  // Topic options (common topics for each sector)
  final Map<String, List<String>> _topicOptions = {
    'Business': [
      'Business Strategy',
      'Entrepreneurship',
      'Management',
      'Finance',
      'Sales',
      'Operations'
    ],
    'Digital Marketing': [
      'Social Media Marketing',
      'Content Marketing',
      'SEO',
      'Email Marketing',
      'PPC Advertising',
      'Analytics'
    ],
    'Programming': [
      'Web Development',
      'Mobile Development',
      'Data Science',
      'AI & Machine Learning',
      'Backend Development',
      'Frontend Development'
    ],
    'Design': [
      'UI/UX Design',
      'Graphic Design',
      'Web Design',
      'Branding',
      'Product Design',
      'Animation'
    ],
    'Tourism': [
      'Tourism Management',
      'Hospitality',
      'Travel Planning',
      'Cultural Tourism',
      'Eco Tourism',
      'Event Management'
    ],
    'Transportation': [
      'Logistics',
      'Supply Chain',
      'Fleet Management',
      'Transport Planning',
      'Last Mile Delivery',
      'Route Optimization'
    ],
    'Education': [
      'Teaching Methods',
      'Curriculum Design',
      'E-Learning',
      'Student Assessment',
      'Educational Technology',
      'Adult Education'
    ],
    'Agriculture': [
      'Sustainable Farming',
      'Crop Management',
      'Livestock Management',
      'Agribusiness',
      'Agricultural Technology',
      'Market Access'
    ],
    'Culture': [
      'Cultural Heritage',
      'Arts Management',
      'Cultural Tourism',
      'Traditional Crafts',
      'Cultural Events',
      'Museum Management'
    ],
    'Socialmedia': [
      'Content Creation',
      'Community Management',
      'Influencer Marketing',
      'Social Media Strategy',
      'Platform Optimization',
      'Engagement Tactics'
    ],
    'Health': [
      'Public Health',
      'Healthcare Management',
      'Health Education',
      'Nutrition',
      'Mental Health',
      'Telemedicine'
    ],
    'Autre': [
      'General Skills',
      'Personal Development',
      'Communication',
      'Leadership',
      'Project Management',
      'Other'
    ],
  };

  final List<String> _toneOptions = ['simple', 'professional', 'casual', 'friendly', 'formal', 'conversational'];
  final List<String> _styleOptions = ['funny', 'step by step', 'quick tips', 'deep dive', 'overview', 'tutorial'];
  final List<String> _lengthOptions = ['1', '2', '3', '4', '5'];

  void _completeOnboarding() async {
    // Validate selections (tone and length have defaults, so only check others)
    if (_selectedSector == null || _selectedTopic == null || _selectedStyle == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select sector, topic, and style'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Show loading
    if (!mounted) return;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      // Generate course using API (tone and length have defaults)
      await ref.read(generatedCourseProvider.notifier).generateCourse(
        topic: _selectedTopic!,
        sector: _selectedSector!,
        tone: _selectedTone ?? 'simple',
        style: _selectedStyle!,
        length: _selectedLength ?? '3',
      );

      // Save preferences
      final preferences = {
        'topic': _selectedTopic!,
        'sector': _selectedSector!,
        'tone': _selectedTone ?? 'simple',
        'style': _selectedStyle!,
        'length': _selectedLength ?? '3',
      };
      await StorageService.write('user_preferences', preferences);
      
      // Mark onboarding as completed
      await StorageService.setOnboardingCompleted(true);
      
      if (!mounted) return;
      
      // Close loading dialog
      Navigator.of(context).pop();
      
      // Get first available course (or use generated course)
      final courses = ref.read(mockCoursesProvider);
      if (courses.isNotEmpty) {
        final firstCourseId = courses.first.id;
        // Redirect to course overview page with generated course data
        context.go('/course-overview/$firstCourseId');
      } else {
        context.go('/my-courses');
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // Close loading dialog
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error generating course: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableTopics = _selectedSector != null 
        ? (_topicOptions[_selectedSector] ?? [])
        : <String>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back button
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppColors.textPrimary,
                        ),
                        onPressed: () => context.pop(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Personalize your\nLearning Experience',
                    style: GoogleFonts.montserrat(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Select your preferences to get a tailored learning journey',
                    style: GoogleFonts.roboto(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    
                    // Sector Section
                    _buildSectionHeader(
                      'Sector',
                      'Choose your sector',
                      Icons.business,
                    ),
                    const SizedBox(height: 12),
                    _buildChipSection(
                      options: _sectorOptions,
                      selectedValue: _selectedSector,
                      onSelected: (value) {
                        setState(() {
                          _selectedSector = value;
                          _selectedTopic = null; // Reset topic when sector changes
                        });
                      },
                    ),
                    const SizedBox(height: 24),

                    // Topic Section (only show if sector is selected)
                    if (_selectedSector != null && availableTopics.isNotEmpty) ...[
                      _buildSectionHeader(
                        'Topic',
                        'Choose your topic',
                        Icons.topic,
                      ),
                      const SizedBox(height: 12),
                      _buildChipSection(
                        options: availableTopics,
                        selectedValue: _selectedTopic,
                        onSelected: (value) {
                          setState(() {
                            _selectedTopic = value;
                          });
                        },
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Tone Section - Hidden (default value: 'simple')
                    // _buildSectionHeader(
                    //   'Tone',
                    //   'Select preferred tone',
                    //   Icons.record_voice_over,
                    // ),
                    // const SizedBox(height: 12),
                    // _buildChipSection(
                    //   options: _toneOptions,
                    //   selectedValue: _selectedTone,
                    //   onSelected: (value) {
                    //     setState(() {
                    //       _selectedTone = value ?? 'simple'; // Keep default if null
                    //     });
                    //   },
                    // ),
                    // const SizedBox(height: 24),

                    // Style Section
                    _buildSectionHeader(
                      'Style',
                      'Select learning style',
                      Icons.style,
                    ),
                    const SizedBox(height: 12),
                    _buildChipSection(
                      options: _styleOptions,
                      selectedValue: _selectedStyle,
                      onSelected: (value) {
                        setState(() {
                          _selectedStyle = value;
                        });
                      },
                    ),
                    const SizedBox(height: 24),

                    // Number of Videos Section - Hidden (default value: '3')
                    // _buildSectionHeader(
                    //   'Number of Videos',
                    //   'Select number of videos',
                    //   Icons.video_library,
                    // ),
                    // const SizedBox(height: 12),
                    // _buildChipSection(
                    //   options: _lengthOptions,
                    //   selectedValue: _selectedLength,
                    //   onSelected: (value) {
                    //     setState(() {
                    //       _selectedLength = value ?? '3'; // Keep default if null
                    //     });
                    //   },
                    // ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Continue Button
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: AppButton(
                text: 'Continue',
                onPressed: _completeOnboarding,
                type: AppButtonType.primary,
                isFullWidth: true,
                size: AppButtonSize.medium,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
            size: 16,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: GoogleFonts.roboto(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChipSection({
    required List<String> options,
    required String? selectedValue,
    required void Function(String?) onSelected,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final isSelected = selectedValue == option;
        return ChoiceChip(
          label: Text(
            option,
            style: GoogleFonts.roboto(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected ? AppColors.white : AppColors.textPrimary,
            ),
          ),
          selected: isSelected,
          onSelected: (selected) {
            onSelected(selected ? option : null);
          },
          selectedColor: AppColors.primary,
          backgroundColor: AppColors.white,
          side: BorderSide(
            color: isSelected ? AppColors.primary : AppColors.lightGrey,
            width: isSelected ? 2 : 1,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          labelPadding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: isSelected ? 4 : 0,
        );
      }).toList(),
    );
  }

}
