import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/auth_provider.dart';
import '../widgets/login_required_modal.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/app_button.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final authNotifier = ref.read(authProvider.notifier);

    // Show login modal if not authenticated
    if (!authState.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          builder: (context) => const LoginRequiredModal(),
        );
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Profile',
          style: GoogleFonts.montserrat(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: AppColors.white,
        elevation: 0,
        actions: [
          if (authState.isAuthenticated)
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: () {
                // Navigate to settings
              },
            ),
        ],
      ),
      body: !authState.isAuthenticated
          ? const Center(
              child: EmptyState(
                title: 'Login Required',
                message: 'Login to view your profile',
                icon: Icons.lock_outline,
              ),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Profile Header
                  _buildProfileHeader(context, authState),
                  const SizedBox(height: 24),

                  // Stats
                  _buildStats(context),
                  const SizedBox(height: 24),

                  // Menu Items
                  _buildMenuItems(context, authNotifier),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, AuthState authState) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: AppColors.white,
      ),
      child: Column(
        children: [
          // Profile Image
          Stack(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                backgroundImage: authState.userImage != null
                    ? NetworkImage(authState.userImage!)
                    : null,
                child: authState.userImage == null
                    ? const Icon(
                        Icons.person,
                        size: 50,
                        color: AppColors.primary,
                      )
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    size: 16,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Name
          Text(
            authState.userName ?? 'User',
            style: GoogleFonts.montserrat(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),

          // Email
          Text(
            authState.userEmail ?? '',
            style: GoogleFonts.roboto(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),

          // Edit Profile Button
          OutlinedButton.icon(
            onPressed: () {
              context.push('/edit-profile');
            },
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(
              'Edit Profile',
              style: GoogleFonts.roboto(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
              side: const BorderSide(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Level', '1', Icons.star_outline),
          _buildStatItem('Points', '0', Icons.emoji_events_outlined),
          _buildStatItem('Courses', '0', Icons.book_outlined),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.montserrat(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.roboto(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItems(BuildContext context, AuthNotifier authNotifier) {
    final menuItems = [
      {
        'icon': Icons.book_outlined,
        'title': 'My Courses',
        'onTap': () => context.go('/my-courses'),
      },
      {
        'icon': Icons.notifications_outlined,
        'title': 'Notifications',
        'onTap': () => context.push('/notifications'),
      },
      {
        'icon': Icons.language_outlined,
        'title': 'Languages',
        'onTap': () {
          // Show language selection
        },
      },
      {
        'icon': Icons.info_outline,
        'title': 'About',
        'onTap': () {
          // Show about dialog
        },
      },
      {
        'icon': Icons.privacy_tip_outlined,
        'title': 'Privacy Policy',
        'onTap': () {
          // Navigate to privacy policy
        },
      },
      {
        'icon': Icons.lock_outline,
        'title': 'Change Password',
        'onTap': () {
          context.push('/change-password');
        },
      },
      {
        'icon': Icons.trending_up_outlined,
        'title': 'Levels & Progress',
        'onTap': () {
          // Navigate to levels page
        },
      },
    ];

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: menuItems.map((item) {
              return ListTile(
                leading: Icon(
                  item['icon'] as IconData,
                  color: AppColors.primary,
                ),
                title: Text(
                  item['title'] as String,
                  style: GoogleFonts.roboto(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: AppColors.textSecondary,
                ),
                onTap: item['onTap'] as VoidCallback,
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),

        // Logout Button
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: AppButton(
            text: 'Logout',
            type: AppButtonType.secondary,
            size: AppButtonSize.large,
            isFullWidth: true,
            onPressed: () async {
              await authNotifier.logout();
              if (context.mounted) {
                context.go('/home');
              }
            },
          ),
        ),
      ],
    );
  }
}

