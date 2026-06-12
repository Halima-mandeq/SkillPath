import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../../state/auth_provider.dart';
import '../../state/course_provider.dart';
import 'home_tab.dart';
import 'search_tab.dart';
import 'notification_tab.dart';
import 'profile_tab.dart';
import 'module_learning_view.dart';
import '../auth/login_screen.dart';

class StudentMainScreen extends StatefulWidget {
  const StudentMainScreen({super.key});

  @override
  State<StudentMainScreen> createState() => _StudentMainScreenState();
}

class _StudentMainScreenState extends State<StudentMainScreen> {
  int _currentIndex = 0;
  bool _isDarkMode = false;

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
    await courseProvider.fetchUserProgressList();
    await courseProvider.fetchNotifications();
  }

  void _onTabChange(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final courseProvider = Provider.of<CourseProvider>(context);

    // Prepare Pages
    final List<Widget> pages = [
      HomeTab(onTabChange: _onTabChange),
      const SearchTab(),
      _buildMyLearningTab(context, courseProvider, authProvider),
      const NotificationTab(),
      const ProfileTab(),
    ];

    final themeData = ThemeData(
      useMaterial3: true,
      brightness: _isDarkMode ? Brightness.dark : Brightness.light,
      primaryColor: AppColors.primary,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: _isDarkMode ? Brightness.dark : Brightness.light,
        primary: AppColors.primary,
      ),
      scaffoldBackgroundColor: _isDarkMode
          ? const Color(0xFF0F172A)
          : AppColors.background,
      cardTheme: CardThemeData(
        color: _isDarkMode ? const Color(0xFF1E293B) : Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: _isDarkMode
                ? Colors.white.withValues(alpha: 0.08)
                : AppColors.borderAccent.withValues(alpha: 0.15),
          ),
        ),
      ),
    );

    return Theme(
      data: themeData,
      child: Scaffold(
        backgroundColor: _isDarkMode
            ? const Color(0xFF0F172A)
            : AppColors.background,
        appBar: AppBar(
          backgroundColor: _isDarkMode ? const Color(0xFF1E293B) : Colors.white,
          elevation: 0.5,
          title: Row(
            children: [
              const Icon(Icons.auto_stories, color: AppColors.primary, size: 24),
              const SizedBox(width: 8),
              Text(
                'SkillPath',
                style: TextStyle(
                  color: _isDarkMode ? Colors.white : AppColors.deepText,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: Icon(
                _isDarkMode ? Icons.light_mode : Icons.dark_mode,
                color: AppColors.primary,
              ),
              onPressed: () => setState(() => _isDarkMode = !_isDarkMode),
            ),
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
        body: courseProvider.isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : IndexedStack(
                index: _currentIndex,
                children: pages,
              ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: _onTabChange,
            type: BottomNavigationBarType.fixed,
            backgroundColor: _isDarkMode
                ? const Color(0xFF1E293B)
                : Colors.white,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: _isDarkMode
                ? Colors.white54
                : AppColors.textSecondary,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
            elevation: 0,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.search_outlined),
                activeIcon: Icon(Icons.search),
                label: 'Search',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.school_outlined),
                activeIcon: Icon(Icons.school),
                label: 'My Learning',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.notifications_none_outlined),
                activeIcon: Icon(Icons.notifications),
                label: 'Alerts',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Extracted My Learning body
  Widget _buildMyLearningTab(BuildContext context, CourseProvider cp, AuthProvider ap) {
    final progressMap = cp.progressMap;
    final enrolledCourses = cp.courses.where((c) => progressMap.containsKey(c.id)).toList();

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
        }

        progress.quizScores.forEach((_, score) {
          totalQuizScoreSum += score;
          totalQuizCount++;
        });
      }
    }

    final double averagePassRate = totalQuizCount > 0 ? (totalQuizScoreSum / totalQuizCount) : 0.0;

    int totalModulesAcrossAll = 0;
    int completedModulesAcrossAll = 0;
    int frontendCompleted = 0;
    int backendCompleted = 0;
    int fullstackCompleted = 0;

    for (var course in enrolledCourses) {
      final progress = progressMap[course.id];
      final total = course.modules.length;
      totalModulesAcrossAll += total;
      
      int completed = 0;
      if (progress != null) {
        completed = progress.completedModules.length;
        completedModulesAcrossAll += completed;
      }

      if (course.difficultyTag == 'frontend') {
        frontendCompleted += completed;
      } else if (course.difficultyTag == 'backend') {
        backendCompleted += completed;
      } else {
        fullstackCompleted += completed;
      }
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSizes.padMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Premium Analytics Panel
            if (enrolledCourses.isNotEmpty) ...[
              Container(
                padding: AppSizes.padMd,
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
                  border: Border.all(
                    color: AppColors.borderAccent.withValues(alpha: 0.15),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Learning Progress Analytics',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.deepText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Radial progress ring on the left
                        RadialProgressWidget(
                          percentage: totalModulesAcrossAll > 0
                              ? (completedModulesAcrossAll / totalModulesAcrossAll)
                              : 0.0,
                          centerText: totalModulesAcrossAll > 0
                              ? '${((completedModulesAcrossAll / totalModulesAcrossAll) * 100).round()}%'
                              : '0%',
                          label: 'COMPLETED',
                        ),
                        const SizedBox(width: AppSizes.spMd),
                        // Vertical Divider
                        Container(
                          height: 80,
                          width: 1,
                          color: AppColors.borderAccent.withValues(alpha: 0.3),
                        ),
                        const SizedBox(width: AppSizes.spMd),
                        // Pathway progress bars on the right
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildCategoryProgressRow(
                                'Frontend Developer',
                                frontendCompleted,
                                enrolledCourses
                                    .where((c) => c.difficultyTag == 'frontend')
                                    .fold(0, (sum, c) => sum + c.modules.length),
                                AppColors.primary,
                              ),
                              const SizedBox(height: 6),
                              _buildCategoryProgressRow(
                                'Backend Developer',
                                backendCompleted,
                                enrolledCourses
                                    .where((c) => c.difficultyTag == 'backend')
                                    .fold(0, (sum, c) => sum + c.modules.length),
                                AppColors.deepText,
                              ),
                              if (enrolledCourses.any((c) => c.difficultyTag == 'fullstack')) ...[
                                const SizedBox(height: 6),
                                _buildCategoryProgressRow(
                                  'Fullstack Specialist',
                                  fullstackCompleted,
                                  enrolledCourses
                                      .where((c) => c.difficultyTag == 'fullstack')
                                      .fold(0, (sum, c) => sum + c.modules.length),
                                  Colors.orange,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Quick Analytics Sub-Stat Bar
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: AppSizes.borderMd,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.orange, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                'Quiz Avg: ${averagePassRate.round()}%',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.deepText,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '$completedCoursesCount of ${enrolledCourses.length} courses completed',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSizes.spLg),

            // Enrolled courses header
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Enrolled Courses',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.deepText,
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
                  border: Border.all(color: AppColors.borderAccent.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.school_outlined, size: 54, color: AppColors.textLight),
                    const SizedBox(height: AppSizes.spMd),
                    const Text(
                      'No enrolled courses yet',
                      style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.deepText),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Tap Enroll Course above to browse available modules and begin.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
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
                  final completed = progress?.completedModules.length ?? 0;
                  final pct = totalModules > 0 ? (completed / totalModules) : 0.0;

                  // Determine a beautiful placeholder image based on difficulty
                  String imageUrl = 'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?auto=format&fit=crop&w=500&q=80';
                  if (course.difficultyTag == 'backend') {
                    imageUrl = 'https://images.unsplash.com/photo-1555066931-4365d14bab8c?auto=format&fit=crop&w=500&q=80';
                  } else if (course.difficultyTag == 'fullstack') {
                    imageUrl = 'https://images.unsplash.com/photo-1498050108023-c5249f4df085?auto=format&fit=crop&w=500&q=80';
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: AppSizes.spLg),
                    elevation: 8,
                    shadowColor: Colors.black.withValues(alpha: 0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ModuleLearningView(course: course),
                          ),
                        ).then((_) => _loadData());
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Top Image with Gradient Overlay
                          Stack(
                            children: [
                              Image.network(
                                imageUrl,
                                height: 140,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    height: 140,
                                    color: AppColors.primary.withValues(alpha: 0.1),
                                    child: const Center(
                                      child: Icon(Icons.code, size: 48, color: AppColors.primary),
                                    ),
                                  );
                                },
                              ),
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        Colors.black.withValues(alpha: 0.7),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 12,
                                right: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    course.difficultyTag.toUpperCase(),
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 12,
                                left: 12,
                                right: 12,
                                child: Text(
                                  course.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    shadows: [
                                      Shadow(
                                        offset: Offset(0, 1),
                                        blurRadius: 4,
                                        color: Colors.black54,
                                      ),
                                    ],
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          // Bottom Content Area
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.category_outlined, size: 16, color: AppColors.textSecondary),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        course.categoryName,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.textSecondary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const Icon(Icons.library_books_outlined, size: 16, color: AppColors.textSecondary),
                                    const SizedBox(width: 4),
                                    Text(
                                      '$totalModules Modules',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Progress: ${(pct * 100).round()}%',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.primary,
                                                ),
                                              ),
                                              Text(
                                                '$completed / $totalModules',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(8),
                                            child: LinearProgressIndicator(
                                              value: pct,
                                              minHeight: 8,
                                              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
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
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }



  Widget _buildCategoryProgressRow(String title, int completed, int total, Color progressColor) {
    final double pct = total > 0 ? (completed / total) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: AppColors.deepText,
              ),
            ),
            Text(
              '$completed/$total',
              style: const TextStyle(
                fontSize: 9.5,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 4,
            backgroundColor: AppColors.borderAccent.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation(progressColor),
          ),
        ),
      ],
    );
  }
}

class RadialProgressWidget extends StatelessWidget {
  final double percentage;
  final String centerText;
  final String label;

  const RadialProgressWidget({
    super.key,
    required this.percentage,
    required this.centerText,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 86,
          height: 86,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: RadialProgressPainter(
                    percentage: percentage,
                    baseColor: AppColors.borderAccent.withValues(alpha: 0.2),
                    progressColor: AppColors.primary,
                    strokeWidth: 8.0,
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      centerText,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.deepText,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 8,
                        color: AppColors.textLight,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class RadialProgressPainter extends CustomPainter {
  final double percentage;
  final Color baseColor;
  final Color progressColor;
  final double strokeWidth;

  RadialProgressPainter({
    required this.percentage,
    required this.baseColor,
    required this.progressColor,
    this.strokeWidth = 8.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final paintBase = Paint()
      ..color = baseColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, paintBase);

    final paintProgress = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final double sweepAngle = 2 * 3.141592653589793 * (percentage.isNaN ? 0.0 : percentage);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.141592653589793 / 2,
      sweepAngle,
      false,
      paintProgress,
    );
  }

  @override
  bool shouldRepaint(covariant RadialProgressPainter oldDelegate) {
    return oldDelegate.percentage != percentage ||
        oldDelegate.baseColor != baseColor ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
