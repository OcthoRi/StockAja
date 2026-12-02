import 'package:flutter/material.dart';

class RoleBadge extends StatelessWidget {
  final String role;

  const RoleBadge({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Chip(
      label: Text(role),
      visualDensity: VisualDensity.compact,
      backgroundColor: scheme.primaryContainer,
      side: BorderSide.none,
    );
  }
}