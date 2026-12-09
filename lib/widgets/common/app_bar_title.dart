import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import 'app_logo.dart';
import 'role_badge.dart';

class AppBarTitle extends StatelessWidget {
  static const double badgeMinWidth = 250;

  final String role;

  const AppBarTitle({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final showBadge = constraints.maxWidth >= badgeMinWidth;
        return Row(
          children: [
            const AppLogo(size: 34),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                AppConstants.appName,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            if (showBadge) ...[
              const SizedBox(width: 8),
              RoleBadge(role: role),
            ],
          ],
        );
      },
    );
  }
}