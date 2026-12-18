import 'package:flutter/material.dart';

import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  int selectedTab = 0;

  // Temporary sample data for UI presentation only.
  final List<Map<String, String>> sampleRequests = [
    {
      'name': 'Ayesha Khan',
      'condition': 'Lower back pain',
      'email': 'ayesha@example.com',
      'phone': '+92 300 1234567',
      'time': '10 minutes ago',
    },
    {
      'name': 'Bilal Ahmed',
      'condition': 'Knee injury',
      'email': 'bilal@example.com',
      'phone': '+92 301 7654321',
      'time': '1 hour ago',
    },
    {
      'name': 'Sara Ali',
      'condition': 'Shoulder pain',
      'email': 'sara@example.com',
      'phone': '+92 302 9876543',
      'time': 'Yesterday',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: AppColors.textColor),
        ),
        title: ResponsiveText(
          text: 'Notifications',
          type: AppTextType.mainHeading,
          customStyle: const TextStyle(color: AppColors.textColor),
        ),
      ),
      body: Column(
        children: [
          ResponsiveGap(
            mobile: AppSpacing.mobileMediumSpace,
            tablet: AppSpacing.tabletMediumSpace,
            web: AppSpacing.webMediumSpace,
          ),
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ResponsiveText(
                        text: 'Your Notifications',
                        type: AppTextType.sectionHeading,
                      ),
                      const SizedBox(height: 5),
                      ResponsiveText(
                        text: 'Stay updated with your patient requests.',
                        type: AppTextType.body,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.notifications_active_outlined,
                  color: AppColors.primaryColor,
                  size: 28,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _buildTab('Requests (3)', 0),
                const SizedBox(width: 20),
                _buildTab('All Notifications', 1),
              ],
            ),
          ),

          const SizedBox(height: 18),

          Expanded(child: _buildNotificationContent()),
        ],
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = selectedTab == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTab = index;
        });
      },
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? AppColors.primaryColor : Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          if (isSelected)
            Container(
              height: 3,
              width: 65,
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNotificationContent() {
    // Both tabs currently use the same sample data.
    if (sampleRequests.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: sampleRequests.length,
      itemBuilder: (context, index) {
        final request = sampleRequests[index];

        return _buildRequestCard(request);
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_none_rounded,
              size: 75,
              color: AppColors.primaryColor.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 16),
            ResponsiveText(
              text: 'No notifications yet',
              type: AppTextType.sectionHeading,
              customStyle: const TextStyle(color: AppColors.textColor),
            ),
            const SizedBox(height: 8),
            ResponsiveText(
              text:
                  'When patients send you requests, '
                  'you will see them here.',
              type: AppTextType.body,
              customStyle: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestCard(Map<String, String> request) {
    return Card(
      color: AppColors.surfaceColor,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Patient information
            Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: AppColors.backgroundColor,
                  child: Text(
                    request['name']![0],
                    style: const TextStyle(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ResponsiveText(
                        text: request['name']!,
                        type: AppTextType.sectionHeading,
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Patient',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Text(
                  request['time']!,
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
                IconButton(
                  onPressed: () {
                    // Delete functionality will be implemented later.
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.grey),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Request message
            Text.rich(
              TextSpan(
                style: const TextStyle(
                  color: AppColors.textColor,
                  fontSize: 14,
                  height: 1.5,
                ),
                children: [
                  TextSpan(
                    text: '${request['name']} ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const TextSpan(
                    text:
                        'has requested to connect with you for '
                        'physiotherapy treatment related to ',
                  ),
                  TextSpan(
                    text: request['condition'],
                    style: const TextStyle(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Patient details
            _buildDetailRow(Icons.email_outlined, request['email']!),
            const SizedBox(height: 8),
            _buildDetailRow(Icons.phone_outlined, request['phone']!),

            const SizedBox(height: 18),

            // Accept and Reject buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      // Reject functionality will be implemented later.
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      minimumSize: const Size(double.infinity, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Accept functionality will be implemented later.
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 44),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Accept'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primaryColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: AppColors.textColor, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
