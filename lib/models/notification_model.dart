import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/role_constants.dart';

enum NotificationType { lowStock, outOfStock, restockSuccess, transactionSuccess }

extension NotificationTypeX on NotificationType {
  String get label => switch (this) {
        NotificationType.lowStock => 'Stok menipis',
        NotificationType.outOfStock => 'Stok habis',
        NotificationType.restockSuccess => 'Barang masuk',
        NotificationType.transactionSuccess => 'Transaksi',
      };

  IconData get icon => switch (this) {
        NotificationType.lowStock => Icons.warning_amber_rounded,
        NotificationType.outOfStock => Icons.remove_shopping_cart_outlined,
        NotificationType.restockSuccess => Icons.move_to_inbox_outlined,
        NotificationType.transactionSuccess => Icons.receipt_long_outlined,
      };

  Color get color => switch (this) {
        NotificationType.lowStock => AppColors.warning,
        NotificationType.outOfStock => AppColors.danger,
        NotificationType.restockSuccess => AppColors.success,
        NotificationType.transactionSuccess => AppColors.primary,
      };
}

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final UserRole targetRole;
  final DateTime timestamp;
  final bool isRead;
  final int? productId;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.targetRole,
    required this.timestamp,
    this.isRead = false,
    this.productId,
  });

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
        id: id,
        title: title,
        message: message,
        type: type,
        targetRole: targetRole,
        timestamp: timestamp,
        isRead: isRead ?? this.isRead,
        productId: productId,
      );
}