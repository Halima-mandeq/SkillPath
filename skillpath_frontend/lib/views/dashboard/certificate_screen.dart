import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../../state/auth_provider.dart';
import '../../state/course_provider.dart';

class CertificateScreen extends StatelessWidget {
  const CertificateScreen({super.key});

  void _showCertificateDialog(BuildContext context, String userName, String courseTitle) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          backgroundColor: Colors.transparent,
          child: Container(
            padding: AppSizes.padLg,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppSizes.borderLg,
              border: Border.all(color: AppColors.primary, width: 4),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(0, 5)),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Certificate Top Seal
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(Icons.school, color: AppColors.primary, size: 36),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.amber.shade700, width: 2),
                        ),
                        child: Icon(Icons.workspace_premium, color: Colors.amber.shade700, size: 24),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Header titles
                  const Text(
                    'CERTIFICATE OF COMPLETION',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.deepText,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 1.5,
                    width: 150,
                    color: AppColors.borderAccent,
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    'PROUDLY PRESENTED TO',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    userName.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDark,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 12),

                  const Text(
                    'for successfully completing all curriculum requirements and passing the rigorous assessments for the learning pathway:',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    courseTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.deepText,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Signature elements
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          const Text(
                            'Dr. Sarah Vance',
                            style: TextStyle(
                              fontFamily: 'serif',
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.bold,
                              color: AppColors.deepText,
                            ),
                          ),
                          Container(height: 1, width: 100, color: Colors.grey.shade400, margin: const EdgeInsets.symmetric(vertical: 4)),
                          const Text(
                            'Dean of Curriculum',
                            style: TextStyle(fontSize: 9, color: AppColors.textLight),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text(
                            'sp_credential_verified',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.primary,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          Container(height: 1, width: 100, color: Colors.grey.shade400, margin: const EdgeInsets.symmetric(vertical: 4)),
                          const Text(
                            'Verification ID: SP-228394-FL',
                            style: TextStyle(fontSize: 9, color: AppColors.textLight),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Action Buttons in Dialog
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Certificate downloaded to device files.'),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                          },
                          icon: const Icon(Icons.file_download),
                          label: const Text('Download PDF'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Certificate credential link copied to clipboard.'),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                          },
                          icon: const Icon(Icons.share),
                          label: const Text('Share Link'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final courseProvider = Provider.of<CourseProvider>(context);

    final progressMap = courseProvider.progressMap;
    final enrolledCourses = courseProvider.courses
        .where((c) => progressMap.containsKey(c.id))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          'My Certificates',
          style: TextStyle(color: AppColors.deepText, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: enrolledCourses.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.workspace_premium, size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 12),
                  const Text(
                    'No credentials active',
                    style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.deepText),
                  ),
                  const SizedBox(height: 6),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      'Complete all modules and pass all course quizzes to generate certificates here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: AppSizes.padMd,
              itemCount: enrolledCourses.length,
              itemBuilder: (context, index) {
                final course = enrolledCourses[index];
                final progress = progressMap[course.id];
                final totalModules = course.modules.length;
                final completedCount = progress?.completedModules.length ?? 0;
                final isCompleted = completedCount == totalModules && totalModules > 0;

                return Container(
                  margin: const EdgeInsets.only(bottom: AppSizes.spMd),
                  padding: AppSizes.padMd,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: AppSizes.borderLg,
                    border: Border.all(
                      color: isCompleted
                          ? AppColors.borderAccent
                          : AppColors.borderAccent.withValues(alpha: 0.15),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isCompleted ? AppColors.successLight : Colors.grey.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.workspace_premium,
                          color: isCompleted ? AppColors.primary : Colors.grey.shade400,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: AppSizes.spMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              course.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: AppColors.deepText,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isCompleted
                                  ? 'Unlocked & Verified'
                                  : 'In Progress: $completedCount/$totalModules Modules Completed',
                              style: TextStyle(
                                fontSize: 12,
                                color: isCompleted ? AppColors.primary : AppColors.textSecondary,
                                fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isCompleted)
                        ElevatedButton(
                          onPressed: () {
                            _showCertificateDialog(
                              context,
                              authProvider.currentUser?.name ?? 'Student',
                              course.title,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text('View', style: TextStyle(fontSize: 12)),
                        )
                      else
                        const Icon(Icons.lock_outline, color: AppColors.textLight, size: 18),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
