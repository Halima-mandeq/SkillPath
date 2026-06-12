import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../../models/course_model.dart';
import '../../state/auth_provider.dart';
import '../../state/course_provider.dart';
import 'module_learning_view.dart';

class HomeTab extends StatelessWidget {
  final Function(int) onTabChange;

  const HomeTab({super.key, required this.onTabChange});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final courseProvider = Provider.of<CourseProvider>(context);
    final progressMap = courseProvider.progressMap;
    final enrolledCourses = courseProvider.courses
        .where((c) => progressMap.containsKey(c.id))
        .toList();

    // Find first incomplete course to resume safely
    CourseModel? courseToResume;
    if (enrolledCourses.isNotEmpty) {
      courseToResume = enrolledCourses.firstWhere((c) {
        final progress = progressMap[c.id];
        return progress != null &&
            progress.completedModules.length < c.modules.length;
      }, orElse: () => enrolledCourses.first);
    } else if (courseProvider.courses.isNotEmpty) {
      courseToResume = courseProvider.courses.first;
    }

    final bool hasEnrolled =
        enrolledCourses.isNotEmpty && courseToResume != null;

    // Badge logic
    int completedQuizzesCount = 0;
    for (var c in enrolledCourses) {
      final prog = progressMap[c.id];
      if (prog != null) {
        completedQuizzesCount += prog.quizScores.length;
      }
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.deepText;
    final cardBgColor = isDark ? const Color(0xFF1E293B) : Colors.white;

    return SingleChildScrollView(
      padding: AppSizes.padMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting & Branding Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back, 👋',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    authProvider.currentUser?.name ?? 'Student',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ],
              ),
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.successLight,
                child: Text(
                  authProvider.currentUser?.name
                          .substring(0, 2)
                          .toUpperCase() ??
                      'SP',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors
                        .deepText, // Keep deep text on success light bg
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spLg),

          // Resume Learning Card
          if (hasEnrolled) ...[
            Container(
              padding: AppSizes.padMd,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: AppSizes.borderLg,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: AppSizes.borderSm,
                        ),
                        child: const Text(
                          'RESUME LEARNING',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Icon(Icons.school, color: Colors.white70, size: 20),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    courseToResume.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Category: ${courseToResume.categoryName}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              ModuleLearningView(course: courseToResume!),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppSizes.borderMd,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Continue Learning'),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            Container(
              padding: AppSizes.padMd,
              decoration: BoxDecoration(
                color: cardBgColor,
                borderRadius: AppSizes.borderLg,
                border: Border.all(
                  color: AppColors.borderAccent.withValues(alpha: 0.5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.school_outlined,
                    size: 48,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Start Your Tech Journey',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Unlock your coding potential. Enroll in courses across frontend, backend, or fullstack domains.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => onTabChange(2), // Move to Courses catalog
                    child: const Text('Explore Course Catalog'),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSizes.spLg),

          // Learning Pathways Categories
          Text(
            'Explore Pathways',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 90,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildPathwayCard(
                  context,
                  title: 'Frontend',
                  icon: Icons.code,
                  color: AppColors.primary,
                  onTap: () {
                    onTabChange(1); // Go to Search / Filter
                  },
                ),
                _buildPathwayCard(
                  context,
                  title: 'Backend',
                  icon: Icons.dns,
                  color: AppColors.deepText,
                  onTap: () {
                    onTabChange(1);
                  },
                ),
                _buildPathwayCard(
                  context,
                  title: 'Fullstack',
                  icon: Icons.layers,
                  color: Colors.orange,
                  onTap: () {
                    onTabChange(1);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.spLg),

          // Achievements Badge Box
          Text(
            'Your Achievements',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: AppSizes.padMd,
            decoration: BoxDecoration(
              color: cardBgColor,
              borderRadius: AppSizes.borderLg,
              border: Border.all(
                color: AppColors.borderAccent.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildAchievementBadge(
                  icon: Icons.emoji_events,
                  title: 'Fast Learner',
                  desc: 'Enrolled in a course',
                  unlocked: hasEnrolled,
                ),
                _buildAchievementBadge(
                  icon: Icons.local_fire_department,
                  title: 'Quiz Whiz',
                  desc: 'Completed quiz',
                  unlocked: completedQuizzesCount > 0,
                ),
                _buildAchievementBadge(
                  icon: Icons.workspace_premium,
                  title: 'Graduated',
                  desc: 'Earned certificate',
                  unlocked: completedQuizzesCount > 1,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.spXL),
        ],
      ),
    );
  }

  Widget _buildPathwayCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    String imageUrl =
        'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?auto=format&fit=crop&w=250&q=80';
    if (title.toLowerCase() == 'backend') {
      imageUrl =
          'https://images.unsplash.com/photo-1555066931-4365d14bab8c?auto=format&fit=crop&w=250&q=80';
    } else if (title.toLowerCase() == 'fullstack') {
      imageUrl =
          'https://images.unsplash.com/photo-1498050108023-c5249f4df085?auto=format&fit=crop&w=250&q=80';
    }

    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppSizes.borderMd,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Image.network(
              imageUrl,
              height: double.infinity,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.8),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: AppSizes.padSm,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: Colors.white, size: 24),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          offset: Offset(0, 1),
                          blurRadius: 2,
                          color: Colors.black87,
                        ),
                      ],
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

  Widget _buildAchievementBadge({
    required IconData icon,
    required String title,
    required String desc,
    required bool unlocked,
  }) {
    final activeColor = unlocked ? AppColors.primary : Colors.grey.shade300;
    return Opacity(
      opacity: unlocked ? 1.0 : 0.45,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: unlocked ? AppColors.successLight : Colors.grey.shade100,
              shape: BoxShape.circle,
              border: Border.all(
                color: unlocked ? AppColors.borderAccent : Colors.grey.shade200,
              ),
            ),
            child: Icon(icon, color: activeColor, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: AppColors.deepText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            desc,
            style: const TextStyle(fontSize: 9, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
