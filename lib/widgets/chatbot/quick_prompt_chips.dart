import 'package:flutter/material.dart';

class QuickPromptChips extends StatelessWidget {
  final List<String> prompts;
  final ValueChanged<String> onSelected;
  final bool enabled;

  const QuickPromptChips({
    super.key,
    required this.prompts,
    required this.onSelected,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    if (prompts.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: prompts.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) => ActionChip(
          label: Text(prompts[index]),
          onPressed: enabled ? () => onSelected(prompts[index]) : null,
        ),
      ),
    );
  }
}