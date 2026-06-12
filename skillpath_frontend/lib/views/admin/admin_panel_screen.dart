import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../../models/course_model.dart';
import '../../models/user_model.dart';
import '../../state/auth_provider.dart';
import '../../state/course_provider.dart';
import '../../services/api_service.dart';
import '../auth/login_screen.dart';
import 'widgets/dashboard_chart.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  int _currentIndex = 0;
  bool _isDarkMode = false;

  // Course Creator Form State
  final _courseTitleController = TextEditingController();
  String? _editingCourseId;

  // Category Creator State
  final _catFormKey = GlobalKey<FormState>();
  final _catNameController = TextEditingController();
  final _catDescController = TextEditingController();

  // Add User Form State
  final _addUserFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = 'student';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadData();
    });
  }

  Future<void> loadData() async {
    final cp = Provider.of<CourseProvider>(context, listen: false);
    await cp.fetchAdminDashboardData();
    await cp.fetchUsers();
    await cp.fetchCategories();
    await cp.fetchCourses();
  }

  @override
  void dispose() {
    _courseTitleController.dispose();
    _catNameController.dispose();
    _catDescController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Action methods
  void blockUnblockUser(UserModel user) async {
    final newStatus = user.status == 'active' ? 'blocked' : 'active';
    final cp = Provider.of<CourseProvider>(context, listen: false);
    final success = await cp.updateUserStatus(user.id, newStatus);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${user.name} is now $newStatus.'),
          backgroundColor: AppColors.primary,
        ),
      );
      loadData();
    }
  }

  void addCategory() async {
    if (!_catFormKey.currentState!.validate()) return;
    final cp = Provider.of<CourseProvider>(context, listen: false);
    final success = await cp.createCategory(
      _catNameController.text.trim(),
      _catDescController.text.trim(),
    );

    if (success && mounted) {
      _catNameController.clear();
      _catDescController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Category created successfully.'),
          backgroundColor: AppColors.primary,
        ),
      );
      loadData();
    }
  }

  void showAddUserDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Add User Account',
            style: TextStyle(
              color: AppColors.deepText,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: _addUserFormKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Enter name' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: Icon(Icons.email),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Enter email' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock),
                    ),
                    validator: (v) =>
                        v == null || v.length < 6 ? 'Enter min 6 chars' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedRole,
                    decoration: const InputDecoration(labelText: 'Role'),
                    items: const [
                      DropdownMenuItem(
                        value: 'student',
                        child: Text('Student'),
                      ),
                      DropdownMenuItem(value: 'admin', child: Text('Admin')),
                    ],
                    onChanged: (val) {
                      if (val != null) _selectedRole = val;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!_addUserFormKey.currentState!.validate()) return;
                final cp = Provider.of<CourseProvider>(context, listen: false);

                // Use admin-authorized endpoint to create user without switching session
                final api = ApiService();
                bool created = false;
                try {
                  final resp = await api.post('/auth/register', {
                    'name': _nameController.text.trim(),
                    'email': _emailController.text.trim(),
                    'password': _passwordController.text,
                    'role': _selectedRole,
                  }, requireAuth: true);
                  api.processResponse(resp);
                  created = true;
                } catch (e) {
                  created = false;
                }

                if (created) {
                  _nameController.clear();
                  _emailController.clear();
                  _passwordController.clear();
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('User added successfully!'),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  }
                  await cp.fetchAdminDashboardData();
                  await cp.fetchUsers();
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Registration failed'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                }
              },
              child: const Text('Add User'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final courseProvider = Provider.of<CourseProvider>(context);

    // Bottom navigation pages
    final List<Widget> pages = [
      buildDashboardTab(courseProvider, authProvider),
      buildCategoriesTab(courseProvider),
      buildCourseCreatorTab(courseProvider),
      buildProfileTab(authProvider),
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
              const Icon(
                Icons.auto_stories,
                color: AppColors.primary,
                size: 24,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'SkillPath Admin',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _isDarkMode ? Colors.white : AppColors.deepText,
                    fontWeight: FontWeight.bold,
                  ),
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
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : IndexedStack(index: _currentIndex, children: pages),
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
            onTap: (index) => setState(() => _currentIndex = index),
            type: BottomNavigationBarType.fixed,
            backgroundColor: _isDarkMode
                ? const Color(0xFF1E293B)
                : Colors.white,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: _isDarkMode
                ? Colors.white54
                : AppColors.textSecondary,
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 11,
            ),
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_outlined),
                activeIcon: Icon(Icons.dashboard),
                label: 'Dashboard',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.category_outlined),
                activeIcon: Icon(Icons.category),
                label: 'Categories',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.add_box_outlined),
                activeIcon: const Icon(Icons.add_box),
                label: _editingCourseId != null
                    ? 'Edit Course'
                    : 'Course Builder',
              ),
              const BottomNavigationBarItem(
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

  // REDESIGNED MOCKUP DASHBOARD - NOW COMPLETELY DYNAMIC FROM DB!
  Widget buildDashboardTab(CourseProvider cp, AuthProvider ap) {
    final stats = cp.adminStats;
    final totalUsersVal = stats['totalUsers'].toString();
    final activeCoursesVal = stats['activeCourses'].toString();
    final totalModulesCount = stats['totalModules'] ?? 0;
    final activeCoursesSubtext = "$totalModulesCount modules total";
    final quizzesVal = stats['quizzesTaken'].toString();
    final quizzesSubtext = "${stats['passRate']}% pass rate";
    final completionVal = "${stats['completionRate']}%";
    const String completionSubtext = "avg per course";

    return RefreshIndicator(
      onRefresh: loadData,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSizes.padMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo + Top Header row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.navigation,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'SkillPath',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: _isDarkMode ? Colors.white : AppColors.deepText,
                      ),
                    ),
                  ],
                ),
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.successLight,
                  child: const Text(
                    'HA',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      color: AppColors.deepText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.spMd),

            // Top Stats Grid Row
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.6,
              children: [
                buildMockupStatCard(
                  title: 'Total users',
                  value: totalUsersVal,
                  subtext: "students enrolled", // Dynamic subtext context
                  color: _isDarkMode
                      ? const Color(0xFF2DD4BF)
                      : AppColors.primary,
                ),
                buildMockupStatCard(
                  title: 'Active courses',
                  value: activeCoursesVal,
                  subtext: activeCoursesSubtext,
                  color: _isDarkMode
                      ? const Color(0xFF2DD4BF)
                      : AppColors.primary,
                ),
                buildMockupStatCard(
                  title: 'Quizzes taken',
                  value: quizzesVal,
                  subtext: quizzesSubtext,
                  color: _isDarkMode
                      ? const Color(0xFF2DD4BF)
                      : AppColors.primary,
                ),
                buildMockupStatCard(
                  title: 'Completion rate',
                  value: completionVal,
                  subtext: completionSubtext,
                  color: _isDarkMode
                      ? const Color(0xFF2DD4BF)
                      : AppColors.primary,
                ),
              ],
            ),
            const SizedBox(height: AppSizes.spLg),

            // Chart Widget Integration
            DashboardChart(
              registrationTrend: cp.registrationTrend,
              courseEnrollments: cp.courseEnrollments,
            ),
            const SizedBox(height: AppSizes.spLg),

            // Dual Layout Section: User Management & Course Management
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 600) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: buildUserManagementSection(cp)),
                      const SizedBox(width: AppSizes.spMd),
                      Expanded(
                        flex: 5,
                        child: buildCourseManagementSection(cp),
                      ),
                    ],
                  );
                } else {
                  return Column(
                    children: [
                      buildUserManagementSection(cp),
                      const SizedBox(height: AppSizes.spLg),
                      buildCourseManagementSection(cp),
                    ],
                  );
                }
              },
            ),
            const SizedBox(height: AppSizes.spXL),
          ],
        ),
      ),
    );
  }

  // LEFT COLUMN: USER MANAGEMENT (DYNAMIC DATABASE INTEGRATED)
  Widget buildUserManagementSection(CourseProvider cp) {
    // Dynamic users from backend
    final usersList = cp.adminUserList;

    return Container(
      padding: AppSizes.padMd,
      decoration: BoxDecoration(
        color: _isDarkMode ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: AppSizes.borderLg,
        border: Border.all(
          color: _isDarkMode
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.borderAccent.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'User management',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: _isDarkMode ? Colors.white : AppColors.deepText,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: showAddUserDialog,
                icon: Icon(
                  Icons.add,
                  size: 14,
                  color: _isDarkMode
                      ? const Color(0xFF2DD4BF)
                      : AppColors.primary,
                ),
                label: Text(
                  '+ Add user',
                  style: TextStyle(
                    color: _isDarkMode
                        ? const Color(0xFF2DD4BF)
                        : AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (usersList.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No registered student users found in database.',
                  style: TextStyle(
                    fontSize: 12,
                    color: _isDarkMode ? Colors.white38 : AppColors.textLight,
                  ),
                ),
              ),
            )
          else
            Column(
              children: usersList.map((user) {
                final status = user['status'] as String? ?? 'active';
                final isActive = status == 'active';
                final progressStr = user['progress'] as String? ?? '0%';

                final String displayId = user['email']!.length > 10
                    ? user['email']!.substring(0, 10) + '...'
                    : user['email']!;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    children: [
                      // Name & ID/email
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user['name'] ?? 'No Name',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: _isDarkMode
                                    ? Colors.white
                                    : AppColors.deepText,
                              ),
                            ),
                            Text(
                              displayId,
                              style: TextStyle(
                                fontSize: 10,
                                color: _isDarkMode
                                    ? Colors.white60
                                    : AppColors.textSecondary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      // Status Badge
                      Expanded(
                        flex: 3,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isActive
                                ? (_isDarkMode
                                      ? const Color(
                                          0xFF0D9488,
                                        ).withValues(alpha: 0.15)
                                      : AppColors.successLight)
                                : (_isDarkMode
                                      ? const Color(
                                          0xFFEF4444,
                                        ).withValues(alpha: 0.15)
                                      : AppColors.errorLight),
                            borderRadius: AppSizes.borderSm,
                          ),
                          child: Text(
                            isActive ? 'Active' : 'Blocked',
                            style: TextStyle(
                              color: isActive
                                  ? (_isDarkMode
                                        ? const Color(0xFF2DD4BF)
                                        : AppColors.deepText)
                                  : (_isDarkMode
                                        ? const Color(0xFFFCA5A5)
                                        : AppColors.errorDark),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      // Progress
                      Expanded(
                        flex: 2,
                        child: Center(
                          child: Text(
                            progressStr,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _isDarkMode
                                  ? Colors.white
                                  : AppColors.deepText,
                            ),
                          ),
                        ),
                      ),
                      // Action Trigger
                      Expanded(
                        flex: 3,
                        child: TextButton(
                          onPressed: () {
                            final dbUser = cp.users.firstWhere(
                              (u) => u.id == user['id'],
                            );
                            blockUnblockUser(dbUser);
                          },
                          child: Text(
                            isActive ? 'Block' : 'Unblock',
                            style: TextStyle(
                              color: isActive
                                  ? (_isDarkMode
                                        ? Colors.white70
                                        : AppColors.textSecondary)
                                  : (_isDarkMode
                                        ? const Color(0xFF2DD4BF)
                                        : AppColors.primary),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  // RIGHT COLUMN: COURSE MANAGEMENT (DYNAMIC DATABASE INTEGRATED)
  Widget buildCourseManagementSection(CourseProvider cp) {
    final courses = cp.courses;

    return Container(
      padding: AppSizes.padMd,
      decoration: BoxDecoration(
        color: _isDarkMode ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: AppSizes.borderLg,
        border: Border.all(
          color: _isDarkMode
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.borderAccent.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Course & quiz management',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: _isDarkMode ? Colors.white : AppColors.deepText,
                  ),
                ),
              ),
              const SizedBox.shrink(),
            ],
          ),
          const SizedBox(height: 8),

          if (courses.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No courses created in database yet.',
                  style: TextStyle(
                    fontSize: 12,
                    color: _isDarkMode ? Colors.white38 : AppColors.textLight,
                  ),
                ),
              ),
            )
          else
            Column(
              children: courses.map((course) {
                final modulesCount = course.modules.length;
                int quizCount = 0;
                for (var m in course.modules) {
                  if (m.quiz.isNotEmpty) quizCount++;
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              course.title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: _isDarkMode
                                    ? Colors.white
                                    : AppColors.deepText,
                              ),
                            ),
                            Text(
                              '$modulesCount modules • $quizCount quizzes',
                              style: TextStyle(
                                fontSize: 10,
                                color: _isDarkMode
                                    ? Colors.white60
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.error,
                              size: 18,
                            ),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  backgroundColor: _isDarkMode
                                      ? const Color(0xFF1E293B)
                                      : null,
                                  title: Text(
                                    'Delete Course',
                                    style: TextStyle(
                                      color: _isDarkMode ? Colors.white : null,
                                    ),
                                  ),
                                  content: Text(
                                    'Are you sure you want to delete "${course.title}"?',
                                    style: TextStyle(
                                      color: _isDarkMode
                                          ? Colors.white70
                                          : null,
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(false),
                                      child: const Text('Cancel'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(true),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.error,
                                      ),
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                final success = await cp.deleteCourse(
                                  course.id,
                                );
                                if (success && mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Course deleted'),
                                      backgroundColor: AppColors.primary,
                                    ),
                                  );
                                  loadData();
                                }
                              }
                            },
                          ),
                          TextButton(
                            onPressed: () {
                              showCreateCourseWizard(
                                context,
                                courseToEdit: course,
                              );
                            },
                            child: Text(
                              'Edit',
                              style: TextStyle(
                                color: _isDarkMode
                                    ? const Color(0xFF2DD4BF)
                                    : AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget buildMockupStatCard({
    required String title,
    required String value,
    required String subtext,
    required Color color,
  }) {
    final cardBg = _isDarkMode
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.white.withValues(alpha: 0.85);
    final borderColor = _isDarkMode
        ? Colors.white.withValues(alpha: 0.1)
        : AppColors.borderAccent.withValues(alpha: 0.25);
    final shadowColor = _isDarkMode
        ? Colors.black.withValues(alpha: 0.2)
        : Colors.black.withValues(alpha: 0.02);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: _isDarkMode
                        ? Colors.white70
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: _isDarkMode ? Colors.white : AppColors.deepText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtext,
            style: TextStyle(
              fontSize: 9.5,
              color: _isDarkMode ? Colors.white38 : AppColors.textLight,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // CATEGORIES TAB
  Widget buildCategoriesTab(CourseProvider cp) {
    return SingleChildScrollView(
      padding: AppSizes.padMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: AppSizes.padMd,
            decoration: BoxDecoration(
              color: _isDarkMode ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: AppSizes.borderLg,
              border: Border.all(
                color: _isDarkMode
                    ? Colors.white.withValues(alpha: 0.08)
                    : AppColors.borderAccent.withValues(alpha: 0.2),
              ),
            ),
            child: Form(
              key: _catFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Create Pathway Category',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _isDarkMode ? Colors.white : AppColors.deepText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _catNameController,
                    decoration: InputDecoration(
                      labelText: 'Category Name',
                      filled: true,
                      fillColor: _isDarkMode
                          ? Colors.white.withValues(alpha: 0.05)
                          : AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Enter name' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _catDescController,
                    decoration: InputDecoration(
                      labelText: 'Description',
                      filled: true,
                      fillColor: _isDarkMode
                          ? Colors.white.withValues(alpha: 0.05)
                          : AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Enter description' : null,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: addCategory,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Add Category'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.spLg),
          Text(
            'Active Categories',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _isDarkMode ? Colors.white : AppColors.deepText,
            ),
          ),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cp.categories.length,
            itemBuilder: (context, index) {
              final cat = cp.categories[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: AppSizes.padMd,
                decoration: BoxDecoration(
                  color: _isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: AppSizes.borderMd,
                  border: Border.all(
                    color: _isDarkMode
                        ? Colors.white.withValues(alpha: 0.08)
                        : AppColors.borderAccent.withValues(alpha: 0.15),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cat.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _isDarkMode ? Colors.white : AppColors.deepText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      cat.description,
                      style: TextStyle(
                        fontSize: 12,
                        color: _isDarkMode
                            ? Colors.white60
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // COURSE CREATOR INTRO PAGE / TAB PLACEHOLDER
  Widget buildCourseCreatorTab(CourseProvider cp) {
    final isDark = _isDarkMode;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.architecture,
                size: 44,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Course Builder Wizard',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.deepText,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Design step-by-step learning pathways with our structured 3-step creation wizard.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white70 : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.03)
                    : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : AppColors.borderAccent.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                children: [
                  buildStepIntroItem(
                    '1',
                    'Course Information',
                    'Configure title, pathway categories, and difficulty levels.',
                    isDark,
                  ),
                  const Divider(height: 20),
                  buildStepIntroItem(
                    '2',
                    'Curriculum Modules',
                    'Create learning modules and customize interactive skill quizzes.',
                    isDark,
                  ),
                  const Divider(height: 20),
                  buildStepIntroItem(
                    '3',
                    'Module Resources & Finish',
                    'Add documents or video links mapped directly to modules.',
                    isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: () => showCreateCourseWizard(context),
              icon: const Icon(Icons.bolt, size: 18),
              label: const Text('Launch Course Builder'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildStepIntroItem(
    String number,
    String title,
    String desc,
    bool isDark,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.deepText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: TextStyle(
                  fontSize: 11.5,
                  color: isDark ? Colors.white60 : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // WIZARD LAUNCH HELPER
  Future<void> showCreateCourseWizard(
    BuildContext context, {
    CourseModel? courseToEdit,
  }) async {
    // Open the wizard and await a boolean result indicating success
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _CourseWizardDialog(courseToEdit: courseToEdit);
      },
    );

    // If dialog returned true, show snackbar and refresh data from parent context
    if (result == true) {
      final cp = Provider.of<CourseProvider>(context, listen: false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            courseToEdit != null
                ? 'Course updated successfully.'
                : 'Course created successfully.',
          ),
          backgroundColor: AppColors.primary,
        ),
      );
      // Refresh admin data
      await cp.fetchAdminDashboardData();
      await cp.fetchCourses();
    }
  }

  // ADMIN PROFILE TAB
  Widget buildProfileTab(AuthProvider ap) {
    final user = ap.currentUser;
    return SingleChildScrollView(
      padding: AppSizes.padMd,
      child: Column(
        children: [
          const SizedBox(height: 20),
          CircleAvatar(
            radius: 46,
            backgroundColor: AppColors.primary,
            child: CircleAvatar(
              radius: 43,
              backgroundColor: _isDarkMode
                  ? const Color(0xFF1E293B)
                  : Colors.white,
              child: Text(
                user?.name.substring(0, 2).toUpperCase() ?? 'AD',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            user?.name ?? 'Admin Manager',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _isDarkMode ? Colors.white : AppColors.deepText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            user?.email ?? 'admin@skillpath.com',
            style: TextStyle(
              fontSize: 13,
              color: _isDarkMode ? Colors.white60 : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _isDarkMode
                  ? const Color(0xFF0D9488).withValues(alpha: 0.12)
                  : AppColors.successLight,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _isDarkMode
                    ? Colors.white.withValues(alpha: 0.08)
                    : AppColors.borderAccent,
              ),
            ),
            child: Text(
              'PROFESSIONAL PROFILE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: _isDarkMode
                    ? const Color(0xFF2DD4BF)
                    : AppColors.deepText,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            color: _isDarkMode ? const Color(0xFF0B1220) : Colors.white,
            child: ListTile(
              leading: const Icon(
                Icons.badge_outlined,
                color: AppColors.primary,
              ),
              title: Text(
                'Role',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : AppColors.deepText,
                ),
              ),
              subtitle: Text(
                user?.role.toUpperCase() ?? 'ADMIN',
                style: TextStyle(
                  color: _isDarkMode ? Colors.white60 : AppColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            color: _isDarkMode ? const Color(0xFF0B1220) : Colors.white,
            child: ListTile(
              leading: const Icon(Icons.business, color: AppColors.primary),
              title: Text(
                'Organization',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : AppColors.deepText,
                ),
              ),
              subtitle: Text(
                'SkillPath',
                style: TextStyle(
                  color: _isDarkMode ? Colors.white60 : AppColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.logout, color: AppColors.error),
              title: const Text(
                'Log Out',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.error,
                ),
              ),
              subtitle: const Text('Exit Admin Session safely'),
              onTap: () {
                ap.logout();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 3-STEP COURSE CREATOR WIZARD DIALOG
// -----------------------------------------------------------------------------
class _CourseWizardDialog extends StatefulWidget {
  final CourseModel? courseToEdit;

  const _CourseWizardDialog({this.courseToEdit});

  @override
  State<_CourseWizardDialog> createState() => _CourseWizardDialogState();
}

class _CourseWizardDialogState extends State<_CourseWizardDialog> {
  int currentStep = 0; // 0: Info, 1: Modules, 2: Resources

  // Step 1 Form Keys & Controllers
  final formKey1 = GlobalKey<FormState>();
  late TextEditingController titleController;
  String? selectedCategoryId;
  String difficultyTag = 'frontend';

  // Step 2 Module Lists (contains quiz data)
  List<ModuleModel> modules = [];

  // Lessons per module (step 2)
  List<List<_TempLesson>> moduleLessons = [];

  // Course-level quiz (step 3)
  List<QuizQuestionModel> courseQuiz = [];

  // Step 4 Resource list + certificate
  List<_TempResource> resources = [];
  String? certificateUrl;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(
      text: widget.courseToEdit?.title ?? '',
    );
    selectedCategoryId = widget.courseToEdit?.categoryId;
    difficultyTag = widget.courseToEdit?.difficultyTag ?? 'frontend';

    if (widget.courseToEdit != null) {
      // Load modules
      modules = widget.courseToEdit!.modules.map((m) {
        return ModuleModel(
          title: m.title,
          order: m.order,
          resources: m.resources,
          quiz: m.quiz,
        );
      }).toList();

      // Load resources into flat temp list
      for (int i = 0; i < modules.length; i++) {
        for (var r in modules[i].resources) {
          resources.add(
            _TempResource(
              moduleIndex: i,
              name: r.name,
              type: r.type,
              link: r.link,
              description: r.description ?? '',
              estimatedMinutes: r.estimatedMinutes ?? 5,
            ),
          );
        }
      }
      // Initialize lessons per module from resources (map video/doc -> lesson)
      moduleLessons = List.generate(modules.length, (i) => []);
      for (int i = 0; i < modules.length; i++) {
        for (var r in modules[i].resources) {
          moduleLessons[i].add(
            _TempLesson(
              id: '',
              title: r.name,
              type: r.type == 'video' ? 'Video' : 'Article',
              duration: r.estimatedMinutes ?? 5,
            ),
          );
        }
      }
    } else {
      // Pre-fill with a default empty module
      modules = [
        ModuleModel(
          title: 'Module 1: Getting Started',
          order: 0,
          resources: [],
          quiz: [],
        ),
      ];
      moduleLessons = [
        [
          _TempLesson(
            id: '',
            title: 'Getting Started',
            type: 'Video',
            duration: 10,
          ),
        ],
      ];
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  void nextStep() {
    if (currentStep == 0) {
      if (formKey1.currentState!.validate()) {
        setState(() => currentStep++);
      }
    } else if (currentStep == 1) {
      if (modules.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please add at least one module before proceeding.'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      setState(() => currentStep++);
    } else if (currentStep < 4) {
      setState(() => currentStep++);
    }
  }

  void prevStep() {
    if (currentStep > 0) {
      setState(() => currentStep--);
    }
  }

  void submitWizard() async {
    final cp = Provider.of<CourseProvider>(context, listen: false);
    final ap = Provider.of<AuthProvider>(context, listen: false);

    // Auto-select first category if none chosen but categories exist
    if ((selectedCategoryId == null || selectedCategoryId!.isEmpty) &&
        cp.categories.isNotEmpty) {
      setState(() => selectedCategoryId = cp.categories.first.id);
    }

    if (titleController.text.trim().isEmpty) {
      // Make sure the user sees the form and an error message
      setState(() => currentStep = 0);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill required course information.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (modules.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one module.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => isSaving = true);

    // Require admin authentication before creating/updating courses
    if (!ap.isAuthenticated ||
        ap.currentUser == null ||
        !ap.currentUser!.isAdmin) {
      setState(() => isSaving = false);

      final proceedToLogin = await showDialog<bool>(
        context: context,
        builder: (dCtx) => AlertDialog(
          title: const Text('Admin Login Required'),
          content: const Text(
            'You must be signed in as an admin to create or update courses. Would you like to log in now?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dCtx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dCtx).pop(true),
              child: const Text('Login'),
            ),
          ],
        ),
      );

      if (proceedToLogin == true) {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
      }

      return;
    }

    // Build final modules: include lessons (as resources), module quizzes, and resources
    List<ModuleModel> finalModules = List.generate(modules.length, (i) {
      final m = modules[i];
      final moduleResources = <ResourceModel>[];

      // Add lessons from moduleLessons as resources
      if (i < moduleLessons.length) {
        for (var ls in moduleLessons[i]) {
          moduleResources.add(
            ResourceModel(
              name: ls.title.trim().isEmpty
                  ? 'Untitled Lesson'
                  : ls.title.trim(),
              type: ls.type.toLowerCase().contains('video') ? 'video' : 'doc',
              link: 'https://',
              description: null,
              estimatedMinutes: ls.duration,
            ),
          );
        }
      }

      // Add explicit resources selected in resources step
      for (var r in resources) {
        if (r.moduleIndex == i) {
          moduleResources.add(
            ResourceModel(
              name: r.name.trim().isEmpty ? 'Untitled Resource' : r.name.trim(),
              type: r.type,
              link: r.link.trim().isEmpty ? 'https://' : r.link.trim(),
              description: r.description.trim().isEmpty
                  ? null
                  : r.description.trim(),
              estimatedMinutes: r.estimatedMinutes,
            ),
          );
        }
      }

      return ModuleModel(
        title: m.title.trim().isEmpty ? 'Untitled Module' : m.title.trim(),
        order: i,
        resources: moduleResources,
        quiz: m.quiz,
      );
    });

    final title = titleController.text.trim();
    final catId = selectedCategoryId ?? '';
    final diff = difficultyTag;

    bool success;
    if (widget.courseToEdit != null) {
      success = await cp.updateCourse(
        widget.courseToEdit!.id,
        title,
        catId,
        diff,
        finalModules,
      );
    } else {
      success = await cp.createCourse(title, catId, diff, finalModules);
    }

    if (mounted) {
      setState(() => isSaving = false);
      if (success) {
        // Close dialog and return success to caller so parent can show SnackBar and refresh
        Navigator.of(context).pop(true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(cp.errorMessage ?? 'An error occurred while saving.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cp = Provider.of<CourseProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Dialog Title Bar
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      widget.courseToEdit != null
                          ? Icons.edit_note
                          : Icons.add_to_photos,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        widget.courseToEdit != null
                            ? 'Edit Course Wizard'
                            : 'Create Course Wizard',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: isDark ? Colors.white : AppColors.deepText,
                        ),
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: isSaving
                      ? null
                      : () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Step Indicator Header
            buildStepIndicator(isDark),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),

            // Dialog Step Content Body
            Expanded(
              child: isSaving
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: AppColors.primary),
                          SizedBox(height: 16),
                          Text('Saving course transaction...'),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      child: buildCurrentStepView(cp, isDark),
                    ),
            ),

            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),

            // Footer Navigation Buttons
            if (!isSaving)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Back Button
                  OutlinedButton(
                    onPressed: currentStep > 0 ? prevStep : null,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Back'),
                  ),
                  // Next / Finish Button
                  ElevatedButton(
                    onPressed: currentStep < 4 ? nextStep : submitWizard,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      currentStep < 4
                          ? 'Next'
                          : (widget.courseToEdit != null
                                ? 'Save Changes'
                                : 'Finish'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget buildStepIndicator(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        buildStepDot(0, 'Info', isDark),
        buildStepLine(0, isDark),
        buildStepDot(1, 'Modules', isDark),
        buildStepLine(1, isDark),
        buildStepDot(2, 'Quiz', isDark),
        buildStepLine(2, isDark),
        buildStepDot(3, 'Resources', isDark),
        buildStepLine(3, isDark),
        buildStepDot(4, 'Review', isDark),
      ],
    );
  }

  Widget buildStepDot(int step, String label, bool isDark) {
    final isActive = currentStep == step;
    final isCompleted = currentStep > step;

    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary
                : isCompleted
                ? AppColors.successLight
                : isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.grey.shade200,
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive
                  ? AppColors.primaryDark
                  : isCompleted
                  ? AppColors.primary
                  : isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.grey.shade300,
              width: 2,
            ),
          ),
          child: Center(
            child: isCompleted
                ? const Icon(Icons.check, color: AppColors.primary, size: 16)
                : Text(
                    '${step + 1}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: isActive
                          ? Colors.white
                          : isDark
                          ? Colors.white60
                          : Colors.grey.shade600,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isActive || isCompleted
                ? FontWeight.bold
                : FontWeight.normal,
            color: isActive
                ? AppColors.primary
                : isDark
                ? Colors.white60
                : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget buildStepLine(int startStep, bool isDark) {
    final isCompleted = currentStep > startStep;
    return Container(
      width: 40,
      height: 3,
      margin: const EdgeInsets.only(bottom: 16, left: 4, right: 4),
      decoration: BoxDecoration(
        color: isCompleted
            ? AppColors.primary
            : isDark
            ? Colors.white.withValues(alpha: 0.1)
            : Colors.grey.shade300,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget buildCurrentStepView(CourseProvider cp, bool isDark) {
    switch (currentStep) {
      case 0:
        return buildStep1Info(cp, isDark);
      case 1:
        return buildStep2Modules(isDark);
      case 2:
        return buildStep3Quiz(isDark);
      case 3:
        return buildStep4Resources(isDark);
      case 4:
        return buildStep5Review(isDark);
      default:
        return const SizedBox();
    }
  }

  // STEP 1: COURSE INFO
  Widget buildStep1Info(CourseProvider cp, bool isDark) {
    return Form(
      key: formKey1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Course Details',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 4),
          const Text(
            'Fill out the basic information for this course pathway.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: titleController,
            decoration: InputDecoration(
              labelText: 'Course Title',
              prefixIcon: const Icon(Icons.title),
              filled: true,
              fillColor: isDark
                  ? Colors.white.withValues(alpha: 0.03)
                  : Colors.grey.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            validator: (v) => v == null || v.trim().isEmpty
                ? 'Please enter course title'
                : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: selectedCategoryId,
            decoration: InputDecoration(
              labelText: 'Category',
              prefixIcon: const Icon(Icons.category_outlined),
              filled: true,
              fillColor: isDark
                  ? Colors.white.withValues(alpha: 0.03)
                  : Colors.grey.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: cp.categories.map((c) {
              return DropdownMenuItem(value: c.id, child: Text(c.name));
            }).toList(),
            onChanged: (val) => setState(() => selectedCategoryId = val),
            validator: (v) => v == null ? 'Please select a category' : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: difficultyTag,
            decoration: InputDecoration(
              labelText: 'Difficulty Tag',
              prefixIcon: const Icon(Icons.speed),
              filled: true,
              fillColor: isDark
                  ? Colors.white.withValues(alpha: 0.03)
                  : Colors.grey.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: const [
              DropdownMenuItem(value: 'frontend', child: Text('FRONTEND')),
              DropdownMenuItem(value: 'backend', child: Text('BACKEND')),
              DropdownMenuItem(value: 'fullstack', child: Text('FULLSTACK')),
            ],
            onChanged: (val) {
              if (val != null) setState(() => difficultyTag = val);
            },
          ),
        ],
      ),
    );
  }

  // STEP 2: MODULES & QUIZZES
  Widget buildStep2Modules(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Modules (${modules.length})',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Define the modules and their interactive quizzes.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  modules.add(
                    ModuleModel(
                      title: 'Module ${modules.length + 1}',
                      order: modules.length,
                      resources: [],
                      quiz: [],
                    ),
                  );
                });
              },
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Module'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.successLight,
                foregroundColor: AppColors.primary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (modules.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                'No modules added yet. Tap "Add Module" to begin.',
                style: TextStyle(color: isDark ? Colors.white38 : Colors.grey),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: modules.length,
            itemBuilder: (context, mIndex) {
              final m = modules[mIndex];

              return Card(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : AppColors.borderAccent.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                margin: const EdgeInsets.only(bottom: 16),
                child: ExpansionTile(
                  initiallyExpanded:
                      mIndex == 0 || mIndex == modules.length - 1,
                  leading: CircleAvatar(
                    radius: 12,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Text(
                      '${mIndex + 1}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  title: Text(
                    m.title.isEmpty ? 'Untitled Module' : m.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.deepText,
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppColors.error,
                    ),
                    onPressed: () {
                      setState(() {
                        modules.removeAt(mIndex);
                        if (mIndex < moduleLessons.length) {
                          moduleLessons.removeAt(mIndex);
                        }
                        // Update order indices
                        for (int i = 0; i < modules.length; i++) {
                          modules[i] = ModuleModel(
                            title: modules[i].title,
                            order: i,
                            resources: modules[i].resources,
                            quiz: modules[i].quiz,
                          );
                        }
                        // Update resources module mappings
                        resources.removeWhere((r) => r.moduleIndex == mIndex);
                        for (var r in resources) {
                          if (r.moduleIndex > mIndex) {
                            r.moduleIndex--;
                          }
                        }
                      });
                    },
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            initialValue: m.title,
                            decoration: const InputDecoration(
                              labelText: 'Module Title',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (val) {
                              modules[mIndex] = ModuleModel(
                                title: val,
                                order: mIndex,
                                resources: m.resources,
                                quiz: m.quiz,
                              );
                            },
                          ),
                          const SizedBox(height: 16),

                          // INLINE QUIZ EDITOR FOR THIS MODULE
                          buildInlineQuizEditor(mIndex, isDark),
                          const SizedBox(height: 12),
                          // LESSONS EDITOR FOR THIS MODULE
                          buildLessonsEditor(mIndex, isDark),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget buildInlineQuizEditor(int mIndex, bool isDark) {
    final module = modules[mIndex];
    final quiz = module.quiz;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.02)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.quiz_outlined,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Module Quiz (${quiz.length} Questions)',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    final updatedQuiz = List<QuizQuestionModel>.from(quiz);
                    updatedQuiz.add(
                      QuizQuestionModel(
                        question: 'New Question',
                        options: ['', '', '', ''],
                        correctOptionIndex: 0,
                      ),
                    );
                    modules[mIndex] = ModuleModel(
                      title: module.title,
                      order: mIndex,
                      resources: module.resources,
                      quiz: updatedQuiz,
                    );
                  });
                },
                icon: const Icon(Icons.add, size: 14),
                label: const Text('Add Q'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (quiz.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No quiz questions configured for this module.',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white30 : Colors.grey.shade500,
                  ),
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: quiz.length,
              itemBuilder: (context, qIndex) {
                final q = quiz[qIndex];
                List<String> options = List.from(q.options);
                while (options.length < 4) {
                  options.add('');
                }

                return Card(
                  color: isDark ? const Color(0xFF0F172A) : Colors.white,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.grey.shade200,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                initialValue: q.question,
                                decoration: const InputDecoration(
                                  labelText: 'Question Text',
                                  isDense: true,
                                  border: UnderlineInputBorder(),
                                ),
                                onChanged: (v) {
                                  final updatedQuiz =
                                      List<QuizQuestionModel>.from(quiz);
                                  updatedQuiz[qIndex] = QuizQuestionModel(
                                    question: v,
                                    options: options,
                                    correctOptionIndex: q.correctOptionIndex,
                                  );
                                  modules[mIndex] = ModuleModel(
                                    title: module.title,
                                    order: mIndex,
                                    resources: module.resources,
                                    quiz: updatedQuiz,
                                  );
                                },
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.error,
                                size: 18,
                              ),
                              onPressed: () {
                                setState(() {
                                  final updatedQuiz =
                                      List<QuizQuestionModel>.from(quiz);
                                  updatedQuiz.removeAt(qIndex);
                                  modules[mIndex] = ModuleModel(
                                    title: module.title,
                                    order: mIndex,
                                    resources: module.resources,
                                    quiz: updatedQuiz,
                                  );
                                });
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Options A, B, C, D
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          childAspectRatio: 2.8,
                          mainAxisSpacing: 6,
                          crossAxisSpacing: 8,
                          children: List.generate(4, (oIndex) {
                            return TextFormField(
                              initialValue: options[oIndex],
                              decoration: InputDecoration(
                                labelText:
                                    'Option ${String.fromCharCode(65 + oIndex)}',
                                isDense: true,
                                border: const OutlineInputBorder(),
                              ),
                              onChanged: (v) {
                                options[oIndex] = v;
                                final updatedQuiz =
                                    List<QuizQuestionModel>.from(quiz);
                                updatedQuiz[qIndex] = QuizQuestionModel(
                                  question: q.question,
                                  options: options,
                                  correctOptionIndex: q.correctOptionIndex,
                                );
                                modules[mIndex] = ModuleModel(
                                  title: module.title,
                                  order: mIndex,
                                  resources: module.resources,
                                  quiz: updatedQuiz,
                                );
                              },
                            );
                          }),
                        ),
                        const SizedBox(height: 8),

                        // Correct option
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Correct Option Index:',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            DropdownButton<int>(
                              value: q.correctOptionIndex,
                              items: const [
                                DropdownMenuItem(
                                  value: 0,
                                  child: Text('Option A'),
                                ),
                                DropdownMenuItem(
                                  value: 1,
                                  child: Text('Option B'),
                                ),
                                DropdownMenuItem(
                                  value: 2,
                                  child: Text('Option C'),
                                ),
                                DropdownMenuItem(
                                  value: 3,
                                  child: Text('Option D'),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    final updatedQuiz =
                                        List<QuizQuestionModel>.from(quiz);
                                    updatedQuiz[qIndex] = QuizQuestionModel(
                                      question: q.question,
                                      options: options,
                                      correctOptionIndex: val,
                                    );
                                    modules[mIndex] = ModuleModel(
                                      title: module.title,
                                      order: mIndex,
                                      resources: module.resources,
                                      quiz: updatedQuiz,
                                    );
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // LESSONS EDITOR
  Widget buildLessonsEditor(int mIndex, bool isDark) {
    final lessons = moduleLessons.length > mIndex
        ? moduleLessons[mIndex]
        : <_TempLesson>[];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.02)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.03)
              : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Lessons (${lessons.length})',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    if (moduleLessons.length <= mIndex) {
                      // ensure index exists
                      while (moduleLessons.length <= mIndex) {
                        moduleLessons.add([]);
                      }
                    }
                    moduleLessons[mIndex].add(
                      _TempLesson(
                        id: '',
                        title: 'New Lesson',
                        type: 'Video',
                        duration: 5,
                      ),
                    );
                  });
                },
                icon: const Icon(Icons.add, size: 14),
                label: const Text('Add Lesson'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (lessons.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                'No lessons defined for this module.',
                style: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
              ),
            )
          else
            Column(
              children: List.generate(lessons.length, (lIndex) {
                final lesson = lessons[lIndex];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                initialValue: lesson.title,
                                decoration: const InputDecoration(
                                  labelText: 'Lesson Title',
                                  isDense: true,
                                ),
                                onChanged: (v) => lesson.title = v,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.error,
                              ),
                              onPressed: () {
                                setState(
                                  () => moduleLessons[mIndex].removeAt(lIndex),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: lesson.type,
                                items: const [
                                  DropdownMenuItem(
                                    value: 'Video',
                                    child: Text('Video'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Article',
                                    child: Text('Article'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Quiz',
                                    child: Text('Quiz'),
                                  ),
                                ],
                                onChanged: (v) =>
                                    setState(() => lesson.type = v ?? 'Video'),
                                decoration: const InputDecoration(
                                  labelText: 'Type',
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 110,
                              child: TextFormField(
                                initialValue: lesson.duration.toString(),
                                decoration: const InputDecoration(
                                  labelText: 'Duration (min)',
                                  isDense: true,
                                ),
                                keyboardType: TextInputType.number,
                                onChanged: (v) {
                                  final parsed =
                                      int.tryParse(v) ?? lesson.duration;
                                  setState(() => lesson.duration = parsed);
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }

  // STEP 3: COURSE-LEVEL QUIZ
  Widget buildStep3Quiz(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Course Quiz',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                SizedBox(height: 2),
                Text(
                  'Optional course-level assessment questions.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  courseQuiz.add(
                    QuizQuestionModel(
                      question: 'New Question',
                      options: ['', '', '', ''],
                      correctOptionIndex: 0,
                    ),
                  );
                });
              },
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Question'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (courseQuiz.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                'No course-level questions added.',
                style: TextStyle(color: isDark ? Colors.white38 : Colors.grey),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: courseQuiz.length,
            itemBuilder: (context, qIndex) {
              final q = courseQuiz[qIndex];
              List<String> options = List.from(q.options);
              while (options.length < 4) {
                options.add('');
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: q.question,
                              decoration: const InputDecoration(
                                labelText: 'Question Text',
                                isDense: true,
                                border: UnderlineInputBorder(),
                              ),
                              onChanged: (v) {
                                setState(
                                  () => courseQuiz[qIndex] = QuizQuestionModel(
                                    question: v,
                                    options: options,
                                    correctOptionIndex: q.correctOptionIndex,
                                  ),
                                );
                              },
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.error,
                            ),
                            onPressed: () =>
                                setState(() => courseQuiz.removeAt(qIndex)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: 2.8,
                        mainAxisSpacing: 6,
                        crossAxisSpacing: 8,
                        children: List.generate(4, (oIndex) {
                          return TextFormField(
                            initialValue: options[oIndex],
                            decoration: InputDecoration(
                              labelText:
                                  'Option ${String.fromCharCode(65 + oIndex)}',
                              isDense: true,
                              border: const OutlineInputBorder(),
                            ),
                            onChanged: (v) {
                              options[oIndex] = v;
                              setState(
                                () => courseQuiz[qIndex] = QuizQuestionModel(
                                  question: q.question,
                                  options: options,
                                  correctOptionIndex: q.correctOptionIndex,
                                ),
                              );
                            },
                          );
                        }),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Correct Option:'),
                          DropdownButton<int>(
                            value: q.correctOptionIndex,
                            items: const [
                              DropdownMenuItem(
                                value: 0,
                                child: Text('Option A'),
                              ),
                              DropdownMenuItem(
                                value: 1,
                                child: Text('Option B'),
                              ),
                              DropdownMenuItem(
                                value: 2,
                                child: Text('Option C'),
                              ),
                              DropdownMenuItem(
                                value: 3,
                                child: Text('Option D'),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) {
                                setState(
                                  () => courseQuiz[qIndex] = QuizQuestionModel(
                                    question: q.question,
                                    options: options,
                                    correctOptionIndex: v,
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  // STEP 4: RESOURCES & CERTIFICATE
  Widget buildStep4Resources(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Module Resources',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                SizedBox(height: 2),
                Text(
                  'Add learning documents or videos mapped to modules.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  resources.add(
                    _TempResource(
                      moduleIndex: 0,
                      name: 'New Resource',
                      type: 'doc',
                      link: 'https://',
                      description: '',
                      estimatedMinutes: 5,
                    ),
                  );
                });
              },
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Resource'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.successLight,
                foregroundColor: AppColors.primary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (resources.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                'No resources configured yet. Tap "Add Resource" to begin.',
                style: TextStyle(color: isDark ? Colors.white38 : Colors.grey),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: resources.length,
            itemBuilder: (context, rIndex) {
              final r = resources[rIndex];

              return Card(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : AppColors.borderAccent.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              initialValue: r.moduleIndex < modules.length
                                  ? r.moduleIndex
                                  : 0,
                              decoration: const InputDecoration(
                                labelText: 'Belongs to Module',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                              items: List.generate(modules.length, (index) {
                                final title = modules[index].title;
                                final display = title.isEmpty
                                    ? 'Module #${index + 1}'
                                    : title;
                                return DropdownMenuItem(
                                  value: index,
                                  child: Text(display),
                                );
                              }),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => r.moduleIndex = val);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.error,
                            ),
                            onPressed: () {
                              setState(() => resources.removeAt(rIndex));
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: TextFormField(
                              initialValue: r.name,
                              decoration: const InputDecoration(
                                labelText: 'Resource Title',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (v) => r.name = v,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: DropdownButtonFormField<String>(
                              initialValue: r.type,
                              decoration: const InputDecoration(
                                labelText: 'Type',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'doc',
                                  child: Text('DOC (PDF)'),
                                ),
                                DropdownMenuItem(
                                  value: 'video',
                                  child: Text('VIDEO'),
                                ),
                              ],
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => r.type = v);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        initialValue: r.link,
                        decoration: const InputDecoration(
                          labelText: 'Resource URL / Link',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (v) => r.link = v,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: TextFormField(
                              initialValue: r.description,
                              decoration: const InputDecoration(
                                labelText: 'Description (Optional)',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (v) => r.description = v,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              initialValue: r.estimatedMinutes.toString(),
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Est. Mins',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (v) {
                                final parsed = int.tryParse(v);
                                if (parsed != null) {
                                  r.estimatedMinutes = parsed;
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  // STEP 5: REVIEW & SUBMIT
  Widget buildStep5Review(bool isDark) {
    final moduleCount = modules.length;
    int lessonsCount = 0;
    for (var list in moduleLessons) {
      lessonsCount += list.length;
    }
    final resourcesCount = resources.length;
    final quizCount =
        courseQuiz.length + modules.fold<int>(0, (p, m) => p + m.quiz.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Review Course',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 12),
        ListTile(
          title: const Text('Title'),
          subtitle: Text(titleController.text.trim()),
          trailing: TextButton(
            onPressed: () => setState(() => currentStep = 0),
            child: const Text('Edit'),
          ),
        ),
        ListTile(
          title: const Text('Category'),
          subtitle: Text(selectedCategoryId ?? '-'),
          trailing: TextButton(
            onPressed: () => setState(() => currentStep = 0),
            child: const Text('Edit'),
          ),
        ),
        ListTile(
          title: const Text('Modules'),
          subtitle: Text('$moduleCount modules · $lessonsCount lessons'),
          trailing: TextButton(
            onPressed: () => setState(() => currentStep = 1),
            child: const Text('Edit'),
          ),
        ),
        ListTile(
          title: const Text('Quiz Questions'),
          subtitle: Text('$quizCount questions'),
          trailing: TextButton(
            onPressed: () => setState(() => currentStep = 2),
            child: const Text('Edit'),
          ),
        ),
        ListTile(
          title: const Text('Resources'),
          subtitle: Text('$resourcesCount resources'),
          trailing: TextButton(
            onPressed: () => setState(() => currentStep = 3),
            child: const Text('Edit'),
          ),
        ),
      ],
    );
  }
}

class _TempResource {
  int moduleIndex;
  String name;
  String type;
  String link;
  String description;
  int estimatedMinutes;

  _TempResource({
    required this.moduleIndex,
    required this.name,
    required this.type,
    required this.link,
    required this.description,
    required this.estimatedMinutes,
  });
}

class _TempLesson {
  String id;
  String title;
  String type;
  int duration;

  _TempLesson({
    required this.id,
    required this.title,
    required this.type,
    required this.duration,
  });
}
