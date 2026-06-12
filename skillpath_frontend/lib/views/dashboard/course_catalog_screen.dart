import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../../state/course_provider.dart';
import 'module_learning_view.dart';

class CourseCatalogScreen extends StatefulWidget {
  const CourseCatalogScreen({super.key});

  @override
  State<CourseCatalogScreen> createState() => _CourseCatalogScreenState();
}

class _CourseCatalogScreenState extends State<CourseCatalogScreen> {
  String? _selectedCategoryId;
  String? _selectedDifficulty;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cp = Provider.of<CourseProvider>(context, listen: false);
      cp.fetchCategories();
      cp.fetchCourses();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    Provider.of<CourseProvider>(context, listen: false).fetchCourses(
      categoryId: _selectedCategoryId,
      difficultyTag: _selectedDifficulty,
    );
  }

  @override
  Widget build(BuildContext context) {
    final courseProvider = Provider.of<CourseProvider>(context);
    final progressMap = courseProvider.progressMap;

    // Filter courses locally by search query
    final filteredCourses = courseProvider.courses.where((c) {
      final matchesSearch =
          c.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          c.categoryName.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          'Course Catalog',
          style: TextStyle(
            color: AppColors.deepText,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          // Filter & Search Header
          Container(
            color: Colors.white,
            padding: AppSizes.padMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Search field
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search courses...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.primary,
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: AppSizes.borderMd,
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                ),
                const SizedBox(height: 12),

                // Categories chips
                const Text(
                  'Categories',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.deepText,
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        selected: _selectedCategoryId == null,
                        label: const Text('All Categories'),
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _selectedCategoryId = null;
                            });
                            _applyFilters();
                          }
                        },
                        selectedColor: AppColors.successLight,
                        checkmarkColor: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      ...courseProvider.categories.map((cat) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: FilterChip(
                            selected: _selectedCategoryId == cat.id,
                            label: Text(cat.name),
                            onSelected: (selected) {
                              setState(() {
                                _selectedCategoryId = selected ? cat.id : null;
                              });
                              _applyFilters();
                            },
                            selectedColor: AppColors.successLight,
                            checkmarkColor: AppColors.primary,
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Difficulty tags
                const Text(
                  'Difficulty',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.deepText,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: ['frontend', 'backend', 'fullstack'].map((diff) {
                    final isSel = _selectedDifficulty == diff;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        selected: isSel,
                        label: Text(diff.toUpperCase()),
                        onSelected: (selected) {
                          setState(() {
                            _selectedDifficulty = selected ? diff : null;
                          });
                          _applyFilters();
                        },
                        selectedColor: AppColors.successLight,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          // Course Cards list
          Expanded(
            child: courseProvider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : filteredCourses.isEmpty
                ? const Center(
                    child: Text(
                      'No courses found matching criteria.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.builder(
                    padding: AppSizes.padMd,
                    itemCount: filteredCourses.length,
                    itemBuilder: (context, index) {
                      final course = filteredCourses[index];
                      final isEnrolled = progressMap.containsKey(course.id);

                      return Container(
                        margin: const EdgeInsets.only(bottom: AppSizes.spMd),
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
                            color: AppColors.borderAccent.withValues(
                              alpha: 0.2,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: AppSizes.padMd,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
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
                                      course.difficultyTag.toUpperCase(),
                                      style: const TextStyle(
                                        color: AppColors.deepText,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  if (isEnrolled)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.successLight,
                                        borderRadius: AppSizes.borderSm,
                                      ),
                                      child: const Row(
                                        children: [
                                          Icon(
                                            Icons.check,
                                            size: 10,
                                            color: AppColors.deepText,
                                          ),
                                          SizedBox(width: 2),
                                          Text(
                                            'Enrolled',
                                            style: TextStyle(
                                              color: AppColors.deepText,
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                course.title,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.deepText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                course.categoryName,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'This course includes ${course.modules.length} modules, structured resources, and quizzes.',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textLight,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: AppSizes.spMd),

                              // Action button
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  ElevatedButton(
                                    onPressed: () async {
                                      final navigator = Navigator.of(context);
                                      if (!isEnrolled) {
                                        await courseProvider.enrollInCourse(
                                          course.id,
                                        );
                                      }
                                      if (mounted) {
                                        navigator.push(
                                          MaterialPageRoute(
                                            builder: (_) => ModuleLearningView(
                                              course: course,
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isEnrolled
                                          ? AppColors.primaryDark
                                          : AppColors.primary,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: AppSizes.borderMd,
                                      ),
                                    ),
                                    child: Text(
                                      isEnrolled
                                          ? 'Resume Learning'
                                          : 'Enroll Now',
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
          ),
        ],
      ),
    );
  }
}
