import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../../models/course_model.dart';
import '../../models/progress_model.dart';
import '../../services/api_service.dart';
import '../../services/launcher_service.dart';
import '../../state/course_provider.dart';

class ModuleLearningView extends StatefulWidget {
  final CourseModel course;

  const ModuleLearningView({super.key, required this.course});

  @override
  State<ModuleLearningView> createState() => _ModuleLearningViewState();
}

class _ModuleLearningViewState extends State<ModuleLearningView> {
  int? _expandedModuleIndex;
  final Map<int, List<int>> _selectedAnswers =
      {}; // moduleIndex -> list of answers
  bool _submittingQuiz = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CourseProvider>(
        context,
        listen: false,
      ).fetchProgress(widget.course.id);
    });
  }

  // Resolves the backend video redirect with JWT authorization
  Future<void> _handleGetResource(
    ResourceModel resource,
    int moduleIndex,
  ) async {
    if (resource.type == 'video') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Redirecting to YouTube resource...'),
          duration: Duration(seconds: 1),
        ),
      );

      try {
        final apiService = ApiService();
        final path = '/courses/${widget.course.id}/modules/$moduleIndex/video';
        final response = await apiService.get(path);

        final finalUrl = response.request?.url.toString();
        if (finalUrl != null &&
            (finalUrl.contains('youtube.com') ||
                finalUrl.contains('youtu.be'))) {
          await LauncherService().launchLink(finalUrl);
        } else {
          await LauncherService().launchLink(resource.link);
        }
      } catch (e) {
        await LauncherService().launchLink(resource.link);
      }
    } else {
      await LauncherService().launchLink(resource.link);
    }
  }

  void _submitQuiz(int moduleIndex, ModuleModel moduleItem) async {
    final answers = _selectedAnswers[moduleIndex];
    if (answers == null || answers.length < moduleItem.quiz.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please answer all ${moduleItem.quiz.length} questions before submitting.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _submittingQuiz = true;
    });

    final cp = Provider.of<CourseProvider>(context, listen: false);
    final result = await cp.submitQuiz(widget.course.id, moduleIndex, answers);

    setState(() {
      _submittingQuiz = false;
    });

    if (result != null && mounted) {
      final bool passed = result['passed'];
      final int score = result['score'];
      final int correct = result['correctCount'];
      final int total = result['totalQuestions'];

      // Show result dialog using the specific status badge colors
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: AppSizes.borderLg),
          title: Text(
            passed ? 'Quiz Passed!' : 'Quiz Failed',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: passed ? AppColors.deepText : AppColors.errorDark,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: AppSizes.padMd,
                decoration: BoxDecoration(
                  color: passed ? AppColors.successLight : AppColors.errorLight,
                  borderRadius: AppSizes.borderMd,
                  border: Border.all(
                    color: passed ? AppColors.borderAccent : AppColors.error,
                  ),
                ),
                child: Text(
                  passed
                      ? '✓ Passed ($score%) - $correct / $total Correct'
                      : '✗ Failed ($score%) - $correct / $total Correct',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: passed ? AppColors.deepText : AppColors.errorDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                passed
                    ? 'Excellent job! The next module has been unlocked in your learning timeline.'
                    : 'You need at least 70% to pass and unlock the next module. Please review the resources and try again.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          actions: [
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  if (passed) {
                    setState(() {
                      // Clear selected answers for this quiz
                      _selectedAnswers.remove(moduleIndex);
                    });
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: passed ? AppColors.primary : AppColors.error,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppSizes.borderMd,
                  ),
                ),
                child: const Text('OK'),
              ),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final courseProvider = Provider.of<CourseProvider>(context);
    final progress = courseProvider.progressMap[widget.course.id];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: Text(
          widget.course.title,
          style: const TextStyle(
            color: AppColors.deepText,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: courseProvider.isLoading && progress == null
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : progress == null
          ? _buildEnrollView(context, courseProvider)
          : ListView.builder(
              padding: AppSizes.padMd,
              itemCount: widget.course.modules.length,
              itemBuilder: (context, index) {
                final moduleItem = widget.course.modules[index];

                // Progression details
                final isUnlocked = progress.isModuleUnlocked(index);
                final isCompleted = progress.isModuleCompleted(index);
                final isExpanded = _expandedModuleIndex == index;

                return _buildModuleTimelineItem(
                  moduleIndex: index,
                  moduleItem: moduleItem,
                  isUnlocked: isUnlocked,
                  isCompleted: isCompleted,
                  isExpanded: isExpanded,
                  progress: progress,
                );
              },
            ),
    );
  }

  Widget _buildModuleTimelineItem({
    required int moduleIndex,
    required ModuleModel moduleItem,
    required bool isUnlocked,
    required bool isCompleted,
    required bool isExpanded,
    required ProgressModel progress,
  }) {
    Color timelineColor = AppColors.textLight.withValues(alpha: 0.3);
    IconData icon = Icons.lock_outline;
    Color iconColor = AppColors.textLight;
    Color cardBorderColor = Colors.transparent;

    if (isCompleted) {
      timelineColor = AppColors.primary;
      icon = Icons.check_circle;
      iconColor = AppColors.primary;
    } else if (isUnlocked) {
      timelineColor = AppColors.borderAccent;
      icon = Icons.play_circle_filled;
      iconColor = AppColors.primary;
      cardBorderColor = AppColors.primary.withValues(alpha: 0.3);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left timeline indicators
        Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: isUnlocked ? AppColors.successLight : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isUnlocked
                      ? AppColors.primary
                      : AppColors.textLight.withValues(alpha: 0.5),
                  width: 2,
                ),
              ),
              child: Icon(icon, size: 16, color: iconColor),
            ),
            if (moduleIndex < widget.course.modules.length - 1)
              Container(
                width: 2,
                height: 120, // fixed height for connector line
                color: timelineColor,
              ),
          ],
        ),
        const SizedBox(width: AppSizes.spMd),

        // Right timeline details card
        Expanded(
          child: Opacity(
            opacity: isUnlocked ? 1.0 : 0.6,
            child: Container(
              margin: const EdgeInsets.only(bottom: AppSizes.spMd),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: AppSizes.borderLg,
                border: Border.all(
                  color: isExpanded ? AppColors.primary : cardBorderColor,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.01),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: AppSizes.borderLg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Bar
                    ListTile(
                      onTap: isUnlocked
                          ? () {
                              setState(() {
                                _expandedModuleIndex = isExpanded
                                    ? null
                                    : moduleIndex;
                              });
                            }
                          : null,
                      title: Text(
                        'Module ${moduleItem.order + 1}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        moduleItem.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.deepText,
                        ),
                      ),
                      trailing: isUnlocked
                          ? Icon(
                              isExpanded
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                              color: AppColors.primary,
                            )
                          : const Icon(
                              Icons.lock,
                              size: 18,
                              color: AppColors.textLight,
                            ),
                    ),

                    // Content panel (Expanded)
                    if (isUnlocked && isExpanded) ...[
                      const Divider(height: 1, color: AppColors.successLight),
                      Padding(
                        padding: AppSizes.padMd,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Resources header
                            const Text(
                              'Learning Resources',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.deepText,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Resource Items list
                            ...moduleItem.resources.map((res) {
                              final isVideo = res.type == 'video';
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: AppSizes.padSm,
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: AppSizes.borderMd,
                                  border: Border.all(
                                    color: AppColors.borderAccent.withValues(
                                      alpha: 0.3,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      isVideo
                                          ? Icons.play_circle_outline
                                          : Icons.description_outlined,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            res.name,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.deepText,
                                            ),
                                          ),
                                          Text(
                                            isVideo
                                                ? 'Video Tutorial'
                                                : 'Reference Document',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          _handleGetResource(res, moduleIndex),
                                      style: TextButton.styleFrom(
                                        foregroundColor: AppColors.primary,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                      ),
                                      child: const Text(
                                        'Get Resource',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),

                            const SizedBox(height: AppSizes.spMd),
                            const Divider(color: AppColors.successLight),
                            const SizedBox(height: 8),

                            // Quiz header / state
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Module Quiz Evaluation',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.deepText,
                                  ),
                                ),
                                if (isCompleted)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.successLight,
                                      borderRadius: AppSizes.borderSm,
                                    ),
                                    child: Text(
                                      '✓ Passed (${progress.getModuleScore(moduleIndex)}%)',
                                      style: const TextStyle(
                                        color: AppColors.deepText,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Renders quiz form if not completed or optionally retake
                            _buildQuizSection(moduleIndex, moduleItem),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuizSection(int moduleIndex, ModuleModel moduleItem) {
    final quizQuestions = moduleItem.quiz;
    if (quizQuestions.isEmpty) {
      return const Text('No quiz questions in this module.');
    }

    if (!_selectedAnswers.containsKey(moduleIndex)) {
      _selectedAnswers[moduleIndex] = List.filled(quizQuestions.length, -1);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...quizQuestions.asMap().entries.map((entry) {
          final qIdx = entry.key;
          final q = entry.value;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Q${qIdx + 1}: ${q.question}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.deepText,
                  ),
                ),
                const SizedBox(height: 6),
                ...q.options.asMap().entries.map((optEntry) {
                  final optIdx = optEntry.key;
                  final optText = optEntry.value;
                  final isSelected =
                      _selectedAnswers[moduleIndex]?[qIdx] == optIdx;

                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedAnswers[moduleIndex]?[qIdx] = optIdx;
                      });
                    },
                    borderRadius: AppSizes.borderSm,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.successLight
                            : Colors.white,
                        borderRadius: AppSizes.borderSm,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.borderAccent.withValues(alpha: 0.4),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            size: 16,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              optText,
                              style: TextStyle(
                                fontSize: 12,
                                color: isSelected
                                    ? AppColors.deepText
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        }),

        const SizedBox(height: AppSizes.spSm),
        ElevatedButton(
          onPressed: _submittingQuiz
              ? null
              : () => _submitQuiz(moduleIndex, moduleItem),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: AppSizes.borderMd),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          child: _submittingQuiz
              ? const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(Colors.white),
                  ),
                )
              : const Text(
                  'Submit Quiz',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
        ),
      ],
    );
  }

  Widget _buildEnrollView(BuildContext context, CourseProvider cp) {
    return Center(
      child: Padding(
        padding: AppSizes.padLg,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.lock_outline,
              size: 84,
              color: AppColors.textLight,
            ),
            const SizedBox(height: 24),
            const Text(
              'Not Enrolled',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.deepText,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'You need to enroll in this course to access its modules, videos, and quizzes.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () async {
                final newProgress = await cp.enrollInCourse(widget.course.id);
                if (!context.mounted) return;
                if (newProgress == null && cp.errorMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(cp.errorMessage!),
                      backgroundColor: AppColors.error,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Successfully enrolled!'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                  // Refresh the progress
                  cp.fetchProgress(widget.course.id);
                }
              },
              icon: const Icon(Icons.school, size: 24),
              label: const Text('Enroll Now', style: TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(borderRadius: AppSizes.borderLg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
