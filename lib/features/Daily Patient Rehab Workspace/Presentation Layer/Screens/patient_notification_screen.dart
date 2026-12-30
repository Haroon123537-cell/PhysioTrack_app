import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_dimensions.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Entities/notification_entity.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/notification_provider.dart';
import 'package:provider/provider.dart';

class PatientNotificationScreen extends StatefulWidget {
  const PatientNotificationScreen({super.key});

  @override
  State<PatientNotificationScreen> createState() =>
      _PatientNotificationScreenState();
}

class _PatientNotificationScreenState extends State<PatientNotificationScreen> {
  final ScrollController _scrollController = ScrollController();
  String _selectedFilter = 'All';

  Widget _buildNotificationFilters() {
    final filters = ['All', 'Unread', 'Read'];

    return Row(
      children: filters.map((filter) {
        final isSelected = _selectedFilter == filter;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: isSelected
                ? ElevatedButton(
                    style: AppButtonTheme.primary(horizontalPadding: 12),
                    onPressed: () {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                    child: ResponsiveText(
                      text: filter,
                      type: AppTextType.button,
                    ),
                  )
                : TextButton(
                    style: AppButtonTheme.text(horizontalPadding: 12),
                    onPressed: () {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                    child: ResponsiveText(
                      text: filter,
                      type: AppTextType.smallBody,
                    ),
                  ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMarkAllAsReadButton() {
    final double width = MediaQuery.of(context).size.width;

    return Align(
      alignment: Alignment.centerRight,
      child: TextButton.icon(
        style: AppButtonTheme.text(horizontalPadding: 8),
        onPressed: () async {
          final patientId = FirebaseAuth.instance.currentUser?.uid;

          if (patientId != null) {
            await context.read<NotificationProvider>().markAllAsRead(patientId);
          }
        },
        icon: Icon(
          Icons.done_all_outlined,
          color: AppColors.primaryColor,
          size: AppDimensions.inputIconSize(width),
        ),
        label: ResponsiveText(
          text: 'Mark all as read',
          type: AppTextType.smallBody,
          customStyle: const TextStyle(
            color: AppColors.primaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationTile(NotificationEntity notification) {
    final double width = MediaQuery.of(context).size.width;

    IconData leadingIcon;
    Color leadingColor;
    Color leadingBackground;

    // Different leading icons for notification types
    switch (notification.type) {
      case NotificationType.planAssigned:
        leadingIcon = Icons.assignment_outlined;
        leadingColor = AppColors.primaryColor;
        leadingBackground = const Color(0xFFDDF5EF);
        break;

      case NotificationType.connectionRequestSent:
        leadingIcon = Icons.person_add_alt_1;
        leadingColor = const Color(0xFF087DA8);
        leadingBackground = const Color(0xFFE2F2FA);
        break;

      case NotificationType.requestAccepted:
        leadingIcon = Icons.check_circle_outline;
        leadingColor = const Color(0xFF16A34A);
        leadingBackground = const Color(0xFFE2F6E9);
        break;

      case NotificationType.progressSubmitted:
        leadingIcon = Icons.send_outlined;
        leadingColor = const Color(0xFF087DA8);
        leadingBackground = const Color(0xFFE2F2FA);
        break;

      case NotificationType.requestDeclined:
        leadingIcon = Icons.cancel_outlined;
        leadingColor = const Color(0xFFDC2626);
        leadingBackground = const Color(0xFFFEE2E2);
        break;
    }

    return Card(
      color: notification.isRead
          ? AppColors.surfaceColor
          : AppColors.backgroundColor,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.borderColor, width: 0.6),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),

        // Leading icon
        leading: CircleAvatar(
          radius: 23,
          backgroundColor: leadingBackground,
          child: Icon(
            leadingIcon,
            color: leadingColor,
            size: AppDimensions.dashboardIconSize(width),
          ),
        ),

        // Notification title
        title: Row(
          children: [
            Expanded(
              child: ResponsiveText(
                text: notification.title,
                type: AppTextType.cardTitle,
                //customStyle:  TextStyle(fontWeight: FontWeight.w600),
              ),
            ),

            // Red unread indicator
            if (!notification.isRead)
              Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),

        // Notification message and date
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ResponsiveText(
                text: notification.message,
                type: AppTextType.smallBody,
              ),
              ResponsiveGap(
                mobile: AppSpacing.mobileVerySmallSpace,
                tablet: AppSpacing.tabletVerySmallSpace,
                web: AppSpacing.webVerySmallSpace,
              ),
              ResponsiveText(
                text: _formatNotificationDate(notification.createdAt),
                type: AppTextType.smallBody,
                customStyle: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        // Three-dot menu for individual notification
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: AppColors.textColor),
          onSelected: (value) async {
            final provider = context.read<NotificationProvider>();

            if (value == 'unread') {
              context.read<NotificationProvider>().markAsUnread(
                notification.id,
              );
            } else if (value == 'unread') {
              context.read<NotificationProvider>().markAsUnread(
                notification.id,
              );
            } else if (value == 'remove') {
              context.read<NotificationProvider>().deleteNotification(
                notification.id,
              );
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'read',
              child: ResponsiveText(
                text: notification.isRead ? 'Mark as unread' : 'Mark as read',
                type: AppTextType.label,
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: ResponsiveText(
                text: 'Remove notification',
                type: AppTextType.status,
              ),
            ),
          ],
        ),

        onTap: () async {
          if (!notification.isRead) {
            await context.read<NotificationProvider>().markAsRead(
              notification.id,
            );
          }
        },
      ),
    );
  }

  String _formatNotificationDate(DateTime date) {
    final now = DateTime.now();

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today, ${TimeOfDay.fromDateTime(date).format(context)}';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildNotificationList() {
    return Consumer<NotificationProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primaryColor),
          );
        }

        if (provider.errorMessage != null) {
          return Center(
            child: ResponsiveText(
              text: provider.errorMessage ?? 'Unable to load notifications.',
              type: AppTextType.smallBody,
            ),
          );
        }

        final notifications = provider.notifications.where((notification) {
          if (_selectedFilter == 'Unread') {
            return !notification.isRead;
          }
          if (_selectedFilter == 'Read') {
            return notification.isRead;
          }
          return true;
        }).toList();

        if (notifications.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 35),
            child: Center(
              child: ResponsiveText(
                text: 'No notifications yet.',
                type: AppTextType.body,
              ),
            ),
          );
        }

        final now = DateTime.now();

        final today = notifications.where((notification) {
          final date = notification.createdAt;
          return date.year == now.year &&
              date.month == now.month &&
              date.day == now.day;
        }).toList();

        final yesterday = notifications.where((notification) {
          final date = notification.createdAt;
          final yesterdayDate = now.subtract(const Duration(days: 1));

          return date.year == yesterdayDate.year &&
              date.month == yesterdayDate.month &&
              date.day == yesterdayDate.day;
        }).toList();

        final older = notifications.where((notification) {
          final date = notification.createdAt;
          final yesterdayDate = now.subtract(const Duration(days: 1));

          return date.isBefore(
            DateTime(
              yesterdayDate.year,
              yesterdayDate.month,
              yesterdayDate.day,
            ),
          );
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (today.isNotEmpty) ...[
              ResponsiveText(text: 'Today', type: AppTextType.sectionHeading),
              ResponsiveGap(
                mobile: AppSpacing.mobileSmallSpace,
                tablet: AppSpacing.tabletSmallSpace,
                web: AppSpacing.webSmallSpace,
              ),
              ...today.map(_buildNotificationTile),
            ],

            if (yesterday.isNotEmpty) ...[
              ResponsiveGap(
                mobile: AppSpacing.mobileSmallSpace,
                tablet: AppSpacing.tabletSmallSpace,
                web: AppSpacing.webSmallSpace,
              ),
              ResponsiveText(
                text: 'Yesterday',
                type: AppTextType.sectionHeading,
              ),
              ResponsiveGap(
                mobile: AppSpacing.mobileSmallSpace,
                tablet: AppSpacing.tabletSmallSpace,
                web: AppSpacing.webSmallSpace,
              ),
              ...yesterday.map(_buildNotificationTile),
            ],

            if (older.isNotEmpty) ...[
              ResponsiveGap(
                mobile: AppSpacing.mobileSmallSpace,
                tablet: AppSpacing.tabletSmallSpace,
                web: AppSpacing.webSmallSpace,
              ),
              ResponsiveText(text: 'Older', type: AppTextType.sectionHeading),
              ResponsiveGap(
                mobile: AppSpacing.mobileSmallSpace,
                tablet: AppSpacing.tabletSmallSpace,
                web: AppSpacing.webSmallSpace,
              ),
              ...older.map(_buildNotificationTile),
            ],
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final patientId = FirebaseAuth.instance.currentUser?.uid;

      if (patientId != null) {
        context.read<NotificationProvider>().listenToNotifications(patientId);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: ResponsiveText(
          text: 'Notification',
          type: AppTextType.mainHeading,
        ),
      ),
      body: SafeArea(
        child: Scrollbar(
          controller: _scrollController,
          thumbVisibility: false,
          child: SingleChildScrollView(
            controller: _scrollController,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ResponsiveGap(
                    mobile: AppSpacing.webMediumSpace,
                    tablet: AppSpacing.tabletMediumSpace,
                    web: AppSpacing.webMediumSpace,
                  ),
                  _buildNotificationFilters(),
                  ResponsiveGap(
                    mobile: AppSpacing.webMediumSpace,
                    tablet: AppSpacing.tabletMediumSpace,
                    web: AppSpacing.webMediumSpace,
                  ),
                  _buildMarkAllAsReadButton(),
                  ResponsiveGap(
                    mobile: AppSpacing.webMediumSpace,
                    tablet: AppSpacing.tabletMediumSpace,
                    web: AppSpacing.webMediumSpace,
                  ),
                  _buildNotificationList(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
