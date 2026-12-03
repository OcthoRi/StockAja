import 'package:flutter/material.dart';

enum RestockStatus { pending, approved, rejected }

extension RestockStatusX on RestockStatus {
  String get label => switch (this) {
        RestockStatus.pending => 'Pending',
        RestockStatus.approved => 'Approved',
        RestockStatus.rejected => 'Rejected',
      };

  IconData get icon => switch (this) {
        RestockStatus.pending => Icons.hourglass_top,
        RestockStatus.approved => Icons.check_circle,
        RestockStatus.rejected => Icons.cancel,
      };

  Color get color => switch (this) {
        RestockStatus.pending => Colors.orange.shade800,
        RestockStatus.approved => Colors.green.shade700,
        RestockStatus.rejected => Colors.red.shade700,
      };
}

class RestockRequestModel {
  final String id;
  final int productId;
  final String productName;
  final int qty;
  final String note;
  final RestockStatus status;
  final String requestedBy;
  final DateTime requestedAt;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final String? reviewNote;
  final bool isReceived;

  const RestockRequestModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.qty,
    required this.status,
    required this.requestedBy,
    required this.requestedAt,
    this.note = '',
    this.reviewedBy,
    this.reviewedAt,
    this.reviewNote,
    this.isReceived = false,
  });

  bool get awaitingReceipt => status == RestockStatus.approved && !isReceived;

  RestockRequestModel copyWith({
    RestockStatus? status,
    String? reviewedBy,
    DateTime? reviewedAt,
    String? reviewNote,
    bool? isReceived,
  }) =>
      RestockRequestModel(
        id: id,
        productId: productId,
        productName: productName,
        qty: qty,
        note: note,
        status: status ?? this.status,
        requestedBy: requestedBy,
        requestedAt: requestedAt,
        reviewedBy: reviewedBy ?? this.reviewedBy,
        reviewedAt: reviewedAt ?? this.reviewedAt,
        reviewNote: reviewNote ?? this.reviewNote,
        isReceived: isReceived ?? this.isReceived,
      );
}