import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/auth_provider.dart';
import '../widgets/login_required_modal.dart';
import '../../../core/widgets/empty_state.dart';

class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = ref.read(authProvider);
      if (!authState.isAuthenticated) {
        showDialog(
          context: context,
          builder: (context) => const LoginRequiredModal(),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Community',
          style: GoogleFonts.montserrat(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: AppColors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // Show filter options
            },
          ),
        ],
      ),
      body: !authState.isAuthenticated
          ? const Center(
              child: EmptyState(
                title: 'Login Required',
                message: 'Login to view community posts',
                icon: Icons.lock_outline,
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Create Post Button
                  _buildCreatePostButton(context),
                  const SizedBox(height: 16),

                  // Posts List
                  _buildPostsList(context),
                ],
              ),
            ),
    );
  }

  Widget _buildCreatePostButton(BuildContext context) {
    return Container(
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
      child: InkWell(
        onTap: () {
          // Navigate to create post
        },
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              child: const Icon(
                Icons.person,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Share an opportunity or ask a question...',
                style: GoogleFonts.roboto(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostsList(BuildContext context) {
    // Mock posts data
    final posts = [
      {
        'id': '1',
        'type': 'job',
        'title': 'AI Developer Position Available',
        'description':
            'We are looking for an AI developer with experience in machine learning...',
        'author': 'Tech Company',
        'authorImage': '',
        'likes': 24,
        'comments': 5,
        'shares': 3,
        'isLiked': false,
        'timeAgo': '2 hours ago',
      },
      {
        'id': '2',
        'type': 'funding',
        'title': 'Startup Funding Opportunity',
        'description':
            'Apply for our startup funding program. We support AI-based startups...',
        'author': 'Venture Capital',
        'authorImage': '',
        'likes': 18,
        'comments': 8,
        'shares': 12,
        'isLiked': true,
        'timeAgo': '5 hours ago',
      },
      {
        'id': '3',
        'type': 'lab',
        'title': 'AI Research Lab Opening',
        'description':
            'Join our AI research lab and work on cutting-edge projects...',
        'author': 'Research Institute',
        'authorImage': '',
        'likes': 32,
        'comments': 15,
        'shares': 7,
        'isLiked': false,
        'timeAgo': '1 day ago',
      },
    ];

    if (posts.isEmpty) {
      return const EmptyState(
        title: 'No Posts Yet',
        message: 'Be the first to share!',
        icon: Icons.people_outline,
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        return _buildPostCard(context, posts[index]);
      },
    );
  }

  Widget _buildPostCard(BuildContext context, Map<String, dynamic> post) {
    final type = post['type'] as String;
    IconData typeIcon;
    Color typeColor;

    switch (type) {
      case 'job':
        typeIcon = Icons.work_outline;
        typeColor = AppColors.primary;
        break;
      case 'funding':
        typeIcon = Icons.attach_money;
        typeColor = AppColors.success;
        break;
      case 'lab':
        typeIcon = Icons.science_outlined;
        typeColor = AppColors.warning;
        break;
      default:
        typeIcon = Icons.info_outline;
        typeColor = AppColors.textSecondary;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: const Icon(
                    Icons.person,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post['author'] as String,
                        style: GoogleFonts.roboto(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        post['timeAgo'] as String,
                        style: GoogleFonts.roboto(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(typeIcon, size: 14, color: typeColor),
                      const SizedBox(width: 4),
                      Text(
                        type.toUpperCase(),
                        style: GoogleFonts.roboto(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: typeColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Title
            Text(
              post['title'] as String,
              style: GoogleFonts.roboto(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),

            // Description
            Text(
              post['description'] as String,
              style: GoogleFonts.roboto(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),

            // Actions
            Row(
              children: [
                _buildActionButton(
                  context,
                  Icons.thumb_up_outlined,
                  post['likes'].toString(),
                  post['isLiked'] as bool,
                  () {
                    // Handle like
                  },
                ),
                const SizedBox(width: 24),
                _buildActionButton(
                  context,
                  Icons.comment_outlined,
                  post['comments'].toString(),
                  false,
                  () {
                    // Handle comment
                  },
                ),
                const SizedBox(width: 24),
                _buildActionButton(
                  context,
                  Icons.share_outlined,
                  post['shares'].toString(),
                  false,
                  () {
                    // Handle share
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    IconData icon,
    String count,
    bool isActive,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: isActive ? AppColors.primary : AppColors.textSecondary,
          ),
          const SizedBox(width: 4),
          Text(
            count,
            style: GoogleFonts.roboto(
              fontSize: 14,
              color: isActive ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

