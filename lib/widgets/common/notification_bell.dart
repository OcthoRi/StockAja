import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../providers/notification_provider.dart';
import '../../screens/notification/notification_screen.dart';

class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select<NotificationProvider, int>(
      (provider) => provider.unreadCount,
    );

    return IconButton(
      tooltip: count > 0 ? 'Notifikasi ($count belum dibaca)' : 'Notifikasi',
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const NotificationScreen()),
      ),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text(count > 99 ? '99+' : '$count'),
        backgroundColor: AppColors.danger,
        textColor: Colors.white,
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}