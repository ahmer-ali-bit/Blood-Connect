import 'dart:convert';
import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/community/community_provider.dart';
import 'package:blood_connect/utils/profile_image_helper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CommunityProvider(),
      child: const _CommunityView(),
    );
  }
}

class _CommunityView extends StatelessWidget {
  const _CommunityView();

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    final provider = context.watch<CommunityProvider>();
    final posts = provider.posts;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: height * 0.015),

            // 🔹 Header
            Padding(
              padding: EdgeInsets.symmetric(horizontal: width * 0.05),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 24),
                  const Text(
                    'Community',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.more_vert,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: height * 0.02),

            // 🔹 Horizontal Filter Chips
            SizedBox(
              height: height * 0.045,
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: width * 0.05),
                scrollDirection: Axis.horizontal,
                itemCount: provider.filters.length,
                separatorBuilder: (_, _) => SizedBox(width: width * 0.03),
                itemBuilder: (context, index) {
                  final filter = provider.filters[index];
                  final isSelected = provider.selectedFilter == filter;

                  return GestureDetector(
                    onTap: () =>
                        context.read<CommunityProvider>().setFilter(filter),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: width * 0.05),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryRed
                            : AppColors.backgroundWhite,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primaryRed
                              : AppColors.borderGrey,
                        ),
                      ),
                      child: Text(
                        filter,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: height * 0.02),
            const Divider(color: AppColors.borderGrey, height: 1, thickness: 1),

            // 🔹 Posts List
            Expanded(
              child: posts.isEmpty
                  ? const Center(
                      child: Text(
                        'No posts found.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      itemCount: posts.length,
                      separatorBuilder: (_, _) => const Divider(
                        color: AppColors.borderGrey,
                        height: 1,
                        thickness: 1,
                      ),
                      itemBuilder: (context, index) {
                        return _CommunityPostCard(post: posts[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// 🟢 CRASH-PROOF POST CARD WIDGET
// =====================================================
class _CommunityPostCard extends StatelessWidget {
  final Map<String, dynamic> post;

  const _CommunityPostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final provider = context.read<CommunityProvider>();

    final String? postImgStr = post['postImage'];
    final String? bannerTitle = post['bannerTitle'];

    // Safe Author Avatar
    final authorImageProvider = ProfileImageHelper.resolve(
      savedImage: post['authorImage'],
    );

    return Padding(
      padding: EdgeInsets.all(width * 0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 Author Info Row
          Row(
            children: [
              CircleAvatar(
                radius: width * 0.055,
                backgroundColor: AppColors.lightRed,
                backgroundImage: authorImageProvider,
                child: authorImageProvider == null
                    ? const Icon(
                        Icons.water_drop_rounded,
                        color: AppColors.primaryRed,
                        size: 20,
                      )
                    : null,
              ),
              SizedBox(width: width * 0.03),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post['authorName'] ?? 'BloodConnect',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      post['timeAgo'] ?? '',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.more_horiz,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),

          SizedBox(height: width * 0.03),

          // 🔹 Text Content
          Text(
            post['content'] ?? '',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
              height: 1.4,
            ),
          ),

          // 🟢 🔹 SAFE BANNER RENDER (No Asset Exception!)
          if (postImgStr != null && postImgStr.isNotEmpty) ...[
            SizedBox(height: width * 0.03),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _buildPostImageWidget(width, postImgStr),
            ),
          ] else if (bannerTitle != null && bannerTitle.isNotEmpty) ...[
            // Programmatic Banner Card Fallback (Exact Design Match)
            SizedBox(height: width * 0.03),
            Container(
              width: double.infinity,
              height: width * 0.45,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(
                  colors: [Color(0xFFFDE8E8), Color(0xFFFFCDD2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -20,
                    bottom: -20,
                    child: Icon(
                      Icons.water_drop_rounded,
                      size: width * 0.4,
                      color: AppColors.primaryRed.withValues(alpha: 0.15),
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.water_drop_rounded,
                          size: 40,
                          color: AppColors.primaryRed,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          bannerTitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.primaryRed,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          SizedBox(height: width * 0.04),

          // 🔹 Likes & Shares Counter Row
          Row(
            children: [
              GestureDetector(
                onTap: () => provider.toggleLike(post['id']),
                child: Row(
                  children: [
                    Icon(
                      post['isLiked'] == true
                          ? Icons.thumb_up_alt_rounded
                          : Icons.thumb_up_alt_outlined,
                      color: post['isLiked'] == true
                          ? AppColors.primaryRed
                          : AppColors.textSecondary,
                      size: 20,
                    ),
                    SizedBox(width: width * 0.015),
                    Text(
                      '${post['likes'] ?? 0}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                '${post['shares'] ?? 0} Shares',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Helper function to safely render Network/Base64/Asset image
  Widget _buildPostImageWidget(double width, String imagePath) {
    if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        width: double.infinity,
        height: width * 0.5,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _errorBanner(width),
      );
    } else if (imagePath.startsWith('assets/')) {
      return Image.asset(
        imagePath,
        width: double.infinity,
        height: width * 0.5,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _errorBanner(width),
      );
    } else {
      try {
        return Image.memory(
          base64Decode(imagePath),
          width: double.infinity,
          height: width * 0.5,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _errorBanner(width),
        );
      } catch (_) {
        return _errorBanner(width);
      }
    }
  }

  Widget _errorBanner(double width) {
    return Container(
      width: double.infinity,
      height: width * 0.5,
      color: AppColors.lightRed,
      child: const Center(
        child: Icon(Icons.water_drop, color: AppColors.primaryRed, size: 40),
      ),
    );
  }
}
