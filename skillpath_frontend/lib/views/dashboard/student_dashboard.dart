import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../../state/auth_provider.dart';
import '../../state/course_provider.dart';
import 'course_catalog_screen.dart';
import 'module_learning_view.dart';
import '../auth/login_screen.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final courseProvider = Provider.of<CourseProvider>(context, listen: false);
    await courseProvider.fetchCourses();
    for (var course in courseProvider.courses) {
      await courseProvider.fetchProgress(course.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final courseProvider = Provider.of<CourseProvider>(context);

    // Calculate Dashboard Statistics
    final progressMap = courseProvider.progressMap;
    final enrolledCourses = courseProvider.courses
        .where((c) => progressMap.containsKey(c.id))
        .toList();

    int activeCoursesCount = 0;
    int completedCoursesCount = 0;
    double totalQuizScoreSum = 0;
    int totalQuizCount = 0;

    for (var course in enrolledCourses) {
      final progress = progressMap[course.id];
      if (progress != null) {
        final totalModules = course.modules.length;
        final completedModulesCount = progress.completedModules.length;

        if (completedModulesCount == totalModules && totalModules > 0) {
          completedCoursesCount++;
        } else {
          activeCoursesCount++;
        }

        progress.quizScores.forEach((_, score) {
          totalQuizScoreSum += score;
          totalQuizCount++;
        });
      }
    }

    final double averagePassRate = totalQuizCount > 0
        ? (totalQuizScoreSum / totalQuizCount)
        : 0.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My SkillPath',
              style: TextStyle(
                color: AppColors.deepText,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              'Hello, ${authProvider.currentUser?.name ?? "Student"}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.primary),
            onPressed: () {
              authProvider.logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: courseProvider.isLoading && enrolledCourses.isEmpty
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : RefreshIndicator(
              onRefresh: _loadData,
              color: AppColors.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: AppSizes.padMd,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // STATS GRID - Premium custom cards
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: AppSizes.spSm,
                      childAspectRatio: 0.9,
                      children: [
                        _buildStatCard(
                          icon: Icons.play_circle_outline,
                          value: activeCoursesCount.toString(),
                          label: 'Active',
                          color: AppColors.primary,
                        ),
                        _buildStatCard(
                          icon: Icons.check_circle_outline,
                          value: completedCoursesCount.toString(),
                          label: 'Completed',
                          color: AppColors.deepText,
                        ),
                        _buildStatCard(
                          icon: Icons.percent,
                          value: '${averagePassRate.round()}%',
                          label: 'Pass Rate',
                          color: averagePassRate >= 70
                              ? AppColors.primary
                              : AppColors.error,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.spLg),

                    // Enrolled courses header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Enrolled Courses',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.deepText,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const CourseCatalogScreen(),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.add,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          label: const Text(
                            'Explore Catalog',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.spSm),

                    if (enrolledCourses.isEmpty)
                      Container(
                        padding: AppSizes.padLg,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: AppSizes.borderLg,
                          border: Border.all(
                            color: AppColors.borderAccent.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.school_outlined,
                              size: 64,
                              color: AppColors.textLight,
                            ),
                            const SizedBox(height: AppSizes.spMd),
                            const Text(
                              'No courses enrolled yet',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.deepText,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Browse the catalog and choose from categories to begin learning.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: AppSizes.spMd),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const CourseCatalogScreen(),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: AppSizes.borderMd,
                                ),
                              ),
                              child: const Text('Go to Catalog'),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: enrolledCourses.length,
                        itemBuilder: (context, index) {
                          final course = enrolledCourses[index];
                          final progress = progressMap[course.id];
                          final totalModules = course.modules.length;
                          final completed =
                              progress?.completedModules.length ?? 0;
                          final pct = totalModules > 0
                              ? (completed / totalModules)
                              : 0.0;

                          return Container(
                            margin: const EdgeInsets.only(
                              bottom: AppSizes.spMd,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: AppSizes.borderLg,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.02),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: AppSizes.borderLg,
                                onTap: () {
                                  Navigator.of(context)
                                      .push(
                                        MaterialPageRoute(
                                          builder: (_) => ModuleLearningView(
                                            course: course,
                                          ),
                                        ),
                                      )
                                      .then((_) => _loadData());
                                },
                                child: Padding(
                                  padding: AppSizes.padMd,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.successLight,
                                              borderRadius: AppSizes.borderSm,
                                            ),
                                            child: Text(
                                              course.difficultyTag
                                                  .toUpperCase(),
                                              style: const TextStyle(
                                                color: AppColors.deepText,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            '$completed / $totalModules Modules',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        course.title,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.deepText,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        course.categoryName,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textLight,
                                        ),
                                      ),
                                      const SizedBox(height: AppSizes.spMd),
                                      // Progress bar
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              child: LinearProgressIndicator(
                                                value: pct,
                                                minHeight: 6,
                                                backgroundColor: AppColors
                                                    .borderAccent
                                                    .withValues(alpha: 0.3),
                                                valueColor:
                                                    const AlwaysStoppedAnimation(
                                                      AppColors.primary,
                                                    ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: AppSizes.spSm),
                                          Text(
                                            '${(pct * 100).round()}%',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: AppSizes.padSm,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppSizes.borderLg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.015),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: AppColors.borderAccent.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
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
}
