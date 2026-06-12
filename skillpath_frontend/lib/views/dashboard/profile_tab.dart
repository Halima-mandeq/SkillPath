import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../../state/auth_provider.dart';
import '../../state/course_provider.dart';
import '../auth/login_screen.dart';
import 'certificate_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final courseProvider = Provider.of<CourseProvider>(context);

    final user = authProvider.currentUser;

    // Stat generation
    final progressMap = courseProvider.progressMap;
    final enrolledCourses = courseProvider.courses
        .where((c) => progressMap.containsKey(c.id))
        .toList();

    int completedCoursesCount = 0;
    int certificatesCount = 0;
    double scoreSum = 0;
    int quizCount = 0;

    for (var course in enrolledCourses) {
      final progress = progressMap[course.id];
      if (progress != null) {
        final totalModules = course.modules.length;
        final completedModules = progress.completedModules.length;

        if (completedModules == totalModules && totalModules > 0) {
          completedCoursesCount++;
          certificatesCount++;
        }

        progress.quizScores.forEach((_, score) {
          scoreSum += score;
          quizCount++;
        });
      }
    }

    final double averagePass = quizCount > 0 ? (scoreSum / quizCount) : 0.0;

    return SingleChildScrollView(
      padding: AppSizes.padMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Premium Profile Header Card
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primaryDark, AppColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: AppSizes.borderLg,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 41,
                    backgroundColor: AppColors.background,
                    child: Text(
                      user?.name.substring(0, 2).toUpperCase() ?? 'SP',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user?.name ?? 'SkillPath Student',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? 'student@skillpath.com',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white30, width: 0.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.verified, color: Colors.amber, size: 13),
                      const SizedBox(width: 4),
                      Text(
                        user?.role.toUpperCase() ?? 'STUDENT',
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.spXL),

          // User Dashboard Quick Stats
          const Text(
            'Performance Analytics',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.deepText,
            ),
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.6,
            children: [
              _buildMetricCard(
                icon: Icons.bookmark_added_outlined,
                value: enrolledCourses.length.toString(),
                label: 'Enrolled Courses',
                color: AppColors.primary,
              ),
              _buildMetricCard(
                icon: Icons.assignment_turned_in_outlined,
                value: completedCoursesCount.toString(),
                label: 'Completed Courses',
                color: AppColors.deepText,
              ),
              _buildMetricCard(
                icon: Icons.percent,
                value: '${averagePass.round()}%',
                label: 'Average Score',
                color: averagePass >= 70 ? AppColors.primary : AppColors.error,
              ),
              _buildMetricCard(
                icon: Icons.card_membership_outlined,
                value: certificatesCount.toString(),
                label: 'Certificates Earned',
                color: Colors.orange.shade700,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spLg),

          // Verified Skills & Badges Board
          const Text(
            'Verified Achievements & Badges',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.deepText,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: AppSizes.padMd,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppSizes.borderLg,
              border: Border.all(color: AppColors.borderAccent.withValues(alpha: 0.15)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDynamicBadge(
                  icon: Icons.flash_on,
                  title: 'Initiator',
                  description: 'Enrolled in 2+ courses',
                  unlocked: enrolledCourses.length >= 2,
                  color: Colors.amber,
                ),
                _buildDynamicBadge(
                  icon: Icons.verified_user,
                  title: 'Quiz Master',
                  description: 'Pass rate >= 80%',
                  unlocked: averagePass >= 80,
                  color: Colors.teal,
                ),
                _buildDynamicBadge(
                  icon: Icons.workspace_premium,
                  title: 'Graduate',
                  description: '1+ Course Completed',
                  unlocked: completedCoursesCount >= 1,
                  color: Colors.blueAccent,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.spLg),

          // Action Options list
          const Text(
            'Account Settings & Security',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.deepText,
            ),
          ),
          const SizedBox(height: 8),

          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppSizes.borderLg,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.01),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(color: AppColors.borderAccent.withValues(alpha: 0.15)),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: AppColors.successLight, shape: BoxShape.circle),
                    child: const Icon(Icons.card_membership, color: AppColors.primary, size: 18),
                  ),
                  title: const Text(
                    'My Certificates',
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.deepText, fontSize: 13),
                  ),
                  subtitle: const Text('View and download course credentials', style: TextStyle(fontSize: 11)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 12, color: AppColors.textLight),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CertificateScreen()),
                    );
                  },
                ),
                Divider(color: Colors.grey.shade100, height: 1),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: AppColors.background, shape: BoxShape.circle),
                    child: const Icon(Icons.lock_outline, color: AppColors.primary, size: 18),
                  ),
                  title: const Text(
                    'Update Password',
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.deepText, fontSize: 13),
                  ),
                  subtitle: const Text('Change account security credentials', style: TextStyle(fontSize: 11)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 12, color: AppColors.textLight),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Use the "Forgot Password" option on login to reset your security keys.'),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  },
                ),
                Divider(color: Colors.grey.shade100, height: 1),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: AppColors.errorLight, shape: BoxShape.circle),
                    child: const Icon(Icons.logout, color: AppColors.error, size: 18),
                  ),
                  title: const Text(
                    'Log Out',
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.errorDark, fontSize: 13),
                  ),
                  subtitle: const Text('Sign out of active learning session', style: TextStyle(fontSize: 11)),
                  onTap: () {
                    authProvider.logout();
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.spXL),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: AppSizes.padMd,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppSizes.borderLg,
        border: Border.all(color: AppColors.borderAccent.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDynamicBadge({
    required IconData icon,
    required String title,
    required String description,
    required bool unlocked,
    required Color color,
  }) {
    return Opacity(
      opacity: unlocked ? 1.0 : 0.35,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: unlocked ? color.withValues(alpha: 0.1) : Colors.grey.shade100,
              shape: BoxShape.circle,
              border: Border.all(
                color: unlocked ? color.withValues(alpha: 0.3) : Colors.grey.shade300,
              ),
            ),
            child: Icon(icon, color: unlocked ? color : Colors.grey, size: 22),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 11,
              color: AppColors.deepText,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            description,
            style: const TextStyle(
              fontSize: 8,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
