import 'package:flutter/material.dart';

enum SnackType { success, error, warning, info }

void showSnack(
  BuildContext context,
  String message, {
  SnackType type = SnackType.info,
  double bottomOffset = 0,
}) {
  showSnackOn(
    ScaffoldMessenger.of(context),
    message,
    type: type,
    bottomOffset: bottomOffset,
  );
}

void showSnackOn(
  ScaffoldMessengerState messenger,
  String message, {
  SnackType type = SnackType.info,
  double bottomOffset = 0,
}) {
  final IconData icon = switch (type) {
    SnackType.success => Icons.check_circle,
    SnackType.error => Icons.error,
    SnackType.warning => Icons.warning_amber_rounded,
    SnackType.info => Icons.info,
  };
  final Color color = switch (type) {
    SnackType.success => const Color(0xFF059669),
    SnackType.error => const Color(0xFFDC2626),
    SnackType.warning => const Color(0xFFD97706),
    SnackType.info => const Color(0xFF334155),
  };

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: color,
        elevation: 6,
        margin: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottomOffset),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: Duration(seconds: type == SnackType.error ? 4 : 2),
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}