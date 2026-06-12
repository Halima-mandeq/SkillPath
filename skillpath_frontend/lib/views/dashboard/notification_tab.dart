import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../../state/course_provider.dart';

class NotificationTab extends StatelessWidget {
  const NotificationTab({super.key});

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final courseProvider = Provider.of<CourseProvider>(context);
    final notifications = courseProvider.notifications;

    return Padding(
      padding: AppSizes.padMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Notifications',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.deepText,
                ),
              ),
              if (notifications.any((n) => !n.isRead))
                TextButton(
                  onPressed: () async {
                    await courseProvider.markNotificationsRead();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Notifications marked as read.'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    }
                  },
                  child: const Text(
                    'Mark all read',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.spSm),

          // Notifications List or Empty Placeholder
          Expanded(
            child: notifications.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.notifications_none_outlined,
                          size: 64,
                          color: AppColors.textLight,
                        ),
                        const SizedBox(height: AppSizes.spMd),
                        const Text(
                          'No notifications yet',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.deepText,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'You will receive updates about your learning path and quizzes here.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final item = notifications[index];
                      Color badgeBg;
                      Color badgeColor;
                      Color borderCol;

                      switch (item.type) {
                        case 'success':
                          badgeBg = AppColors.successLight;
                          badgeColor = AppColors.deepText;
                          borderCol = AppColors.borderAccent;
                          break;
                        case 'warning':
                          badgeBg = AppColors.errorLight;
                          badgeColor = AppColors.error;
                          borderCol = AppColors.error.withValues(alpha: 0.3);
                          break;
                        default:
                          badgeBg = Colors.blue.shade50;
                          badgeColor = Colors.blue.shade700;
                          borderCol = Colors.blue.shade200;
                      }

                      return Container(
                        margin: const EdgeInsets.only(bottom: AppSizes.spMd),
                        padding: AppSizes.padMd,
                        decoration: BoxDecoration(
                          color: item.isRead ? Colors.white : Colors.blue.shade50.withValues(alpha: 0.2),
                          borderRadius: AppSizes.borderLg,
                          border: Border.all(
                            color: item.isRead
                                ? AppColors.borderAccent.withValues(alpha: 0.15)
                                : AppColors.primary.withValues(alpha: 0.3),
                            width: item.isRead ? 1 : 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.005),
                              blurRadius: 5,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Circular Icon Badge
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: badgeBg,
                                shape: BoxShape.circle,
                                border: Border.all(color: borderCol, width: 0.5),
                              ),
                              child: Icon(
                                item.icon,
                                color: badgeColor,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: AppSizes.spMd),

                            // Content text
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.title,
                                          style: TextStyle(
                                            fontWeight: item.isRead ? FontWeight.bold : FontWeight.w900,
                                            fontSize: 14,
                                            color: AppColors.deepText,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        _formatTime(item.createdAt),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: AppColors.textLight,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.body,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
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
